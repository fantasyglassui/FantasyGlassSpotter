"""Compare filtered WoW Forever packs without installing them."""
import argparse
import collections
import hashlib
import json
import pathlib
import tempfile
import zipfile
from field_index import extra_chests
from farm_records import connect, mobs, objects


def read_pack(pack):
    with tempfile.TemporaryDirectory() as tmp, zipfile.ZipFile(pack) as z:
        for name, limit in [('README.md', 1000000), ('wowforever.sqlite', 128*1024*1024)]:
            members = [i for i in z.infolist() if i.filename==name]
            if len(members)!=1 or members[0].file_size>limit:
                raise ValueError('Invalid member: '+name)
        if len(z.infolist())>10000 or b'forever' not in z.read('README.md').lower():
            raise ValueError('Invalid pack')
        raw = z.read('wowforever.sqlite')
        db = pathlib.Path(tmp)/'data.sqlite'
        db.write_bytes(raw)
        with connect(db) as c:
            if c.execute('PRAGMA quick_check').fetchone()!=('ok',):
                raise ValueError('Invalid database')
            points, samples = mobs(c)
            rares = {i for i, in c.execute(
                "SELECT id FROM npcs WHERE classification IN ('rare','rareelite')") if i in points}
            groups = dict(mobs=set(points), rares=rares, spawn_points=set(), loot=set(),
                          skinning=set(), herb=set(), ore=set(), fish=set(), chest=set(), extra_chest=set())
            zones = collections.defaultdict(lambda: {k:set() for k in groups})
            for i,maps in points.items():
                for zone,pairs in maps.items():
                    if i in rares:
                        zones[zone]['rares'].add(i)
                    zones[zone]['mobs'].add(i)
                    for x,y in pairs:
                        groups['spawn_points'].add((i,zone,x,y))
                        zones[zone]['spawn_points'].add((i,x,y))
            for key in samples:
                kind = 'skinning' if key[2]==393 else 'loot'
                groups[kind].add(key)
                for zone in points[key[0]]:
                    zones[zone][kind].add(key)
            for i,_,_,kind,zone,x,y in objects(c):
                groups[kind].add((i,zone,x,y))
                zones[zone][kind].add((i,x,y))
            for i,z,x,y in extra_chests(c):
                groups['extra_chest'].add((i,z,x,y))
                zones[z]['extra_chest'].add((i,x,y))
            return hashlib.sha256(raw).hexdigest(),groups,samples,zones


def snapshot(pack):
    return read_pack(pack)[:3]


def counts(x,y):
    return {k:dict(old=len(x[k]),new=len(y[k]),added=len(y[k]-x[k]),
                   missing=len(x[k]-y[k])) for k in x}


def compare(old,new,zones=False):
    a,x,l,z1 = read_pack(old)
    b,y,m,z2 = read_pack(new)
    shared = l.keys() & m.keys()
    changed = {k for k in shared if l[k]!=m[k]}
    regressed = [k for k in changed if any(u>v for u,v in zip(l[k],m[k]))]
    dist = collections.Counter('low' if n<20 else 'medium' if n<100 else 'high'
                               for _,n,_ in m.values())
    result = dict(old_database_sha256=a,new_database_sha256=b,coverage=counts(x,y),
                  changed_loot_samples=len(changed),decreased_samples=sorted(regressed),
                  sample_strength=dict(dist),added_rare_ids=sorted(y['rares']-x['rares']),
                  missing_rare_ids=sorted(x['rares']-y['rares']))
    if zones:
        result['zones'] = {z:counts(z1[z],z2[z]) for z in sorted(z1.keys()|z2.keys())}
    return result


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('old')
    p.add_argument('new')
    p.add_argument('--zones',action='store_true',help='Include coverage by UI map ID')
    args=p.parse_args()
    print(json.dumps(compare(args.old,args.new,args.zones),indent=2))
