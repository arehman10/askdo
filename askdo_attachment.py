"""Prepare selected files locally for askdo's document-aware draft request."""
import base64
import json
import math
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys
import tempfile
import wave

MIB = 1024 * 1024
MAX_BYTES = 16 * MIB
MAX_TEXT = 120_000
OFFICE = {".doc", ".docx", ".rtf", ".odt", ".ppt", ".pptx", ".odp"}
TEXT = {".txt", ".md", ".do", ".ado", ".log", ".csv", ".tsv", ".json"}
IMAGES = {".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg",
          ".webp": "image/webp"}
AUDIO = {".wav": "wav", ".mp3": "mp3", ".m4a": "mov", ".flac": "flac",
         ".ogg": "ogg", ".opus": "ogg", ".aac": "aac"}
VIDEO = {".mp4": "mov", ".mov": "mov", ".m4v": "mov", ".webm": "matroska",
         ".mkv": "matroska", ".avi": "avi"}


class PreparationError(Exception):
    pass


def local_program(name):
    """Finder-launched Stata may have a shorter PATH than a Mac terminal."""
    resolved = shutil.which(name)
    if resolved or sys.platform != "darwin":
        return resolved
    candidates = [Path("/opt/homebrew/bin") / name, Path("/usr/local/bin") / name]
    if name == "soffice":
        for apps in (Path("/Applications"), Path.home() / "Applications"):
            candidates.append(apps / "LibreOffice.app/Contents/MacOS/soffice")
    return next((str(p) for p in candidates if p.is_file() and os.access(p, os.X_OK)), None)


def run_local(command, timeout=120, variables=None):
    env = os.environ.copy()
    for name in ("OPENAI_API_KEY", "ANTHROPIC_API_KEY"):
        env.pop(name, None)
    env.update(variables or {})
    try:
        return subprocess.run(command, stdin=subprocess.DEVNULL, capture_output=True,
                              timeout=timeout, env=env, check=False,
                              creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    except subprocess.TimeoutExpired as exc:
        raise PreparationError("The local file reader timed out. Try a shorter file.") from exc


def powershell(script, variables, timeout=120):
    shell = Path(os.environ["SystemRoot"]) / "System32/WindowsPowerShell/v1.0/powershell.exe"
    fixed = "$ErrorActionPreference = 'Stop'\n[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)\n"
    encoded = base64.b64encode((fixed + script).encode("utf-16le")).decode("ascii")
    return run_local([str(shell), "-NoProfile", "-NonInteractive", "-STA",
                      "-EncodedCommand", encoded], timeout=timeout, variables=variables)


WORD_PDF = """
$app = $null
$doc = $null
$previousLinks = $null
try {
    $app = New-Object -ComObject Word.Application
    $app.Visible = $false
    $app.DisplayAlerts = 0
    $app.AutomationSecurity = 3
    $previousLinks = $app.Options.UpdateLinksAtOpen
    $app.Options.UpdateLinksAtOpen = $false
    $doc = $app.Documents.Open($env:ASKDO_SOURCE, $false, $true, $false)
    $doc.ExportAsFixedFormat($env:ASKDO_TARGET, 17)
} finally {
    if ($doc) { $discard = 0; $doc.Close([ref]$discard) }
    if ($app) {
        if ($null -ne $previousLinks) { $app.Options.UpdateLinksAtOpen = $previousLinks }
        $app.Quit()
    }
}
"""

SLIDES_PDF = """
$app = $null
$deck = $null
$alreadyRunning = [bool](Get-Process POWERPNT -ErrorAction SilentlyContinue)
$oldAlerts = $null
$oldSecurity = $null
try {
    $app = New-Object -ComObject PowerPoint.Application
    $oldAlerts = $app.DisplayAlerts
    $oldSecurity = $app.AutomationSecurity
    $app.AutomationSecurity = 3
    $app.DisplayAlerts = 1
    $deck = $app.Presentations.Open($env:ASKDO_SOURCE, -1, 0, 0)
    $deck.SaveAs($env:ASKDO_TARGET, 32)
} finally {
    if ($deck) { $deck.Close() }
    if ($app) {
        if ($null -ne $oldAlerts) { $app.DisplayAlerts = $oldAlerts }
        if ($null -ne $oldSecurity) { $app.AutomationSecurity = $oldSecurity }
        if (-not $alreadyRunning -and $app.Presentations.Count -eq 0) { $app.Quit() }
    }
}
"""


def office_pdf(source, scratch):
    out = scratch / "pages.pdf"
    # Use a private LibreOffice profile so a reader's existing application stays untouched.
    office = local_program("soffice") or local_program("libreoffice")
    if not office and os.name == "nt":
        candidate = Path(os.environ.get("ProgramFiles", "")) / "LibreOffice/program/soffice.exe"
        if candidate.is_file():
            office = str(candidate)
    if office:
        local = scratch / ("pages" + source.suffix.lower())
        shutil.copyfile(source, local)
        result = run_local([office, "-env:UserInstallation=" + (scratch / "profile").as_uri(),
                            "--headless", "--convert-to", "pdf", "--outdir", str(scratch), str(local)])
        if result.returncode == 0 and out.is_file() and out.stat().st_size:
            return out
    if os.name == "nt":
        script = SLIDES_PDF if source.suffix.lower() in {".ppt", ".pptx", ".odp"} else WORD_PDF
        result = powershell(script, {"ASKDO_SOURCE": str(source), "ASKDO_TARGET": str(out)})
        if result.returncode == 0 and out.is_file() and out.stat().st_size:
            return out
    raise PreparationError("Could not render the document. Install LibreOffice, use Microsoft Office on Windows, or export the document to PDF.")


def read_text(path):
    if path.stat().st_size > 4 * MAX_TEXT + 4:
        raise PreparationError("Text exceeds the attachment limit of 120,000 characters. Select a shorter file.")
    data = path.read_bytes()
    try:
        encoding = "utf-16" if data.startswith((b"\xff\xfe", b"\xfe\xff")) else "utf-8-sig"
        text = data.decode(encoding).strip()
    except UnicodeError as exc:
        raise PreparationError("Save the text or transcript as UTF-8 or Unicode text and try again.") from exc
    if not text or "\x00" in text:
        raise PreparationError("The selected text or transcript is empty or contains binary data.")
    return text


def ffmpeg_exe():
    binary = local_program("ffmpeg")
    if binary:
        return binary
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except (ImportError, RuntimeError) as exc:
        raise PreparationError("Install FFmpeg on PATH, or install imageio-ffmpeg in Stata's Python, to read video or compressed audio.") from exc


def ffmpeg_input(path, demuxer):
    return [ffmpeg_exe(), "-nostdin", "-hide_banner", "-protocol_whitelist", "file,pipe",
            "-f", demuxer, "-i", str(path)]


def media_info(command):
    # FFmpeg reports stream metadata on stderr; a probe with no output returns nonzero.
    result = run_local(command)
    detail = result.stderr.decode("utf-8", errors="replace")
    match = re.search(r"Duration:\s*(\d+):(\d+):(\d+(?:\.\d+)?)", detail)
    if not match:
        raise PreparationError("FFmpeg could not read the media duration. Export a regular audio or video file and try again.")
    hours, minutes, seconds = map(float, match.groups())
    duration = hours * 3600 + minutes * 60 + seconds
    if duration <= 0 or duration > 3600:
        raise PreparationError("Use a media clip longer than zero and no more than 60 minutes.")
    return duration, bool(re.search(r"Stream #\d+:\d+[^\r\n]*?: Audio:", detail))


WINDOWS_TRANSCRIBE = """
Add-Type -AssemblyName System.Speech
$installed = @([System.Speech.Recognition.SpeechRecognitionEngine]::InstalledRecognizers())
if (-not $installed.Count) { exit 2 }
$selected = $installed | Where-Object { $_.Culture.Name -eq [Globalization.CultureInfo]::CurrentUICulture.Name } | Select-Object -First 1
if (-not $selected) { $selected = $installed[0] }
$engine = [System.Speech.Recognition.SpeechRecognitionEngine]::new($selected)
try {
    $engine.LoadGrammar([System.Speech.Recognition.DictationGrammar]::new())
    $engine.SetInputToWaveFile($env:ASKDO_WAVE)
    $null = Register-ObjectEvent $engine SpeechRecognized -SourceIdentifier AskdoWords
    $null = Register-ObjectEvent $engine RecognizeCompleted -SourceIdentifier AskdoFinished
    $engine.RecognizeAsync([System.Speech.Recognition.RecognizeMode]::Multiple)
    $end = Wait-Event -SourceIdentifier AskdoFinished -Timeout 1750
    if (-not $end -or $end.SourceEventArgs.Error) { exit 2 }
    foreach ($eventRecord in @(Get-Event -SourceIdentifier AskdoWords -ErrorAction SilentlyContinue)) {
        [Console]::WriteLine($eventRecord.SourceEventArgs.Result.Text)
    }
} finally { $engine.Dispose() }
"""


def transcribe(wav, scratch):
    model = os.environ.get("ASKDO_WHISPER_MODEL")
    if model:
        cli = local_program("whisper-cli")
        if not cli or not Path(model).expanduser().is_file():
            raise PreparationError("ASKDO_WHISPER_MODEL needs an installed local model file and whisper-cli on PATH.")
        prefix = scratch / "speech"
        result = run_local([cli, "-m", str(Path(model).expanduser().resolve()), "-f", str(wav),
                            "-l", "auto", "-otxt", "-of", str(prefix)], timeout=1800)
        if result.returncode == 0 and prefix.with_suffix(".txt").is_file():
            transcript = prefix.with_suffix(".txt").read_text(encoding="utf-8-sig").strip()
            if transcript:
                return transcript
    elif os.name == "nt":
        result = powershell(WINDOWS_TRANSCRIBE, {"ASKDO_WAVE": str(wav)}, timeout=1800)
        transcript = result.stdout.decode("utf-8", errors="replace").strip()
        if result.returncode == 0 and transcript:
            return transcript
    raise PreparationError("Local speech recognition produced no usable transcript. Supply transcript(filename.txt), or configure whisper-cli and ASKDO_WHISPER_MODEL. Windows also supports an installed desktop speech recognizer.")


def compatible_wave(path):
    if path.suffix.lower() != ".wav":
        return False
    try:
        with wave.open(str(path), "rb") as audio:
            if audio.getnframes() <= 0 or audio.getnframes() > audio.getframerate() * 3600:
                raise PreparationError("Use a nonempty audio clip of at most 60 minutes.")
            return audio.getsampwidth() == 2 and audio.getframerate() == 16000 and audio.getnchannels() == 1
    except (wave.Error, EOFError):
        return False


def media_parts(path, sidecar, scratch):
    ext = path.suffix.lower()
    is_video = ext in VIDEO
    command = None
    has_audio = True
    if is_video or not compatible_wave(path):
        command = ffmpeg_input(path, VIDEO.get(ext) or AUDIO[ext])
        duration, has_audio = media_info(command)
    parts = []
    if sidecar:
        parts.append(("text/plain", "User-supplied transcript:\n" + read_text(sidecar)))
    elif has_audio:
        wav = path
        if command:
            wav = scratch / "speech.wav"
            result = run_local(command + ["-map", "0:a:0", "-vn", "-ac", "1", "-ar", "16000",
                                          "-c:a", "pcm_s16le", str(wav)], timeout=300)
            if result.returncode or not wav.is_file():
                raise PreparationError("FFmpeg could not extract the audio track.")
        parts.append(("text/plain", "Locally recognized speech (may contain transcription errors):\n" +
                      transcribe(wav, scratch)))
    else:
        parts.append(("text/plain", "This video has no audio track."))
    if is_video:
        count = min(16, max(1, math.ceil(duration / 5)))
        parts.append(("text/plain", f"Video length {duration:.2f} seconds. {count} sampled still frames follow; activity between these times is not represented."))
        for index in range(count):
            at = index * duration / count
            frame = scratch / f"frame-{index:02}.jpg"
            # Input seeking avoids decoding the entire video for each image.
            seek = command.index("-i")
            args = command[:seek] + ["-ss", f"{at:.4f}"] + command[seek:]
            result = run_local(args + ["-map", "0:v:0", "-frames:v", "1", "-vf",
                                       "scale=w='min(1280,iw)':h='min(1280,ih)':force_original_aspect_ratio=decrease",
                                       "-q:v", "4", str(frame)])
            if result.returncode or not frame.is_file() or not frame.stat().st_size:
                raise PreparationError(f"FFmpeg could not extract the video frame near {at:.2f} seconds.")
            parts.extend([("text/plain", f"Video frame near {at:.2f} seconds:"), ("image/jpeg", frame)])
    return parts


def binary_part(path, mime):
    if path.stat().st_size > MAX_BYTES:
        raise PreparationError("The prepared attachment exceeds 16 MiB. Use a smaller file.")
    data = path.read_bytes()
    signatures = {"application/pdf": data.startswith(b"%PDF-"), "image/png": data.startswith(b"\x89PNG\r\n\x1a\n"),
                  "image/jpeg": data.startswith(b"\xff\xd8\xff"), "image/webp": data[:4] == b"RIFF" and data[8:12] == b"WEBP"}
    if not signatures[mime]:
        raise PreparationError("The file contents do not match the selected PDF or image format.")
    return data


def prepare(source, manifest, transcript=None):
    path = Path(source).resolve(strict=True)
    manifest = Path(manifest)
    sidecar = Path(transcript).resolve(strict=True) if transcript else None
    if manifest.resolve() in {path, sidecar}:
        raise PreparationError("The temporary manifest must be separate from the source and transcript.")
    if not path.is_file() or path.stat().st_size == 0:
        raise PreparationError("Choose a nonempty local file.")
    ext = path.suffix.lower()
    if sidecar and ext not in AUDIO and ext not in VIDEO:
        raise PreparationError("transcript() is available with audio or video.")
    if path.stat().st_size > 512 * MIB:
        raise PreparationError("Choose a file of 512 MiB or less.")
    with tempfile.TemporaryDirectory(prefix="askdo-media-", dir=manifest.parent) as temp:
        scratch = Path(temp)
        if ext in OFFICE or ext == ".pdf":
            parts = [("application/pdf", path if ext == ".pdf" else office_pdf(path, scratch))]
        elif ext in IMAGES:
            parts = [(IMAGES[ext], path)]
        elif ext in TEXT:
            parts = [("text/plain", read_text(path))]
        elif ext in AUDIO or ext in VIDEO:
            parts = media_parts(path, sidecar, scratch)
        else:
            raise PreparationError("Unsupported attachment. Use a PDF, Word document, slide deck, PNG, JPEG, WebP, plain text, or supported audio/video file.")
        normalized = []
        total = chars = 0
        for mime, item in parts:
            if mime == "text/plain":
                chars += len(item)
                total += len(item.encode("utf-8"))
                value = item
            else:
                content = binary_part(item, mime)
                total += len(content)
                value = base64.b64encode(content).decode("ascii")
            if total > MAX_BYTES or chars > MAX_TEXT:
                raise PreparationError("The prepared attachment exceeds 16 MiB or 120,000 text characters. Select a shorter input.")
            normalized.append({"mime": mime, "data": value})
        data = json.dumps({"version": 1, "parts": normalized}, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
        if len(data) > 24 * MIB:
            raise PreparationError("The encoded attachment exceeds 24 MiB. Select a smaller input.")
        stage = scratch / "manifest.json"
        stage.write_bytes(data)
        os.replace(stage, manifest)
    return [entry["mime"] for entry in normalized]


def stata_entry():
    from sfi import Macro
    cwd = Path(Macro.getLocal("askdo_workdir"))
    try:
        source = cwd / Path(Macro.getLocal("using")).expanduser()
        target = cwd / Macro.getLocal("manifest")
        textfile = Macro.getLocal("transcript")
        mimes = prepare(source, target, cwd / Path(textfile).expanduser() if textfile else None)
        Macro.setLocal("askdo_prepared_parts", str(len(mimes)))
    except (OSError, PreparationError) as exc:
        Macro.setLocal("askdo_prepare_error", str(exc))


if __name__ == "__main__":
    stata_entry()
