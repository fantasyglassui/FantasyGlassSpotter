"""Generate native Forever farming NPC, loot and skinning records."""
import collections
import json
import sys
from farm_records import connect, mobs, lua_maps, emit

with connect(sys.argv[1]) as db:
    points, samples = mobs(db)
    rows = collections.defaultdict(list)
    for (npc,item,prof),values in sorted(samples.items()):
        rows[npc].append((item,prof,values))
    lines = []
    for npc,en,fr,lo,hi,rank in db.execute(
            'SELECT id,name_en,name_fr,level_min,level_max,classification FROM npcs ORDER BY id'):
        if npc not in points:
            continue
        label = json.dumps(en or fr or str(npc),ensure_ascii=False)
        r = {'elite':1,'rareelite':2,'worldboss':3,'rare':4}.get(rank,0)
        lines.append(f'add({npc},{label},{lo or 0},{hi or lo or 0},{r},{lua_maps(points[npc])})')
        for item,prof,(d,n,qty) in rows[npc]:
            t = 'foreverSkinning' if prof==393 else 'foreverLoot'
            lines.append(f'ns.{t}[{item}]=ns.{t}[{item}] or {{}}; ns.{t}[{item}][{npc}]={{{d},{n},{qty}}}')
            if prof==0:
                lines.append(f'link({item},{npc})')
emit('ForeverCommunity.lua',lines,sys.argv[2])
print(len(points),'mapped mobs,',len(samples),'relationships')
