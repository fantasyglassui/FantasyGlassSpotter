// Builds the Spotter companion website (a static site for GitHub Pages) from the add-on's data.
// Usage: node tools/build_site.js [outDir]   (default: _site)
// It runs the data add-on's Lua files in a Lua VM (fengari), writes the tables as JSON next to the
// pages in site/ (which carries its own fonts). Nothing here is part of the add-on.
const fs = require('fs');
const path = require('path');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');

const root = path.join(__dirname, '..');
const out = path.resolve(process.argv[2] || path.join(root, '_site'));
const dataDir = path.join(root, 'FantasyGlassSpotter_Data');

// zone names (the same list the contribution review uses)
const zoneSrc = fs.readFileSync(path.join(__dirname, 'review_contributions.js'), 'utf8');
const ZONES = {};
for (const m of zoneSrc.match(/const ZONES = \{([\s\S]*?)\};/)[1].matchAll(/(\d+):\s*(['"])((?:\\.|(?!\2).)*)\2/g)) ZONES[m[1]] = m[3];

const ENCODER = `
local function enc(v, out)
  local t = type(v)
  if t == "number" then
    if v ~= v or v == math.huge or v == -math.huge then out[#out+1] = "null"
    elseif v == math.floor(v) then out[#out+1] = string.format("%d", v)
    else out[#out+1] = string.format("%.4g", v) end
  elseif t == "string" then
    out[#out+1] = '"' .. v:gsub('[%c"\\\\]', function(c)
      if c == '"' then return '\\\\"' elseif c == '\\\\' then return '\\\\\\\\' elseif c == '\\n' then return '\\\\n' end
      return string.format('\\\\u%04x', c:byte()) end) .. '"'
  elseif t == "boolean" then out[#out+1] = v and "true" or "false"
  elseif t == "table" then
    local n = #v
    local isArray = n > 0 or next(v) == nil
    if isArray then for k in pairs(v) do if type(k) ~= "number" or k < 1 or k > n or k ~= math.floor(k) then isArray = false; break end end end
    if isArray then
      out[#out+1] = "["
      for i = 1, n do if i > 1 then out[#out+1] = "," end; if v[i] == nil then out[#out+1] = "null" else enc(v[i], out) end end
      out[#out+1] = "]"
    else
      out[#out+1] = "{"
      local first = true
      local keys = {}
      for k in pairs(v) do keys[#keys+1] = k end
      table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
      for _, k in ipairs(keys) do
        if not first then out[#out+1] = "," end
        first = false
        enc(tostring(k), out); out[#out+1] = ":"; enc(v[k], out)
      end
      out[#out+1] = "}"
    end
  else out[#out+1] = "null" end
end
function toJSON(v) local out = {}; enc(v, out); return table.concat(out) end
`;

const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
function run(code, name) {
  if (lauxlib.luaL_loadbuffer(L, to_luastring(code), null, to_luastring('@' + name)) !== lua.LUA_OK ||
      lua.lua_pcall(L, 0, 0, 0) !== lua.LUA_OK) {
    throw new Error(name + ': ' + lua.lua_tojsstring(L, -1));
  }
}
function json(expr) {
  run(`__out = toJSON(${expr})`, 'export');
  lua.lua_getglobal(L, to_luastring('__out'));
  const s = lua.lua_tojsstring(L, -1);
  lua.lua_pop(L, 1);
  return s;
}

run(ENCODER, 'encoder');
run('FantasyGlassSpotter = {}', 'ns');
for (const f of ['Spawns.lua', 'Routes.lua', 'Loot.lua', 'Nodes.lua', 'Forever.lua', 'Community.lua', 'ForeverCommunity.lua', 'ForeverGathering.lua', 'ForeverContainers.lua']) {
  run(fs.readFileSync(path.join(dataDir, f), 'utf8'), f);
}
// the mobs, without the client-only fields (friendly-to)
run(`
local ns = FantasyGlassSpotter
-- drop and skinning chances as flat npc, drops, kills triples per item: the community pack's tables
-- (v36 and later: [item][npc] = { drops, kills, units }) or, for older packs, its flat lists
local function flat(byItem, old)
  if not byItem then return old or {} end
  local out = {}
  for item, byNpc in pairs(byItem) do
    local list = {}
    local npcs = {}
    for npc in pairs(byNpc) do npcs[#npcs + 1] = npc end
    table.sort(npcs)
    for _, npc in ipairs(npcs) do
      local r = byNpc[npc]
      if r[2] and r[2] > 0 then list[#list + 1] = npc; list[#list + 1] = r[1] or 0; list[#list + 1] = r[2] end
    end
    if #list > 0 then out[item] = list end
  end
  return out
end
site = { mobs = {}, routes = ns.routes or {}, items = {}, nodes = ns.nodes or {}, drops = flat(ns.foreverLoot, ns.dropRates),
  skins = flat(ns.foreverSkinning, ns.skinRates), respawn = ns.communityRespawn or {}, pack = ns.foreverPack or {} }
for id, b in pairs(ns.bundled) do
  if next(b[7]) then site.mobs[id] = { b[1], b[2], b[3], b[4] or 0, b[6] or false, b[7] } end
end
-- items: the bundled name, else the community pack's (names only the game knows stay out)
local packNames = ns.foreverItemNames or {}
for id, it in pairs(ns.items or {}) do
  local name = it[1] or packNames[id]
  if name then site.items[id] = { name, it[2] or {} } end
end
`, 'collect');

fs.mkdirSync(path.join(out, 'data'), { recursive: true });
const files = {
  'mobs.json': json('site.mobs'),
  'routes.json': json('site.routes'),
  'items.json': json('site.items'),
  'nodes.json': json('site.nodes'),
  'drops.json': json('{ drops = site.drops, skins = site.skins, respawn = site.respawn }'),
};
for (const [f, s] of Object.entries(files)) fs.writeFileSync(path.join(out, 'data', f), s);
fs.writeFileSync(path.join(out, 'data', 'meta.json'), JSON.stringify({
  zones: ZONES,
  pack: JSON.parse(json('site.pack')),
  version: (fs.readFileSync(path.join(root, 'FantasyGlassSpotter', 'FantasyGlassSpotter.toc'), 'utf8').match(/## Version: (\S+)/) || [])[1],
  built: new Date().toISOString().slice(0, 10),
}));
fs.cpSync(path.join(root, 'site'), out, { recursive: true }); // pages, and map/ (tiles, Leaflet, zone boxes)
// stamp the page's own files with this build, so browsers fetch the new ones after each update
const stamp = (process.env.GITHUB_SHA || String(Date.now())).slice(0, 10);
const indexFile = path.join(out, 'index.html');
fs.writeFileSync(indexFile, fs.readFileSync(indexFile, 'utf8')
  .replace('href="style.css"', `href="style.css?v=${stamp}"`).replace('src="app.js"', `src="app.js?v=${stamp}"`));
fs.copyFileSync(path.join(root, 'media', 'icon.svg'), path.join(out, 'icon.svg'));
fs.copyFileSync(path.join(dataDir, 'ForeverPackLicense.txt'), path.join(out, 'ForeverPackLicense.txt'));
fs.writeFileSync(path.join(out, '.nojekyll'), '');
const size = Object.values(files).reduce((a, s) => a + s.length, 0);
console.log(`site built in ${out}: ${Object.keys(JSON.parse(files['mobs.json'])).length} mobs, ${(size / 1048576).toFixed(1)} MB of data`);
