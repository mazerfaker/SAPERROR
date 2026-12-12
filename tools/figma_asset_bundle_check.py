"""Read-only preflight for individual Figma SVG exports. Not an origin certificate."""
import hashlib
import json
import pathlib
import re
import sys
import xml.etree.ElementTree as ET
import zipfile

ROOT = pathlib.Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "docs/figma-ui-audit/asset-export-manifest.json"

def inspect(path):
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    expected = {e["export_filename"]: e for e in manifest["entries"]}
    found = {}
    errors = []
    with zipfile.ZipFile(path) as archive:
        for entry in archive.infolist():
            if entry.is_dir():
                continue
            name = pathlib.PurePosixPath(entry.filename).name
            if name in {".DS_Store", "Thumbs.db"} or entry.filename.startswith("__MACOSX/"):
                continue
            if name not in expected:
                errors.append(f"Unexpected file: {entry.filename}")
                continue
            if name in found:
                errors.append(f"Duplicate: {name}")
                continue
            if entry.file_size <= 0 or entry.file_size > 10 * 1024 * 1024:
                errors.append(f"Invalid file size: {name}")
                continue
            data = archive.read(entry)
            if re.search(rb"<!DOCTYPE|<!ENTITY", data, re.I):
                errors.append(f"XML external entity/DTD forbidden: {name}")
                continue
            try:
                svg = ET.fromstring(data)
            except ET.ParseError as exc:
                errors.append(f"Invalid SVG {name}: {exc}")
                continue
            if svg.tag != "{http://www.w3.org/2000/svg}svg":
                errors.append(f"SVG root required: {name}")
                continue
            for el in svg.iter():
                if el.tag.rsplit("}", 1)[-1] in {"script", "foreignObject"}:
                    errors.append(f"Unsupported active SVG content: {name}")
                for key, value in el.attrib.items():
                    if key.rsplit("}", 1)[-1] == "href" and not value.startswith(("#", "data:image/")):
                        errors.append(f"External SVG reference: {name}")
                    if re.search(r"url\(\s*['\"]?(?:https?:|file:|//)", value, re.I):
                        errors.append(f"External SVG URL: {name}")
            width = svg.get("width")
            height = svg.get("height")
            viewbox = svg.get("viewBox")
            if not width or not height:
                errors.append(f"Explicit SVG width and height required: {name}")
            def numeric(value):
                match = re.fullmatch(r"([0-9.]+)(?:px)?", value or "")
                return float(match.group(1)) if match else None
            try:
                w, h = numeric(width), numeric(height)
            except ValueError:
                w, h = None, None
            if w is None or h is None or w <= 0 or h <= 0:
                errors.append(f"Non-positive or non-pixel SVG dimensions: {name}")
            elif (w >= 1425 and h >= 961) or (w >= 1920 and h >= 1080):
                errors.append(f"Whole-screen export suspected: {name}")
            found[name] = dict(node_id=expected[name]["node_id"], sha256=hashlib.sha256(data).hexdigest(),
                               bytes=len(data), width=width, height=height, viewBox=viewbox)
    errors.extend(f"Missing: {name}" for name in sorted(expected.keys() - found.keys()))
    return dict(expected=len(expected), found=len(found), files=found, errors=errors,
                warning="Structural preflight only; verify original export provenance and visual match separately.")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Usage: python tools/figma_asset_bundle_check.py exports.zip")
    result = inspect(sys.argv[1])
    print(json.dumps(result, indent=2, ensure_ascii=False))
    sys.exit(1 if result["errors"] else 0)
