"""Build only named, observed Solid Chests."""
import collections
import pathlib
import sys
from farm_records import connect, objects, lua_maps

rows = collections.defaultdict(set)
with connect(sys.argv[1]) as db:
    for i,en,fr,kind,z,x,y in objects(db):
        if kind=='chest':
            rows[z].add((x,y))
template = pathlib.Path(__file__).with_name('ForeverContainers.lua').read_text(encoding='utf-8')
lines = ['local maps='+lua_maps(rows) if line.startswith('local maps=') else line
         for line in template.split('\n-- additive pack ',1)[0].splitlines()]
pathlib.Path(sys.argv[2]).write_text('\n'.join(lines)+'\n',encoding='utf-8')
print(sum(map(len,rows.values())),'native chest observations')
