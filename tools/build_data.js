// Fantasy Glass Spotter data builder: spawns, patrol routes, loot and translated names
// usage: node tools/build_data.js <QuestieDB checkout> FantasyGlassSpotter_Data
const fs = require('fs');
const path = require('path');
const luaparse = require('luaparse');
const [qdb, outDir] = process.argv.slice(2);
fs.mkdirSync(outDir, { recursive: true });

// ---------- zone mapping
const zsrc = fs.readFileSync(path.join(qdb, 'support/Forever/Zones/areaIdToUiMapId.lua'), 'utf8');
const blocks = [...zsrc.matchAll(/\[\[return \{([\s\S]*?)\}\]\]/g)].map(m => m[1]);
const parseMap = s => { const o = {}; for (const m of s.matchAll(/\[(\d+)\]\s*=\s*(\d+)/g)) o[+m[1]] = +m[2]; return o; };
const areaToUi = Object.assign({}, parseMap(blocks[1]), parseMap(blocks[0]));

// ---------- lua table parsing helpers
function extract(file, marker) {
  const src = fs.readFileSync(file, 'utf8');
  const start = src.indexOf(marker) + marker.length;
  const end = src.indexOf(']]', start);
  return luaparse.parse(src.slice(start, end), { luaVersion: '5.1', comments: false }).body[0].arguments[0];
}
function val(n) {
  if (!n) return null;
  switch (n.type) {
    case 'NumericLiteral': return n.value;
    case 'StringLiteral': return n.raw.slice(1, -1).replace(/\\'/g, "'").replace(/\\"/g, '"').replace(/\\\\/g, '\\');
    case 'NilLiteral': return null;
    case 'UnaryExpression': return -val(n.argument);
    case 'TableConstructorExpression': {
      const arr = [], obj = {}; let isObj = false;
      for (const f of n.fields) {
        if (f.type === 'TableValue') arr.push(val(f.value));
        else { isObj = true; obj[val(f.key)] = val(f.value); }
      }
      return isObj ? obj : arr;
    }
  }
  return null;
}
const luaStr = s => '"' + String(s).replace(/\\/g, '\\\\').replace(/"/g, '\\"').replace(/\n/g, '\\n') + '"';
const r1 = v => Math.round(v * 10) / 10;

// Ramer-Douglas-Peucker on [[x,y],...]
function rdp(pts, eps) {
  if (pts.length < 3) return pts;
  const [ax, ay] = pts[0], [bx, by] = pts[pts.length - 1];
  const dx = bx - ax, dy = by - ay, len = Math.hypot(dx, dy) || 1e-9;
  let idx = 0, max = 0;
  for (let i = 1; i < pts.length - 1; i++) {
    const [px, py] = pts[i];
    const d = (dx === 0 && dy === 0) ? Math.hypot(px - ax, py - ay) : Math.abs(dy * px - dx * py + bx * ay - by * ax) / len;
    if (d > max) { max = d; idx = i; }
  }
  if (max <= eps) return [pts[0], pts[pts.length - 1]];
  return rdp(pts.slice(0, idx + 1), eps).slice(0, -1).concat(rdp(pts.slice(idx), eps));
}
// drop the return leg of out-and-back patrols
function trimPingPong(p) {
  const n = p.length;
  if (n < 4) return p;
  for (let mid = Math.floor(n / 2) - 1; mid <= Math.ceil(n / 2) + 1; mid++) {
    if (mid <= 0 || mid >= n - 1) continue;
    let ok = true;
    for (let i = 1; mid + i < n && mid - i >= 0; i++) {
      const a = p[mid + i], b = p[mid - i];
      if (Math.abs(a[0] - b[0]) > 0.6 || Math.abs(a[1] - b[1]) > 0.6) { ok = false; break; }
    }
    if (ok) return p.slice(0, mid + 1);
  }
  return p;
}

// ---------- NPCs
const npcRoot = extract(path.join(qdb, 'data/Forever/foreverNpcDB.lua'), 'QuestieDB.npcData = [[');
const npcLines = [], routeLines = [];
const keptNpc = new Set();
let routeVerts = 0, routeCount = 0;
for (const f of npcRoot.fields) {
  const id = val(f.key), d = val(f.value);
  const [name, , , minL, maxL, rank, spawns, waypoints, , , , , friendly, subName] = d;
  if (!name || /^\[|DND|\(Only GM|Trigger|Invisible|Bunny/i.test(name)) continue;
  const maps = {};
  if (spawns && typeof spawns === 'object') {
    for (const [area, coords] of Object.entries(spawns)) {
      const ui = areaToUi[+area];
      if (!ui || !Array.isArray(coords)) continue;
      maps[ui] = maps[ui] || [];
      for (const c of coords) if (Array.isArray(c) && c[0] >= 0 && c[1] >= 0) maps[ui].push(r1(c[0]), r1(c[1]));
    }
  }
  const mapEntries = Object.entries(maps).filter(([, a]) => a.length);
  if (!mapEntries.length) continue;
  keptNpc.add(id);
  const m = mapEntries.map(([ui, a]) => `[${ui}]={${a.join(',')}}`).join(',');
  npcLines.push(`[${id}]={${luaStr(name)},${minL || 0},${maxL || 0},${rank || 0},${friendly ? luaStr(friendly) : 'nil'},${subName ? luaStr(subName) : 'nil'},{${m}}},`);

  // routes
  if (waypoints && typeof waypoints === 'object') {
    const rmaps = {};
    for (const [area, paths] of Object.entries(waypoints)) {
      const ui = areaToUi[+area];
      if (!ui || !Array.isArray(paths)) continue;
      for (const p of paths) {
        if (!Array.isArray(p)) continue;
        let pts = p.filter(c => Array.isArray(c) && c[0] >= 0 && c[1] >= 0);
        if (pts.length < 2) continue;
        pts = rdp(trimPingPong(pts), 0.25).map(([x, y]) => [r1(x), r1(y)]);
        if (pts.length < 2) continue;
        (rmaps[ui] = rmaps[ui] || []).push('{' + pts.flat().join(',') + '}');
        routeVerts += pts.length; routeCount++;
      }
    }
    const re = Object.entries(rmaps);
    if (re.length) routeLines.push(`[${id}]={${re.map(([ui, ps]) => `[${ui}]={${ps.join(',')}}`).join(',')}},`);
  }
}

// ---------- items with npc drops (only droppers we have spawns for)
const itemRoot = extract(path.join(qdb, 'data/Forever/foreverItemDB.lua'), 'QuestieDB.itemData = [[');
const itemLines = [];
const keptItems = new Set();
for (const f of itemRoot.fields) {
  const id = val(f.key), d = val(f.value);
  const [name, npcDrops] = d;
  if (!name || !Array.isArray(npcDrops)) continue;
  const drops = [...new Set(npcDrops.filter(n => keptNpc.has(n)))];
  if (!drops.length) continue;
  keptItems.add(id);
  itemLines.push(`[${id}]={${luaStr(name)},{${drops.join(',')}}},`);
}

const credit = `-- Generated by Fantasy Glass Spotter's data builder. Do not edit.
-- Source: QuestieDB (https://github.com/Questie/QuestieDB), WoW: Forever data
-- (Classic Era data converted to WoW: Forever coordinates by the QuestieDB team).
-- Used under the GNU GPLv3 per QuestieDB's LICENSE.md; distributed under GPLv3.
local ns = FantasyGlassSpotter
if not ns then return end
`;
fs.writeFileSync(path.join(outDir, 'Spawns.lua'), credit +
  `-- [npcID] = { name, minLevel, maxLevel, rank, friendlyTo, subName, { [uiMapID] = { x1,y1, x2,y2, ... } } }  (0-100)
ns.bundled = {
${npcLines.join('\n')}
}
`);
fs.writeFileSync(path.join(outDir, 'Routes.lua'), credit +
  `-- [npcID] = { [uiMapID] = { { x1,y1, x2,y2, ... }, ... } }  patrol paths (0-100)
ns.routes = {
${routeLines.join('\n')}
}
`);
fs.writeFileSync(path.join(outDir, 'Loot.lua'), credit +
  `-- [itemID] = { name, { npcID, ... } }  which mobs drop the item (no drop rates in source data)
ns.items = {
${itemLines.join('\n')}
}
`);

// ---------- localized names, one file per locale, each only builds on its own client
const locales = [];
for (const file of fs.readdirSync(path.join(qdb, 'l10n/Forever/lookupNpcs'))) {
  const loc = file.replace('.lua', '');
  const nsrc = fs.readFileSync(path.join(qdb, 'l10n/Forever/lookupNpcs', file), 'utf8');
  const npcNames = [];
  for (const m of nsrc.matchAll(/^\[(\d+)\] = \{"((?:[^"\\]|\\.)*)"/gm)) if (keptNpc.has(+m[1])) npcNames.push(`[${m[1]}]="${m[2]}",`);
  const itemFile = path.join(qdb, 'l10n/Forever/lookupItems', file);
  const itemNames = [];
  if (fs.existsSync(itemFile)) {
    const isrc = fs.readFileSync(itemFile, 'utf8');
    for (const m of isrc.matchAll(/^\[(\d+)\] = "((?:[^"\\]|\\.)*)"/gm)) if (keptItems.has(+m[1])) itemNames.push(`[${m[1]}]="${m[2]}",`);
  }
  locales.push(loc);
  fs.writeFileSync(path.join(outDir, `Names_${loc}.lua`),
    `if GetLocale() ~= "${loc}" then return end\n` + credit +
    `ns.npcNames = {\n${npcNames.join('\n')}\n}\nns.itemNames = {\n${itemNames.join('\n')}\n}\n`);
}
console.log({ npcs: keptNpc.size, routes: routeCount, routeVerts, items: keptItems.size, locales });
for (const f of fs.readdirSync(outDir)) console.log(f, fs.statSync(path.join(outDir, f)).size);

// merge repeated points and tidy patrol paths (tools/compact_data.js)
require('./compact_data').compactAll(outDir);
