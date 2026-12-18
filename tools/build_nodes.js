// Builds Nodes.lua (herbs, ore, treasure chests) for FantasyGlassSpotter_Data
// usage: node tools/build_nodes.js <QuestieDB checkout> FantasyGlassSpotter_Data
const fs = require('fs');
const path = require('path');
const luaparse = require('luaparse');
const [qdb, outDir] = process.argv.slice(2);

const zsrc = fs.readFileSync(path.join(qdb, 'support/Forever/Zones/areaIdToUiMapId.lua'), 'utf8');
const blocks = [...zsrc.matchAll(/\[\[return \{([\s\S]*?)\}\]\]/g)].map(m => m[1]);
const parseMap = s => { const o = {}; for (const m of s.matchAll(/\[(\d+)\]\s*=\s*(\d+)/g)) o[+m[1]] = +m[2]; return o; };
const areaToUi = Object.assign({}, parseMap(blocks[1]), parseMap(blocks[0]));

// [name] = [kind, skill, itemID for the icon]
const NODES = {
  // herbs (Herbalism skill)
  'Peacebloom': ['herb', 1, 2447], 'Silverleaf': ['herb', 1, 765], 'Earthroot': ['herb', 15, 2449],
  'Mageroyal': ['herb', 50, 785], 'Briarthorn': ['herb', 70, 2450], 'Stranglekelp': ['herb', 85, 3820],
  'Bruiseweed': ['herb', 100, 2453], 'Wild Steelbloom': ['herb', 115, 3355], 'Grave Moss': ['herb', 120, 3369],
  'Kingsblood': ['herb', 125, 3356], 'Liferoot': ['herb', 150, 3357], 'Fadeleaf': ['herb', 160, 3818],
  'Goldthorn': ['herb', 170, 3821], "Khadgar's Whisker": ['herb', 185, 3358], 'Wintersbite': ['herb', 195, 3819],
  'Firebloom': ['herb', 205, 4625], 'Purple Lotus': ['herb', 210, 8831], "Arthas' Tears": ['herb', 220, 8836],
  'Sungrass': ['herb', 230, 8838], 'Blindweed': ['herb', 235, 8839], 'Ghost Mushroom': ['herb', 245, 8845],
  'Gromsblood': ['herb', 250, 8846], 'Golden Sansam': ['herb', 260, 13464], 'Dreamfoil': ['herb', 270, 13463],
  'Mountain Silversage': ['herb', 280, 13465], 'Plaguebloom': ['herb', 285, 13466], 'Icecap': ['herb', 290, 13467],
  'Black Lotus': ['herb', 300, 13468],
  // ore (Mining skill)
  'Copper Vein': ['ore', 1, 2770], 'Tin Vein': ['ore', 65, 2771], 'Incendicite Mineral Vein': ['ore', 65, 3340],
  'Silver Vein': ['ore', 75, 2775], 'Ooze Covered Silver Vein': ['ore', 75, 2775], 'Lesser Bloodstone Deposit': ['ore', 75, 4278],
  'Iron Deposit': ['ore', 125, 2772], 'Indurium Mineral Vein': ['ore', 150, 5833], 'Gold Vein': ['ore', 155, 2776],
  'Ooze Covered Gold Vein': ['ore', 155, 2776], 'Mithril Deposit': ['ore', 175, 3858], 'Ooze Covered Mithril Deposit': ['ore', 175, 3858],
  'Truesilver Deposit': ['ore', 230, 7911], 'Ooze Covered Truesilver Deposit': ['ore', 230, 7911], 'Dark Iron Deposit': ['ore', 230, 11370],
  'Small Thorium Vein': ['ore', 245, 10620], 'Ooze Covered Thorium Vein': ['ore', 245, 10620], 'Rich Thorium Vein': ['ore', 275, 10620],
  'Ooze Covered Rich Thorium Vein': ['ore', 275, 10620], 'Hakkari Thorium Vein': ['ore', 275, 10620],
  // treasure chests (no skill; locked ones need lockpicking or a key)
  'Battered Chest': ['chest', 0, 0], 'Tattered Chest': ['chest', 0, 0], 'Solid Chest': ['chest', 0, 0],
  'Large Battered Chest': ['chest', 0, 0], 'Large Iron Bound Chest': ['chest', 0, 0], 'Large Solid Chest': ['chest', 0, 0],
  'Large Mithril Bound Chest': ['chest', 0, 0], 'Mithril Bound Trunk': ['chest', 0, 0], 'Buccaneer\'s Strongbox': ['chest', 0, 0],
};

const src = fs.readFileSync(path.join(qdb, 'data/Forever/foreverObjectDB.lua'), 'utf8');
const marker = 'QuestieDB.objectData = [[';
const start = src.indexOf(marker) + marker.length;
const root = luaparse.parse(src.slice(start, src.indexOf(']]', start)), { luaVersion: '5.1' }).body[0].arguments[0];
function val(n) {
  if (!n) return null;
  switch (n.type) {
    case 'NumericLiteral': return n.value;
    case 'StringLiteral': return n.raw.slice(1, -1).replace(/\\'/g, "'").replace(/\\"/g, '"');
    case 'UnaryExpression': return -val(n.argument);
    case 'TableConstructorExpression': {
      const arr = [], obj = {}; let isObj = false;
      for (const f of n.fields) {
        if (f.type === 'TableValue') arr.push(val(f.value)); else { isObj = true; obj[val(f.key)] = val(f.value); }
      }
      return isObj ? obj : arr;
    }
  }
  return null;
}
const r1 = v => Math.round(v * 10) / 10;
const merged = {}; // name -> { ui -> Set("x,y") }
let found = 0;
for (const f of root.fields) {
  const d = val(f.value);
  const name = d[0], spawns = d[3];
  if (!NODES[name] || !spawns || typeof spawns !== 'object') continue;
  found++;
  const m = merged[name] = merged[name] || {};
  for (const [area, coords] of Object.entries(spawns)) {
    const ui = areaToUi[+area];
    if (!ui || !Array.isArray(coords)) continue;
    const set = m[ui] = m[ui] || new Set();
    for (const c of coords) if (Array.isArray(c) && c[0] >= 0 && c[1] >= 0) set.add(r1(c[0]) + ',' + r1(c[1]));
  }
}
const esc = s => s.replace(/\\/g, '\\\\').replace(/"/g, '\\"');
const lines = [];
let pts = 0;
for (const [name, maps] of Object.entries(merged)) {
  const [kind, skill, item] = NODES[name];
  const ms = Object.entries(maps).filter(([, s]) => s.size).map(([ui, s]) => { pts += s.size; return `[${ui}]={${[...s].join(',')}}`; });
  if (!ms.length) continue;
  lines.push(`["${esc(name)}"]={"${kind}",${skill},${item},{${ms.join(',')}}},`);
}
const out = `-- Generated by Fantasy Glass Spotter's data builder. Do not edit.
-- Source: QuestieDB (https://github.com/Questie/QuestieDB) WoW: Forever object data
-- (Classic Era node positions converted to WoW: Forever coordinates by the QuestieDB team).
-- Used under the GNU GPLv3 per QuestieDB's LICENSE.md; distributed under GPLv3.
local ns = FantasyGlassSpotter
if not ns then return end
-- [node name] = { kind ("herb"/"ore"/"chest"), required skill, item ID for its icon, { [uiMapID] = { x1,y1, ... } } }  (0-100)
ns.nodes = {
${lines.join('\n')}
}
`;
fs.writeFileSync(path.join(outDir, 'Nodes.lua'), out);
console.log({ objectIDs: found, nodeTypes: lines.length, points: pts, bytes: out.length, missing: Object.keys(NODES).filter(n => !merged[n]) });

// merge repeated points and tidy patrol paths (tools/compact_data.js)
require('./compact_data').compactAll(outDir);
