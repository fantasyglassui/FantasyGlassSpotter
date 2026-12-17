// Runs the Lua 5.1 syntax check on every add-on file, then the test suites
// (tests/suite.lua, tests/suite_deDE.lua) in a Lua VM with a mock of the game's API.
const fs = require('fs');
const path = require('path');
const luaparse = require('luaparse');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');

const root = path.join(__dirname, '..');
process.chdir(root);
const folders = ['FantasyGlassSpotter', 'FantasyGlassSpotter_Data'];
let failed = false;

// 1. syntax (the game runs Lua 5.1)
for (const dir of folders) {
  for (const f of fs.readdirSync(dir).filter(n => n.endsWith('.lua'))) {
    try { luaparse.parse(fs.readFileSync(path.join(dir, f), 'utf8'), { luaVersion: '5.1' }); }
    catch (e) { console.log(`FAIL syntax ${dir}/${f}: ${e.message}`); failed = true; }
  }
}
// every file in a TOC exists
for (const dir of folders) {
  const toc = fs.readFileSync(path.join(dir, dir + '.toc'), 'utf8');
  for (const line of toc.split(/\r?\n/)) {
    if (line && !line.startsWith('#') && !fs.existsSync(path.join(dir, line.trim()))) {
      console.log(`FAIL ${dir}.toc lists a missing file: ${line}`); failed = true;
    }
  }
}
// calls WoW: Forever forbids to add-ons (they trigger the "blocked from an action" popup)
const FORBIDDEN = [/COMBAT_LOG_EVENT/, /CombatLogGetCurrentEventInfo/];
for (const dir of folders) {
  for (const f of fs.readdirSync(dir).filter(n => n.endsWith('.lua'))) {
    const src = fs.readFileSync(path.join(dir, f), 'utf8').split('\n').filter(l => !/^\s*--/.test(l)).join('\n');
    for (const re of FORBIDDEN) {
      if (re.test(src)) { console.log(`FAIL ${dir}/${f} uses ${re.source}, which add-ons may not use`); failed = true; }
    }
  }
}
console.log(failed ? 'syntax / TOC / forbidden calls: FAILED' : 'syntax / TOC / forbidden calls: ok');

// 2. suites
function runSuite(file) {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  lua.lua_newtable(L);
  for (const dir of folders) {
    for (const f of fs.readdirSync(dir).filter(n => n.endsWith('.lua'))) {
      const p = dir + '/' + f;
      lua.lua_pushstring(L, to_luastring(p));
      lua.lua_pushstring(L, to_luastring(fs.readFileSync(p, 'utf8')));
      lua.lua_settable(L, -3);
    }
  }
  lua.lua_setglobal(L, to_luastring('FILES'));
  const out = [];
  const origLog = console.log;
  const status = lauxlib.luaL_dofile(L, to_luastring(file));
  if (status !== 0) { console.log(`ERROR in ${file}: ${lua.lua_tojsstring(L, -1)}`); return false; }
  return true;
}
// capture the Lua print output to find failures
const realWrite = process.stdout.write.bind(process.stdout);
let buffer = '';
process.stdout.write = (chunk, ...rest) => { buffer += chunk; return realWrite(chunk, ...rest); };
for (const suite of ['tests/suite.lua', 'tests/suite_deDE.lua', 'tests/suite_fgui.lua']) {
  if (!runSuite(suite)) failed = true;
}
process.stdout.write = realWrite;
if (/^FAIL /m.test(buffer) || /SOME TESTS FAILED/.test(buffer)) failed = true;
const passes = (buffer.match(/^PASS /gm) || []).length;
console.log(`\n${passes} checks passed${failed ? ', some FAILED' : ''}`);
process.exit(failed ? 1 : 0);
