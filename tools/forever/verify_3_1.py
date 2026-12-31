"""Check a 4.3 Reforged Final source tree. Optionally rebuild the v39 data in temporary storage."""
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
        raise SystemExit("Usage: verify_3_1.py [original-v39.zip]")
    entries = (here / "3.1.sha256").read_text(encoding="utf-8").splitlines()
    if len(entries) != 290:
        raise SystemExit("Expected all 290 entries in the 4.3 Reforged Final manifest")
    bad = []
    names = {}
    folders = ("FantasyGlassSpotter", "FantasyGlassSpotter_Data")
    for line in entries:
        expected, name = line.split("  ", 1)
        key = name.casefold()
        parts = name.split("/")
        if key in names or parts[0] not in folders or any(x in ("", ".", "..") for x in parts) or chr(92) in name:
            bad.append("Duplicate or invalid manifest path  " + name)
            continue
        names[key] = name
        path = root / name
        if root not in path.resolve().parents or not path.is_file():
            bad.append("Missing or outside addon root  " + name)
        elif hashlib.sha256(path.read_bytes()).hexdigest() != expected:
            bad.append("Changed  " + name)
    # The manifest is a developer consistency check. Extra user files are allowed.
    for folder in folders:
        toc = f"{folder}/{folder}.toc"
        if names.get(toc.casefold()) != toc or not (root / toc).is_file():
            bad.append("Missing TOC  " + toc)
            continue
        lines = [s.strip() for s in (root / toc).read_text(encoding="utf-8-sig").splitlines()]
        fields = {"Version": "4.3", "X-Build": "Reforged Final", "Interface": "16001"}
        if folder == folders[0]:
            fields.update(SavedVariables="FantasyGlassSpotterDB",
                          SavedVariablesPerCharacter="FantasyGlassSpotterFarmDB")
        else:
            fields.update(Dependencies=folders[0], LoadOnDemand="1")
        for field, value in fields.items():
            prefix = "## " + field + ":"
            if [s[len(prefix):].strip() for s in lines if s.startswith(prefix)] != [value]:
                bad.append("Unexpected " + field + " in " + toc)
        loads = set()
        order = []
        for line in lines:
            if not line or line.startswith("#"):
                continue
            item = folder + "/" + line.replace(chr(92), "/")
            if item in loads or names.get(item.casefold()) != item or "/tests/" in item.casefold():
                bad.append("Invalid or duplicate TOC entry  " + item)
            loads.add(item)
            order.append(item)
        if folder == folders[0] and f"{folder}/Installation.lua" not in loads:
            bad.append("Missing installation check in main TOC")
        if folder == folders[0]:
            required = [f"{folder}/{m}.lua" for m in ("Core", "Integrity", "Theme", "Tools",
                        "InterfaceProfiles", "SettingsView", "FarmPicks", "FieldRoute", "FarmTrends", "QuickPlan", "FarmAssist", "FarmReport", "MiniTracker", "FarmHome", "ReforgedUI", "FarmDashboard", "Installation", "Slash")]
        else:
            required = [f"{folder}/{m}.lua" for m in ("Spawns", "Forever", "ForeverCommunity",
                        "ForeverGathering", "ForeverContainers", "FieldIndex")]
        if [name for name in order if name in required] != required:
            bad.append("Missing or reordered required modules in " + toc)
    if bad:
        raise SystemExit("\n".join(bad))
    print(f"Version 4.3 Reforged Final verified {len(entries)} merged files", flush=True)
    if len(sys.argv) == 2:
        pack = Path(sys.argv[1]).resolve()
        if hashlib.sha256(pack.read_bytes()).hexdigest() != "ea7cc0c1cc613fe60b0acc26db076ad34d2034fddc164639a53efca44c221511":
            raise SystemExit("Expected the original v39 ZIP")
        subprocess.run([sys.executable, "-B", str(data / "verify_dev46.py"), str(pack)], check=True,
                       env=dict(os.environ, PYTHONDONTWRITEBYTECODE="1"))


if __name__ == "__main__":
    main()
