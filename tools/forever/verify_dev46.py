"""Offline 3.1 DEV05 release checks. Run with the original WoW Forever v36 ZIP."""
import ast
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys
import tempfile
import warnings
import zipfile
from verify_v36 import HASH, verify

root=Path(__file__).resolve().parent

def audit():
    for folder in [root, root.parent/'FantasyGlassSpotter']:
        lines=(folder/(folder.name+'.toc')).read_text(encoding='utf-8').splitlines()
        files=[line.strip().replace(chr(92),'/') for line in lines if line.strip() and not line.startswith('#')]
        assert len(set(files))==len(files)
        for f in files:
            assert (folder/f).is_file() and '..' not in f and 'tests/' not in f
            code=(folder/f).read_text(encoding='utf-8')
            assert not re.search(r'\b(?:loadstring|dofile|RunScript|os\.execute|io\.popen)\s*\(',code), f
    for f in root.glob('*.py'):
        ast.parse(f.read_text(encoding='utf-8'))
    print('Both manifests and offline scripts checked')

def check(pack):
    verify(pack)
    with tempfile.TemporaryDirectory() as tmp:
        tmp=Path(tmp)
        def stage(source,target,*args):
            return subprocess.run([sys.executable,str(root/'update_forever.py'),str(source),str(target),*args],
                                  capture_output=True,timeout=120)
        good=tmp/'valid'
        assert stage(pack,good,'--require-sha256',HASH,'--require-version','36').returncode==0
        report=json.loads((good/'FieldReview.json').read_text(encoding='utf-8'))
        assert report['object_ids']==52 and report['extra_chest_points']==26 and len(report['rare_ids'])==26 and report["material_links"]==44
        assert not report['source_position_flags'] and not report['truncated']
        for name,digest in report['staged_sha256'].items():
            assert digest==hashlib.sha256((good/name).read_bytes()).hexdigest()
        assert stage(pack,good).returncode!=0
        for flag,arg in [('--require-sha256','0'*64),('--require-version','33')]:
            assert stage(pack,tmp/'bad',flag,arg).returncode!=0 and not (tmp/'bad').exists()
        for duplicate in ('AGENTS.md','README.md','wowforever.sqlite'):
            with warnings.catch_warnings(), zipfile.ZipFile(tmp/'dup.zip','w') as z:
                warnings.simplefilter('ignore',UserWarning)
                for name in ('LICENSE.txt','README.md','wowforever.sqlite','AGENTS.md',duplicate):
                    z.writestr(name,b'Forever')
            res=stage(tmp/'dup.zip',tmp/'bad')
            assert res.returncode and not (tmp/'bad').exists() and (b'duplicate' in res.stderr or b'metadata' in res.stderr)
    print('3.1 DEV05 independent staging, checksums, version mismatch, duplicate metadata, overwrite guard and field index passed')

if __name__=='__main__':
    if not __debug__:
        raise RuntimeError('Run without -O')
    audit()
    check(Path(sys.argv[1]).resolve())
