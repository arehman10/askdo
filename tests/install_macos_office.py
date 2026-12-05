"""Install LibreOffice Still for the macOS CI runner, retaining Homebrew checksum checks."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess


def main():
    if Path("/Applications/LibreOffice.app/Contents/MacOS/soffice").is_file():
        return
    install = ["brew", "install", "--cask", "libreoffice-still"]
    if subprocess.run(install).returncode == 0:
        return
    meta = json.loads(subprocess.check_output(["brew", "info", "--json=v2", "--cask", "libreoffice-still"]))["casks"][0]
    suffix = meta["url"].split("download.documentfoundation.org/libreoffice/stable/", 1)[1]
    url = "https://ftp.osuosl.org/pub/tdf/libreoffice/stable/" + suffix
    dmg = Path(os.environ["RUNNER_TEMP"]) / "libreoffice-verified.dmg"
    subprocess.run(["curl", "--fail", "--location", "--retry", "2", "--output", str(dmg), url], check=True)
    with dmg.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    if digest != meta["sha256"]:
        raise SystemExit("Independent mirror also differs from the Homebrew SHA-256")
    cache = Path(subprocess.check_output(["brew", "--cache", "--cask", "libreoffice-still"], text=True).strip())
    cache.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(dmg, cache)
    subprocess.run(install, check=True)


if __name__ == "__main__":
    main()
