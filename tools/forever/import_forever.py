"""Build native gathering points. Reuse only relevant labels already in Spotter."""
from collections import defaultdict
import json
import pathlib
import re
import sys
from farm_records import connect, objects, mobs, lua_maps, emit

rows = defaultdict(lambda:defaultdict(set))
meta = {}
with connect(sys.argv[1]) as db:
    _, samples = mobs(db)
    eligible = {k[1] for k in samples}
    gathering = [r for r in objects(db) if r[3]!='chest']
    blindweed = db.execute("""
        SELECT 1 FROM loot WHERE type='object' AND id=142143 AND profession=182
          AND item=8839 AND drops BETWEEN 1 AND opened AND quantity>=drops
    """).fetchone()
    translations = defaultdict(set)
    for i,en,fr,kind,*_ in gathering:
        if en and fr:
            translations[fr,kind].add(en)
    for i,en,fr,kind,z,x,y in gathering:
        choices = translations[fr,kind]
        label = en or (next(iter(choices)) if len(choices)==1 else fr) or 'Object #'+str(i)
        if i==142143 and kind=='herb' and not en and not fr and blindweed:
            label='Blindweed'
        if i in meta and meta[i] != (label,kind):
            raise ValueError('Ambiguous gathering kind for object %d' % i)
        meta[i] = label,kind
        rows[i][z].add((x,y))
lines = []
for i,maps in sorted(rows.items()):
    name,kind = meta[i]
    lines.append(f'add({i},{json.dumps(name,ensure_ascii=False)},"{kind}",{lua_maps(maps)})')
lines.append('ns.foreverItemNames={}')
baseline = pathlib.Path(__file__).with_name('ForeverGathering.lua').read_text(encoding='utf-8')
for i,name in re.findall(r'^ns\.foreverItemNames\[(\d+)\]=(".*")$',baseline,re.M):
    if int(i) in eligible:
        lines.append(f'ns.foreverItemNames[{i}]={json.dumps(json.loads(name),ensure_ascii=False)}')
emit('ForeverGathering.lua',lines,sys.argv[2])
print(len(rows),'object IDs,',sum(len(p) for m in rows.values() for p in m.values()),'gathering positions')
