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
// every .lua file of a folder, subfolders included, as "Folder/Sub/File.lua"
function luaFiles(dir) {
  const out = [];
  for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
    const p = dir + '/' + e.name;
    if (e.isDirectory()) out.push(...luaFiles(p));
    else if (e.name.endsWith('.lua')) out.push(p);
  }
  return out;
}
const tocFiles = dir => fs.readFileSync(path.join(dir, dir + '.toc'), 'utf8').split(/\r?\n/)
  .filter(l => l.trim() && !l.startsWith('#')).map(l => l.trim().replace(/\\/g, '/'));

// 1. syntax (the game runs Lua 5.1)
for (const dir of folders) {
  for (const f of luaFiles(dir)) {
    try { luaparse.parse(fs.readFileSync(f, 'utf8'), { luaVersion: '5.1' }); }
    catch (e) { console.log(`FAIL syntax ${f}: ${e.message}`); failed = true; }
  }
}
// every file in a TOC exists
for (const dir of folders) {
  const listed = new Set(tocFiles(dir));
  for (const f of listed) {
    if (!fs.existsSync(path.join(dir, f))) { console.log(`FAIL ${dir}.toc lists a missing file: ${f}`); failed = true; }
  }
  for (const f of luaFiles(dir)) {
    if (!listed.has(f.slice(dir.length + 1))) { console.log(`FAIL ${f} is not in ${dir}.toc, so the game never loads it`); failed = true; }
  }
}
// calls WoW: Forever forbids to add-ons (they trigger the "blocked from an action" popup)
const FORBIDDEN = [/COMBAT_LOG_EVENT/, /CombatLogGetCurrentEventInfo/];
for (const dir of folders) {
  for (const f of luaFiles(dir)) {
    const src = fs.readFileSync(f, 'utf8').split('\n').filter(l => !/^\s*--/.test(l)).join('\n');
    for (const re of FORBIDDEN) {
      if (re.test(src)) { console.log(`FAIL ${f} uses ${re.source}, which add-ons may not use`); failed = true; }
    }
  }
}
console.log(failed ? 'syntax / TOC / forbidden calls: FAILED' : 'syntax / TOC / forbidden calls: ok');

// translations: every key is a text the add-on uses, and keeps the same placeholders (%d, %s, ...)
// ("%.0s" swallows a value a language doesn't need, such as an English plural "s")
{
  const used = new Set();
  for (const f of luaFiles('FantasyGlassSpotter')) {
    if (f.includes('/Locales/') || f.endsWith('/Locale.lua')) continue;
    for (const line of fs.readFileSync(f, 'utf8').split('\n')) {
      if (/^\s*--/.test(line)) continue;
      for (const m of line.matchAll(/L\["((?:[^"\\]|\\.)*)"\]/g)) used.add(m[1]);
    }
  }
  const specs = t => (t.match(/%[-.\d]*[a-zA-Z%]/g) || []).map(x => x === '%.0s' ? '%s' : x).filter(x => x !== '%%').join(' ');
  const pipes = t => (t.match(/\|[rcT]/g) || []).join('');
  let n = 0, bad = 0;
  for (const f of luaFiles('FantasyGlassSpotter/Locales')) {
    for (const m of fs.readFileSync(f, 'utf8').matchAll(/^L\["((?:[^"\\]|\\.)*)"\] = "((?:[^"\\]|\\.)*)"$/gm)) {
      n++;
      const [, key, val] = m;
      if (!used.has(key)) { console.log(`FAIL ${f}: "${key}" isn't used by the add-on any more`); bad++; }
      if (specs(key) !== specs(val)) { console.log(`FAIL ${f}: placeholders differ in "${key}"`); bad++; }
      if (pipes(key) !== pipes(val)) { console.log(`FAIL ${f}: color codes differ in "${key}"`); bad++; }
    }
    const missing = [...used].filter(k => !new RegExp('^L\\["' + k.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') + '"\\]', 'm').test(fs.readFileSync(f, 'utf8')));
    if (missing.length) console.log(`note: ${f} leaves ${missing.length} texts in English`);
  }
  if (bad) failed = true;
  console.log(`translations: ${n} checked${bad ? ', some FAILED' : ', ok'}`);
}

// merging players' contribution codes into Community.lua
{
  const os = require('os');
  const { execFileSync } = require('child_process');
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'fgsc-'));
  // two players saw the same new spot; one saw a lone spot once (dropped); one saw another spot 6 times (kept)
  fs.writeFileSync(path.join(tmp, 'issue-1.txt'), 'Code:\n```\nFGSC1;v=1.1.0;loc=enUS;77777=Forever_Newcomer^12^13^rare~1429:111.222.1,800.800.1;R77777=300,320\n```');
  fs.writeFileSync(path.join(tmp, 'issue-2.txt'), 'FGSC1;v=1.1.0;loc=deDE;77777=Forever_Newcomer^12^12^rare~1429:115.225.2;6500=Tyrant_Devilsaur^56^56^elite~1449:500.500.6;R77777=310;P6500=1449:400.400,450.400,500.420;X6500=1449:100.100');
  fs.writeFileSync(path.join(tmp, 'issue-3.txt'), 'FGSC1;v=1.1.0;loc=deDE;77777=Forever_Newcomer^12^12^rare~1429:115.225.2;P6500=1449:401.401,452.401,499.421;X6500=1449:101.101'); 
  const out = path.join(tmp, 'Community.lua');
  execFileSync('node', ['tools/merge_contributions.js', tmp, out]);
  const gen = fs.readFileSync(out, 'utf8');
  const ok = (c, msg) => { console.log((c ? 'PASS ' : 'FAIL ') + msg); if (!c) failed = true; };
  try { luaparse.parse(gen, { luaVersion: '5.1' }); ok(true, 'merged Community.lua is valid Lua'); } catch (e) { ok(false, 'merged Community.lua is valid Lua: ' + e.message); }
  ok(/\[77777\]=\{"Forever Newcomer",12,12,4,\{\[1429\]=\{11\.\d,22\.\d\}\}\}/.test(gen), 'a spot several players saw is kept, a lone single sighting is dropped');
  ok(/\[6500\]=\{"Tyrant Devilsaur",56,56,1,\{\[1449\]=\{50,50\}\}\}/.test(gen), 'a spot one player saw many times is kept');
  ok(/\[77777\]=\{310,3\}/.test(gen), 'respawn time is the median of everyone\'s measurements');
  ok(/\[6500\]=\{\[1449\]=\{\{40,40,45,40,50,42\}\}\}/.test(gen), 'a patrol two players walked is kept');
  ok(/\[6500\]=\{\[1449\]=\{10,10\}\}/.test(gen), 'a spot two players found empty is removed');
  // and the game side: Community.lua adds its spots to the database when it loads
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  const prog = 'FantasyGlassSpotter = { bundled = { [6500] = { "Tyrant Devilsaur", 56, 56, 1, nil, nil, { [1449] = { 10, 10, 30, 30 } } } } }\n'
    + gen + '\nlocal ns = FantasyGlassSpotter\n'
    + 'assert(ns.bundled[77777] and ns.bundled[77777][1] == "Forever Newcomer" and #ns.bundled[77777][7][1429] == 2, "new mob added")\n'
    + 'assert(#ns.bundled[6500][7][1449] == 4, "spot appended to a known mob: " .. #ns.bundled[6500][7][1449])\n'
    + 'assert(ns.routes[6500][1449][1][1] == 40, "patrol added")\n'
    + 'assert(ns.communityRespawn[77777][1] == 310, "respawn")';
  const st = lauxlib.luaL_dostring(L, to_luastring(prog));
  ok(st === 0, 'Community.lua merges into the database in game' + (st ? ': ' + lua.lua_tojsstring(L, -1) : ''));
  // the review page for the same codes
  const { build } = require('../tools/review_contributions');
  const html = path.join(tmp, 'review.html');
  const sum = build(tmp, html, {}, 'FantasyGlassSpotter_Data');
  const page = fs.readFileSync(html, 'utf8');
  ok(sum.codes === 3 && sum.patrols[0] === 1 && page.includes("Un'Goro Crater") && page.includes('Tyrant Devilsaur'), 'review page lists what would be merged');
  try { new Function(page.split('<script>')[1].split('</script>')[0]); ok(true, 'review page script is valid'); }
  catch (e) { ok(false, 'review page script is valid: ' + e.message); }
  fs.rmSync(tmp, { recursive: true, force: true });
}

// players' confirmations, drops and levels, and a saved-data file turned into a code
{
  const os = require('os');
  const { execFileSync } = require('child_process');
  const ok = (c, msg) => { console.log((c ? 'PASS ' : 'FAIL ') + msg); if (!c) failed = true; };
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'fgsc2-'));
  fs.writeFileSync(path.join(tmp, 'a.txt'), 'FGSC1;v=2.3.0;loc=enUS;C448=1429:250.929;D3100=8:2318.3,2770.1;L448=9,13;C448=1415:100.100;GSPeacebloom=1429:105.105.2,700.700.1;GCPeacebloom=1429:356.694;GRPeacebloom=600,620;GSCopper_Vein=1429:120.880.6;D90006498=6:15417.6,4304.2;D90006500=3:15417.3');
  fs.writeFileSync(path.join(tmp, 'b.txt'), 'FGSC1;v=2.3.0;loc=enUS;C448=1429:250.929;D3100=4:2318.2;L448=9,13;D9=50:99.999;GSPeacebloom=1429:106.106.1;GCPeacebloom=1429:356.694;GRPeacebloom=640;GSPeacebloom=1415:500.500.9;D90006498=5:15417.5');
  const out = path.join(tmp, 'Community.lua');
  execFileSync('node', ['tools/merge_contributions.js', tmp, out]);
  const gen = fs.readFileSync(out, 'utf8');
  try { luaparse.parse(gen, { luaVersion: '5.1' }); ok(true, 'Community.lua with confirmations, drops and levels is valid Lua'); } catch (e) { ok(false, 'Community.lua with confirmations, drops and levels is valid Lua: ' + e.message); }
  ok(/\[448\]=\{\[1429\]=\{25,92\.9,2\}\}/.test(gen) && !gen.includes('[1415]='), 'a spot two players confirmed is listed with 2 players; continent maps are left out');
  ok(/\[3100\]=\{12,2318,5,2770,1\}/.test(gen), 'drop counts add up across players (12 looted)');
  ok(/\[9\]=\{50\}/.test(gen), 'a drop count above what was looted is dropped');
  const skinPart = gen.split('ns.communitySkins = {')[1].split('\n}\n')[0];
  ok(/\[6498\]=\{11,15417,11,4304,2\}/.test(skinPart), 'skinning adds up across players (11 skinned Devilsaurs) and goes to communitySkins');
  ok(!skinPart.includes('[6500]=') && !gen.includes('[90006498]') && !/\[6498\]=\{11,/.test(gen.split('ns.communitySkins')[0]), 'skinning under 10 is left out, and skinning never counts as drops');
  ok(/\[448\]=\{9,13\}/.test(gen), 'levels two players saw are kept');
  ok(/\["Peacebloom"\]=\{\[1429\]=\{10\.5,10\.5\}\}/.test(gen) && /\["Copper Vein"\]=\{\[1429\]=\{12,88\}\}/.test(gen), 'herb spots two players picked, and ore picked 6 times by one, are kept; a lone single pick is not');
  ok(/\["Peacebloom"\]=\{\[1429\]=\{35\.6,69\.4,2\}\}/.test(gen), 'a database herb spot two players gathered at is listed as confirmed');
  ok(/\["Peacebloom"\]=620/.test(gen), 'a node respawn time is the middle of players\' picks');
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  const prog = 'FantasyGlassSpotter = { bundled = { [448] = { "Hogger", 11, 11, 1, nil, nil, { [1429] = { 25, 92.9 } } } }, dropRates = { [2318] = { 3100, 10, 40 } }, nodes = { ["Peacebloom"] = { "herb", 1, 2447, { [1429] = { 35.6, 69.4 } } } } }\n'
    + gen + '\nlocal ns = FantasyGlassSpotter\n'
    + 'assert(ns.bundled[448][2] == 9 and ns.bundled[448][3] == 13, "levels applied")\n'
    + 'assert(ns.dropRates[2318][2] == 15 and ns.dropRates[2318][3] == 52, "drops added to the pack counts: " .. ns.dropRates[2318][2] .. "/" .. ns.dropRates[2318][3])\n'
    + 'assert(ns.dropRates[2770][1] == 3100 and ns.dropRates[2770][2] == 1 and ns.dropRates[2770][3] == 12, "a new item for the mob")\n'
    + 'assert(ns.communityConfirmed[448][1429][3] == 2, "confirmations")\n'
    + 'assert(ns.communityLoot[3100][1] == 12 and ns.communitySkins[6498][2] == 15417, "players\' drops and skinning kept for the pack")\n'
    + 'assert(#ns.nodes["Peacebloom"][4][1429] == 4 and ns.nodes["Peacebloom"][4][1429][3] == 10.5, "herb spots added to the database")\n'
    + 'assert(ns.communityNodeRespawn["Peacebloom"] == 620, "node respawn")';
  const st = lauxlib.luaL_dostring(L, to_luastring(prog));
  ok(st === 0, 'drops and levels merge into the data in game' + (st ? ': ' + lua.lua_tojsstring(L, -1) : ''));
  // a saved-data file (as the game writes it) becomes the add-on's own contribution code
  const sv = path.join(tmp, 'FantasyGlassSpotter.lua');
  fs.writeFileSync(sv, 'FantasyGlassSpotterDB = {\n["mobs"] = {\n[99800] = {\n["name"] = "Saved \\"Find\\"",\n["minLevel"] = 7,\n["maxLevel"] = 8,\n["class"] = "normal",\n'
    + '["maps"] = {\n[1429] = {\n{\n["x"] = 0.41,\n["y"] = 0.42,\n["n"] = 6,\n["mine"] = true,\n["t"] = 1766000000,\n},\n},\n[1415] = {\n{\n["x"] = 0.5,\n["y"] = 0.5,\n["n"] = 9,\n["mine"] = true,\n},\n},\n},\n},\n},\n'
    + '["drops"] = {\n[3100] = {\n["k"] = 4,\n["i"] = {\n[2318] = 3,\n},\n},\n},\n["skins"] = {\n[6498] = {\n["k"] = 3,\n["i"] = {\n[15417] = 3,\n},\n},\n},\n["settings"] = {\n},\n}\n');
  try {
    const { savedToCode } = require('../tools/saved_code');
    const { code } = savedToCode(sv);
    ok(code.startsWith('FGSC1;') && code.includes('99800=Saved_"Find"^7^8^normal~1429:410.420.6') && !code.includes('1415:'), 'a saved-data file becomes a contribution code (continent spots left out): ' + code.slice(0, 120));
    ok(code.includes('D3100=4:2318.3'), 'with its drop counts');
    ok(code.includes('D90006498=3:15417.3'), 'and its skinning, in the drops format with the mob ID moved up by 90000000');
  } catch (e) { ok(false, 'saved-data file to code: ' + e.message); }
  fs.rmSync(tmp, { recursive: true, force: true });
}

// the data cleanup tool
{
  const { dedupe, simplify } = require('../tools/compact_data');
  const ok = (c, msg) => { console.log((c ? 'PASS ' : 'FAIL ') + msg); if (!c) failed = true; };
  ok(JSON.stringify(dedupe([10, 10, 10.1, 10, 20, 20, 10, 10.1])) === '[10,10,20,20]', 'repeated spots become one');
  ok(JSON.stringify(simplify([0, 0, 0, 0, 5, 0.05, 10, 0, 10, 10])) === '[0,0,10,0,10,10]', 'patrol paths drop points that add nothing');
}

// the WoW Forever pack importer (Python), on a tiny made-up pack
{
  const { spawnSync } = require('child_process');
  const r = spawnSync('python3', ['-I', path.join('tests', 'test_import.py')], { encoding: 'utf8', timeout: 180000 });
  if (r.error) { console.log('FAIL the pack importer test needs python3: ' + r.error.message); failed = true; }
  else {
    process.stdout.write(r.stdout);
    if (r.status !== 0) { console.log('FAIL the pack importer test: ' + (r.stderr || '').slice(-300)); failed = true; }
  }
}

// 2. suites
function runSuite(file) {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  lua.lua_newtable(L);
  for (const dir of folders) {
    for (const p of luaFiles(dir)) {
      lua.lua_pushstring(L, to_luastring(p));
      lua.lua_pushstring(L, to_luastring(fs.readFileSync(p, 'utf8')));
      lua.lua_settable(L, -3);
    }
  }
  lua.lua_setglobal(L, to_luastring('FILES'));
  // the main add-on's files in TOC order, as the game loads them
  lua.lua_newtable(L);
  tocFiles('FantasyGlassSpotter').forEach((f, i) => {
    lua.lua_pushinteger(L, i + 1);
    lua.lua_pushstring(L, to_luastring(f));
    lua.lua_settable(L, -3);
  });
  lua.lua_setglobal(L, to_luastring('TOC'));
  const out = [];
  const origLog = console.log;
  const status = lauxlib.luaL_dofile(L, to_luastring(file));
  if (status !== 0) { console.log(`ERROR in ${file}: ${lua.lua_tojsstring(L, -1)}`); return false; }
  return true;
}
// (checks above printed before the capture started)
const EARLY_PASSES = 24;
// capture the Lua print output to find failures
const realWrite = process.stdout.write.bind(process.stdout);
let buffer = '';
process.stdout.write = (chunk, ...rest) => { buffer += chunk; return realWrite(chunk, ...rest); };
for (const suite of ['tests/suite.lua', 'tests/suite_deDE.lua', 'tests/suite_frFR.lua', 'tests/suite_fgui.lua']) {
  if (!runSuite(suite)) failed = true;
}
process.stdout.write = realWrite;
if (/^FAIL /m.test(buffer) || /SOME TESTS FAILED/.test(buffer)) failed = true;
const passes = (buffer.match(/^PASS /gm) || []).length + EARLY_PASSES;
console.log(`\n${passes} checks passed${failed ? ', some FAILED' : ''}`);
process.exit(failed ? 1 : 0);
