// Fantasy Glass Spotter: tidies the generated data (run after build_data.js / build_nodes.js; they call it)
//  * spawn and node points closer than 0.15% of the map (~5 yards: the same spot after rounding) become one
//  * patrol paths lose points that add nothing (repeats, and points on a straight line within 0.15%)
// usage: node tools/compact_data.js FantasyGlassSpotter_Data
const fs = require('fs');
const path = require('path');

const SAME = 0.15; // map percent

function dedupe(nums) {
  const out = [];
  for (let i = 0; i + 1 < nums.length; i += 2) {
    const x = nums[i], y = nums[i + 1];
    let dup = false;
    for (let j = 0; j < out.length; j += 2) {
      if (Math.abs(out[j] - x) <= SAME && Math.abs(out[j + 1] - y) <= SAME) { dup = true; break; }
    }
    if (!dup) out.push(x, y);
  }
  return out;
}

// Douglas-Peucker on a path (keeps its first and last points)
function simplify(nums) {
  const pts = [];
  for (let i = 0; i + 1 < nums.length; i += 2) {
    const p = [nums[i], nums[i + 1]];
    const last = pts[pts.length - 1];
    if (!last || last[0] !== p[0] || last[1] !== p[1]) pts.push(p);
  }
  if (pts.length <= 2) return pts.flat();
  const keep = new Array(pts.length).fill(false);
  keep[0] = keep[pts.length - 1] = true;
  const stack = [[0, pts.length - 1]];
  while (stack.length) {
    const [a, b] = stack.pop();
    let far = -1, fd = 0;
    const [ax, ay] = pts[a], [bx, by] = pts[b];
    const len = Math.hypot(bx - ax, by - ay);
    for (let i = a + 1; i < b; i++) {
      const [px, py] = pts[i];
      const d = len === 0 ? Math.hypot(px - ax, py - ay) : Math.abs((bx - ax) * (ay - py) - (ax - px) * (by - ay)) / len;
      if (d > fd) { fd = d; far = i; }
    }
    if (far >= 0 && fd > SAME) { keep[far] = true; stack.push([a, far], [far, b]); }
  }
  return pts.filter((_, i) => keep[i]).flat();
}

const nums = s => s.split(',').filter(Boolean).map(Number);
const fmt = a => a.join(',');

function compactFile(file, fn, re) {
  if (!fs.existsSync(file)) return;
  const src = fs.readFileSync(file, 'utf8');
  let before = 0, after = 0;
  const out = src.replace(re, (m, head, list) => {
    const a = nums(list), b = fn(a);
    before += a.length / 2; after += b.length / 2;
    return head + fmt(b) + '}';
  });
  fs.writeFileSync(file, out);
  console.log(`${path.basename(file)}: ${before} -> ${after} points (${(100 * (1 - after / before)).toFixed(1)}% fewer), ${(src.length / 1024).toFixed(0)} -> ${(out.length / 1024).toFixed(0)} KB`);
}

function compactAll(dir) {
  // a map's flat list: "[1429]={x,y,...}" (spawns and nodes)
  compactFile(path.join(dir, 'Spawns.lua'), dedupe, /(\[\d+\]=\{)([-\d.,]+)\}/g);
  compactFile(path.join(dir, 'Nodes.lua'), dedupe, /(\[\d+\]=\{)([-\d.,]+)\}/g);
  // a patrol path: "{x,y,...}" inside a map's list of paths
  compactFile(path.join(dir, 'Routes.lua'), simplify, /([{,]\{)([-\d.,]+)\}/g);
}

if (require.main === module) {
  const dir = process.argv[2];
  if (!dir) { console.error('usage: node tools/compact_data.js FantasyGlassSpotter_Data'); process.exit(1); }
  compactAll(dir);
}
module.exports = { dedupe, simplify, compactAll };
