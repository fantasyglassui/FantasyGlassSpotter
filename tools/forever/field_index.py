"""Build the field index only from the filtered Forever projection."""
import collections
import json
import pathlib
import re
from farm_records import connect, mobs, objects, lua_maps

EXTRA = {2849, 106318, 106319}

def integer(i):
    if type(i) is not int or not 0 < i < 2**31:
        raise ValueError("Invalid field ID")
    return i

def extra_chests(c):
    for i,z,x,y in c.execute("""
            SELECT DISTINCT o.id,p.zone,p.x,p.y FROM objects o
            JOIN positions p ON p.type='object' AND o.id=p.id
            JOIN loot l ON l.type='object' AND l.id=o.id
            JOIN items it ON it.id=l.item
            WHERE o.name_fr='Coffre endommagé' AND l.profession=0 AND l.drops>0
            AND l.opened>=l.drops AND l.quantity>=l.drops
            AND coalesce(it.class,-1)<>12 AND coalesce(it.bind,0)<>4 AND coalesce(it.starts_quest,0)=0
            AND p.zone>0 AND p.x BETWEEN 0 AND 1 AND p.y BETWEEN 0 AND 1
        """):
        if i in EXTRA:
            yield i, z, round(x*100,2), round(y*100,2)

def generate(db, stage, version, digest):
    if not re.fullmatch(r'[0-9]{1,9}|unknown',version) or not re.fullmatch('[a-f0-9]{64}',digest):
        raise ValueError("Invalid pack metadata")
    # Only use a known node material of the same profession. Ignore incidental drops.
    nodes=pathlib.Path(__file__).with_name('Nodes.lua').read_text(encoding='utf-8')
    catalog={(182 if kind=='herb' else 186,int(item)) for kind,item in
             re.findall(r'^\["[^"]+"\]=\{"(herb|ore)",\d+,(\d+),',nodes,re.M) if int(item)>0}
    materials=collections.defaultdict(set)
    entries = {}
    extra = collections.defaultdict(set)
    with connect(db) as c:
        points, samples = mobs(c)
        for obj,prof,item in c.execute("""
            SELECT l.id,l.profession,l.item FROM loot l JOIN items i ON i.id=l.item
            WHERE l.type='object' AND l.profession IN (182,186)
              AND l.drops BETWEEN 1 AND l.opened AND l.quantity>=l.drops
              AND coalesce(i.class,-1)<>12 AND coalesce(i.bind,0)<>4 AND coalesce(i.starts_quest,0)=0
        """):
            if (prof,item) in catalog:
                materials[obj].add(integer(item))
        rares = sorted(integer(i) for i, in c.execute(
            "SELECT id FROM npcs WHERE classification IN ('rare','rareelite')") if i in points)
        for i,en,fr,kind,z,x,y in objects(c):
            if kind=='chest':
                entries[integer(i)]='Solid Chest'
        for i,z,x,y in extra_chests(c):
            entries[integer(i)]='Battered Chest'
            extra[integer(z)].add((x,y))
        issues=[]
        for typ,i,z,x,y,n in c.execute("""SELECT type,id,zone,x,y,count(*) FROM positions
            WHERE type IN ('npc','object') GROUP BY type,id,zone,x,y
            HAVING count(*)>1 OR zone<=0 OR x NOT BETWEEN 0 AND 1 OR y NOT BETWEEN 0 AND 1
            OR (x=0 AND y=0) OR (x=1 AND y=1) LIMIT 501"""):
            issues.append(dict(kind=typ,id=i,zone=z,x=x,y=y,records=n))
    # Reuse the staging importer's resolved labels, including its translations.
    source=(stage/'ForeverGathering.lua').read_text(encoding='utf-8')
    for i,label in re.findall(r'^add\(([0-9]+),("(?:[^"\\]|\\.)*"),"(?:herb|ore|fish)",',source,re.M):
        name=json.loads(label)
        if not name or len(name.encode())>120 or any(ord(c)<32 or c=='|' for c in name):
            raise ValueError('Invalid field label')
        entries[integer(int(i))]=name
    yields={}
    by_name={}
    for obj,name in entries.items():
        matches=materials.get(obj)
        if not matches or len(matches)!=1:
            continue
        item=next(iter(matches))
        if by_name.setdefault(name,item)!=item:
            raise ValueError("Conflicting material IDs for "+name)
        yields[obj]=item
    lines=['-- Forever community observations, CC BY 4.0. See ForeverCommunityNotice.txt.',
           'local ns=FantasyGlassSpotter','if not ns then return end',
           'ns.fieldIndex={version="'+version+'",digest="'+digest+'",',
           'rare={'+','.join('[%d]=true'%n for n in rares)+'},objects={']
    for i,name in sorted(entries.items()):
        lines.append('[%d]=%s,'%(i,json.dumps(name,ensure_ascii=False)))
    lines += ['},materials={'+','.join('[%d]=%d'%(i,yields[i]) for i in sorted(yields))+'}}',
              'for id,item in pairs(ns.fieldIndex.materials) do',
              ' local node=ns.nodes[ns.fieldIndex.objects[id]]',
              ' if node and node[3]==0 then node[3]=item end',
              'end']
    if extra:
        lines += ['local maps='+lua_maps(extra),
                  'ns.foreverNodes["Battered Chest"]=maps',
                  'local entry=ns.nodes["Battered Chest"] or {"chest",0,0,{}}',
                  'ns.nodes["Battered Chest"]=entry',
                  'for z,flat in pairs(maps) do',
                  ' local out={}; for i,v in ipairs(flat) do out[i]=v end',
                  ' local old=entry[4][z] or {}',
                  ' for j=1,#old-1,2 do',
                  '  local near=false',
                  '  for k=1,#flat-1,2 do if (flat[k]-old[j])^2+(flat[k+1]-old[j+1])^2<=.04 then near=true; break end end',
                  '  if not near then out[#out+1]=old[j]; out[#out+1]=old[j+1] end',
                  ' end',
                  ' entry[4][z]=out','end']
    target=stage/'FieldIndex.lua'
    target.write_text('\n'.join(lines)+'\n',encoding='utf-8')
    audit=dict(version=version,database=digest,mapped_mobs=len(points),links=len(samples),rare_ids=rares,
               object_ids=len(entries),material_links=len(yields),extra_chest_points=sum(map(len,extra.values())),
               source_position_flags=issues[:500],truncated=len(issues)>500)
    (stage/'FieldReview.json').write_text(json.dumps(audit,indent=2,allow_nan=False)+'\n',encoding='utf-8')
