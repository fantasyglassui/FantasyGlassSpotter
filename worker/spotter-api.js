// Fantasy Glass Spotter: the "Send your data" endpoint (a Cloudflare Worker with one KV namespace bound as SUBMISSIONS).
//   POST /submit   body: a "Contribute data" code (FGSC1;...), from the Spotter website's Send your data page
//   GET  /export?since=<ms>   the codes sent after that time, as JSON, for the nightly GitHub job that merges them
//   GET  /health
// No secrets and nothing personal: codes hold mob spots, levels, drops and respawn times, never player names.
// Rate limits use a hash of the sender's address that changes daily and expires after an hour.
const ORIGINS = ['https://spotter.fantasyglassui.com', 'http://localhost:8765'];
const MAX_BYTES = 64 * 1024;          // a code is a few KB; the biggest ones stay well under this
const PER_HOUR = 10;                  // codes one address may send in an hour
const KEEP_DAYS = 120;                // codes are kept this long (the nightly job copies them to GitHub)
const BLOCK = /^(v|loc)=[\w.\-]{1,20}$|^\d+=[^;]{1,80}~[\d:.,~]+$|^[PX]\d+=\d+:[\d.,]+$|^R\d+=[\d,]+$|^C\d+=\d+:[\d.,]+$|^D\d+=\d+:[\d.,]*$|^L\d+=\d+,\d+$|^G[SC][^=;:]{1,60}=\d+:[\d.,]+$|^GR[^=;:]{1,60}=[\d,]+$/;

function cors(req) {
  const o = req.headers.get('Origin');
  return {
    'Access-Control-Allow-Origin': ORIGINS.includes(o) ? o : ORIGINS[0],
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type',
    'Vary': 'Origin',
  };
}
const json = (req, body, status = 200) => new Response(JSON.stringify(body), {
  status, headers: { 'Content-Type': 'application/json; charset=utf-8', 'Cache-Control': 'no-store', ...cors(req) },
});
async function sha256(text) {
  const buf = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(text));
  return [...new Uint8Array(buf)].map(b => b.toString(16).padStart(2, '0')).join('');
}

// a code is FGSC1; then blocks we know; anything else is refused
function check(text) {
  const m = text.match(/FGSC1;[^\s`]+/);
  if (!m) return { error: 'No Spotter code found. In the add-on, open Settings > Data > Contribute data... (or type /fgs contribute) and make your code.' };
  const code = m[0];
  const blocks = code.split(';').slice(1);
  if (blocks.length < 3) return { error: 'That code is empty.' };
  if (blocks.length > 5000) return { error: 'That code is too long.' };
  for (const b of blocks) if (!BLOCK.test(b)) return { error: 'That doesn\'t look like a Spotter code (it may have been cut off when copying).' };
  return { code };
}

export default {
  async fetch(req, env) {
    const url = new URL(req.url);
    if (req.method === 'OPTIONS') return new Response(null, { status: 204, headers: cors(req) });
    if (url.pathname === '/health') return json(req, { ok: true });

    if (url.pathname === '/submit' && req.method === 'POST') {
      const len = Number(req.headers.get('Content-Length') || 0);
      if (len > MAX_BYTES) return json(req, { ok: false, error: 'That code is too long.' }, 413);
      const text = (await req.text()).slice(0, MAX_BYTES);
      const r = check(text);
      if (r.error) return json(req, { ok: false, error: r.error }, 400);
      const day = new Date().toISOString().slice(0, 10);
      const who = 'rate:' + (await sha256(day + '|' + (req.headers.get('CF-Connecting-IP') || '?'))).slice(0, 24);
      const sent = Number((await env.SUBMISSIONS.get(who)) || 0);
      if (sent >= PER_HOUR) return json(req, { ok: false, error: 'Thanks! That\'s plenty for now: try again in an hour.' }, 429);
      await env.SUBMISSIONS.put(who, String(sent + 1), { expirationTtl: 3600 });
      const hash = (await sha256(r.code)).slice(0, 16);
      const dupe = 'seen:' + hash;
      if (await env.SUBMISSIONS.get(dupe)) return json(req, { ok: true, duplicate: true });
      const now = Date.now();
      const ttl = KEEP_DAYS * 86400;
      await env.SUBMISSIONS.put('sub:' + String(now).padStart(15, '0') + ':' + hash, r.code, { expirationTtl: ttl });
      await env.SUBMISSIONS.put(dupe, '1', { expirationTtl: ttl });
      return json(req, { ok: true });
    }

    if (url.pathname === '/export' && req.method === 'GET') {
      const since = Math.max(0, Number(url.searchParams.get('since') || 0));
      const out = [];
      let cursor;
      do {
        const page = await env.SUBMISSIONS.list({ prefix: 'sub:', cursor, limit: 1000 });
        for (const k of page.keys) {
          const t = Number(k.name.split(':')[1]);
          if (t > since && out.length < 2000) out.push({ t, key: k.name });
        }
        cursor = page.list_complete ? null : page.cursor;
      } while (cursor && out.length < 2000);
      out.sort((a, b) => a.t - b.t);
      const items = [];
      for (const e of out) {
        const code = await env.SUBMISSIONS.get(e.key);
        if (code) items.push({ t: e.t, id: e.key.split(':')[2], code });
      }
      return json(req, { ok: true, items });
    }
    return json(req, { ok: false, error: 'Not found' }, 404);
  },
};
