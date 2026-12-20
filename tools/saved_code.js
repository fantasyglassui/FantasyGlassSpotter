// Fantasy Glass Spotter: turns a player's saved data (WTF/.../SavedVariables/FantasyGlassSpotter.lua) into the
// same "Contribute data" code the add-on makes in game, so it can be merged like any other contribution.
// usage: node tools/saved_code.js <FantasyGlassSpotter.lua> [out.txt]
// The file is read as data (luaparse), never run: its tables are rebuilt as a plain Lua table and handed to
// the add-on, loaded under the test suite's mock of the game, whose own ns:ContributionCode() writes the code.
const fs = require('fs');
const path = require('path');
const luaparse = require('luaparse');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');

const root = path.join(__dirname, '..');

// the saved file's FantasyGlassSpotterDB as plain JS data (strings, numbers, booleans and tables only)
function readSaved(file) {
  const ast = luaparse.parse(fs.readFileSync(file, 'latin1'), { comments: false, encodingMode: 'x-user-defined' });
  const val = n => {
    switch (n.type) {
      case 'StringLiteral': return n.value != null ? n.value : n.raw.slice(1, -1);
      case 'NumericLiteral': case 'BooleanLiteral': return n.value;
      case 'NilLiteral': return null;
      case 'UnaryExpression': if (n.operator === '-') return -val(n.argument); break;
      case 'TableConstructorExpression': {
        const o = new Map(); let i = 1;
        for (const f of n.fields) {
          if (f.type === 'TableKey') o.set(val(f.key), val(f.value));
          else if (f.type === 'TableKeyString') o.set(f.key.name, val(f.value));
          else o.set(i++, val(f.value));
        }
        return o;
      }
    }
    throw new Error('unexpected ' + n.type + ' in saved data');
  };
  for (const st of ast.body) {
    if (st.type === 'AssignmentStatement' && st.variables[0].name === 'FantasyGlassSpotterDB') return val(st.init[0]);
  }
  throw new Error('no FantasyGlassSpotterDB in ' + file);
}
// back to a Lua table literal (keys and strings escaped, so nothing in the data can become code)
function toLua(v) {
  if (v === null) return 'nil';
  if (typeof v === 'boolean') return v ? 'true' : 'false';
  if (typeof v === 'number') return Number.isFinite(v) ? String(v) : '0';
  if (typeof v === 'string') return JSON.stringify(v).replace(/\\u([0-9a-f]{4})/gi, (_, h) => '\\' + parseInt(h, 16)).replace(/\\\//g, '/');
  const parts = [];
  for (const [k, x] of v) parts.push('[' + toLua(k) + ']=' + toLua(x));
  return '{' + parts.join(',') + '}';
}

function savedToCode(file) {
  const dbLua = toLua(readSaved(file));
  const suite = fs.readFileSync(path.join(root, 'tests', 'suite.lua'), 'utf8');
  const cut = suite.indexOf('for _, f in ipairs(frames) do f:Fire("OnEvent", "ADDON_LOADED"');
  if (cut < 0) throw new Error('tests/suite.lua changed: no ADDON_LOADED line to stop at');
  // the suite's mock and add-on loading, quiet, with this player's saved data in place before ADDON_LOADED
  const prog = 'local realPrint = print; print = function() end\n' + suite.slice(0, cut)
    + '\nFantasyGlassSpotterDB = ' + dbLua + '\n'
    + 'for _, f in ipairs(frames) do f:Fire("OnEvent", "ADDON_LOADED", "FantasyGlassSpotter") end\n'
    + 'for _, f in ipairs(frames) do f:Fire("OnEvent", "PLAYER_LOGIN") end\n'
    + 'local ns = FantasyGlassSpotter\nlocal code, st = ns:ContributionCode()\n'
    + 'RESULT_CODE = code or ""\nRESULT_STATS = string.format("%d mobs (%d new), %d spots, %d respawn times, %d patrols, %d empty spots", st.mobs, st.newMobs, st.spots, st.respawns, st.patrols, st.moved)\n';
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  const files = p => fs.readdirSync(p, { withFileTypes: true }).flatMap(e => e.isDirectory() ? files(p + '/' + e.name) : e.name.endsWith('.lua') ? [p + '/' + e.name] : []);
  lua.lua_newtable(L);
  for (const dir of ['FantasyGlassSpotter', 'FantasyGlassSpotter_Data']) {
    for (const p of files(path.join(root, dir)).map(p => path.relative(root, p).replace(/\\/g, '/'))) {
      lua.lua_pushstring(L, to_luastring(p));
      lua.lua_pushstring(L, to_luastring(fs.readFileSync(path.join(root, p), 'utf8')));
      lua.lua_settable(L, -3);
    }
  }
  lua.lua_setglobal(L, to_luastring('FILES'));
  lua.lua_newtable(L);
  fs.readFileSync(path.join(root, 'FantasyGlassSpotter', 'FantasyGlassSpotter.toc'), 'utf8').split(/\r?\n/)
    .filter(l => l.trim() && !l.startsWith('#')).forEach((f, i) => {
      lua.lua_pushinteger(L, i + 1); lua.lua_pushstring(L, to_luastring(f.trim().replace(/\\/g, '/'))); lua.lua_settable(L, -3);
    });
  lua.lua_setglobal(L, to_luastring('TOC'));
  const cwd = process.cwd(); process.chdir(root);
  const status = lauxlib.luaL_dostring(L, to_luastring(prog));
  process.chdir(cwd);
  if (status !== 0) throw new Error(lua.lua_tojsstring(L, -1));
  lua.lua_getglobal(L, to_luastring('RESULT_CODE'));
  // the mock says version 9.9.9: the code carries the add-on version this checkout is
  const version = (fs.readFileSync(path.join(root, 'FantasyGlassSpotter', 'FantasyGlassSpotter.toc'), 'utf8').match(/^## Version:\s*(\S+)/m) || [])[1] || '?';
  const code = lua.lua_tojsstring(L, -1).replace(/^FGSC1;v=[^;]*/, 'FGSC1;v=' + version);
  lua.lua_getglobal(L, to_luastring('RESULT_STATS')); const stats = lua.lua_tojsstring(L, -1);
  return { code, stats };
}

module.exports = { savedToCode, readSaved };
if (require.main === module) {
  const [file, out] = process.argv.slice(2);
  if (!file) { console.log('usage: node tools/saved_code.js <FantasyGlassSpotter.lua> [out.txt]'); process.exit(1); }
  const { code, stats } = savedToCode(file);
  console.log(stats);
  if (out) fs.writeFileSync(out, code + '\n');
  else if (code) console.log(code);
}
