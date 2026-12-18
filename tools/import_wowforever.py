#!/usr/bin/env python3
"""Fantasy Glass Spotter: adds the WoW Forever Community Data Pack to the bundled data.

usage: python3 -I tools/import_wowforever.py <pack .zip or wowforever.sqlite> FantasyGlassSpotter_Data [QuestieDB checkout]

Writes FantasyGlassSpotter_Data/Forever.lua, which (in game) adds to the QuestieDB data:
  * creatures the database lacks, with where players saw them on Forever
  * spots on Forever where players saw known creatures and the database has none close by
  * Forever's rank (rare, elite...) and levels where they differ
  * herb, ore and chest spots players saw (needs the QuestieDB checkout to know which object is which)
  * drop chances from what players looted, and droppers the database lacks (no quest items)
  * skinning chances from what players skinned

The pack: https://wowaddons.gg/data (a new one comes out each night). Its community observations are
under CC BY 4.0: Spotter credits WowAddons and its contributors (README, Forever.lua, Settings).
Given the pack's .zip, the pack's license is copied to FantasyGlassSpotter_Data/ForeverPackLicense.txt.

What is taken, by the pack's license (ForeverPackLicense.txt):
  * creatures, objects, positions and loot: community observations, CC BY 4.0
  * item names only for items the game's files lack (players' observations, English or French only);
    other item names are Blizzard client data, so the game supplies them (C_Item.GetItemNameByID)
The database is opened read-only, with trusted_schema off, after an integrity check.
"""
import os, pathlib, re, sqlite3, sys, tempfile, zipfile

SAME = 1.5            # map percent: a pack spot this close to a database spot is that spot
MIN_OPENED = 3        # kills (or openings) before a drop chance is shown
RANK = {"normal": 0, "elite": 1, "rareelite": 2, "worldboss": 3, "rare": 4}
SKIP_NAME = re.compile(r"totem", re.I)   # summoned totems stand wherever players fight
SKIP_OBJECTS = {35591}                    # the fishing bobber players cast, not a node
QUEST_ITEM = 12                           # Enum.ItemClass.Questitem: Spotter isn't for questing
HERBALISM, MINING, SKINNING = 182, 186, 393
PACK_MEMBERS = {"LICENSE.txt": 1 << 20, "README.md": 1 << 20, "wowforever.sqlite": 128 << 20}

def open_pack(path, tmp):
    """The pack's .zip (checked, the database taken out to tmp) or its sqlite: (db path, license text, AGENTS.md text)"""
    if not zipfile.is_zipfile(path):
        agents = os.path.join(os.path.dirname(path), "AGENTS.md")
        return path, None, open(agents, encoding="utf-8").read() if os.path.exists(agents) else ""
    with zipfile.ZipFile(path) as z:
        infos = z.infolist()
        if len(infos) > 10000:
            sys.exit("too many files in the pack")
        for name, limit in PACK_MEMBERS.items():
            found = [i for i in infos if i.filename == name]
            if len(found) != 1:
                sys.exit("the pack needs exactly one " + name)
            if found[0].file_size > limit:
                sys.exit(name + " is too large")
        if "forever" not in z.read("README.md").decode("utf-8", "replace").lower():
            sys.exit("not a WoW Forever data pack")
        db = os.path.join(tmp, "wowforever.sqlite")
        with open(db, "wb") as f:
            f.write(z.read("wowforever.sqlite"))
        agents = z.read("AGENTS.md").decode("utf-8", "replace") if "AGENTS.md" in z.namelist() else ""
        return db, z.read("LICENSE.txt").decode("utf-8"), agents

def connect(db_path):
    con = sqlite3.connect(pathlib.Path(db_path).resolve().as_uri() + "?mode=ro", uri=True)
    con.execute("PRAGMA trusted_schema = OFF")
    if con.execute("PRAGMA quick_check").fetchone()[0] != "ok":
        sys.exit("the database failed its integrity check")
    return con

def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'

def num(v):
    return ("%.1f" % v).rstrip("0").rstrip(".")

def read_spawns(data_dir):
    """Spotter's bundled creatures: id -> (min, max, rank, {map: [(x, y)]})"""
    out = {}
    src = open(os.path.join(data_dir, "Spawns.lua"), encoding="utf-8").read()
    for m in re.finditer(r'^\[(\d+)\]=\{"(?:[^"\\]|\\.)*",(\d+),(\d+),(\d+),(.*)$', src, re.M):
        maps = {}
        for mm in re.finditer(r'\[(\d+)\]=\{([-\d.,]*)\}', m.group(5)):
            v = [float(x) for x in mm.group(2).split(",") if x]
            maps[int(mm.group(1))] = list(zip(v[0::2], v[1::2]))
        out[int(m.group(1))] = (int(m.group(2)), int(m.group(3)), int(m.group(4)), maps)
    return out

def read_nodes(data_dir):
    """Spotter's herbs, ore and chests: name -> {map: [(x, y)]}"""
    out = {}
    src = open(os.path.join(data_dir, "Nodes.lua"), encoding="utf-8").read()
    for m in re.finditer(r'^\["((?:[^"\\]|\\.)*)"\]=\{"\w+",\d+,\d+,\{(.*)\}\},?$', src, re.M):
        maps = {}
        for mm in re.finditer(r'\[(\d+)\]=\{([-\d.,]*)\}', m.group(2)):
            v = [float(x) for x in mm.group(2).split(",") if x]
            maps[int(mm.group(1))] = list(zip(v[0::2], v[1::2]))
        out[m.group(1).replace('\\"', '"')] = maps
    return out

def read_loot(data_dir):
    """Spotter's droppers: itemID -> set(npcID)"""
    out = {}
    src = open(os.path.join(data_dir, "Loot.lua"), encoding="utf-8").read()
    for m in re.finditer(r'^\[(\d+)\]=\{"(?:[^"\\]|\\.)*",\{([\d,]*)\}\},?$', src, re.M):
        out[int(m.group(1))] = {int(x) for x in m.group(2).split(",") if x}
    return out

def node_kinds(data_dir):
    """Spotter's node types: name -> herb, ore or chest"""
    src = open(os.path.join(data_dir, "Nodes.lua"), encoding="utf-8").read()
    return {m.group(1).replace('\\"', '"'): m.group(2) for m in re.finditer(r'^\["((?:[^"\\]|\\.)*)"\]=\{"(\w+)"', src, re.M)}

def object_names(qdb):
    """Questie's object names: objectID -> name (to tell which pack object is which herb or vein)"""
    path = qdb and os.path.join(qdb, "data", "Forever", "foreverObjectDB.lua")
    if not path or not os.path.exists(path):
        return {}
    src = open(path, encoding="utf-8").read()
    return {int(m.group(1)): m.group(2) for m in re.finditer(r'^\[(\d+)\] = \{"((?:[^"\\]|\\.)*)"', src, re.M)}

def far_from(x, y, have):
    return all(((x - a) ** 2 + (y - b) ** 2) ** 0.5 > SAME for a, b in have)

def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    with tempfile.TemporaryDirectory() as tmp:
        run(sys.argv[1], sys.argv[2], sys.argv[3] if len(sys.argv) > 3 else None, tmp)

def run(pack, data_dir, qdb, tmp):
    db_path, license_text, agents = open_pack(pack, tmp)
    con = connect(db_path)
    # the pack's version and date (its AGENTS.md)
    version, date = "?", "?"
    m = re.search(r"Pack version (\d+) of (\d{4}-\d{2}-\d{2})", agents)
    if m: version, date = m.group(1), m.group(2)
    zones = {r[0] for r in con.execute("SELECT id FROM zones WHERE type = 3")}   # zones and cities, not continents

    spawns = read_spawns(data_dir)
    npcs = {r[0]: r[1:] for r in con.execute("SELECT id, name_en, name_fr, level_min, level_max, classification FROM npcs")}
    # vendors, trainers and flight masters aren't farmed
    service = {r[0] for r in con.execute("SELECT id FROM npcs WHERE coalesce(roles, '') <> ''")}
    pos = {}
    for kind, i, z, x, y in con.execute("SELECT type, id, zone, x, y FROM positions"):
        if z in zones and 0 <= x <= 1 and 0 <= y <= 1:
            pos.setdefault((kind, i), {}).setdefault(z, []).append((x * 100, y * 100))

    # ---- creatures
    mob_lines, stats = [], {"new_mobs": 0, "new_spots": 0, "ranks": 0, "levels": 0}
    for i in sorted(set(npcs) | {k[1] for k in pos if k[0] == "npc"}):
        en, fr, lo, hi, cl = npcs.get(i, (None, None, None, None, None))
        name = en or fr
        if (name and SKIP_NAME.search(name)) or i in service:
            continue
        maps = pos.get(("npc", i), {})
        known = spawns.get(i)
        new = {}
        for z, pts in maps.items():
            have = list(known[3].get(z, [])) if known else []
            for x, y in pts:
                if far_from(x, y, have):
                    new.setdefault(z, []).append((x, y))
                    have.append((x, y))
        rank = RANK.get(cl) if cl else None
        lo, hi = lo or 0, hi or lo or 0
        if known:
            rank_change = rank is not None and rank != known[2]
            level_change = lo > 0 and (lo < known[0] or hi > known[1] or known[0] == 0)
            if not (new or rank_change or level_change):
                continue
            stats["ranks"] += rank_change
            stats["levels"] += level_change
            entry_name = "false"
        else:
            if not new or not name:
                continue        # a creature with nowhere to show isn't worth carrying
            stats["new_mobs"] += 1
            entry_name = lua_str(name)
        stats["new_spots"] += sum(len(p) for p in new.values())
        map_txt = ",".join("[%d]={%s}" % (z, ",".join("%s,%s" % (num(x), num(y)) for x, y in pts)) for z, pts in sorted(new.items()))
        french_only = "true" if (not known and not en and fr) else "false"
        mob_lines.append("[%d]={%s,%d,%d,%s,{%s},%s}," % (i, entry_name, lo, hi, rank if rank is not None else "false", map_txt, french_only))

    # ---- herbs, ore and chests: the pack's own name for an object, else Questie's; herbs only from
    # objects players picked with Herbalism, ore only from ones they mined, chests from ones they opened
    node_lines, node_spots = [], 0
    names = object_names(qdb)
    for i, en, fr in con.execute("SELECT id, name_en, name_fr FROM objects"):
        if en: names[i] = en            # Spotter's node types are English names
    opened_with = {}
    for i, prof in con.execute("SELECT DISTINCT id, profession FROM loot WHERE type = 'object'"):
        opened_with.setdefault(i, set()).add(prof)
    need = {"herb": HERBALISM, "ore": MINING, "chest": 0}
    if names:
        nodes = read_nodes(data_dir)
        kinds = node_kinds(data_dir)
        add = {}
        for (kind, i), maps in pos.items():
            if kind != "object" or i in SKIP_OBJECTS or names.get(i) not in nodes:
                continue
            if i in opened_with and need[kinds[names[i]]] not in opened_with[i]:
                continue        # players opened it, but not the way that node is gathered
            name = names[i]
            for z, pts in maps.items():
                have = list(nodes[name].get(z, [])) + add.get(name, {}).get(z, [])
                for x, y in pts:
                    if far_from(x, y, have):
                        add.setdefault(name, {}).setdefault(z, []).append((x, y))
                        have.append((x, y))
        for name, maps in sorted(add.items()):
            node_spots += sum(len(p) for p in maps.values())
            node_lines.append("[%s]={%s}," % (lua_str(name), ",".join("[%d]={%s}" % (z, ",".join("%s,%s" % (num(x), num(y)) for x, y in pts)) for z, pts in sorted(maps.items()))))

    # ---- loot: drop chances, and droppers the database lacks
    droppers = read_loot(data_dir)
    # a name only for items the game's files lack (players' observations: English or French only)
    item_names = {r[0]: (r[1] or r[2]) for r in con.execute(
        "SELECT id, name_en, name_fr FROM items WHERE name_de IS NULL AND name_ru IS NULL AND name_cn IS NULL")}
    quest_items = {r[0] for r in con.execute("SELECT id FROM items WHERE class = ?", (QUEST_ITEM,))}
    rates, extra, skins = {}, {}, {}
    for npc, item, drops, opened in con.execute(
            "SELECT id, item, drops, opened FROM loot WHERE type = 'npc' AND profession = ? AND opened >= ? AND opened >= drops "
            "ORDER BY item, id", (SKINNING, MIN_OPENED)):
        if drops > 0 and npc not in service:
            skins.setdefault(item, []).append("%d,%d,%d" % (npc, drops, opened))
    for npc, item, drops, opened in con.execute(
            "SELECT id, item, drops, opened FROM loot WHERE type = 'npc' AND profession = 0 AND opened >= ? AND opened >= drops "
            "ORDER BY item, id", (MIN_OPENED,)):
        if item in quest_items or npc in service:
            continue
        rates.setdefault(item, []).append("%d,%d,%d" % (npc, drops, opened))
        if npc not in droppers.get(item, set()) and drops > 0:
            extra.setdefault(item, []).append(npc)
    rate_lines = ["[%d]={%s}," % (item, ",".join(v)) for item, v in sorted(rates.items())]
    skin_lines = ["[%d]={%s}," % (item, ",".join(v)) for item, v in sorted(skins.items())]
    extra_lines = ["[%d]={%s,{%s}}," % (item, lua_str(item_names[item]) if item not in droppers and item_names.get(item) else "false",
                                        ",".join(map(str, sorted(npcs_)))) for item, npcs_ in sorted(extra.items())]

    out = os.path.join(data_dir, "Forever.lua")
    with open(out, "w", encoding="utf-8") as f:
        f.write("""-- Generated by tools/import_wowforever.py. Do not edit.
-- Data from the WoW Forever Community Data Pack by WowAddons (https://wowaddons.gg/data) and its
-- contributors, under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/): what players saw on
-- WoW: Forever. Pack version %s of %s. The pack's full license: ForeverPackLicense.txt. Item names here are
-- only those players observed; the game names every other item.
local ns = FantasyGlassSpotter
if not (ns and ns.bundled) then return end
ns.foreverPack = { version = %s, date = "%s" }
ns.frenchOnly = ns.frenchOnly or {}

-- creatures: [npcID] = { name (false: keep the database's), minLevel, maxLevel, rank (false: keep),
--   { [uiMapID] = { x1,y1, ... } } (0-100: spots the database lacks), name only known in French }
local mobs = {
%s
}
for id, m in pairs(mobs) do
	local b = ns.bundled[id]
	if not b then
		b = { m[1], m[2], m[3], m[4] or 0, nil, nil, {} }
		ns.bundled[id] = b
		if m[6] then ns.frenchOnly[id] = true end
	else
		if m[2] > 0 and (b[2] == 0 or m[2] < b[2]) then b[2] = m[2] end
		if m[3] > b[3] then b[3] = m[3] end
		if m[4] then b[4] = m[4] end
	end
	for mapID, pts in pairs(m[5]) do
		local list = b[7][mapID] or {}
		for i = 1, #pts do list[#list + 1] = pts[i] end
		b[7][mapID] = list
	end
end

-- herbs, ore and chests: [name] = { [uiMapID] = { x1,y1, ... } } (spots the database lacks)
local nodes = {
%s
}
for name, maps in pairs(nodes) do
	local n = ns.nodes and ns.nodes[name]
	if n then
		for mapID, pts in pairs(maps) do
			local list = n[4][mapID] or {}
			for i = 1, #pts do list[#list + 1] = pts[i] end
			n[4][mapID] = list
		end
	end
end

-- drop chances players measured: [itemID] = { npcID, drops, kills, npcID, drops, kills, ... }
ns.dropRates = {
%s
}

-- skinning chances players measured: [itemID] = { npcID, skins, skinned, ... }
ns.skinRates = {
%s
}

-- droppers the database lacks: [itemID] = { name (false: the game names it), { npcID, ... } }
local loot = {
%s
}
for id, l in pairs(loot) do
	local it = ns.items and ns.items[id]
	if it then
		for _, npc in ipairs(l[2]) do table.insert(it[2], npc) end
	elseif ns.items then
		ns.items[id] = { l[1], l[2] }
	end
end
""" % (version, date, version if version != "?" else 0, date, "\n".join(mob_lines), "\n".join(node_lines), "\n".join(rate_lines),
       "\n".join(skin_lines), "\n".join(extra_lines)))
    if license_text:
        with open(os.path.join(data_dir, "ForeverPackLicense.txt"), "w", encoding="utf-8", newline="\n") as f:
            f.write(license_text)
    print("pack %s of %s: %d new creatures, %d new spots, %d ranks and %d level ranges from Forever, %d herb/ore/chest spots, "
          "drop chances for %d items, skinning chances for %d items, droppers added to %d items -> %s (%d KB)" % (
              version, date, stats["new_mobs"], stats["new_spots"], stats["ranks"], stats["levels"], node_spots,
              len(rates), len(skins), len(extra), out, os.path.getsize(out) // 1024))

if __name__ == "__main__":
    main()
