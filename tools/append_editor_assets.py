from pathlib import Path
import sys, zipfile
root=Path(__file__).resolve().parents[1]
with zipfile.ZipFile(sys.argv[1],"a",compression=zipfile.ZIP_DEFLATED) as z:
    known=set(z.namelist())
    for directory in ("assets/ui/new_ui/generated","assets/audio/replacements/generated"):
        folder=root/directory
        if not folder.is_dir():
            raise SystemExit(f"Missing editor resources: {directory}")
        for p in sorted(folder.rglob("*")):
            if p.is_file():
                name=p.relative_to(root).as_posix()
                if name not in known:
                    z.write(p,name)
                    known.add(name)
