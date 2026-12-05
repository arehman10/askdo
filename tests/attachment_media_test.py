"""Exercise the shipped attachment reader with locally generated files and no model calls."""
import argparse
import base64
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import wave
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "package" if (ROOT / "package").is_dir() else ROOT))
import askdo_attachment as reader


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--work", type=Path, required=True)
    parser.add_argument("--test-tools", type=Path)
    args = parser.parse_args()
    if args.test_tools:
        sys.path.insert(0, str(args.test_tools.resolve()))
    from PIL import Image
    from docx import Document
    from pptx import Presentation
    import pypdf
    results = {}
    for tool, expected in (("ffmpeg", "/opt/homebrew/bin/ffmpeg"), ("whisper-cli", "/usr/local/bin/whisper-cli"),
                           ("soffice", "/Applications/LibreOffice.app/Contents/MacOS/soffice")):
        with mock.patch.object(reader.sys, "platform", "darwin"), mock.patch.object(reader.shutil, "which", return_value=None), \
             mock.patch.object(Path, "is_file", lambda p: p.as_posix() == expected), mock.patch.object(reader.os, "access", return_value=True):
            assert Path(reader.local_program(tool)).as_posix() == expected
    folder = args.work.resolve()
    folder.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="source-", dir=folder) as td:
        work = Path(td)
        def check(name, source, expected, transcript=None):
            manifest = work / (name + ".json")
            mimes = reader.prepare(source, manifest, transcript)
            parts = json.loads(manifest.read_text(encoding="utf-8"))["parts"]
            assert [p["mime"] for p in parts] == mimes
            assert set(mimes) == set(expected), (name, mimes)
            assert all(set(p) == {"data","mime"} for p in parts)
            results[name] = mimes
            return parts

        picture = work / "plot.png"
        Image.new("RGB", (120, 80), "blue").save(picture)
        image_parts = check("picture", picture, ["image/png"])
        assert base64.b64decode(image_parts[0]["data"]) == picture.read_bytes()
        code = work / "instructions.do"
        code.write_text("* Calculate the mean of income.", encoding="utf-8")
        assert check("source", code, ["text/plain"])[0]["data"] == code.read_text()
        doc = Document()
        doc.add_heading("Exercise", level=1)
        doc.add_paragraph("Calculate the mean of income.", style="List Number")
        doc.add_picture(str(picture))
        doc.add_page_break()
        doc.add_paragraph("Report the output in a table.", style="List Number")
        word = work / "instructions.docx"
        doc.save(word)
        doc_parts = check("word", word, ["application/pdf"])
        pdf = work / "exercise.pdf"
        pdf.write_bytes(base64.b64decode(doc_parts[0]["data"]))
        pages = pypdf.PdfReader(pdf).pages
        assert len(pages) == 2 and "mean of income" in pages[0].extract_text() and "output in a table" in pages[1].extract_text()
        assert len(pages[0].images) > 0, "Word drawing lost on PDF rendering"
        assert check("pdf", pdf, ["application/pdf"])[0]["data"] == doc_parts[0]["data"]
        deck = Presentation()
        slide = deck.slides.add_slide(deck.slide_layouts[0])
        slide.shapes.title.text = "Draw an income graph"
        slides = work / "lecture.pptx"
        deck.save(slides)
        slide_parts = check("slides", slides, ["application/pdf"])
        exported = work / "slides.pdf"
        exported.write_bytes(base64.b64decode(slide_parts[0]["data"]))
        assert "Draw an income graph" in pypdf.PdfReader(exported).pages[0].extract_text()
        if os.name == "nt":
            speech = """
Add-Type -AssemblyName System.Speech
$speaker = [System.Speech.Synthesis.SpeechSynthesizer]::new()
try {
    $speaker.Rate = -1
    $speaker.SetOutputToWaveFile($env:ASKDO_TARGET)
    $speaker.Speak("Calculate the average income. Draw a graph of income by region.")
} finally { $speaker.Dispose() }
"""
            spoken = work / "teacher.wav"
            assert reader.powershell(speech, {"ASKDO_TARGET": str(spoken)}).returncode == 0
            parts = check("audio_local_speech", spoken, ["text/plain"])
            print("Local recognizer:", parts[0]["data"][:200], flush=True)
            assert "income" in parts[0]["data"].lower(), "Speech not meaningfully recognized"
            audio = work / "teacher.mp3"
            ffmpeg = reader.ffmpeg_exe()
            subprocess.run([ffmpeg, "-loglevel", "error", "-i", str(spoken), str(audio)], check=True)
            assert "income" in check("compressed_audio", audio, ["text/plain"])[0]["data"].lower()
            movie = work / "lesson.mp4"
            subprocess.run([ffmpeg, "-loglevel", "error", "-f", "lavfi", "-i", "testsrc2=size=160x120:rate=4",
                            "-i", str(spoken), "-c:v", "libx264", "-c:a", "aac", "-shortest", str(movie)], check=True)
            movie_parts = check("movie_sound_and_frames", movie, ["text/plain","image/jpeg"])
            assert "income" in movie_parts[0]["data"].lower()
            assert any(p["data"].startswith("Video frame near") for p in movie_parts)
            assert any(base64.b64decode(p["data"]).startswith(b"\xff\xd8") for p in movie_parts if p["mime"] == "image/jpeg")
            notes = work / "lecture.txt"
            notes.write_text("Compare income across regions.", encoding="utf-8")
            assert notes.read_text() in check("movie_user_transcript", movie, ["text/plain","image/jpeg"], notes)[0]["data"]
            silent = work / "silent.mp4"
            subprocess.run([ffmpeg, "-loglevel", "error", "-i", str(movie), "-c:v", "copy", "-an", str(silent)], check=True)
            assert "no audio track" in check("silent_video", silent, ["text/plain","image/jpeg"])[0]["data"]
        else:
            ffmpeg = reader.ffmpeg_exe()
            note = work / "captions.txt"
            note.write_text("Count the observations by region.", encoding="utf-8")
            wav = work / "audio.wav"
            with wave.open(str(wav), "wb") as handle:
                handle.setparams((1, 2, 16000, 0, "NONE", "PCM"))
                handle.writeframes(bytes(32000))
            assert note.read_text() in check("audio_user_transcript", wav, ["text/plain"], note)[0]["data"]
            mp3 = work / "audio.mp3"
            subprocess.run([ffmpeg, "-loglevel", "error", "-i", str(wav), str(mp3)], check=True)
            check("compressed_audio_user_transcript", mp3, ["text/plain"], note)
            movie = work / "frames.mp4"
            subprocess.run([ffmpeg, "-loglevel", "error", "-f", "lavfi", "-i", "testsrc2=size=160x120:rate=4",
                            "-t", "7", "-c:v", "libx264", str(movie)], check=True)
            frames = check("silent_video", movie, ["text/plain", "image/jpeg"])
            assert "no audio track" in frames[0]["data"]
            assert sum(p["mime"] == "image/jpeg" for p in frames) == 2
            assert note.read_text() in check("movie_user_transcript", movie, ["text/plain", "image/jpeg"], note)[0]["data"]
        code.write_text("x" * 120001, encoding="utf-8")
        try:
            reader.prepare(code, work/"oversize.json")
            raise AssertionError("Oversize instructions accepted")
        except reader.PreparationError:
            assert not (work/"oversize.json").exists()
    result = {"passed": sorted(results), "model_calls": 0}
    (folder / "media-checks.json").write_text(json.dumps(result, indent=2), encoding="utf-8")
    print(json.dumps(result))


if __name__ == "__main__":
    main()
