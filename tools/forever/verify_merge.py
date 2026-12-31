"""Verify a 4.3 Reforged Final cumulative ZIP without extracting it or loading addon code.

Run the verifier from the reviewed developer source tree. Supply --baseline
if the original project's Tools/DEV49.json lives elsewhere.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import stat
import zipfile

HERE = Path(__file__).resolve().parent
MANIFEST = "FantasyGlassSpotter/tests/3.1.sha256"
FOLDERS = {"FantasyGlassSpotter", "FantasyGlassSpotter_Data"}


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def digest(stream):
    h = hashlib.sha256()
    for chunk in iter(lambda: stream.read(65536), b""):
        h.update(chunk)
    return h.hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("--baseline", type=Path, default=HERE.parents[2] / "Tools" / "DEV49.json")
    args = parser.parse_args()
    require(args.baseline.is_file(), "Pass --baseline with the original project's Tools/DEV49.json")
    baseline = json.loads(args.baseline.read_bytes())
    require(isinstance(baseline, dict) and len(baseline) == 174, "Expected the 3.0 DEV49 inventory")
    local = (HERE / "3.1.sha256").read_bytes()
    target = {MANIFEST: hashlib.sha256(local).hexdigest()}
    for line in local.decode("utf-8").splitlines():
        sha, sep, name = line.partition("  ")
        parts = name.split("/")
        require(sep and re.fullmatch(r"[a-f0-9]{64}", sha) and name not in target and
                len(parts) > 1 and parts[0] in FOLDERS and not any(p in ("", ".", "..") for p in parts)
                and "\\" not in name and ":" not in name, "Malformed developer manifest")
        target[name] = sha
    require(len(target) == 291 and len({s.casefold() for s in target}) == len(target),
            "Incomplete or conflicting 4.3 Reforged Final manifest")
    require(baseline.keys() <= target.keys(), "This merge would require deleting a base file")
    expected = {n for n, sha in target.items() if baseline.get(n) != sha}
    with zipfile.ZipFile(args.archive) as archive:
        entries = archive.infolist()
        require(len(entries) == len(expected) and {e.filename for e in entries} == expected,
                "Missing, duplicate, extra or unchanged archive member")
        for e in entries:
            require(not (e.is_dir() or stat.S_ISLNK(e.external_attr >> 16) or e.flag_bits & 1)
                    and e.orig_filename == e.filename, "Unsupported entry " + e.filename)
            with archive.open(e) as stream:
                require(digest(stream) == target[e.filename], "Changed archive member " + e.filename)
    with args.archive.open("rb") as stream:
        print(f"4.3 Reforged Final verified {len(expected)} merge files, {len(target)} resulting files, SHA-256 {digest(stream)}")


if __name__ == "__main__":
    main()
