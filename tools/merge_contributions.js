// Fantasy Glass Spotter: merges players' "Contribute data" codes into FantasyGlassSpotter_Data/Community.lua
// usage: node tools/merge_contributions.js <folder with codes> <Community.lua> [--min-players 2] [--min-sightings 5] [--radius 1.5]
// (tools/review_contributions.js uses analyze() to show what this would do)
const fs = require('fs');
// skinning travels in the drops block with the mob's ID moved up by this much (ns.SKIN_CODE_OFFSET in the add-on)
const SKIN_CODE_OFFSET = 90000000;
const path = require('path');

const RANK = { normal: 0, elite: 1, rareelite: 2, worldboss: 3, rare: 4 };
// the world and continent maps: a spot on one of these covers far too much ground, so it's never kept
const NOT_ZONES = new Set([946, 947, 948, 1414, 1415, 1945, 12, 13, 113]);
const median = a => { const s = [...a].sort((x, y) => x - y); const i = Math.floor(s.length / 2); return s.length % 2 ? s[i] : (s[i - 1] + s[i]) / 2; };
const r1 = v => Math.round(v * 10) / 10;
const tally = (m, k) => m.set(k, (m.get(k) || 0) + 1);
const top = m => [...m.entries()].sort((a, b) => b[1] - a[1])[0]?.[0];
const flatPts = s => [...s.matchAll(/(\d+)\.(\d+)/g)].map(p => [+p[1] / 10, +p[2] / 10]).filter(([x, y]) => x <= 100 && y <= 100);
const segDist = (p, a, b) => {
  const vx = b[0] - a[0], vy = b[1] - a[1], l2 = vx * vx + vy * vy;
  const t = l2 ? Math.max(0, Math.min(1, ((p[0] - a[0]) * vx + (p[1] - a[1]) * vy) / l2)) : 0;
  return Math.hypot(p[0] - (a[0] + t * vx), p[1] - (a[1] + t * vy));
};
const toPath = (p, path) => Math.min(...path.slice(1).map((b, i) => segDist(p, path[i], b)));
const pathLen = pts => pts.slice(1).reduce((s, b, i) => s + Math.hypot(b[0] - pts[i][0], b[1] - pts[i][1]), 0);

// every code in a folder's files (one code = one player; the same code twice counts once)
function readCodes(inDir) {
  const codes = new Set();
  for (const f of fs.readdirSync(inDir)) {
    if (f.toLowerCase() === 'readme.md' || f.startsWith('.')) continue;
    const text = fs.readFileSync(path.join(inDir, f), 'utf8');
    for (const m of text.matchAll(/FGSC1;[^\s`]+/g)) codes.add(m[0]);
  }
  return codes;
}

// what the codes say, and what would be kept: spots, patrols, moved spots, respawn times
function analyze(codes, { minPlayers = 2, minSightings = 5, radius = 1.5 } = {}) {
  const mobs = new Map();     // id -> { names, min, max, ranks, maps: Map(mapID -> [{x,y,n,player}]) }
  const respawn = new Map();  // id -> [seconds]
  const patrols = new Map();  // "id:map" -> [{ pts, player }]
  const moved = new Map();    // "id:map" -> [{ x, y, player }]
  const confirm = new Map();  // "id:map:x:y" (x, y 0-1000: the database spot) -> Set(players)
  const drops = new Map();    // id -> { looted, items: Map(item -> drops), players: Set }
  const skins = new Map();    // id -> { looted (times skinned), items: Map(item -> times), players: Set }
  const levels = new Map();   // id -> [{ min, max, player }]
  const nodeSpots = new Map(); // "name|map" -> [{ x, y, n, player }]
  const nodeConf = new Map();  // "name|map|x|y" -> Set(players)
  const nodeResp = new Map();  // name -> [seconds]
  let player = 0;
  for (const code of codes) {
    player++;
    for (const block of code.split(';').slice(1)) {
      if (/^(v|loc)=/.test(block)) continue;
      // herbs and ore: GS (new spots), GC (database spots gathered at), GR (respawn seconds)
      let gm = block.match(/^G([SCR])([^=;:]{1,60})=(.+)$/);
      if (gm) {
        const name = gm[2].replace(/_/g, ' ').trim();
        if (!name) continue;
        if (gm[1] === 'R') {
          const list = nodeResp.get(name) || [];
          for (const v of gm[3].split(',').map(Number)) if (v >= 60 && v <= 3 * 3600) list.push(v);
          nodeResp.set(name, list);
          continue;
        }
        const pm = gm[3].match(/^(\d+):([\d.,]+)$/);
        if (!pm || NOT_ZONES.has(+pm[1])) continue;
        if (gm[1] === 'S') {
          const key = name + '|' + pm[1];
          const list = nodeSpots.get(key) || [];
          for (const p of pm[2].matchAll(/(\d+)\.(\d+)\.(\d+)/g)) {
            if (+p[1] < 1000 && +p[2] < 1000 && +p[3] > 0) list.push({ x: +p[1] / 10, y: +p[2] / 10, n: Math.min(+p[3], 99), player });
          }
          nodeSpots.set(key, list);
        } else {
          for (const p of pm[2].matchAll(/(\d+)\.(\d+)/g)) {
            if (+p[1] >= 1000 || +p[2] >= 1000) continue;
            const key = `${name}|${pm[1]}|${+p[1]}|${+p[2]}`;
            (nodeConf.get(key) || nodeConf.set(key, new Set()).get(key)).add(player);
          }
        }
        continue;
      }
      let cm = block.match(/^C(\d+)=(\d+):([\d.,]+)$/);
      if (cm) {
        if (NOT_ZONES.has(+cm[2])) continue;
        for (const p of cm[3].matchAll(/(\d+)\.(\d+)/g)) {
          if (+p[1] > 1000 || +p[2] > 1000) continue;
          const key = `${cm[1]}:${cm[2]}:${+p[1]}:${+p[2]}`;
          (confirm.get(key) || confirm.set(key, new Set()).get(key)).add(player);
        }
        continue;
      }
      cm = block.match(/^D(\d+)=(\d+):([\d.,]*)$/);
      if (cm) {
        const looted = +cm[2];
        if (looted <= 0 || looted > 100000) continue;
        // skinning comes in the same block, with the mob's ID moved up by SKIN_CODE_OFFSET
        const skin = +cm[1] >= SKIN_CODE_OFFSET;
        const id = skin ? +cm[1] - SKIN_CODE_OFFSET : +cm[1];
        if (id <= 0 || id >= SKIN_CODE_OFFSET) continue;
        const into = skin ? skins : drops;
        const d = into.get(id) || { looted: 0, items: new Map(), players: new Set() };
        d.looted += looted; d.players.add(player);
        for (const p of cm[3].matchAll(/(\d+)\.(\d+)/g)) if (+p[2] <= looted) d.items.set(+p[1], (d.items.get(+p[1]) || 0) + +p[2]);
        into.set(id, d);
        continue;
      }
      cm = block.match(/^L(\d+)=(\d+),(\d+)$/);
      if (cm) {
        if (+cm[2] >= 1 && +cm[3] >= +cm[2] && +cm[3] <= 63) (levels.get(+cm[1]) || levels.set(+cm[1], []).get(+cm[1])).push({ min: +cm[2], max: +cm[3], player });
        continue;
      }
      const pm0 = block.match(/^([PX])(\d+)=(\d+):([\d.,]+)$/);
      if (pm0 && NOT_ZONES.has(+pm0[3])) continue;
      if (pm0) {
        const key = pm0[2] + ':' + pm0[3];
        const pts = flatPts(pm0[4]);
        if (pm0[1] === 'P' && pts.length >= 2 && pts.length <= 60) (patrols.get(key) || patrols.set(key, []).get(key)).push({ pts, player });
        if (pm0[1] === 'X') for (const [x, y] of pts) (moved.get(key) || moved.set(key, []).get(key)).push({ x, y, player });
        continue;
      }
      let m = block.match(/^R(\d+)=([\d,]+)$/);
      if (m) {
        const list = respawn.get(+m[1]) || [];
        for (const v of m[2].split(',').map(Number)) if (v > 0 && v < 172800) list.push(v);
        respawn.set(+m[1], list);
        continue;
      }
      m = block.match(/^(\d+)=([^^~]*)\^(\d+)\^(\d+)\^([^~]*)~(.+)$/);
      if (!m) continue;
      const id = +m[1];
      const mob = mobs.get(id) || { names: new Map(), min: [], max: [], ranks: new Map(), maps: new Map() };
      const name = m[2].replace(/_/g, ' ').trim();
      if (name) tally(mob.names, name);
      if (+m[3] > 0) mob.min.push(+m[3]);
      if (+m[4] > 0) mob.max.push(+m[4]);
      if (RANK[m[5]] !== undefined) tally(mob.ranks, m[5]);
      for (const part of m[6].split('~')) {
        const pm = part.match(/^(\d+):(.+)$/);
        if (!pm || NOT_ZONES.has(+pm[1])) continue;
        const pts = mob.maps.get(+pm[1]) || [];
        for (const p of pm[2].matchAll(/(\d+)\.(\d+)\.(\d+)/g)) {
          const x = +p[1] / 10, y = +p[2] / 10, n = Math.min(+p[3], 99);
          if (x <= 100 && y <= 100 && n > 0) pts.push({ x, y, n, player });
        }
        mob.maps.set(+pm[1], pts);
      }
      mobs.set(id, mob);
    }
  }

  const result = { codes: codes.size, mobs: new Map(), spots: [], patrols: [], moved: [], respawn: [], confirmed: [], drops: [], skins: [], levels: [], nodeSpots: [], nodeConfirmed: [], nodeRespawn: [], minPlayers, minSightings };
  // herb and ore spots: clustered like mobs' (25 yards is about 1 map unit in most zones)
  for (const [key, pts] of [...nodeSpots.entries()].sort()) {
    const [name, mapID] = [key.slice(0, key.lastIndexOf('|')), +key.slice(key.lastIndexOf('|') + 1)];
    const clusters = [];
    for (const p of pts.sort((a, b) => b.n - a.n)) {
      const c = clusters.find(c => Math.hypot(c.x - p.x, c.y - p.y) <= radius);
      if (c) { c.x = (c.x * c.n + p.x * p.n) / (c.n + p.n); c.y = (c.y * c.n + p.y * p.n) / (c.n + p.n); c.n += p.n; c.players.add(p.player); }
      else clusters.push({ x: p.x, y: p.y, n: p.n, players: new Set([p.player]) });
    }
    for (const c of clusters) result.nodeSpots.push({ name, mapID, x: c.x, y: c.y, n: c.n, players: c.players.size, kept: c.players.size >= minPlayers || c.n >= minSightings });
  }
  for (const [key, players] of [...nodeConf.entries()].sort()) {
    const parts = key.split('|');
    const y = +parts.pop(), x = +parts.pop(), mapID = +parts.pop();
    result.nodeConfirmed.push({ name: parts.join('|'), mapID, x: x / 10, y: y / 10, players: players.size });
  }
  for (const [name, list] of [...nodeResp.entries()].sort()) {
    if (list.length) result.nodeRespawn.push({ name, secs: Math.round(median(list)), count: list.length, kept: list.length >= 3 });
  }
  // confirmations: every database spot players saw the mob at, with how many players
  for (const [key, players] of [...confirm.entries()].sort()) {
    const [id, mapID, x, y] = key.split(':').map(Number);
    result.confirmed.push({ id, mapID, x: x / 10, y: y / 10, players: players.size });
  }
  // drops: everyone's counts added up (kept from 10 looted corpses on)
  for (const [id, d] of [...drops.entries()].sort((a, b) => a[0] - b[0])) {
    result.drops.push({ id, looted: d.looted, items: [...d.items.entries()].sort((a, b) => b[1] - a[1]), players: d.players.size, kept: d.looted >= 10 });
  }
  // skinning: the same, kept from 10 skinned corpses on
  for (const [id, d] of [...skins.entries()].sort((a, b) => a[0] - b[0])) {
    result.skins.push({ id, looted: d.looted, items: [...d.items.entries()].sort((a, b) => b[1] - a[1]), players: d.players.size, kept: d.looted >= 10 });
  }
  // levels: the middle of what players saw, when enough players saw it
  for (const [id, list] of [...levels.entries()].sort((a, b) => a[0] - b[0])) {
    const players = new Set(list.map(l => l.player)).size;
    result.levels.push({ id, min: Math.round(median(list.map(l => l.min))), max: Math.round(median(list.map(l => l.max))), players, kept: players >= minPlayers });
  }
  // spots: cluster each mob's points per map; keep the ones enough players (or sightings) back up
  for (const [id, mob] of [...mobs.entries()].sort((a, b) => a[0] - b[0])) {
    result.mobs.set(id, {
      name: top(mob.names) || '', rank: RANK[top(mob.ranks)] || 0,
      min: mob.min.length ? Math.round(median(mob.min)) : 0, max: mob.max.length ? Math.round(median(mob.max)) : 0,
    });
    for (const [mapID, pts] of [...mob.maps.entries()].sort((a, b) => a[0] - b[0])) {
      const clusters = [];
      for (const p of pts.sort((a, b) => b.n - a.n)) {
        const c = clusters.find(c => Math.hypot(c.x - p.x, c.y - p.y) <= radius);
        if (c) {
          c.x = (c.x * c.n + p.x * p.n) / (c.n + p.n); c.y = (c.y * c.n + p.y * p.n) / (c.n + p.n);
          c.n += p.n; c.players.add(p.player);
        } else clusters.push({ x: p.x, y: p.y, n: p.n, players: new Set([p.player]) });
      }
      for (const c of clusters) {
        result.spots.push({ id, mapID, x: c.x, y: c.y, n: c.n, players: c.players.size,
          kept: c.players.size >= minPlayers || c.n >= minSightings });
      }
    }
  }
  // patrols: paths several players walked (most points near the other's path) are kept, longest first
  const similar = (a, b) => a.filter(p => toPath(p, b) <= radius).length >= a.length * 0.7;
  for (const [key, list] of patrols) {
    const groups = [];
    for (const e of list.sort((a, b) => pathLen(b.pts) - pathLen(a.pts))) {
      const g = groups.find(g => similar(e.pts, g.pts) || similar(g.pts, e.pts));
      if (g) g.players.add(e.player); else groups.push({ pts: e.pts, players: new Set([e.player]) });
    }
    const [id, mapID] = key.split(':').map(Number);
    for (const g of groups) result.patrols.push({ id, mapID, pts: g.pts, players: g.players.size, kept: g.players.size >= minPlayers });
  }
  // moved spots: removed when enough players report the same one
  for (const [key, list] of moved) {
    const clusters = [];
    for (const p of list) {
      const c = clusters.find(c => Math.hypot(c.x - p.x, c.y - p.y) <= radius);
      if (c) c.players.add(p.player); else clusters.push({ x: p.x, y: p.y, players: new Set([p.player]) });
    }
    const [id, mapID] = key.split(':').map(Number);
    for (const c of clusters) result.moved.push({ id, mapID, x: c.x, y: c.y, players: c.players.size, kept: c.players.size >= minPlayers });
  }
  for (const [id, list] of [...respawn.entries()].sort((a, b) => a[0] - b[0])) {
    result.respawn.push({ id, secs: Math.round(median(list)), count: list.length, kept: list.length >= 3 });
  }
  return result;
}

// Community.lua from an analysis
function toLua(r) {
  const byMob = new Map();
  for (const s of r.spots) if (s.kept) {
    const m = byMob.get(s.id) || new Map();
    (m.get(s.mapID) || m.set(s.mapID, []).get(s.mapID)).push(`${r1(s.x)},${r1(s.y)}`);
    byMob.set(s.id, m);
  }
  const out = [];
  for (const [id, maps] of [...byMob.entries()].sort((a, b) => a[0] - b[0])) {
    const mob = r.mobs.get(id);
    out.push(`[${id}]={${JSON.stringify(mob.name)},${mob.min},${mob.max},${mob.rank},{${[...maps.entries()].map(([m, p]) => `[${m}]={${p.join(',')}}`).join(',')}}}`);
  }
  const pat = new Map();
  for (const p of r.patrols) if (p.kept) {
    const s = pat.get(p.id) || [];
    s.push(`[${p.mapID}]={{${p.pts.map(([x, y]) => `${r1(x)},${r1(y)}`).join(',')}}}`);
    pat.set(p.id, s);
  }
  const mv = new Map();
  for (const p of r.moved) if (p.kept) {
    const m = mv.get(p.id) || new Map();
    (m.get(p.mapID) || m.set(p.mapID, []).get(p.mapID)).push(`${r1(p.x)},${r1(p.y)}`);
    mv.set(p.id, m);
  }
  const resp = r.respawn.filter(x => x.kept).map(x => `[${x.id}]={${x.secs},${x.count}}`);
  const conf = new Map();
  for (const c of r.confirmed) {
    const m = conf.get(c.id) || new Map();
    (m.get(c.mapID) || m.set(c.mapID, []).get(c.mapID)).push(`${r1(c.x)},${r1(c.y)},${c.players}`);
    conf.set(c.id, m);
  }
  const loot = r.drops.filter(d => d.kept).map(d => `[${d.id}]={${[d.looted, ...d.items.flat()].join(',')}}`);
  const skin = (r.skins || []).filter(d => d.kept).map(d => `[${d.id}]={${[d.looted, ...d.items.flat()].join(',')}}`);
  const lvl = r.levels.filter(l => l.kept).map(l => `[${l.id}]={${l.min},${l.max}}`);
  const nspots = new Map();
  for (const s of r.nodeSpots) if (s.kept) {
    const m = nspots.get(s.name) || new Map();
    (m.get(s.mapID) || m.set(s.mapID, []).get(s.mapID)).push(`${r1(s.x)},${r1(s.y)}`);
    nspots.set(s.name, m);
  }
  const nconf = new Map();
  for (const c of r.nodeConfirmed) {
    const m = nconf.get(c.name) || new Map();
    (m.get(c.mapID) || m.set(c.mapID, []).get(c.mapID)).push(`${r1(c.x)},${r1(c.y)},${c.players}`);
    nconf.set(c.name, m);
  }
  const byName = m => [...m.entries()].map(([name, maps]) => `[${JSON.stringify(name)}]={${[...maps.entries()].map(([k, p]) => `[${k}]={${p.join(',')}}`).join(',')}}`).join(',\n');
  const nresp = r.nodeRespawn.filter(x => x.kept).map(x => `[${JSON.stringify(x.name)}]=${x.secs}`);
  return `-- Generated by tools/merge_contributions.js from players' "Contribute data" codes. Do not edit.
-- Spawn spots, patrols and respawn times that players of WoW: Forever recorded, added to the bundled database.
local ns = FantasyGlassSpotter
if not ns or not ns.bundled then return end
-- [npcID] = { name, minLevel, maxLevel, rank, { [uiMapID] = { x1,y1, x2,y2, ... } } }  (0-100)
local spots = {
${out.join(',\n')}
}
for id, c in pairs(spots) do
\tlocal b = ns.bundled[id]
\tif not b then
\t\tb = { c[1], c[2], c[3], c[4], nil, nil, {} }
\t\tns.bundled[id] = b
\tend
\tfor mapID, pts in pairs(c[5]) do
\t\tlocal list = b[7][mapID] or {}
\t\tfor i = 1, #pts do list[#list + 1] = pts[i] end
\t\tb[7][mapID] = list
\tend
end
-- [npcID] = { median respawn seconds, measurements }
ns.communityRespawn = {
${resp.join(',\n')}
}
-- patrols players walked: [npcID] = { [uiMapID] = { { x1,y1, ... } } } (0-100), added to the database's
local patrols = {
${[...pat.entries()].map(([id, s]) => `[${id}]={${s.join(',')}}`).join(',\n')}
}
ns.routes = ns.routes or {}
for id, maps in pairs(patrols) do
\tns.routes[id] = ns.routes[id] or {}
\tfor mapID, path in pairs(maps) do
\t\tlocal list = ns.routes[id][mapID] or {}
\t\tlist[#list + 1] = path[1]
\t\tns.routes[id][mapID] = list
\tend
end
-- database spots several players found empty again and again: [npcID] = { [uiMapID] = { x1,y1, ... } }
local moved = {
${[...mv.entries()].map(([id, m]) => `[${id}]={${[...m.entries()].map(([k, p]) => `[${k}]={${p.join(',')}}`).join(',')}}`).join(',\n')}
}
for id, maps in pairs(moved) do
\tlocal b = ns.bundled[id]
\tif b then
\t\tfor mapID, gone in pairs(maps) do
\t\t\tlocal flat = b[7][mapID]
\t\t\tif flat then
\t\t\t\tlocal kept = {}
\t\t\t\tfor i = 1, #flat - 1, 2 do
\t\t\t\t\tlocal near = false
\t\t\t\t\tfor j = 1, #gone - 1, 2 do
\t\t\t\t\t\tif math.abs(flat[i] - gone[j]) <= 0.8 and math.abs(flat[i + 1] - gone[j + 1]) <= 0.8 then near = true end
\t\t\t\t\tend
\t\t\t\t\tif not near then kept[#kept + 1] = flat[i]; kept[#kept + 1] = flat[i + 1] end
\t\t\t\tend
\t\t\t\tb[7][mapID] = #kept > 0 and kept or nil
\t\t\tend
\t\tend
\tend
end
-- database spots players saw the mob at on WoW: Forever: [npcID] = { [uiMapID] = { x, y, players, ... } } (0-100)
ns.communityConfirmed = {
${[...conf.entries()].map(([id, m]) => `[${id}]={${[...m.entries()].map(([k, p]) => `[${k}]={${p.join(',')}}`).join(',')}}`).join(',\n')}
}
-- what mobs dropped when players looted them: [npcID] = { looted, itemID, drops, itemID, drops, ... },
-- added to the drop chances (ns.dropRates: [itemID] = { npcID, drops, kills, ... })
local loot = {
${loot.join(',\n')}
}
ns.dropRates = ns.dropRates or {}
for id, d in pairs(loot) do
\tlocal looted, got = d[1], {}
\tfor i = 2, #d - 1, 2 do got[d[i]] = d[i + 1] end
\t-- items already counted for this mob: more kills, and these drops
\tfor item, list in pairs(ns.dropRates) do
\t\tfor i = 1, #list - 2, 3 do
\t\t\tif list[i] == id then list[i + 1] = list[i + 1] + (got[item] or 0); list[i + 2] = list[i + 2] + looted; got[item] = nil end
\t\tend
\tend
\tfor item, n in pairs(got) do
\t\tlocal list = ns.dropRates[item] or {}
\t\tlist[#list + 1], list[#list + 2], list[#list + 3] = id, n, looted
\t\tns.dropRates[item] = list
\tend
end
-- with the community pack, these drops fill its gaps when the data loads (ns:MergePlayerRecords)
ns.communityLoot = loot
-- what skinning mobs gave players: [npcID] = { skinned, itemID, times, itemID, times, ... }
ns.communitySkins = {
${skin.join(',\n')}
}
-- levels players saw on WoW: Forever: [npcID] = { minLevel, maxLevel }
local levels = {
${lvl.join(',\n')}
}
for id, l in pairs(levels) do
\tlocal b = ns.bundled[id]
\tif b then b[2], b[3] = l[1], l[2] end
end
-- herb and ore spots players gathered that the database lacks: [node] = { [uiMapID] = { x1,y1, ... } } (0-100)
local nodeSpots = {
${byName(nspots)}
}
for name, maps in pairs(nodeSpots) do
\tlocal d = ns.nodes and ns.nodes[name]
\tif d then
\t\tfor mapID, pts in pairs(maps) do
\t\t\tlocal list = d[4][mapID] or {}
\t\t\tfor i = 1, #pts do list[#list + 1] = pts[i] end
\t\t\td[4][mapID] = list
\t\tend
\tend
end
-- database herb and ore spots players gathered at on WoW: Forever: [node] = { [uiMapID] = { x, y, players, ... } }
ns.communityNodeConfirmed = {
${byName(nconf)}
}
-- how long node types take to come back, from players' picks (seconds)
ns.communityNodeRespawn = {
${nresp.join(',\n')}
}
`;
}

function parseArgs(argv) {
  const opt = (name, def) => { const i = argv.indexOf(name); return i >= 0 ? Number(argv[i + 1]) : def; };
  const plain = argv.filter((a, i) => !a.startsWith('--') && !(i > 0 && argv[i - 1].startsWith('--')));
  return { plain, minPlayers: opt('--min-players', 2), minSightings: opt('--min-sightings', 5), radius: opt('--radius', 1.5) };
}

if (require.main === module) {
  const a = parseArgs(process.argv.slice(2));
  const [inDir, outFile] = a.plain;
  if (!inDir || !outFile) { console.error('usage: node tools/merge_contributions.js <folder> <Community.lua>'); process.exit(1); }
  const r = analyze(readCodes(inDir), a);
  fs.writeFileSync(outFile, toLua(r));
  const k = list => list.filter(x => x.kept).length;
  console.log(`${r.codes} codes, ${new Set(r.spots.filter(s => s.kept).map(s => s.id)).size} mobs, ${k(r.spots)} spots, ${k(r.respawn)} respawn times, ${k(r.patrols)} patrols, ${k(r.moved)} moved spots, ${r.confirmed.length} confirmed spots, drops for ${k(r.drops)} mobs, skinning for ${k(r.skins)} mobs, ${k(r.levels)} level fixes, ${k(r.nodeSpots)} herb and ore spots, ${r.nodeConfirmed.length} confirmed, ${k(r.nodeRespawn)} node respawn times -> ${outFile}`);
}
module.exports = { readCodes, analyze, toLua, parseArgs, RANK, SKIN_CODE_OFFSET };
