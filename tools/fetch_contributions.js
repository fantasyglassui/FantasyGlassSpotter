// Fantasy Glass Spotter: copies the codes players sent on the website's "Send your data" page into contributions/
// usage: node tools/fetch_contributions.js [contributions] [https://spotter-api.fantasyglassui.com]
// Remembers how far it got in contributions/.cursor; prints how many new codes it saved.
const fs = require('fs');
const path = require('path');

async function main() {
  const dir = process.argv[2] || 'contributions';
  const api = (process.argv[3] || 'https://spotter-api.fantasyglassui.com').replace(/\/$/, '');
  const cursorFile = path.join(dir, '.cursor');
  const since = fs.existsSync(cursorFile) ? Number(fs.readFileSync(cursorFile, 'utf8').trim()) || 0 : 0;
  const r = await fetch(`${api}/export?since=${since}`, { headers: { 'User-Agent': 'FantasyGlassSpotter-nightly' } });
  if (!r.ok) throw new Error(`export answered ${r.status}`);
  const body = await r.json();
  let saved = 0, last = since;
  for (const it of body.items || []) {
    // the same checks the merge tool makes later; a code is one line of FGSC1;...
    if (typeof it.code !== 'string' || !/^FGSC1;[^\s`]+$/.test(it.code) || it.code.length > 65536) continue;
    const id = String(it.id || '').replace(/[^0-9a-f]/g, '').slice(0, 16) || 'x';
    const file = path.join(dir, `web-${new Date(it.t).toISOString().slice(0, 10)}-${id}.txt`);
    if (!fs.existsSync(file)) { fs.writeFileSync(file, it.code + '\n'); saved++; }
    last = Math.max(last, Number(it.t) || 0);
  }
  fs.writeFileSync(cursorFile, String(last) + '\n');
  console.log(`${saved} new codes`);
  if (process.env.GITHUB_OUTPUT) fs.appendFileSync(process.env.GITHUB_OUTPUT, `saved=${saved}\n`);
}
main().catch(e => { console.error(e.message); process.exit(1); });
