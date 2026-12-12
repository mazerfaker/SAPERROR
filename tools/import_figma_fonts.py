"""Acquire upstream font releases used by the revised Figma BOOT frame.
Do not claim these versions are byte-identical to the artist's installed copies.
Run in a network-enabled private repository CI runner.
"""
from pathlib import Path, PurePosixPath
import hashlib
import io
import json
import urllib.request
import zipfile
from fontTools.ttLib import TTFont

DEST = Path("assets/fonts/figma")
DOT_BASE = "https://raw.githubusercontent.com/google/fonts/d5ef175583bb5f7a3b01bc6c4603dd4a1f445f34/ofl/dotgothic16/"
DOT_SHA1 = "844fc6373c3d5716eb9bde1d0663d8fffa4f8f06"
PIXEL_URL = "https://opengameart.org/sites/default/files/public_pixel_font_1_24.zip"

def get(url):
    request = urllib.request.Request(url, headers={"User-Agent": "SAPERROR-font-source-audit/1.0"})
    with urllib.request.urlopen(request, timeout=60) as response:
        data = response.read(12 * 1024 * 1024 + 1)
    if not data or len(data) > 12 * 1024 * 1024:
        raise ValueError(f"Unexpected download size: {url}")
    return data

def sha(data):
    return hashlib.sha256(data).hexdigest()

def validate(data, family, required):
    with TTFont(io.BytesIO(data)) as font:
        name = font["name"]
        families = {r.toUnicode() for r in name.names if r.nameID in (1, 16)}
        styles = {r.toUnicode() for r in name.names if r.nameID in (2, 17)}
        assert family in families, (family, families)
        assert "Regular" in styles, styles
        cmap = font.getBestCmap()
        missing = sorted({c for c in required if ord(c) not in cmap})
        assert not missing, (family, "missing glyphs", missing)
        return dict(family=family, styles=sorted(styles), versions=sorted({r.toUnicode() for r in name.names if r.nameID == 5}))

def main():
    dot = get(DOT_BASE + "DotGothic16-Regular.ttf")
    git_hash = hashlib.sha1(f"blob {len(dot)}\0".encode() + dot).hexdigest()
    assert git_hash == DOT_SHA1, (git_hash, DOT_SHA1)
    dot_license = get(DOT_BASE + "OFL.txt")
    assert b"SIL OPEN FONT LICENSE" in dot_license.upper()
    pixel_zip = get(PIXEL_URL)
    with zipfile.ZipFile(io.BytesIO(pixel_zip)) as z:
        candidates = [n for n in z.namelist() if PurePosixPath(n).name.lower() == "publicpixel.ttf" and not n.startswith("__MACOSX/")]
        assert len(candidates) == 1, ("expected original PublicPixel.ttf", candidates)
        pixel = z.read(candidates[0])
        licenses = [n for n in z.namelist() if PurePosixPath(n).name.lower() in ("license.txt", "license.md", "licence.txt", "cc0.txt") and not n.startswith("__MACOSX/")]
        assert licenses, "No original license text in Public Pixel release"
        pixel_license = z.read(licenses[0])
        assert b"creative commons" in pixel_license.lower() or b"cc0" in pixel_license.lower(), "Unexpected license"
    title_required = "ACT 1 // BOOT"
    body_required = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789АБВГҐДЕЄЖЗИІЇЙКЛМНОПРСТУФХЦЧШЩЬЮЯабвгґдеєжзиіїйклмнопрстуфхцчшщьюя←–'?!.,:/"
    manifest = {"note": "Upstream font releases; artist's exact Figma-installed versions have not been compared.", "files": [
        {"filename": "DotGothic16-Regular.ttf", "sha256": sha(dot), "source": DOT_BASE + "DotGothic16-Regular.ttf", "license": "OFL-1.1", "git_blob_sha1": git_hash, **validate(dot, "DotGothic16", title_required)},
        {"filename": "PublicPixel.ttf", "sha256": sha(pixel), "source": PIXEL_URL, "source_zip_sha256": sha(pixel_zip), "license": "CC0-1.0", **validate(pixel, "Public Pixel", body_required)}
    ]}
    DEST.mkdir(parents=True, exist_ok=True)
    (DEST / "DotGothic16-Regular.ttf").write_bytes(dot)
    (DEST / "PublicPixel.ttf").write_bytes(pixel)
    (DEST / "DotGothic16-OFL.txt").write_bytes(dot_license)
    (DEST / "PublicPixel-LICENSE.txt").write_bytes(pixel_license)
    (DEST / "SOURCES.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("FIGMA_FONT_ACQUISITION_QA files=2 families=2 glyphs=verified")
    for item in manifest["files"]:
        print(item["filename"], item["sha256"], item["versions"])

if __name__ == "__main__":
    main()
