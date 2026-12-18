// Fantasy Glass Spotter: a page to look over players' contributions before merging them
// usage: node tools/review_contributions.js contributions review.html [--min-players 2] [--min-sightings 5] [--radius 1.5]
// Open the page in a browser: per zone, the database's spots (grey), new spots players reported (green: solid
// = would be added, hollow = needs more players), patrols (blue: solid = would be added, dashed = not yet) and
// database spots players keep finding empty (red: solid = would be removed).
const fs = require('fs');
const path = require('path');
const { readCodes, analyze, parseArgs } = require('./merge_contributions');

const ZONES = {
  1411: 'Durotar', 1412: 'Mulgore', 1413: 'The Barrens', 1416: 'Alterac Mountains', 1417: 'Arathi Highlands',
  1418: 'Badlands', 1419: 'Blasted Lands', 1420: 'Tirisfal Glades', 1421: 'Silverpine Forest', 1422: 'Western Plaguelands',
  1423: 'Eastern Plaguelands', 1424: 'Hillsbrad Foothills', 1425: 'The Hinterlands', 1426: 'Dun Morogh', 1427: 'Searing Gorge',
  1428: 'Burning Steppes', 1429: 'Elwynn Forest', 1430: 'Deadwind Pass', 1431: 'Duskwood', 1432: 'Loch Modan',
  1433: 'Redridge Mountains', 1434: 'Stranglethorn Vale', 1435: 'Swamp of Sorrows', 1436: 'Westfall', 1437: 'Wetlands',
  1438: 'Teldrassil', 1439: 'Darkshore', 1440: 'Ashenvale', 1441: 'Thousand Needles', 1442: 'Stonetalon Mountains',
  1443: 'Desolace', 1444: 'Feralas', 1445: 'Dustwallow Marsh', 1446: 'Tanaris', 1447: 'Azshara', 1448: 'Felwood',
  1449: "Un'Goro Crater", 1450: 'Moonglade', 1451: 'Silithus', 1452: 'Winterspring', 1453: 'Stormwind City',
  1454: 'Orgrimmar', 1455: 'Ironforge', 1456: 'Thunder Bluff', 1457: 'Darnassus', 1458: 'Undercity',
};

// the database's spots and names for the mobs the contributions mention
function loadDatabase(dataDir, ids) {
  const src = fs.readFileSync(path.join(dataDir, 'Spawns.lua'), 'utf8');
  const db = {};
  for (const m of src.matchAll(/^\[(\d+)\]=\{"((?:[^"\\]|\\.)*)",(.*)$/gm)) {
    const id = +m[1];
    if (!ids.has(id)) continue;
    const maps = {};
    for (const mm of m[3].matchAll(/\[(\d+)\]=\{([-\d.,]*)\}/g)) {
      const nums = mm[2].split(',').filter(Boolean).map(Number);
      const pts = [];
      for (let i = 0; i + 1 < nums.length; i += 2) pts.push([nums[i], nums[i + 1]]);
      maps[mm[1]] = pts;
    }
    db[id] = { name: m[2].replace(/\\"/g, '"'), maps };
  }
  return db;
}

function build(inDir, outFile, opts, dataDir) {
  const r = analyze(readCodes(inDir), opts);
  const ids = new Set([...r.spots, ...r.patrols, ...r.moved].map(x => x.id));
  const db = loadDatabase(dataDir, ids);
  const name = id => (r.mobs.get(id)?.name) || db[id]?.name || `NPC ${id}`;
  // everything grouped by zone
  const zones = {};
  const zone = m => (zones[m] = zones[m] || { mapID: m, name: ZONES[m] || `Map ${m}`, spots: [], patrols: [], moved: [], mobs: {} });
  for (const s of r.spots) { const z = zone(s.mapID); z.spots.push(s); z.mobs[s.id] = name(s.id); }
  for (const p of r.patrols) { const z = zone(p.mapID); z.patrols.push(p); z.mobs[p.id] = name(p.id); }
  for (const p of r.moved) { const z = zone(p.mapID); z.moved.push(p); z.mobs[p.id] = name(p.id); }
  for (const z of Object.values(zones)) {
    z.db = {};
    for (const id of Object.keys(z.mobs)) z.db[id] = db[id]?.maps[z.mapID] || [];
  }
  const k = list => list.filter(x => x.kept).length;
  const data = {
    summary: {
      codes: r.codes, minPlayers: r.minPlayers, minSightings: r.minSightings,
      spots: [k(r.spots), r.spots.length], patrols: [k(r.patrols), r.patrols.length],
      moved: [k(r.moved), r.moved.length], respawn: [k(r.respawn), r.respawn.length],
      newMobs: [...new Set(r.spots.filter(s => s.kept && !db[s.id]).map(s => s.id))].length,
    },
    zones: Object.values(zones).sort((a, b) => (b.spots.length + b.patrols.length + b.moved.length) - (a.spots.length + a.patrols.length + a.moved.length)),
    respawn: r.respawn.map(x => ({ ...x, name: name(x.id) })),
  };
  fs.writeFileSync(outFile, page(data));
  return data.summary;
}

function page(data) {
  return `<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>Fantasy Glass Spotter: contributions to review</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
:root { --bg:#121419; --panel:#1b1f27; --rim:#3a404b; --text:#efede4; --dim:#b8b0c4; --faint:#8a8496; --accent:#5cb8ff;
  --good:#7dffa0; --bad:#ff7a7a; --patrol:#6fb6ff; }
* { box-sizing: border-box; }
body { margin:0; background:var(--bg); color:var(--text); font:14px/1.45 system-ui, -apple-system, "Segoe UI", sans-serif; }
header { padding:20px 24px 8px; }
h1 { margin:0 0 4px; font-size:20px; font-weight:600; }
.sub { color:var(--dim); margin:0; }
.cards { display:flex; flex-wrap:wrap; gap:10px; padding:12px 24px; }
.card { background:var(--panel); border:1px solid var(--rim); border-radius:8px; padding:10px 14px; min-width:150px; }
.card b { font-size:22px; display:block; font-variant-numeric: tabular-nums; }
.card span { color:var(--faint); font-size:12px; }
main { display:grid; grid-template-columns: 240px 1fr; gap:14px; padding:8px 24px 24px; }
nav { background:var(--panel); border:1px solid var(--rim); border-radius:8px; overflow:auto; max-height:76vh; }
nav button { display:flex; justify-content:space-between; width:100%; text-align:left; background:none; border:0; border-bottom:1px solid #262b34;
  color:var(--text); padding:8px 12px; cursor:pointer; font:inherit; }
nav button:hover { background:#232833; }
nav button.on { background:#24374a; box-shadow: inset 3px 0 var(--accent); }
nav small { color:var(--faint); }
section { background:var(--panel); border:1px solid var(--rim); border-radius:8px; padding:14px; min-width:0; }
.tools { display:flex; gap:10px; align-items:center; margin-bottom:10px; flex-wrap:wrap; }
select { background:#11141a; color:var(--text); border:1px solid var(--rim); border-radius:6px; padding:5px 8px; font:inherit; }
.legend { display:flex; gap:14px; flex-wrap:wrap; color:var(--dim); font-size:12px; }
.legend i { display:inline-block; width:10px; height:10px; border-radius:50%; margin-right:5px; vertical-align:-1px; }
svg { width:100%; height:auto; background:#0e1015; border:1px solid var(--rim); border-radius:6px; display:block; }
table { width:100%; border-collapse:collapse; margin-top:12px; font-size:13px; }
th, td { text-align:left; padding:6px 8px; border-bottom:1px solid #262b34; }
th { color:var(--faint); font-weight:500; }
td.num { text-align:right; font-variant-numeric: tabular-nums; }
.kept { color:var(--good); } .wait { color:var(--faint); } .gone { color:var(--bad); }
.empty { color:var(--faint); padding:30px; text-align:center; }
</style></head><body>
<header>
  <h1>Contributions to review</h1>
  <p class="sub" id="sub"></p>
</header>
<div class="cards" id="cards"></div>
<main>
  <nav id="zones"></nav>
  <section id="zone"></section>
</main>
<script>
const DATA = ${JSON.stringify(data)};
const S = DATA.summary;
document.getElementById('sub').textContent = S.codes + ' codes from players. Merging adds what at least ' + S.minPlayers +
  ' players report (or one player saw ' + S.minSightings + '+ times, for spots).';
const card = (n, label) => '<div class="card"><b>' + n + '</b><span>' + label + '</span></div>';
document.getElementById('cards').innerHTML =
  card(S.spots[0] + ' / ' + S.spots[1], 'new spots to add / reported') +
  card(S.newMobs, 'mobs the database lacks') +
  card(S.patrols[0] + ' / ' + S.patrols[1], 'patrols to add / reported') +
  card(S.moved[0] + ' / ' + S.moved[1], 'spots to remove / reported') +
  card(S.respawn[0] + ' / ' + S.respawn[1], 'respawn times to add / reported');
const nav = document.getElementById('zones'), out = document.getElementById('zone');
if (!DATA.zones.length) { out.innerHTML = '<div class="empty">No contributions yet. Save Spawn data issues in the contributions folder and run this again.</div>'; }
DATA.zones.forEach((z, i) => {
  const b = document.createElement('button');
  b.innerHTML = '<span>' + esc(z.name) + '</span><small>' + (z.spots.length + z.patrols.length + z.moved.length) + '</small>';
  b.onclick = () => show(i);
  nav.appendChild(b);
});
function esc(s) { return String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]); }
function show(i, mob) {
  [...nav.children].forEach((b, j) => b.classList.toggle('on', j === i));
  const z = DATA.zones[i];
  const only = x => !mob || String(x.id) === mob;
  const W = 600, H = 400, X = v => v / 100 * W, Y = v => v / 100 * H;
  let svg = '<svg viewBox="0 0 ' + W + ' ' + H + '">';
  for (let g = 10; g < 100; g += 10) svg += '<line x1="' + X(g) + '" y1="0" x2="' + X(g) + '" y2="' + H + '" stroke="#1c2028"/><line x1="0" y1="' + Y(g) + '" x2="' + W + '" y2="' + Y(g) + '" stroke="#1c2028"/>';
  for (const [id, pts] of Object.entries(z.db)) if (!mob || id === mob)
    for (const [x, y] of pts) svg += '<circle cx="' + X(x) + '" cy="' + Y(y) + '" r="2.5" fill="#6b6f78"><title>' + esc(z.mobs[id]) + ' (database)</title></circle>';
  for (const p of z.patrols.filter(only)) {
    const d = p.pts.map(([x, y], k) => (k ? 'L' : 'M') + X(x) + ' ' + Y(y)).join(' ');
    svg += '<path d="' + d + '" fill="none" stroke="var(--patrol)" stroke-width="2.5" ' + (p.kept ? '' : 'stroke-dasharray="6 5" opacity=".6"') +
      '><title>' + esc(z.mobs[p.id]) + ' patrol, ' + p.players + ' player(s)' + (p.kept ? ', will be added' : '') + '</title></path>';
  }
  for (const s of z.spots.filter(only)) {
    const r = 3 + Math.min(6, s.players * 1.5);
    svg += '<circle cx="' + X(s.x) + '" cy="' + Y(s.y) + '" r="' + r + '" ' + (s.kept ? 'fill="var(--good)"' : 'fill="none" stroke="var(--good)" stroke-width="1.5"') +
      '><title>' + esc(z.mobs[s.id]) + ': ' + s.players + ' player(s), seen ' + s.n + ' times' + (s.kept ? ', will be added' : ', needs more players') + '</title></circle>';
  }
  for (const m of z.moved.filter(only)) {
    const x = X(m.x), y = Y(m.y), c = m.kept ? 'var(--bad)' : '#a35a5a';
    svg += '<g stroke="' + c + '" stroke-width="2.5"><line x1="' + (x - 5) + '" y1="' + (y - 5) + '" x2="' + (x + 5) + '" y2="' + (y + 5) + '"/><line x1="' + (x + 5) + '" y1="' + (y - 5) + '" x2="' + (x - 5) + '" y2="' + (y + 5) + '"/><title>' +
      esc(z.mobs[m.id]) + ' never there for ' + m.players + ' player(s)' + (m.kept ? ', will be removed' : '') + '</title></g>';
  }
  svg += '</svg>';
  const rows = Object.entries(z.mobs).sort((a, b) => a[1].localeCompare(b[1])).map(([id, n]) => {
    const c = (list, kept) => list.filter(x => String(x.id) === id && x.kept === kept).length;
    return '<tr><td>' + esc(n) + ' <span class="wait">' + id + '</span></td>' +
      '<td class="num kept">' + c(z.spots, true) + '</td><td class="num wait">' + c(z.spots, false) + '</td>' +
      '<td class="num kept">' + c(z.patrols, true) + '</td><td class="num wait">' + c(z.patrols, false) + '</td>' +
      '<td class="num gone">' + c(z.moved, true) + '</td><td class="num wait">' + c(z.moved, false) + '</td>' +
      '<td class="num wait">' + z.db[id].length + '</td></tr>';
  }).join('');
  const opts = '<option value="">All mobs</option>' + Object.entries(z.mobs).sort((a, b) => a[1].localeCompare(b[1]))
    .map(([id, n]) => '<option value="' + id + '"' + (id === mob ? ' selected' : '') + '>' + esc(n) + '</option>').join('');
  out.innerHTML = '<div class="tools"><b>' + esc(z.name) + '</b><select id="mob">' + opts + '</select>' +
    '<div class="legend"><span><i style="background:#6b6f78"></i>database</span><span><i style="background:var(--good)"></i>new spot (hollow: needs more players)</span>' +
    '<span><i style="background:var(--patrol)"></i>patrol (dashed: not yet)</span><span><i style="background:var(--bad)"></i>spot to remove</span></div></div>' + svg +
    '<table><thead><tr><th>Mob</th><th class="num">Spots to add</th><th class="num">waiting</th><th class="num">Patrols to add</th><th class="num">waiting</th>' +
    '<th class="num">Spots to remove</th><th class="num">waiting</th><th class="num">Database spots</th></tr></thead><tbody>' + rows + '</tbody></table>';
  document.getElementById('mob').onchange = e => show(i, e.target.value);
}
if (DATA.zones.length) show(0);
</script></body></html>`;
}

if (require.main === module) {
  const a = parseArgs(process.argv.slice(2));
  const [inDir, outFile] = a.plain;
  if (!inDir || !outFile) { console.error('usage: node tools/review_contributions.js <folder> <review.html>'); process.exit(1); }
  const s = build(inDir, outFile, a, path.join(__dirname, '..', 'FantasyGlassSpotter_Data'));
  console.log(`${s.codes} codes: ${s.spots[0]}/${s.spots[1]} spots, ${s.patrols[0]}/${s.patrols[1]} patrols, ${s.moved[0]}/${s.moved[1]} moved spots would be merged -> ${outFile}`);
}
module.exports = { build };
