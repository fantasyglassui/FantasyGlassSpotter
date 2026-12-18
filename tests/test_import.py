"""Checks tools/import_wowforever.py on a tiny made-up pack. Prints PASS/FAIL lines.

usage: python3 -I tests/test_import.py
"""
import os, pathlib, sqlite3, subprocess, sys, tempfile, zipfile

ROOT = pathlib.Path(__file__).resolve().parent.parent
TOOL = ROOT / "tools" / "import_wowforever.py"
failed = False

def ok(cond, msg):
    global failed
    print(("PASS " if cond else "FAIL ") + msg)
    if not cond:
        failed = True

def make_pack(tmp):
    db = os.path.join(tmp, "wowforever.sqlite")
    c = sqlite3.connect(db)
    c.executescript("""
    CREATE TABLE zones (id INTEGER, type INTEGER);
    CREATE TABLE npcs (id INTEGER, name_en TEXT, name_fr TEXT, level_min INTEGER, level_max INTEGER, classification TEXT, roles TEXT);
    CREATE TABLE objects (id INTEGER, name_en TEXT, name_fr TEXT);
    CREATE TABLE positions (type TEXT, id INTEGER, zone INTEGER, x REAL, y REAL);
    CREATE TABLE loot (type TEXT, id INTEGER, item INTEGER, profession INTEGER, drops INTEGER, opened INTEGER, quantity INTEGER);
    CREATE TABLE items (id INTEGER, name_en TEXT, name_fr TEXT, name_de TEXT, name_ru TEXT, name_cn TEXT, class INTEGER);
    INSERT INTO zones VALUES (1429, 3);
    INSERT INTO npcs VALUES (900001, 'Pack Wolf', NULL, 5, 6, 'normal', NULL);
    INSERT INTO npcs VALUES (900002, 'Pack Vendor', NULL, 10, 10, 'normal', 'vendor');
    INSERT INTO npcs VALUES (900003, 'Off Map', NULL, 5, 5, 'normal', NULL);
    INSERT INTO positions VALUES ('npc', 900001, 1429, 0.40, 0.50);
    INSERT INTO positions VALUES ('npc', 900002, 1429, 0.20, 0.20);
    INSERT INTO positions VALUES ('npc', 900003, 1429, 1.70, 0.20);
    INSERT INTO objects VALUES (35591, 'Fishing Bobber', NULL);
    INSERT INTO objects VALUES (1617, NULL, 'Feuillargent');
    INSERT INTO objects VALUES (1618, 'Peacebloom', NULL);
    INSERT INTO positions VALUES ('object', 35591, 1429, 0.30, 0.30);
    INSERT INTO positions VALUES ('object', 1618, 1429, 0.60, 0.60);
    INSERT INTO positions VALUES ('object', 1617, 1429, 0.70, 0.70);
    INSERT INTO loot VALUES ('object', 1618, 2447, 182, 3, 3, 3);
    INSERT INTO loot VALUES ('npc', 900001, 5000, 0, 2, 10, 2);
    INSERT INTO loot VALUES ('npc', 900001, 5001, 0, 5, 10, 5);
    INSERT INTO loot VALUES ('npc', 900001, 5002, 0, 4, 10, 4);
    INSERT INTO loot VALUES ('npc', 900001, 2318, 393, 6, 9, 6);
    INSERT INTO loot VALUES ('npc', 900002, 5000, 0, 9, 10, 9);
    INSERT INTO items VALUES (5000, 'Wolf Fang', 'Croc', 'Zahn', 'Klyk', 'Ya', 2);
    INSERT INTO items VALUES (5001, 'Pack Trinket', 'Bibelot', NULL, NULL, NULL, 15);
    INSERT INTO items VALUES (5002, 'Wolf Letter', 'Lettre', 'Brief', 'Pismo', 'Xin', 12);
    """)
    c.commit(); c.close()
    z = os.path.join(tmp, "pack.zip")
    with zipfile.ZipFile(z, "w") as f:
        f.write(db, "wowforever.sqlite")
        f.writestr("LICENSE.txt", "WoW Forever Community Data Pack License\nCC BY 4.0\n")
        f.writestr("README.md", "WoW Forever Community Data Pack\n")
        f.writestr("AGENTS.md", "Pack version 7 of 2026-01-02\n")
    return z

def make_data(tmp):
    d = os.path.join(tmp, "data"); os.mkdir(d)
    open(os.path.join(d, "Spawns.lua"), "w").write("")
    open(os.path.join(d, "Loot.lua"), "w").write("")
    open(os.path.join(d, "Nodes.lua"), "w").write('["Peacebloom"]={"herb",1,2447,{[1429]={10,10}}},\n["Silverleaf"]={"herb",1,765,{}},\n')
    qdb = os.path.join(tmp, "qdb", "data", "Forever"); os.makedirs(qdb)
    open(os.path.join(qdb, "foreverObjectDB.lua"), "w").write('[1617] = {"Silverleaf"},\n[35591] = {"Peacebloom"},\n')
    return d, os.path.join(tmp, "qdb")

with tempfile.TemporaryDirectory() as tmp:
    pack = make_pack(tmp)
    data, qdb = make_data(tmp)
    r = subprocess.run([sys.executable, "-I", str(TOOL), pack, data, qdb], capture_output=True, text=True, timeout=120, cwd=tmp)
    ok(r.returncode == 0, "the importer reads a pack .zip" + ("" if r.returncode == 0 else ": " + r.stderr[-300:]))
    out = open(os.path.join(data, "Forever.lua"), encoding="utf-8").read() if r.returncode == 0 else ""
    ok("version = 7" in out and '"2026-01-02"' in out, "the pack's version comes from its AGENTS.md")
    ok('[900001]={"Pack Wolf",5,6,0,{[1429]={40,50}},false}' in out, "a new creature is added with its spot")
    ok("[900002]" not in out, "vendors and other service NPCs are left out")
    ok("[900003]" not in out, "spots off the map are dropped")
    ok('["Peacebloom"]={[1429]={60,60}}' in out and "30,30" not in out, "herb spots are added, the fishing bobber is not")
    ok('["Silverleaf"]={[1429]={70,70}}' in out, "an object the pack only names in French takes Questie's English name")
    ok("[5000]={900001,2,10}" in out and "900002,9" not in out, "drop chances, without service NPCs")
    ok("[5002]" not in out, "quest items are left out")
    ok("[2318]={900001,6,9}" in out, "skinning chances are kept")
    ok('[5001]={"Pack Trinket",{900001}}' in out and "[5000]={false,{900001}}" in out,
       "only item names players observed are bundled; the game names the rest")
    lic = os.path.join(data, "ForeverPackLicense.txt")
    ok(os.path.exists(lic) and "CC BY 4.0" in open(lic).read(), "the pack's license is copied beside the data")
    # a zip that isn't a pack is refused
    bad = os.path.join(tmp, "bad.zip")
    with zipfile.ZipFile(bad, "w") as f:
        f.writestr("README.md", "something else")
    r = subprocess.run([sys.executable, "-I", str(TOOL), bad, data], capture_output=True, text=True, timeout=120, cwd=tmp)
    ok(r.returncode != 0, "a zip that isn't a WoW Forever pack is refused")

sys.exit(1 if failed else 0)
