"""Import the exact prepared sound pack, validating before replacing generated assets."""
from pathlib import Path
import hashlib, io, json, shutil, wave, zipfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "assets/audio/replacements"
ARCHIVE = SOURCE / "SAPERROR_SFX_replacements.zip"
OUT = SOURCE / "generated"
SHA = "79687ecf56bf8e4258cecc44f5ab869242d25f7b913e0715a38bdd51e57468ed"
EVENTS = set("key reveal flood flag unflag fault win loss invalid boot shutdown k30 hum purchase module repair shield reroll scanner rewind cleanse portal rule archive phase anomaly imm_watcher imm_liar imm_loop imm_admin imm_double imm_phantom imm_parasite imm_portal imm_mimic imm_null imm_instability imm_magnet imm_rewrite imm_echo imm_voice_admin menu_click".split())

def sha(data):
    return hashlib.sha256(data).hexdigest()

def main():
    if not ARCHIVE.is_file():
        if OUT.exists():
            shutil.rmtree(OUT)
        print("SFX_PACK pending: previous sounds retained")
        return
    if sha(ARCHIVE.read_bytes()) != SHA:
        raise ValueError("SFX pack SHA-256 mismatch")
    temp = SOURCE / "generated_tmp"
    if temp.exists():
        shutil.rmtree(temp)
    temp.mkdir(parents=True)
    with zipfile.ZipFile(ARCHIVE) as z:
        manifest = z.read("manifest.json")
        records = json.loads(manifest)["events"]
        if len(records) != len(EVENTS) or {r["event"] for r in records} != EVENTS:
            raise ValueError("Unexpected event inventory")
        for r in records:
            event = r["event"]
            if r["file"] != f"wav/{event}.wav" or r["loop"] != (event == "hum"):
                raise ValueError(f"Bad manifest entry: {event}")
            raw = z.read(r["file"])
            if sha(raw) != r["sha256"]:
                raise ValueError(f"Bad WAV checksum: {event}")
            with wave.open(io.BytesIO(raw)) as w:
                if w.getnchannels() != 1 or w.getsampwidth() != 2 or w.getframerate() != (48000 if event == "hum" else 22050):
                    raise ValueError(f"Bad PCM format: {event}")
                duration = w.getnframes() / w.getframerate()
                if not 0.02 < duration < (25.0 if event == "hum" else 2.0):
                    raise ValueError(f"Bad duration: {event}")
            (temp / f"{event}.wav").write_bytes(raw)
        (temp / "manifest.json").write_bytes(manifest)
    if OUT.exists():
        shutil.rmtree(OUT)
    temp.rename(OUT)
    print(f"SFX_PACK imported={len(EVENTS)} verified=sha256")

if __name__ == "__main__":
    main()
