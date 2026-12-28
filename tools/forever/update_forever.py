"""Stage NPC/loot/gathering/container updates from an explicitly supplied Forever pack.
Review staged files before installation.
"""
from contextlib import closing
from field_index import generate
from merge_forever import merge_directory, validate_generated, NAMES
import re, hashlib, os, shutil, argparse, pathlib, sqlite3, subprocess, sys, tempfile, zipfile
p=argparse.ArgumentParser(description=__doc__); p.add_argument('pack',type=pathlib.Path); p.add_argument('output',type=pathlib.Path); p.add_argument("--additive",action="store_true",help="Preserve bundled records in staged output")
p.add_argument('--require-version',type=int,help='Require this pack version in the publisher metadata')
p.add_argument('--require-sha256',help='Require this SHA-256 of the uncompressed database')
a=p.parse_args()
root=pathlib.Path(__file__).resolve().parent
if a.output.resolve()==root: raise ValueError("Output must be a separate staging directory")
with tempfile.TemporaryDirectory() as tmp:
 db=pathlib.Path(tmp)/'wowforever.sqlite'
 with zipfile.ZipFile(a.pack) as z:
  if len(z.infolist())>10000: raise ValueError("Too many archive members")
  for name,limit in [('LICENSE.txt',1000000),('README.md',1000000),('wowforever.sqlite',128*1024*1024)]:
   if sum(i.filename==name for i in z.infolist())!=1: raise ValueError("Missing or duplicate archive member: "+name)
   if z.getinfo(name).file_size>limit: raise ValueError('Oversized archive member: '+name)
  license=z.read('LICENSE.txt').decode('utf-8'); readme=z.read('README.md').decode('utf-8')
  if 'forever' not in readme.lower(): raise ValueError('Not a recognized Forever pack')
  info=[i for i in z.infolist() if i.filename=='AGENTS.md']
  if len(info)>1 or (info and info[0].file_size>1000000): raise ValueError('Invalid pack metadata')
  version='unknown'
  if len(info)==1 and info[0].file_size<=1000000:
   match=re.search(rb'^Pack version ([0-9]{1,9}) of (\d{4}-\d{2}-\d{2}),',z.read(info[0]),re.M)
   if match: version=match.group(1).decode('ascii')
  if a.require_version is not None and str(a.require_version)!=version:
   raise ValueError('Wrong or unknown pack version: '+version)
  raw=z.read('wowforever.sqlite')
  digest=hashlib.sha256(raw).hexdigest()
  if a.require_sha256 and digest!=a.require_sha256.lower():
   raise ValueError('Database SHA-256 mismatch')
  db.write_bytes(raw)
  del raw
 with closing(sqlite3.connect(db.as_uri()+"?mode=ro",uri=True)) as c:
  c.execute("PRAGMA trusted_schema=OFF")
  if c.execute('pragma quick_check').fetchone()[0]!='ok': raise ValueError('Invalid SQLite database')
 for script,out in [('import_npcs.py','ForeverCommunity.lua'),('import_forever.py','ForeverGathering.lua'),('import_containers.py','ForeverContainers.lua')]:
  subprocess.run([sys.executable,str(root/script),str(db),str(pathlib.Path(tmp)/out)],check=True,timeout=120)
 a.output.parent.mkdir(parents=True,exist_ok=True)
 if a.output.exists(): raise ValueError("Use a new staging directory")
 stage=pathlib.Path(tempfile.mkdtemp(prefix=".fgs-",dir=a.output.parent))
 try:
  for name in ['ForeverCommunity.lua','ForeverGathering.lua','ForeverContainers.lua']:
   (stage/name).write_bytes((pathlib.Path(tmp)/name).read_bytes())
  for name in NAMES: validate_generated((root/name).read_text(encoding='utf-8'),(stage/name).read_text(encoding='utf-8'),name)
  generate(db,stage,version,digest)
  if a.additive: merge_directory(root,stage)
  # Stamp each validated projection independently to detect partial addon merges.
  for name in NAMES:
   file=stage/name
   body=file.read_text(encoding='utf-8')
   key='ns.'+name[:-4]+'Digest'
   body=re.sub(r'^'+re.escape(key)+r'="[0-9a-f]{64}"\n','',body,flags=re.M)
   guard='if not ns then return end\n'
   if guard not in body: raise ValueError("Missing template guard")
   stamp=key+'="'+digest+'"\n'
   file.write_text(body.replace(guard,guard+stamp,1),encoding='utf-8')
  review=stage/'FieldReview.json' 
  import json
  report=json.loads(review.read_text(encoding='utf-8'))
  report['additive']=a.additive
  report['staged_sha256']={f.name:hashlib.sha256(f.read_bytes()).hexdigest() for f in sorted(stage.glob('*.lua'))}
  report['changed_files']=[k for k,v in report['staged_sha256'].items()
   if not (root/k).exists() or hashlib.sha256((root/k).read_bytes()).hexdigest()!=v]
  review.write_text(json.dumps(report,indent=2)+'\n',encoding='utf-8')
  (stage/'SourceLicense.txt').write_text(license,encoding='utf-8')
  (stage/'SourcePack.txt').write_text(a.pack.name+'\nVersion '+version+'\nDatabase SHA-256 '+digest+'\nReview attribution and generated files before replacing bundled data.\n',encoding='utf-8')
 
  os.replace(stage,a.output)
 finally:
  if stage.exists(): shutil.rmtree(stage)

