// Fantasy Glass Spotter website. One world map that stays put; mobs, items, herbs, ore, zones and search
// open in the panel beside it and the map moves to their spots.
// Everything comes from data/*.json, built from the add-on's data by tools/build_site.js.
"use strict";
const RANKS = ["normal", "elite", "rareelite", "worldboss", "rare"];
const RANK_LABEL = { elite: "Elite", rareelite: "Rare elite", worldboss: "Boss", rare: "Rare" };
const KIND_LABEL = { herb: "Herb", ore: "Ore", chest: "Chest" };
const KIND_COLOR = { herb: "#8fd0a6", ore: "#f08f5c", chest: "#e3b55f" };
const SPOT = "#e3b55f", RARE_SPOT = "#d6e1f0", PATROL = "#9cc2ff";
const $ = (sel) => document.querySelector(sel);
const view = $("#view");
const panel = $("#panel");
let D = null;

const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const fold = (s) => String(s).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
const zoneName = (m) => (D.meta.zones[m] || "Map " + m);
const pct = (c, kills) => (kills < 10 ? "~" : "") + (c >= 0.1 ? Math.round(c * 100) : (c * 100).toFixed(1)) + "%";
const levels = (a, b) => (!a ? "?" : a === b ? String(a) : a + "\u2013" + b);
// a chance's lower 95% bound: a 1-in-1 drop ranks below 300 drops in 1,000 kills
const sure = (c, k) => { if (!k) return 0; const z = 1.96, d = 1 + (z * z) / k; return (c + (z * z) / (2 * k) - z * Math.sqrt((c * (1 - c)) / k + (z * z) / (4 * k * k))) / d; };
const fmtTime = (s) => (s >= 3600 ? (s / 3600).toFixed(1).replace(/\.0$/, "") + " h" : Math.round(s / 60) + " min");
const plural = (n, one, many) => n.toLocaleString() + " " + (n === 1 ? one : many);
const narrow = () => window.matchMedia("(max-width: 860px)").matches;
const reduceMotion = () => window.matchMedia("(prefers-reduced-motion: reduce)").matches;

async function load() {
  const names = ["mobs", "items", "nodes", "drops", "routes", "meta"];
  const parts = await Promise.all(names.map((n) => fetch("data/" + n + ".json").then((r) => { if (!r.ok) throw new Error("data/" + n + ".json"); return r.json(); })));
  D = {};
  names.forEach((n, i) => (D[n] = parts[i]));
  // per-mob indexes: drops with chances, skinning, zones
  D.dropsByMob = {};
  for (const [item, list] of Object.entries(D.drops.drops)) {
    for (let i = 0; i + 2 < list.length; i += 3) {
      const [npc, n, k] = [list[i], list[i + 1], list[i + 2]];
      if (k > 0) (D.dropsByMob[npc] = D.dropsByMob[npc] || []).push({ item: +item, chance: n / k, kills: k });
    }
  }
  D.skinsByMob = {};
  for (const [item, list] of Object.entries(D.drops.skins)) {
    for (let i = 0; i + 2 < list.length; i += 3) {
      if (list[i + 2] > 0) (D.skinsByMob[list[i]] = D.skinsByMob[list[i]] || []).push({ item: +item, chance: list[i + 1] / list[i + 2], kills: list[i + 2] });
    }
  }
  D.mobsByZone = {};
  for (const [id, m] of Object.entries(D.mobs)) for (const z of Object.keys(m[5])) (D.mobsByZone[z] = D.mobsByZone[z] || []).push(+id);
  D.nodesByZone = {};
  for (const [name, n] of Object.entries(D.nodes)) for (const z of Object.keys(n[3])) (D.nodesByZone[z] = D.nodesByZone[z] || []).push(name);
  $("#built").textContent = `Data of add-on version ${D.meta.version || "?"}` + (D.meta.pack && D.meta.pack.version ? `, data pack ${D.meta.pack.version} (${D.meta.pack.date})` : "") + `, built ${D.meta.built}.`;
  await startMap();
  route();
}

const itemName = (id) => (D.items[id] && D.items[id][0]) || "Item " + id;
const mobLink = (id) => {
  const m = D.mobs[id];
  if (!m) return "NPC " + id;
  const rank = RANKS[m[3]] || "normal";
  return `<a class="rank-${rank}" href="#mob/${id}">${esc(m[0])}</a>`;
};
const nodeLink = (nm) => `<a href="#node/${encodeURIComponent(nm)}"><span class="dot ${D.nodes[nm][0]}" aria-hidden="true"></span>${esc(nm)}</a>`;

/* ---------- the map ---------- */
// The Fantasy Glass UI website's map (fantasyglassui.com/map: OpenMap's zone art), drawn with Leaflet from this site.
// map/zones.json says where each zone sits on it (tools/map_zones.py); spots are 0-100 on their zone.
const WM = { ok: false };
async function startMap() {
  const el = $("#map");
  if (!window.L) { el.innerHTML = '<p class="faint" style="padding:20px">The map needs JavaScript.</p>'; return; }
  try {
    const get = (u) => fetch(u).then((r) => { if (!r.ok) throw new Error(u); return r.json(); });
    const [meta, zones, have] = await Promise.all([get("map/tiles/meta.json"), get("map/zones.json"), get("map/tiles-have.json").catch(() => null)]);
    WM.meta = meta; WM.zones = zones;
    if (have) { WM.have = {}; for (const [z, list] of Object.entries(have)) for (const k of list) WM.have[z + "/" + k] = 1; }
  } catch (e) { el.innerHTML = '<p class="faint" style="padding:20px">The world map could not load.</p>'; return; }
  const { width: W, height: H, maxZoom: Z } = WM.meta, TS = WM.meta.tileSize || 256;
  const map = L.map(el, { crs: L.CRS.Simple, minZoom: 0, maxZoom: Z + 1, zoomSnap: 0.25, zoomDelta: 0.5, wheelPxPerZoomLevel: 120,
    attributionControl: false, zoomControl: false, maxBoundsViscosity: 1 });
  L.control.zoom({ position: "topright" }).addTo(map);
  const ll = (x, y) => map.unproject([x, y], Z);
  const bounds = L.latLngBounds(ll(0, H), ll(W, 0));
  // room to slide the map out from under the panel
  map.setMaxBounds(L.latLngBounds(ll(-W * 0.6, H * 1.15), ll(W * 1.15, -H * 0.15)));
  const Tiles = L.TileLayer.extend({
    createTile(c, done) {
      if (WM.have && !WM.have[c.z + "/" + c.y + "/" + c.x]) { const sea = document.createElement("div"); setTimeout(() => done(null, sea), 0); return sea; }
      return L.TileLayer.prototype.createTile.call(this, c, done);
    },
  });
  new Tiles("map/tiles/{z}/{y}/{x}.webp", { tileSize: TS, minZoom: 0, maxZoom: Z + 1, maxNativeZoom: Z, noWrap: true, bounds, keepBuffer: 3 }).addTo(map);
  el.style.background = WM.meta.sea || "#1d2a30";
  map.fitBounds(bounds, pad());
  Object.assign(WM, { ok: true, map, ll, bounds, spots: L.layerGroup().addTo(map), labels: [] });
  addZoneLabels();
  map.on("zoomend moveend", tidyLabels);
  window.addEventListener("resize", () => map.invalidateSize());
}
const onWorld = (z) => !!(WM.ok && WM.zones[z]);
function zonePx(z, x, y) {
  const r = WM.zones[z];
  return [r[0] + (x / 100) * (r[2] - r[0]), r[1] + (y / 100) * (r[3] - r[1])];
}
// keep what the map shows clear of the panel
function pad() { return narrow() ? { paddingTopLeft: [20, 20], paddingBottomRight: [20, 20] } : { paddingTopLeft: [panel.offsetWidth + 40, 30], paddingBottomRight: [60, 30] }; }
function fly(b) {
  const o = Object.assign({ maxZoom: WM.meta.maxZoom }, pad());
  if (reduceMotion()) WM.map.fitBounds(b, o); else WM.map.flyToBounds(b, Object.assign({ duration: 0.8 }, o));
}
function zoneBounds(z) {
  const r = WM.zones[z], p = Math.max(r[2] - r[0], r[3] - r[1]) * 0.05;
  return L.latLngBounds(WM.ll(r[0] - p, r[3] + p), WM.ll(r[2] + p, r[1] - p));
}
function showWorldView() { if (WM.ok) { clearSpots(); highlightZone(null); fly(WM.bounds); } }
function clearSpots() { if (WM.ok) WM.spots.clearLayers(); }
function addDot(z, x, y, color, r, tip, href) {
  const [px, py] = zonePx(z, x, y);
  const m = L.circleMarker(WM.ll(px, py), { radius: r || 5.5, color: "rgba(255,255,255,0.9)", weight: 1.5, fillColor: color, fillOpacity: 1 });
  if (tip) m.bindTooltip(esc(tip), { direction: "top", offset: [0, -6] });
  if (href) m.on("click", () => { location.hash = href; });
  return m.addTo(WM.spots);
}
function addLine(z, line, color) {
  const pts = [];
  for (let i = 0; i + 1 < line.length; i += 2) { const [px, py] = zonePx(z, line[i], line[i + 1]); pts.push(WM.ll(px, py)); }
  L.polyline(pts, { color, weight: 2.5, opacity: 0.9 }).addTo(WM.spots);
}
// zone names on the world map: a name shows once its zone is wide enough on screen, and never on top of a bigger zone's
function addZoneLabels() {
  for (const z of Object.keys(D.mobsByZone)) {
    if (!onWorld(z) || !D.meta.zones[z]) continue;
    const r = WM.zones[z];
    const rares = D.mobsByZone[z].filter((id) => [2, 4].includes(D.mobs[id][3])).length;
    const tip = `${zoneName(z)}: ${plural(D.mobsByZone[z].length, "mob", "mobs")}` + (rares ? `, ${plural(rares, "rare", "rares")}` : "");
    const m = L.marker(WM.ll((r[0] + r[2]) / 2, (r[1] + r[3]) / 2), { title: tip, keyboard: true, zIndexOffset: -100,
      icon: L.divIcon({ className: "zone-label", html: `<span>${esc(zoneName(z))}</span>`, iconSize: null }) });
    m.on("click", () => { location.hash = "zone/" + z; }).addTo(WM.map);
    WM.labels.push([m, r, z]);
  }
  WM.labels.sort((a, b) => (b[1][2] - b[1][0]) * (b[1][3] - b[1][1]) - (a[1][2] - a[1][0]) * (a[1][3] - a[1][1]));
  tidyLabels();
}
function tidyLabels() {
  if (!WM.ok) return;
  const k = Math.pow(2, WM.map.getZoom() - WM.meta.maxZoom), placed = [];
  for (const [m, r] of WM.labels) {
    const el = m.getElement();
    if (!el) continue;
    el.style.display = "";
    const span = el.firstChild, p = WM.map.latLngToContainerPoint(m.getLatLng());
    const bw = (span.offsetWidth || 80) + 8, bh = (span.offsetHeight || 18) + 6;
    const box = [p.x - bw / 2, p.y - bh / 2, p.x + bw / 2, p.y + bh / 2];
    const clash = placed.some((o) => box[0] < o[2] && box[2] > o[0] && box[1] < o[3] && box[3] > o[1]);
    if ((r[2] - r[0]) * k < 80 || clash) el.style.display = "none"; else placed.push(box);
  }
}
function highlightZone(z) { for (const [m, , id] of WM.labels || []) { const el = m.getElement(); if (el) el.classList.toggle("on", id === z); } }

// a dungeon or other map that isn't on the world map: a plain 0-100 grid in the panel
function gridCanvas(spots, lines, color) {
  const c = document.createElement("canvas");
  c.className = "grid";
  const W = 800, H = 560;
  c.width = W; c.height = H;
  const g = c.getContext("2d");
  g.strokeStyle = "rgba(61,85,96,0.6)"; g.lineWidth = 1;
  for (let i = 0; i <= 10; i++) {
    g.beginPath(); g.moveTo((i * W) / 10, 0); g.lineTo((i * W) / 10, H); g.stroke();
    g.beginPath(); g.moveTo(0, (i * H) / 10); g.lineTo(W, (i * H) / 10); g.stroke();
  }
  g.fillStyle = "rgba(159,177,176,0.8)"; g.font = "18px 'Instrument Sans', sans-serif";
  for (let i = 1; i < 10; i++) { g.fillText(i * 10, (i * W) / 10 + 4, 20); g.fillText(i * 10, 4, (i * H) / 10 - 4); }
  for (const line of lines || []) {
    g.strokeStyle = PATROL; g.lineWidth = 3; g.beginPath();
    for (let i = 0; i + 1 < line.length; i += 2) { const x = (line[i] / 100) * W, y = (line[i + 1] / 100) * H; i === 0 ? g.moveTo(x, y) : g.lineTo(x, y); }
    g.stroke();
  }
  for (let i = 0; i + 1 < spots.length; i += 2) {
    const x = (spots[i] / 100) * W, y = (spots[i + 1] / 100) * H;
    g.beginPath(); g.arc(x, y, 8, 0, Math.PI * 2); g.fillStyle = color || SPOT; g.fill();
    g.lineWidth = 2; g.strokeStyle = "rgba(255,255,255,0.9)"; g.stroke();
  }
  return c;
}

// spots in each zone: a button per zone; the chosen zone's spots go on the map (or a grid when it isn't on it)
function zoneSpots(byZone, linesByZone, color, tip) {
  const holder = $("#spots");
  const zones = Object.keys(byZone).sort((a, b) => byZone[b].length - byZone[a].length);
  if (!zones.length) { holder.innerHTML = '<p class="faint">No spots known yet.</p>'; clearSpots(); return; }
  holder.innerHTML = `<div class="zones" role="group" aria-label="Zones">${zones.map((z) =>
    `<button type="button" data-z="${z}" aria-pressed="false">${esc(zoneName(z))}<span>${byZone[z].length / 2}</span></button>`).join("")}</div>
    <p class="where" id="where"></p><div id="gridbox"></div>`;
  const show = (z) => {
    holder.querySelectorAll(".zones button").forEach((b) => b.setAttribute("aria-pressed", String(b.dataset.z === z)));
    const n = byZone[z].length / 2, patrols = linesByZone && linesByZone[z];
    $("#where").innerHTML = `${plural(n, "spot", "spots")} in <a href="#zone/${z}">${esc(zoneName(z))}</a>` + (patrols ? ". Blue lines are patrol paths." : ".");
    clearSpots();
    const box = $("#gridbox");
    box.replaceChildren();
    if (onWorld(z)) {
      for (const line of patrols || []) addLine(z, line, PATROL);
      const s = byZone[z];
      for (let i = 0; i + 1 < s.length; i += 2) addDot(z, s[i], s[i + 1], color || SPOT, 5.5, tip);
      highlightZone(z);
      fly(zoneBounds(z));
    } else {
      box.appendChild(gridCanvas(byZone[z], patrols, color));
      $("#where").innerHTML += " This map isn't on the world map, so here it is on a plain grid.";
    }
  };
  holder.querySelectorAll(".zones button").forEach((b) => (b.onclick = () => show(b.dataset.z)));
  show(zones[0]);
}

/* ---------- pages ---------- */
function setPage(title, nav) {
  document.title = title ? title + " - Fantasy Glass Spotter" : "Fantasy Glass Spotter: WoW: Forever spawns, drops, herbs and ore";
  document.querySelectorAll("nav a").forEach((a) => (a.dataset.nav === nav ? a.setAttribute("aria-current", "page") : a.removeAttribute("aria-current")));
  panel.scrollTop = 0;
}

function home() {
  const mobs = Object.keys(D.mobs).length, rares = Object.values(D.mobs).filter((m) => [2, 4].includes(m[3])).length;
  const spots = Object.values(D.mobs).reduce((a, m) => a + Object.values(m[5]).reduce((b, p) => b + p.length / 2, 0), 0);
  const examples = [["mob/6", "Kobold Vermin"], ["item/2589", "Linen Cloth"], ["node/Peacebloom", "Peacebloom"], ["node/Copper%20Vein", "Copper Vein"]]
    .filter(([h]) => { const [k, a] = h.split("/"); return k === "mob" ? D.mobs[a] : k === "item" ? D.items[a] : D.nodes[decodeURIComponent(a)]; });
  view.innerHTML = `
    <h1 class="home">Where it spawns, what it drops</h1>
    <p class="lede">Mob spawns, rares, drop chances, skinning, herbs, ore and chests for WoW: Forever. It's the data the Fantasy Glass Spotter add-on puts on your maps.</p>
    <p class="faint">Search at the top, or click a zone on the map.</p>
    ${examples.length ? `<div class="try">${examples.map(([h, t]) => `<a href="#${h}">${esc(t)}</a>`).join("")}</div>` : ""}
    <dl class="facts">
      <dt>${mobs.toLocaleString()}</dt><dd>mobs</dd>
      <dt>${rares.toLocaleString()}</dt><dd>rares</dd>
      <dt>${Math.round(spots).toLocaleString()}</dt><dd>spawn spots</dd>
      <dt>${Object.keys(D.drops.drops).length.toLocaleString()}</dt><dd>items with drop chances</dd>
      <dt>${Object.keys(D.nodes).length}</dt><dd>herb, ore and chest types</dd>
    </dl>
    <h2>In the game</h2>
    <p>The add-on puts all of this on your world map and minimap, tells you when a rare is up, builds farming routes and counts your gold per hour.</p>
    <div class="actions"><a class="btn primary" href="https://www.curseforge.com/projects/1882649" rel="noopener">Get Fantasy Glass Spotter</a><a class="btn" href="#send">Send your data</a></div>`;
  setPage(null, null);
  showWorldView();
}

function chanceRows(list, kind) {
  return list.slice(0, 40).map((d) => `<tr><td>${kind === "mob" ? mobLink(d.npc) : `<a href="#item/${d.item}">${esc(itemName(d.item))}</a>`}</td>
    <td class="chance"><div class="bar-c"><b>${pct(d.chance, d.kills)}</b><i style="--w:${Math.min(100, d.chance * 100).toFixed(1)}%"></i></div></td>
    <td class="r faint">${d.kills.toLocaleString()}</td></tr>`).join("");
}

function showMob(id) {
  const m = D.mobs[id];
  if (!m) return notFound();
  const rank = RANKS[m[3]] || "normal";
  const drops = (D.dropsByMob[id] || []).slice().sort((a, b) => b.chance - a.chance);
  const skins = (D.skinsByMob[id] || []).slice().sort((a, b) => b.chance - a.chance);
  const others = Object.entries(D.items).filter(([iid, it]) => it[1].includes(id) && !drops.some((d) => d.item === +iid)).map(([iid]) => +iid);
  const resp = D.drops.respawn[id];
  view.innerHTML = `
    <h1 class="rank-${rank}">${esc(m[0])}${RANK_LABEL[rank] ? `<span class="rank rank-${rank}">${RANK_LABEL[rank]}</span>` : ""}</h1>
    ${m[4] ? `<p class="title">${esc(m[4])}</p>` : ""}
    <p class="meta">Level ${levels(m[1], m[2])}${resp ? `, back in about ${fmtTime(resp[0])} (measured ${plural(resp[1], "time", "times")})` : ""}</p>
    <p class="meta small">NPC ${id}</p>
    <h2>Where it spawns</h2><div id="spots"></div>
    <h2>Drops</h2>
    ${drops.length ? `<table><thead><tr><th>Item</th><th>Chance</th><th class="r">Kills</th></tr></thead><tbody>${chanceRows(drops, "item")}</tbody></table>
      <p class="faint small">Chances from kills players counted. A ~ means fewer than 10 kills so far.</p>` : '<p class="faint">No drop chances counted yet.</p>'}
    ${others.length ? `<h2>Also drops</h2><p class="faint small">No chance counted yet.</p><ul class="list-links">${others.slice(0, 60).map((i) => `<li><a href="#item/${i}">${esc(itemName(i))}</a></li>`).join("")}</ul>` : ""}
    ${skins.length ? `<h2>Skinning</h2><table><thead><tr><th>Item</th><th>Chance</th><th class="r">Skinned</th></tr></thead><tbody>${chanceRows(skins, "item")}</tbody></table>` : ""}`;
  setPage(m[0], null);
  zoneSpots(m[5], D.routes[id], [2, 4].includes(m[3]) ? RARE_SPOT : SPOT, m[0]);
}

function showItem(id) {
  const it = D.items[id];
  const rates = D.drops.drops[id] || [];
  const list = [];
  for (let i = 0; i + 2 < rates.length; i += 3) if (rates[i + 2] > 0) list.push({ npc: rates[i], chance: rates[i + 1] / rates[i + 2], kills: rates[i + 2] });
  list.sort((a, b) => sure(b.chance, b.kills) - sure(a.chance, a.kills));
  const counted = new Set(list.map((d) => d.npc));
  const rest = ((it && it[1]) || []).filter((n) => !counted.has(n) && D.mobs[n]);
  if (!it && !list.length) return notFound();
  view.innerHTML = `
    <h1>${esc(itemName(id))}</h1>
    <p class="meta">Item ${id}. <a href="https://www.wowhead.com/classic/item=${id}" rel="noopener">See it on Wowhead</a></p>
    <h2>Best droppers</h2>
    ${list.length ? `<table><thead><tr><th>Mob</th><th>Chance</th><th class="r">Kills</th></tr></thead><tbody>${chanceRows(list, "mob")}</tbody></table>
      <p class="faint small">From kills players counted, best bet first: a mob with many kills ranks above one that dropped it once. The map shows where the top one spawns.</p>` : '<p class="faint">No chances counted yet.</p>'}
    ${rest.length ? `<h2>Also dropped by</h2><table><thead><tr><th>Mob</th><th>Level</th><th>Zones</th></tr></thead><tbody>${rest.slice(0, 80).map((n) => `<tr><td>${mobLink(n)}</td><td class="n">${levels(D.mobs[n][1], D.mobs[n][2])}</td><td class="faint">${Object.keys(D.mobs[n][5]).slice(0, 2).map(zoneName).join(", ")}</td></tr>`).join("")}</tbody></table>` : ""}
    <h2>Where to farm it</h2><div id="spots"></div>`;
  setPage(itemName(id), null);
  const best = list.find((d) => D.mobs[d.npc]) || (rest[0] && { npc: rest[0] });
  if (best) { const m = D.mobs[best.npc]; zoneSpots(m[5], D.routes[best.npc], SPOT, m[0]); $("#spots").insertAdjacentHTML("afterbegin", `<p class="faint">${mobLink(best.npc)}, level ${levels(m[1], m[2])}</p>`); }
  else { $("#spots").innerHTML = '<p class="faint">No spawn spots known for its droppers.</p>'; showWorldView(); }
}

function showNode(name) {
  const n = D.nodes[name];
  if (!n) return notFound();
  view.innerHTML = `<h1>${esc(name)}</h1>
    <p class="meta"><span class="dot ${n[0]}" aria-hidden="true"></span>${KIND_LABEL[n[0]] || n[0]}${n[1] ? `, needs skill ${n[1]}` : ""}</p>
    <h2>Where to find it</h2><div id="spots"></div>`;
  setPage(name, "nodes");
  zoneSpots(n[3], null, KIND_COLOR[n[0]] || SPOT, name);
}

function showZone(z) {
  const mobs = (D.mobsByZone[z] || []).slice().sort((a, b) => (D.mobs[a][1] - D.mobs[b][1]) || D.mobs[a][0].localeCompare(D.mobs[b][0]));
  const nodes = (D.nodesByZone[z] || []).slice().sort((a, b) => (D.nodes[a][1] - D.nodes[b][1]) || a.localeCompare(b));
  if (!mobs.length && !nodes.length) return notFound();
  const rares = mobs.filter((id) => ["rare", "rareelite"].includes(RANKS[D.mobs[id][3]]));
  const lv = mobs.map((id) => D.mobs[id][1]).filter((x) => x > 0).sort((a, b) => a - b);
  view.innerHTML = `
    <h1>${esc(zoneName(z))}</h1>
    <p class="meta">${lv.length ? `Mostly level ${lv[Math.floor(lv.length * 0.1)]}\u2013${lv[Math.floor(lv.length * 0.9)]}. ` : ""}${plural(mobs.length, "kind of mob", "kinds of mobs")}, ${plural(rares.length, "rare", "rares")}, ${plural(nodes.length, "herb, ore or chest type", "herb, ore and chest types")}.</p>
    ${rares.length ? `<h2>Rares</h2><p class="faint small">On the map in pale blue. Click one to open it.</p><ul class="list-links">${rares.map((id) => `<li>${mobLink(id)} <span class="faint small">${levels(D.mobs[id][1], D.mobs[id][2])}</span></li>`).join("")}</ul>` : ""}
    <h2>Mobs</h2><table><thead><tr><th>Mob</th><th>Level</th><th class="r">Spots</th></tr></thead><tbody>
      ${mobs.map((id) => `<tr><td>${mobLink(id)}</td><td class="n">${levels(D.mobs[id][1], D.mobs[id][2])}</td><td class="r faint">${D.mobs[id][5][z].length / 2}</td></tr>`).join("")}</tbody></table>
    ${nodes.length ? `<h2>Herbs, ore and chests</h2><table><thead><tr><th>Node</th><th>Skill</th><th class="r">Spots</th></tr></thead><tbody>
      ${nodes.map((nm) => `<tr><td>${nodeLink(nm)}</td><td class="n">${D.nodes[nm][1] || ""}</td><td class="r faint">${D.nodes[nm][3][z].length / 2}</td></tr>`).join("")}</tbody></table>` : ""}`;
  setPage(zoneName(z), "zones");
  clearSpots();
  if (onWorld(z)) {
    for (const id of rares) {
      const s = D.mobs[id][5][z] || [];
      for (let i = 0; i + 1 < s.length; i += 2) addDot(z, s[i], s[i + 1], RARE_SPOT, 6.5, D.mobs[id][0], "mob/" + id);
    }
    highlightZone(z);
    fly(zoneBounds(z));
  } else showWorldView();
}

function showZones() {
  const zones = Object.keys(D.mobsByZone).filter((z) => D.meta.zones[z]).sort((a, b) => zoneName(a).localeCompare(zoneName(b)));
  view.innerHTML = `<h1>Zones</h1><p class="meta">Every zone with known spawns. Click one here or on the map.</p>
    <table><thead><tr><th>Zone</th><th class="r">Mobs</th><th class="r">Nodes</th></tr></thead><tbody>
    ${zones.map((z) => `<tr><td><a href="#zone/${z}">${esc(zoneName(z))}</a></td><td class="r">${D.mobsByZone[z].length}</td><td class="r faint">${(D.nodesByZone[z] || []).length}</td></tr>`).join("")}</tbody></table>`;
  setPage("Zones", "zones");
  showWorldView();
}

function showNodes() {
  const groups = { herb: [], ore: [], chest: [] };
  for (const [name, n] of Object.entries(D.nodes)) (groups[n[0]] = groups[n[0]] || []).push(name);
  const titles = { herb: "Herbs", ore: "Ore", chest: "Chests" };
  view.innerHTML = `<h1>Herbs, ore and chests</h1><p class="meta">Sorted by the skill they need. Open one to see where it is.</p>
    ${Object.entries(groups).filter(([, l]) => l.length).map(([k, list]) => `<h2>${titles[k] || k}</h2><table><thead><tr><th>Name</th><th>Skill</th><th class="r">Zones</th></tr></thead><tbody>
    ${list.sort((a, b) => D.nodes[a][1] - D.nodes[b][1] || a.localeCompare(b)).map((nm) => `<tr><td>${nodeLink(nm)}</td><td class="n">${D.nodes[nm][1] || ""}</td><td class="r faint">${Object.keys(D.nodes[nm][3]).length}</td></tr>`).join("")}</tbody></table>`).join("")}`;
  setPage("Herbs and ore", "nodes");
  showWorldView();
}

// Send your data: paste the add-on's "Contribute data" code; a nightly job merges what players send
const API = "https://spotter-api.fantasyglassui.com";
function showSend() {
  view.innerHTML = `<h1>Send your data</h1>
    <p class="lede">Spotter records the mobs you see, where, at what level, what they drop and how fast they come back. Send it here and it fills gaps for every player in the next update.</p>
    <ol class="steps">
      <li>In the game, open Spotter's <b>Settings</b>, then <b>Data</b>, then <b>Contribute data</b>. Or type <code>/fgs contribute</code>.</li>
      <li>Click <b>Make my code</b>, then copy it (Ctrl+C, or Cmd+C on a Mac).</li>
      <li>Paste it below and click <b>Send</b>.</li>
    </ol>
    <label for="code" class="faint small">Your code</label>
    <textarea id="code" rows="7" spellcheck="false" placeholder="FGSC1;v=...;loc=...;..."></textarea>
    <div class="row"><button id="send" class="btn primary" type="button">Send</button><span id="sendStatus" class="status" role="status"></span></div>
    <h2>What's in a code</h2>
    <p class="faint">Mob names, levels and map positions, what mobs dropped when you looted them, how long they took to come back,
      and which known spots you saw them at. Nothing about you or your character. A spot is only added once enough players
      report it, so one wrong report can't change anything. Codes are kept for 120 days.</p>`;
  setPage("Send your data", "send");
  showWorldView();
  const box = $("#code"), btn = $("#send"), st = $("#sendStatus");
  const say = (t, cls) => { st.textContent = t; st.className = "status" + (cls ? " " + cls : ""); };
  btn.onclick = async () => {
    const text = box.value.trim();
    if (!/FGSC1;/.test(text)) { say("That isn't a Spotter code. A code starts with FGSC1;", "err"); return; }
    btn.disabled = true; say("Sending...");
    try {
      const r = await fetch(API + "/submit", { method: "POST", headers: { "Content-Type": "text/plain" }, body: text });
      const j = await r.json().catch(() => ({}));
      if (j.ok) { say(j.duplicate ? "Already sent. This code is in the next update." : "Sent. It goes into the next update.", "ok"); box.value = ""; }
      else say(j.error || "The server didn't accept it. Try again later.", "err");
    } catch (e) { say("Couldn't reach the server. Try again later.", "err"); }
    btn.disabled = false;
  };
}

function search(q) {
  const f = fold(q.trim());
  if (f.length < 2) return home();
  const hit = (s) => fold(s).includes(f);
  const starts = (s) => fold(s).startsWith(f);
  const rankBy = (a, b, na, nb) => (starts(nb) - starts(na)) || na.localeCompare(nb);
  const mobs = Object.entries(D.mobs).filter(([, m]) => hit(m[0])).sort((a, b) => rankBy(a, b, a[1][0], b[1][0])).slice(0, 50);
  const items = Object.entries(D.items).filter(([, it]) => hit(it[0])).sort((a, b) => rankBy(a, b, a[1][0], b[1][0])).slice(0, 50);
  const nodes = Object.keys(D.nodes).filter(hit);
  const zones = Object.keys(D.meta.zones).filter((z) => D.mobsByZone[z] && hit(D.meta.zones[z]));
  const total = mobs.length + items.length + nodes.length + zones.length;
  view.innerHTML = `<h1>${esc(q)}</h1>
    <p class="meta">${total ? plural(total, "match", "matches") + (mobs.length === 50 || items.length === 50 ? ". Showing the first 50 of each kind." : ".") : "Nothing matches. Try a shorter part of the name."}</p>
    ${zones.length ? `<h2>Zones</h2><ul class="list-links">${zones.map((z) => `<li><a href="#zone/${z}">${esc(zoneName(z))}</a></li>`).join("")}</ul>` : ""}
    ${nodes.length ? `<h2>Herbs, ore and chests</h2><ul class="list-links">${nodes.map((n) => `<li>${nodeLink(n)}</li>`).join("")}</ul>` : ""}
    ${mobs.length ? `<h2>Mobs</h2><table><tbody>${mobs.map(([id, m]) => `<tr><td>${mobLink(+id)}</td><td class="n">${levels(m[1], m[2])}</td><td class="faint">${Object.keys(m[5]).slice(0, 2).map(zoneName).join(", ")}</td></tr>`).join("")}</tbody></table>` : ""}
    ${items.length ? `<h2>Items</h2><ul class="list-links">${items.map(([id, it]) => `<li><a href="#item/${id}">${esc(it[0])}</a></li>`).join("")}</ul>` : ""}`;
  setPage(q, null);
  showWorldView();
}

function notFound() {
  view.innerHTML = '<h1>Not found</h1><p class="meta">That page doesn\'t exist or its data is gone. Search for it at the top.</p>';
  setPage("Not found", null);
  showWorldView();
}

function route() {
  if (!D) return;
  const h = decodeURIComponent(location.hash.slice(1));
  const [kind, ...rest] = h.split("/");
  const arg = rest.join("/");
  if (kind !== "q") $("#q").value = "";
  if (kind === "mob") showMob(+arg);
  else if (kind === "send") showSend();
  else if (kind === "item") showItem(+arg);
  else if (kind === "node") showNode(arg);
  else if (kind === "zone") showZone(arg);
  else if (kind === "zones" || kind === "map") showZones();
  else if (kind === "nodes") showNodes();
  else if (kind === "q") { $("#q").value = arg; search(arg); }
  else home();
}

let timer;
$("#q").addEventListener("input", (e) => {
  clearTimeout(timer);
  timer = setTimeout(() => { const v = e.target.value; history.replaceState(null, "", v ? "#q/" + encodeURIComponent(v) : "#"); v ? search(v) : home(); }, 160);
});
$("#q").addEventListener("keydown", (e) => { if (e.key === "Escape") { e.target.value = ""; history.replaceState(null, "", "#"); home(); } });
document.addEventListener("keydown", (e) => {
  if (e.key === "/" && !/input|textarea/i.test(document.activeElement.tagName)) { e.preventDefault(); $("#q").focus(); }
});
window.addEventListener("hashchange", route);
load().catch((e) => { view.innerHTML = `<h1>The data didn't load</h1><p class="meta">Reload the page to try again.</p><p class="faint small">${esc(e.message)}</p>`; });
