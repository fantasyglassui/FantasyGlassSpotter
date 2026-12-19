// Builds the Spotter companion website (a static site for GitHub Pages) from the add-on's data.
// Usage: node tools/build_site.js [outDir]   (default: _site)
// It runs the data add-on's Lua files in a Lua VM (fengari), writes the tables as JSON next to the
// pages in site/, and copies the fonts. Nothing here is part of the add-on.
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
for (const f of ['Spawns.lua', 'Routes.lua', 'Loot.lua', 'Nodes.lua', 'Forever.lua', 'Community.lua']) {
  run(fs.readFileSync(path.join(dataDir, f), 'utf8'), f);
}
// the mobs, without the client-only fields (friendly-to)
run(`
local ns = FantasyGlassSpotter
site = { mobs = {}, routes = ns.routes or {}, items = {}, nodes = ns.nodes or {}, drops = ns.dropRates or {}, skins = ns.skinRates or {},
  respawn = ns.communityRespawn or {}, pack = ns.foreverPack or {} }
for id, b in pairs(ns.bundled) do
  if next(b[7]) then site.mobs[id] = { b[1], b[2], b[3], b[4] or 0, b[6] or false, b[7] } end
end
for id, it in pairs(ns.items or {}) do
  if it[1] then site.items[id] = it end
end
`, 'collect');

fs.mkdirSync(path.join(out, 'data'), { recursive: true });
fs.mkdirSync(path.join(out, 'fonts'), { recursive: true });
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
for (const f of fs.readdirSync(path.join(root, 'site'))) fs.copyFileSync(path.join(root, 'site', f), path.join(out, f));
for (const f of ['Cinzel-SemiBold.ttf', 'Inter-Regular.ttf', 'Inter-Medium.ttf', 'Inter-SemiBold.ttf', 'SpaceGrotesk-SemiBold.ttf', 'JetBrainsMono-Medium.ttf', 'Cinzel-OFL.txt', 'Inter-OFL.txt', 'SpaceGrotesk-OFL.txt', 'JetBrainsMono-OFL.txt']) {
  fs.copyFileSync(path.join(root, 'FantasyGlassSpotter', 'Media', 'Fonts', f), path.join(out, 'fonts', f));
}
fs.copyFileSync(path.join(root, 'media', 'icon.svg'), path.join(out, 'icon.svg'));
fs.copyFileSync(path.join(dataDir, 'ForeverPackLicense.txt'), path.join(out, 'ForeverPackLicense.txt'));
fs.writeFileSync(path.join(out, '.nojekyll'), '');
const size = Object.values(files).reduce((a, s) => a + s.length, 0);
console.log(`site built in ${out}: ${Object.keys(JSON.parse(files['mobs.json'])).length} mobs, ${(size / 1048576).toFixed(1)} MB of data`);
