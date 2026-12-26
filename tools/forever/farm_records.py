"""Shared WoW Forever farming filters. Coordinates in map percent."""
from collections import defaultdict
from contextlib import closing
import pathlib
import sqlite3


def connect(path):
    db = sqlite3.connect(pathlib.Path(path).resolve().as_uri() + '?mode=ro', uri=True)
    db.execute('PRAGMA trusted_schema=OFF')
    db.execute('PRAGMA query_only=ON')
    return closing(db)


def mobs(db):
    samples = {}
    for npc, item, profession, drops, opened, quantity in db.execute("""
        SELECT l.id,l.item,l.profession,l.drops,l.opened,l.quantity
        FROM loot l JOIN npcs n ON n.id=l.id JOIN items i ON i.id=l.item
        WHERE l.type='npc' AND l.profession IN (0,393) AND coalesce(n.roles,'')=''
          AND coalesce(i.class,-1)<>12 AND coalesce(i.bind,0)<>4
          AND coalesce(i.starts_quest,0)=0 AND l.id>0 AND l.item>0
          AND l.drops>0 AND l.opened>=l.drops AND l.quantity>=l.drops
    """):
        key = npc, item, profession
        if key in samples:
            raise ValueError('Duplicate loot sample for NPC/item/profession %r' % (key,))
        samples[key] = drops, opened, quantity
    eligible = {k[0] for k in samples}
    points = defaultdict(lambda: defaultdict(set))
    for npc, zone, x, y in db.execute("""
        SELECT id,zone,x,y FROM positions WHERE type='npc' AND zone>0
        AND x BETWEEN 0 AND 1 AND y BETWEEN 0 AND 1
    """):
        if npc in eligible:
            points[npc][zone].add((round(x*100,2), round(y*100,2)))
    return points, {k:v for k,v in samples.items() if k[0] in points}


def objects(db):
    kinds = {182:'herb', 186:'ore', 356:'fish', 0:'chest'}
    for i,en,fr,prof,zone,x,y in db.execute("""
        SELECT DISTINCT o.id,o.name_en,o.name_fr,l.profession,p.zone,p.x,p.y
        FROM objects o JOIN loot l ON l.id=o.id AND l.type='object'
        JOIN positions p ON p.id=o.id AND p.type='object'
        JOIN items it ON it.id=l.item AND coalesce(it.class,-1)<>12
          AND coalesce(it.bind,0)<>4 AND coalesce(it.starts_quest,0)=0
        WHERE (l.profession IN (182,186,356) OR (l.profession=0 AND o.name_en='Solid Chest'))
          AND o.id>0 AND o.id<>35591 AND p.zone>0
          AND p.x BETWEEN 0 AND 1 AND p.y BETWEEN 0 AND 1
          AND l.drops>0 AND l.opened>=l.drops AND l.quantity>=l.drops
    """):
        yield i, en, fr, kinds[prof], zone, round(x*100,2), round(y*100,2)


def lua_maps(maps):
    return '{' + ','.join('[%d]={%s}' % (zone, ','.join(
        str(v) for pair in sorted(coords) for v in pair))
        for zone, coords in sorted(maps.items())) + '}'


def emit(template, lines, output):
    header = pathlib.Path(__file__).with_name(template).read_text(encoding='utf-8').split('\nadd(',1)[0]
    pathlib.Path(output).write_text('\n'.join([header]+lines)+'\n',encoding='utf-8')
