"""Check a 3.1 DEV22 merge over 3.0 DEV49. Optionally rebuild the v36 data in temporary storage."""
from pathlib import Path
import os
import hashlib
import subprocess
import sys

here = Path(__file__).resolve().parent
root = here.parents[1]
data = root / "FantasyGlassSpotter_Data"


def main():
    if len(sys.argv) > 2:
        raise SystemExit("Usage: verify_3_1.py [original-v36.zip]")
    entries = (here / "3.1.sha256").read_text(encoding="utf-8").splitlines()
    bad = []
    for line in entries:
        expected, name = line.split("  ", 1)
        path = root / name
        if root not in path.resolve().parents or not path.is_file():
            bad.append("Missing or outside addon root  " + name)
        elif hashlib.sha256(path.read_bytes()).hexdigest() != expected:
            bad.append("Changed  " + name)
    if bad:
        raise SystemExit("\n".join(bad))
    print(f"Version 3.1 DEV22 verified {len(entries)} stock files", flush=True)
    if len(sys.argv) == 2:
        pack = Path(sys.argv[1]).resolve()
        if hashlib.sha256(pack.read_bytes()).hexdigest() != "3d5da79a0481ed6961526dc865e4800d5d28999632b6f0a3320485b2d932bb52":
            raise SystemExit("Expected the original v36 ZIP")
        subprocess.run([sys.executable, "-B", str(data / "verify_dev46.py"), str(pack)], check=True,
                       env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"))


if __name__ == "__main__":
    main()
