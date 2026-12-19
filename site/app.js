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
  g.font = "12px 'Exo 2', sans-serif";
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

// zone chips above one map
function zoneMaps(container, byZone, linesByZone, color) {
  const zones = Object.keys(byZone).sort((a, b) => byZone[b].length - byZone[a].length);
  if (!zones.length) { container.innerHTML = '<p class="faint">No spots known.</p>'; return; }
  const chips = document.createElement("div");
  chips.className = "chips";
  const holder = document.createElement("div");
  const show = (z) => {
    chips.querySelectorAll(".chip").forEach((b) => b.classList.toggle("on", b.dataset.z === z));
    holder.replaceChildren(mapCanvas(byZone[z], linesByZone && linesByZone[z], color));
    const legend = document.createElement("div");
    legend.className = "legend";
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
  show(zones[0]);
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
        <div class="section">Herbs, ore and chests</div><table><tr><th>Node</th><th>Skill</th><th class="r">Spots</th></tr>
        ${nodes.map((nm) => `<tr><td><a href="#node/${encodeURIComponent(nm)}">${esc(nm)}</a> <span class="faint">${KIND_LABEL[D.nodes[nm][0]] || ""}</span></td><td class="num">${D.nodes[nm][1] || ""}</td><td class="r num faint">${D.nodes[nm][3][z].length / 2}</td></tr>`).join("")}</table></div>
    </div>`;
  document.title = zoneName(z) + " - Fantasy Glass Spotter";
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
