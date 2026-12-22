"""Verify the pinned DEV37 farming projection against the actual v33 ZIP."""
from pathlib import Path
import re
import sqlite3
import subprocess
import sys
import tempfile
import zipfile
from merge_forever import NAMES,parse_maps
from compare_forever import snapshot

ROOT=Path(__file__).resolve().parent
HASH='68a7ce0b0e87f2d8d423d56847f635d1b77894d160d608e6c9a9a2aa36936e9d'


def verify(pack):
    if not __debug__:
        raise RuntimeError('Run without -O so verification assertions are enabled')
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        for mode in ([],['--additive']):
            stage=tmp/('additive' if mode else 'clean')
            subprocess.run([sys.executable,str(ROOT/'update_forever.py'),str(pack),str(stage),
                            '--require-version','33','--require-sha256',HASH]+mode,check=True)
            for file in (*NAMES, "FieldIndex.lua"):
                assert (stage/file).read_text(encoding='utf-8')==(ROOT/file).read_text(encoding='utf-8'),file
        with zipfile.ZipFile(pack) as z:
            path=tmp/'v33.sqlite'
            path.write_bytes(z.read('wowforever.sqlite'))
        db=sqlite3.connect(path.as_uri()+'?mode=ro',uri=True)
        try:
            db.execute('PRAGMA trusted_schema=OFF')
            expected={(n,i,p):(d,o,q) for n,i,p,d,o,q in db.execute("""
                SELECT a.id,a.item,a.profession,a.drops,a.opened,a.quantity
                FROM loot a JOIN npcs b ON a.id=b.id JOIN items c ON a.item=c.id
                WHERE a.type='npc' AND a.profession IN (0,393)
                AND (b.roles IS NULL OR b.roles='')
                AND (c.class IS NULL OR c.class!=12) AND (c.bind IS NULL OR c.bind!=4)
                AND (c.starts_quest IS NULL OR c.starts_quest=0)
                AND a.drops BETWEEN 1 AND a.opened AND a.quantity>=a.drops
                AND EXISTS (SELECT 1 FROM positions pos WHERE pos.id=a.id AND pos.type='npc'
                AND pos.zone>0 AND pos.x BETWEEN 0 AND 1 AND pos.y BETWEEN 0 AND 1)
            """)}
        finally:
            db.close()
        text=(ROOT/NAMES[0]).read_text(encoding='utf-8')
        values=re.findall(r'ns\.forever(Loot|Skinning)\[(\d+)\]\[(\d+)\]=\{([0-9,]+)\}',text)
        actual={(int(n),int(i),393 if t=='Skinning' else 0):tuple(map(int,v.split(','))) for t,i,n,v in values}
        assert actual==expected and len(actual)==len(values)==4676
        links=[(int(n),int(i),0) for i,n in re.findall(r'^link\((\d+),(\d+)\)$',text,re.M)]
        assert len(links)==4167 and set(links)=={k for k in expected if k[2]==0}
        digest,groups,_=snapshot(pack)
        assert digest==HASH and len(groups["extra_chest"])==26
        for file,kinds in [(NAMES[0],['spawn_points']),(NAMES[1],['ore','herb','fish'])]:
            data=(ROOT/file).read_text(encoding='utf-8')
            for kind in kinds:
                records={(int(i),z,x,y) for i,rest in re.findall(r'^add\((\d+),(.+)',data,re.M)
                         if kind=='spawn_points' or ',"'+kind+'",{' in rest
                         for z,pts in parse_maps(rest).items() for x,y in pts}
                assert records==groups[kind],kind
        chest=(ROOT/NAMES[2]).read_text(encoding='utf-8')
        maps=parse_maps(next(l for l in chest.splitlines() if l.startswith('local maps=')))
        assert {(z,x,y) for z,ps in maps.items() for x,y in ps}=={p[1:] for p in groups['chest']}
    print('DEV37 v33 checks passed for all samples, links, positions and repeat staging.')


if __name__=='__main__':
    verify(Path(sys.argv[1]).resolve())
