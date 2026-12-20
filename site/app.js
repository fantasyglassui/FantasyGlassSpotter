// Fantasy Glass Spotter website: search and pages for mobs, items, herbs, ore and zones.
// Everything comes from data/*.json, built from the add-on's data by tools/build_site.js.
"use strict";
const RANKS = ["normal", "elite", "rareelite", "worldboss", "rare"];
const RANK_LABEL = { elite: "Elite", rareelite: "Rare elite", worldboss: "Boss", rare: "Rare" };
const KIND_LABEL = { herb: "Herb", ore: "Ore", chest: "Chest" };
const $ = (sel) => document.querySelector(sel);
const view = $("#view");
let D = null;

const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));
const fold = (s) => String(s).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
const zoneName = (m) => (D.meta.zones[m] || "Map " + m);
const pct = (c, kills) => (kills < 10 ? "~" : "") + (c >= 0.1 ? Math.round(c * 100) : (c * 100).toFixed(1)) + "%";
const levels = (a, b) => (!a ? "?" : a === b ? String(a) : a + "-" + b);
const fmtTime = (s) => (s >= 3600 ? (s / 3600).toFixed(1).replace(/\.0$/, "") + "h" : Math.round(s / 60) + "m");

async function load() {
  const names = ["mobs", "items", "nodes", "drops", "routes", "meta"];
  const parts = await Promise.all(names.map((n) => fetch("data/" + n + ".json").then((r) => r.json())));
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
  route();
}

const itemName = (id) => (D.items[id] && D.items[id][0]) || "Item " + id;
const mobLink = (id) => {
  const m = D.mobs[id];
  if (!m) return "NPC " + id;
  const rank = RANKS[m[3]] || "normal";
  return `<a class="rank-${rank}" href="#mob/${id}">${esc(m[0])}</a>`;
};

// a plain grid with the spots (and patrol lines), coordinates 0-100 like in game
function mapCanvas(spots, lines, color) {
  const c = document.createElement("canvas");
  c.className = "map";
  const W = 780, H = 520;
  c.width = W; c.height = H;
  const g = c.getContext("2d");
  g.strokeStyle = "rgba(140,180,255,0.08)";
  g.lineWidth = 1;
  for (let i = 0; i <= 10; i++) {
    g.beginPath(); g.moveTo((i * W) / 10, 0); g.lineTo((i * W) / 10, H); g.stroke();
    g.beginPath(); g.moveTo(0, (i * H) / 10); g.lineTo(W, (i * H) / 10); g.stroke();
  }
  g.fillStyle = "rgba(160,176,212,0.5)";
  g.font = "12px Inter, sans-serif";
  for (let i = 1; i < 10; i++) { g.fillText(i * 10, (i * W) / 10 + 3, 13); g.fillText(i * 10, 3, (i * H) / 10 - 3); }
  for (const line of lines || []) {
    g.strokeStyle = "rgba(124,196,255,0.7)";
    g.lineWidth = 2;
    g.beginPath();
    for (let i = 0; i + 1 < line.length; i += 2) {
      const x = (line[i] / 100) * W, y = (line[i + 1] / 100) * H;
      i === 0 ? g.moveTo(x, y) : g.lineTo(x, y);
    }
    g.stroke();
  }
  for (let i = 0; i + 1 < spots.length; i += 2) {
    const x = (spots[i] / 100) * W, y = (spots[i + 1] / 100) * H;
    g.beginPath(); g.arc(x, y, 7, 0, Math.PI * 2); g.fillStyle = "rgba(0,0,0,0.45)"; g.fill();
    g.beginPath(); g.arc(x, y, 5, 0, Math.PI * 2); g.fillStyle = color || "#f2c86b"; g.fill();
    g.lineWidth = 1.5; g.strokeStyle = "rgba(255,255,255,0.8)"; g.stroke();
  }
  return c;
}

// The world map: the Fantasy Glass UI website's map (fantasyglassui.com/map: OpenMap's zone art), drawn with Leaflet
// from this site. map/zones.json says where each zone sits on it (tools/map_zones.py); spots are 0-100 on their zone.
const WM = {};
async function loadWorld() {
  if (WM.ready) return WM.ready;
  WM.ready = (async () => {
    if (!window.L) return false;
    const get = (u) => fetch(u).then((r) => { if (!r.ok) throw new Error(u); return r.json(); });
    const [meta, zones, have] = await Promise.all([get("map/tiles/meta.json"), get("map/zones.json"), get("map/tiles-have.json").catch(() => null)]);
    WM.meta = meta; WM.zones = zones;
    if (have) { WM.have = {}; for (const [z, list] of Object.entries(have)) for (const k of list) WM.have[z + "/" + k] = 1; }
    return true;
  })().catch(() => false);
  return WM.ready;
}
const onWorld = (z) => !!(WM.zones && WM.zones[z]);
// a spot on a zone (0-100) to the world map's pixels
function zonePx(z, x, y) {
  const r = WM.zones[z];
  return [r[0] + (x / 100) * (r[2] - r[0]), r[1] + (y / 100) * (r[3] - r[1])];
}
function worldMap(el) {
  const { width: W, height: H, maxZoom: Z } = WM.meta, TS = WM.meta.tileSize || 256;
  const map = L.map(el, { crs: L.CRS.Simple, minZoom: 0, maxZoom: Z + 1, zoomSnap: 0.25, zoomDelta: 0.5, wheelPxPerZoomLevel: 120,
    attributionControl: false, maxBoundsViscosity: 1 });
  const ll = (x, y) => map.unproject([x, y], Z);
  const bounds = L.latLngBounds(ll(0, H), ll(W, 0));
  map.setMaxBounds(bounds.pad(0.05));
  const Tiles = L.TileLayer.extend({
    createTile(c, done) {
      if (WM.have && !WM.have[c.z + "/" + c.y + "/" + c.x]) { const sea = document.createElement("div"); setTimeout(() => done(null, sea), 0); return sea; }
      return L.TileLayer.prototype.createTile.call(this, c, done);
    },
  });
  new Tiles("map/tiles/{z}/{y}/{x}.webp", { tileSize: TS, minZoom: 0, maxZoom: Z + 1, maxNativeZoom: Z, noWrap: true, bounds, keepBuffer: 3 }).addTo(map);
  el.style.background = WM.meta.sea || "#2e3c44";
  map.invalidateSize();
  map.fitBounds(bounds);
  return { map, ll, bounds };
}
// fit a zone, with a little of its neighbours around it
function fitZone(w, z) {
  const r = WM.zones[z], pad = Math.max(r[2] - r[0], r[3] - r[1]) * 0.06;
  w.map.fitBounds(L.latLngBounds(w.ll(r[0] - pad, r[3] + pad), w.ll(r[2] + pad, r[1] - pad)));
}
function dot(w, z, x, y, color, r) {
  const [px, py] = zonePx(z, x, y);
  return L.circleMarker(w.ll(px, py), { radius: r || 5, color: "rgba(255,255,255,0.85)", weight: 1.5, fillColor: color, fillOpacity: 1 });
}

// zone chips above one map: the real world map where the zone is on it, else a plain 0-100 grid
function zoneMaps(container, byZone, linesByZone, color) {
  const zones = Object.keys(byZone).sort((a, b) => byZone[b].length - byZone[a].length);
  if (!zones.length) { container.innerHTML = '<p class="faint">No spots known.</p>'; return; }
  const chips = document.createElement("div");
  chips.className = "chips";
  const holder = document.createElement("div");
  const legend = document.createElement("div");
  legend.className = "legend";
  let w = null, layer = null;
  const show = (z) => {
    chips.querySelectorAll(".chip").forEach((b) => b.classList.toggle("on", b.dataset.z === z));
    if (onWorld(z)) {
      if (!w) { holder.replaceChildren(); const el = document.createElement("div"); el.className = "map world"; holder.appendChild(el); w = worldMap(el); }
      if (layer) layer.remove();
      layer = L.layerGroup().addTo(w.map);
      for (const line of (linesByZone && linesByZone[z]) || []) {
        const pts = [];
        for (let i = 0; i + 1 < line.length; i += 2) { const [px, py] = zonePx(z, line[i], line[i + 1]); pts.push(w.ll(px, py)); }
        L.polyline(pts, { color: "#5aa8f0", weight: 2, opacity: 0.85 }).addTo(layer);
      }
      const s = byZone[z];
      for (let i = 0; i + 1 < s.length; i += 2) dot(w, z, s[i], s[i + 1], color || "#f2c76b").addTo(layer);
      fitZone(w, z);
    } else {
      w = null; layer = null;
      holder.replaceChildren(mapCanvas(byZone[z], linesByZone && linesByZone[z], color));
    }
    legend.innerHTML = `${byZone[z].length / 2} spots in <a href="#zone/${z}">${esc(zoneName(z))}</a>` + (linesByZone && linesByZone[z] ? " &middot; lines: patrol paths" : "");
    holder.appendChild(legend);
  };
  for (const z of zones) {
    const b = document.createElement("button");
    b.className = "chip"; b.dataset.z = z;
    b.textContent = `${zoneName(z)} (${byZone[z].length / 2})`;
    b.onclick = () => show(z);
    chips.appendChild(b);
  }
  container.replaceChildren(chips, holder);
  loadWorld().then(() => show(zones[0]));
}

// the whole world: every zone with spawns, named where it is; a click opens the zone
function showWorld() {
  view.innerHTML = `<div class="card"><h1>World map</h1><div class="sub">Kalimdor and the Eastern Kingdoms. Click a zone to see its mobs, rares, herbs and ore.</div>
    <div class="map world big" id="wm"></div>
    <p class="faint small">Map: the <a href="https://fantasyglassui.com/map/" rel="noopener">Fantasy Glass UI world map</a>, from OpenMap's zone art.</p></div>`;
  document.title = "World map - Fantasy Glass Spotter";
  loadWorld().then((ok) => {
    const el = $("#wm");
    if (!el) return;
    if (!ok) { el.outerHTML = '<p class="faint">The map needs JavaScript to show.</p>'; return; }
    const w = worldMap(el);
    const labels = [];
    // a zone's name shows once the zone is wide enough on screen for it (no pile of names when zoomed out)
    // and doesn't sit on a bigger zone's name
    const tidy = () => {
      const k = Math.pow(2, w.map.getZoom() - WM.meta.maxZoom), placed = [];
      for (const [m, r] of labels) {
        const el2 = m.getElement();
        if (!el2) continue;
        el2.style.display = "";
        const span = el2.firstChild, p = w.map.latLngToContainerPoint(m.getLatLng());
        const bw = (span.offsetWidth || 80) + 6, bh = (span.offsetHeight || 20) + 4;
        const box = [p.x - bw / 2, p.y - bh / 2, p.x + bw / 2, p.y + bh / 2];
        const clash = placed.some((o) => box[0] < o[2] && box[2] > o[0] && box[1] < o[3] && box[3] > o[1]);
        if ((r[2] - r[0]) * k < 70 || clash) el2.style.display = "none"; else placed.push(box);
      }
    };
    w.map.on("zoomend", tidy);
    for (const z of Object.keys(D.mobsByZone)) {
      if (!onWorld(z) || !D.meta.zones[z]) continue;
      const r = WM.zones[z];
      const rares = D.mobsByZone[z].filter((id) => [2, 4].includes(D.mobs[id][3])).length;
      const tip = `${zoneName(z)} \u00b7 ${D.mobsByZone[z].length} mobs` + (rares ? `, ${rares} rares` : "");
      const m = L.marker(w.ll((r[0] + r[2]) / 2, (r[1] + r[3]) / 2), { title: tip, keyboard: true,
        icon: L.divIcon({ className: "zone-label", html: `<span>${esc(zoneName(z))}</span>`, iconSize: null }) });
      m.on("click", () => { location.hash = "zone/" + z; }).addTo(w.map);
      labels.push([m, r]);
    }
    labels.sort((a, b) => (b[1][2] - b[1][0]) * (b[1][3] - b[1][1]) - (a[1][2] - a[1][0]) * (a[1][3] - a[1][1]));
    tidy();
  });
}

// Send your data: paste the add-on's "Contribute data" code; a nightly job merges what players send
const API = "https://spotter-api.fantasyglassui.com";
function showSend() {
  document.title = "Send your data - Fantasy Glass Spotter";
  view.innerHTML = `<div class="card"><h1>Send your data</h1>
    <div class="sub">Spotter records the mobs you see, where, at what level, what they drop and how fast they come back.
      Send it here and it helps fill the gaps for every player in the next update.</div>
    <ol class="steps">
      <li>In the game, open Spotter's <b>Settings</b>, then <b>Data &gt; Contribute data...</b> (or type <code>/fgs contribute</code>).</li>
      <li>Click <b>Make my code</b>, then copy it (Ctrl+C, or Cmd+C on a Mac).</li>
      <li>Paste it below and click <b>Send</b>.</li>
    </ol>
    <textarea id="code" rows="7" spellcheck="false" placeholder="FGSC1;v=...;loc=...;..."></textarea>
    <div class="row"><button id="send" class="btn primary">Send</button><span id="sendStatus" class="faint"></span></div>
    <div class="section">What's in a code</div>
    <p class="faint small">Mob names, levels and map positions, what mobs dropped when you looted them, how long they took to come back,
      and which known spots you saw them at. Nothing about you or your character. A spot is only added once enough players
      report it, so one wrong report can't change anything. Codes are kept for 120 days.</p></div>`;
  const box = $("#code"), btn = $("#send"), st = $("#sendStatus");
  btn.onclick = async () => {
    const text = box.value.trim();
    if (!/FGSC1;/.test(text)) { st.textContent = "That isn't a Spotter code yet: it starts with FGSC1;"; return; }
    btn.disabled = true; st.textContent = "Sending...";
    try {
      const r = await fetch(API + "/submit", { method: "POST", headers: { "Content-Type": "text/plain" }, body: text });
      const j = await r.json().catch(() => ({}));
      if (j.ok) { st.textContent = j.duplicate ? "Thanks! You'd already sent this one." : "Thanks! It goes into the next update."; box.value = ""; }
      else st.textContent = j.error || "That didn't work. Try again later.";
    } catch (e) { st.textContent = "Couldn't reach the server. Try again later."; }
    btn.disabled = false;
  };
}

// a zone's rares on its map
function zoneRaresMap(container, z, rares) {
  if (!rares.length) { container.remove(); return; }
  loadWorld().then(() => {
    if (!onWorld(z)) { container.remove(); return; }
    const el = document.createElement("div"); el.className = "map world";
    container.replaceChildren(el);
    const w = worldMap(el);
    for (const id of rares) {
      const s = D.mobs[id][5][z] || [];
      for (let i = 0; i + 1 < s.length; i += 2) {
        dot(w, z, s[i], s[i + 1], "#c9d6e8", 6).bindTooltip(esc(D.mobs[id][0])).on("click", () => { location.hash = "mob/" + id; }).addTo(w.map);
      }
    }
    fitZone(w, z);
  });
}

function chanceRows(list, kind) {
  return list.slice(0, 40).map((d) => `<tr><td>${kind === "mob" ? mobLink(d.npc) : `<a href="#item/${d.item}">${esc(itemName(d.item))}</a>`}</td>
    <td class="r num">${pct(d.chance, d.kills)}</td><td style="width:30%"><div class="bar"><i style="width:${Math.min(100, d.chance * 100)}%"></i></div></td>
    <td class="r faint num">${d.kills}</td></tr>`).join("");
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
    <div class="card">
      <h1 class="rank-${rank}">${esc(m[0])}${RANK_LABEL[rank] ? `<span class="tag">${RANK_LABEL[rank]}</span>` : ""}</h1>
      ${m[4] ? `<div class="sub">&lt;${esc(m[4])}&gt;</div>` : ""}
      <div class="sub">Level ${levels(m[1], m[2])} &middot; NPC ${id}${resp ? ` &middot; respawn ~${fmtTime(resp[0])} (${resp[1]} measured)` : ""}</div>
      <div class="section">Where it spawns</div><div id="maps"></div>
    </div>
    <div class="grid2">
      <div class="card"><div class="section">Drops, from kills players counted</div>
        ${drops.length ? `<table><tr><th>Item</th><th class="r">Chance</th><th></th><th class="r">Kills</th></tr>${chanceRows(drops, "item")}</table>` : '<p class="faint">No drop chances counted yet.</p>'}
        ${others.length ? `<div class="section">Also drops (no chance counted)</div><p>${others.slice(0, 60).map((i) => `<a href="#item/${i}">${esc(itemName(i))}</a>`).join(", ")}</p>` : ""}
      </div>
      <div class="card"><div class="section">Skinning</div>
        ${skins.length ? `<table><tr><th>Item</th><th class="r">Chance</th><th></th><th class="r">Skinned</th></tr>${chanceRows(skins, "item")}</table>` : '<p class="faint">Nobody counted skinning it yet.</p>'}
      </div>
    </div>`;
  zoneMaps($("#maps"), m[5], D.routes[id]);
  document.title = m[0] + " - Fantasy Glass Spotter";
}

function showItem(id) {
  const it = D.items[id];
  const rates = D.drops.drops[id] || [];
  const list = [];
  for (let i = 0; i + 2 < rates.length; i += 3) if (rates[i + 2] > 0) list.push({ npc: rates[i], chance: rates[i + 1] / rates[i + 2], kills: rates[i + 2] });
  list.sort((a, b) => b.chance - a.chance);
  const counted = new Set(list.map((d) => d.npc));
  const rest = ((it && it[1]) || []).filter((n) => !counted.has(n) && D.mobs[n]);
  if (!it && !list.length) return notFound();
  view.innerHTML = `
    <div class="card">
      <h1>${esc(itemName(id))}</h1>
      <div class="sub">Item ${id} &middot; <a href="https://www.wowhead.com/classic/item=${id}" rel="noopener">on Wowhead</a></div>
    </div>
    <div class="card"><div class="section">Best droppers, from kills players counted</div>
      ${list.length ? `<table><tr><th>Mob</th><th class="r">Chance</th><th></th><th class="r">Kills</th></tr>${chanceRows(list, "mob")}</table>` : '<p class="faint">No chances counted yet.</p>'}
      ${rest.length ? `<div class="section">Also dropped by</div><table><tr><th>Mob</th><th>Level</th><th>Zones</th></tr>${rest.slice(0, 80).map((n) => `<tr><td>${mobLink(n)}</td><td class="num">${levels(D.mobs[n][1], D.mobs[n][2])}</td><td class="sub">${Object.keys(D.mobs[n][5]).map(zoneName).join(", ")}</td></tr>`).join("")}</table>` : ""}
    </div>`;
  document.title = itemName(id) + " - Fantasy Glass Spotter";
}

function showNode(name) {
  const n = D.nodes[name];
  if (!n) return notFound();
  const color = n[0] === "herb" ? "#7be3a1" : n[0] === "ore" ? "#ffb36b" : "#f2c86b";
  view.innerHTML = `<div class="card"><h1>${esc(name)}<span class="tag">${KIND_LABEL[n[0]] || n[0]}</span></h1>
    <div class="sub">${n[1] ? `Needs skill ${n[1]}` : ""}</div><div class="section">Where it grows or lies</div><div id="maps"></div></div>`;
  zoneMaps($("#maps"), n[3], null, color);
  document.title = name + " - Fantasy Glass Spotter";
}

function showZone(z) {
  const mobs = (D.mobsByZone[z] || []).slice().sort((a, b) => (D.mobs[a][1] - D.mobs[b][1]) || D.mobs[a][0].localeCompare(D.mobs[b][0]));
  const nodes = (D.nodesByZone[z] || []).slice().sort((a, b) => (D.nodes[a][1] - D.nodes[b][1]));
  if (!mobs.length && !nodes.length) return notFound();
  const rares = mobs.filter((id) => ["rare", "rareelite"].includes(RANKS[D.mobs[id][3]]));
  view.innerHTML = `
    <div class="card"><h1>${esc(zoneName(z))}</h1><div class="sub">${mobs.length} kinds of mobs, ${rares.length} rares, ${nodes.length} herb, ore and chest types</div></div>
    <div class="grid2">
      <div class="card"><div class="section">Mobs</div><table><tr><th>Mob</th><th>Level</th><th class="r">Spots</th></tr>
        ${mobs.map((id) => `<tr><td>${mobLink(id)}</td><td class="num">${levels(D.mobs[id][1], D.mobs[id][2])}</td><td class="r num faint">${D.mobs[id][5][z].length / 2}</td></tr>`).join("")}</table></div>
      <div class="card"><div class="section">Rares</div>${rares.length ? rares.map(mobLink).join("<br>") : '<p class="faint">None known.</p>'}
        <div id="zrares"></div>
        <div class="section">Herbs, ore and chests</div><table><tr><th>Node</th><th>Skill</th><th class="r">Spots</th></tr>
        ${nodes.map((nm) => `<tr><td><a href="#node/${encodeURIComponent(nm)}">${esc(nm)}</a> <span class="faint">${KIND_LABEL[D.nodes[nm][0]] || ""}</span></td><td class="num">${D.nodes[nm][1] || ""}</td><td class="r num faint">${D.nodes[nm][3][z].length / 2}</td></tr>`).join("")}</table></div>
    </div>`;
  document.title = zoneName(z) + " - Fantasy Glass Spotter";
  zoneRaresMap($("#zrares"), z, rares);
}

function showZones() {
  const zones = Object.keys(D.mobsByZone).filter((z) => D.meta.zones[z]).sort((a, b) => zoneName(a).localeCompare(zoneName(b)));
  view.innerHTML = `<div class="card"><h1>Zones</h1><table><tr><th>Zone</th><th class="r">Mobs</th><th class="r">Herb, ore, chest types</th></tr>
    ${zones.map((z) => `<tr><td><a href="#zone/${z}">${esc(zoneName(z))}</a></td><td class="r num">${D.mobsByZone[z].length}</td><td class="r num">${(D.nodesByZone[z] || []).length}</td></tr>`).join("")}</table></div>`;
  document.title = "Zones - Fantasy Glass Spotter";
}

function showNodes() {
  const groups = { herb: [], ore: [], chest: [] };
  for (const [name, n] of Object.entries(D.nodes)) (groups[n[0]] = groups[n[0]] || []).push(name);
  view.innerHTML = `<div class="grid2">${Object.entries(groups).map(([k, list]) => `<div class="card"><div class="section">${KIND_LABEL[k] || k}</div><table><tr><th>Name</th><th>Skill</th><th class="r">Zones</th></tr>
    ${list.sort((a, b) => D.nodes[a][1] - D.nodes[b][1] || a.localeCompare(b)).map((nm) => `<tr><td><a href="#node/${encodeURIComponent(nm)}">${esc(nm)}</a></td><td class="num">${D.nodes[nm][1] || ""}</td><td class="r num faint">${Object.keys(D.nodes[nm][3]).length}</td></tr>`).join("")}</table></div>`).join("")}</div>`;
  document.title = "Herbs & ore - Fantasy Glass Spotter";
}

function search(q) {
  const f = fold(q.trim());
  if (f.length < 2) return home();
  const hit = (s) => fold(s).includes(f);
  const mobs = Object.entries(D.mobs).filter(([, m]) => hit(m[0])).slice(0, 60);
  const items = Object.entries(D.items).filter(([, it]) => hit(it[0])).slice(0, 60);
  const nodes = Object.keys(D.nodes).filter(hit);
  const zones = Object.keys(D.meta.zones).filter((z) => hit(D.meta.zones[z]));
  view.innerHTML = `<div class="grid2">
    <div class="card"><div class="section">Mobs</div>${mobs.length ? `<table>${mobs.map(([id, m]) => `<tr><td>${mobLink(+id)}</td><td class="num">${levels(m[1], m[2])}</td><td class="sub">${Object.keys(m[5]).slice(0, 3).map(zoneName).join(", ")}</td></tr>`).join("")}</table>` : '<p class="faint">No mobs.</p>'}</div>
    <div class="card"><div class="section">Items</div>${items.length ? items.map(([id, it]) => `<a href="#item/${id}">${esc(it[0])}</a>`).join("<br>") : '<p class="faint">No items.</p>'}
      ${nodes.length ? `<div class="section">Herbs, ore and chests</div>${nodes.map((n) => `<a href="#node/${encodeURIComponent(n)}">${esc(n)}</a>`).join("<br>")}` : ""}
      ${zones.length ? `<div class="section">Zones</div>${zones.map((z) => `<a href="#zone/${z}">${esc(zoneName(z))}</a>`).join("<br>")}` : ""}</div>
  </div>`;
  document.title = q + " - Fantasy Glass Spotter";
}

function home() {
  const mobs = Object.keys(D.mobs).length, rares = Object.values(D.mobs).filter((m) => [2, 4].includes(m[3])).length;
  const spots = Object.values(D.mobs).reduce((a, m) => a + Object.values(m[5]).reduce((b, p) => b + p.length / 2, 0), 0);
  view.innerHTML = `<div class="card hero">
    <h1>Where it spawns, what it drops</h1>
    <p>Mob spawns, rares, drop chances, skinning, herbs, ore and chests for WoW: Forever: the data the Fantasy Glass Spotter add-on puts on your maps. Search above, or start with a zone.</p>
    <div class="stats"><div><b>${mobs.toLocaleString()}</b><span>mobs</span></div><div><b>${rares.toLocaleString()}</b><span>rares</span></div>
      <div><b>${Math.round(spots).toLocaleString()}</b><span>spawn spots</span></div><div><b>${Object.keys(D.drops.drops).length.toLocaleString()}</b><span>items with drop chances</span></div>
      <div><b>${Object.keys(D.nodes).length}</b><span>herb, ore and chest types</span></div></div>
  </div>
  <div class="card"><div class="section">In game</div><p class="sub">The add-on shows all of this on your world map and minimap, alerts you when rares are up, builds farming routes and counts gold per hour.
    <a href="https://www.curseforge.com/projects/1882649" rel="noopener">Get Fantasy Glass Spotter</a>.</p></div>`;
  document.title = "Fantasy Glass Spotter: WoW: Forever spawns, drops, herbs and ore";
}

function notFound() { view.innerHTML = '<div class="card"><h1>Not found</h1><p class="sub">Try the search above.</p></div>'; }

function route() {
  if (!D) return;
  const h = decodeURIComponent(location.hash.slice(1));
  const [kind, ...rest] = h.split("/");
  const arg = rest.join("/");
  window.scrollTo(0, 0);
  if (kind === "mob") showMob(+arg);
  else if (kind === "map") showWorld();
  else if (kind === "send") showSend();
  else if (kind === "item") showItem(+arg);
  else if (kind === "node") showNode(arg);
  else if (kind === "zone") showZone(arg);
  else if (kind === "zones") showZones();
  else if (kind === "nodes") showNodes();
  else if (kind === "q") { $("#q").value = arg; search(arg); }
  else home();
}

let timer;
$("#q").addEventListener("input", (e) => {
  clearTimeout(timer);
  timer = setTimeout(() => { const v = e.target.value; history.replaceState(null, "", v ? "#q/" + encodeURIComponent(v) : "#"); v ? search(v) : home(); }, 180);
});
window.addEventListener("hashchange", route);
load().catch((e) => { view.innerHTML = `<div class="card"><h1>Couldn't load the data</h1><p class="sub">${esc(e.message)}</p></div>`; });
