"""Build additive Lua overlays from trusted output of the bundled importers."""
import pathlib, re, hashlib
NAMES=('ForeverCommunity.lua','ForeverGathering.lua','ForeverContainers.lua')
UNION='''local function union(old,new)
 old=old or {}
 for z,flat in pairs(new) do
  local dst=old[z] or {}; old[z]=dst
  for j=1,#flat,2 do
   local found=false
   for k=1,#dst,2 do if dst[k]==flat[j] and dst[k+1]==flat[j+1] then found=true; break end end
   if not found then dst[#dst+1]=flat[j]; dst[#dst+1]=flat[j+1] end
  end
 end
 return old
end
'''
# Validate data records before applying transformations. No arbitrary Lua expressions.
STR=r'"(?:[^"\\\x00-\x1f]|\\["\\/bfnrt])*"'
NUM=r'\d+(?:\.\d+)?'
MAP=r'\{(?:\[\d+\]=\{'+NUM+r'(?:,'+NUM+r')*\})(?:,\[\d+\]=\{'+NUM+r'(?:,'+NUM+r')*\})*\}'
NPC=re.compile(r'add\(\d+,'+STR+r',\d+,\d+,[0-4],'+MAP+r'\)')
NODE=re.compile(r'add\(\d+,'+STR+r',"(?:herb|ore|fish)",'+MAP+r'\)')
LOOT=re.compile(r'ns\.(foreverLoot|foreverSkinning)\[(\d+)\]=ns\.\1\[\2\] or \{\}; ns\.\1\[\2\]\[\d+\]=\{\d+,\d+,\d+\}')
ITEM=re.compile(r'link\((\d+),(\d+)\)')
def parse_maps(record):
 """Decode the restricted map grammar into numeric coordinate pairs."""
 result={}
 for zone, values in re.findall(r'\[(\d+)\]=\{([^}]+)\}',record):
  zone=int(zone); coords=[float(v) for v in values.split(',')]
  if not 0<zone<2**31 or zone in result or len(coords)%2 or any(not 0<=v<=100 for v in coords):
   raise ValueError('Invalid map coordinates')
  result[zone]=list(zip(coords[::2],coords[1::2]))
 if not result: raise ValueError('Empty map')
 return result

def validate_generated(old,new,name):
 if len(new)>16*1024*1024: raise ValueError('Generated data too large')
 if name=='ForeverContainers.lua':
  a=old.split('\n-- additive pack ',1)[0].rstrip().splitlines(); b=new.splitlines()
  if len(a)!=len(b) or any(x!=y for x,y in zip(a,b) if not y.startswith('local maps=')) or sum(y.startswith('local maps=') for y in b)!=1: raise ValueError('Unexpected container template')
  records=[y[11:] for y in b if y.startswith('local maps=')]
  if not all(re.fullmatch(MAP,r) for r in records): raise ValueError('Invalid container map')
  for r in records: parse_maps(r)
  return
 header,sep,body=new.partition('\nadd(')
 if not sep or header!=old.partition('\nadd(')[0]: raise ValueError('Unexpected generated header')
 patterns=(NPC,LOOT,ITEM) if name=='ForeverCommunity.lua' else (NODE,re.compile(r'ns\.foreverItemNames=\{\}'),re.compile(r'ns\.foreverItemNames\[\d+\]='+STR))
 for line in ('add('+body).splitlines():
  if not any(p.fullmatch(line) for p in patterns): raise ValueError('Unexpected generated record: '+line[:100])
  if line.startswith('add('): parse_maps(line[line.index(',{')+1:])
def map_literal(maps):
 return '{'+','.join('[%d]={%s}'%(z,','.join(str(v) for pair in pairs for v in pair)) for z,pairs in sorted(maps.items()))+'}'

def merge(old,new,name=None):
 if name is None:
  name='ForeverContainers.lua' if 'local maps=' in new else ('ForeverCommunity.lua' if 'ns.foreverSpawns=' in new else 'ForeverGathering.lua')
 validate_generated(old,new,name)
 marker='-- additive pack '+hashlib.sha256(new.encode()).hexdigest()
 if marker in old or old==new: return old
 lines=['local ns=FantasyGlassSpotter','if not ns then return end']
 if name=='ForeverContainers.lua':
  maps=parse_maps(next(x[11:] for x in new.splitlines() if x.startswith('local maps=')))
  lines+=['local name="Solid Chest"','local d=ns.nodes[name] or {"chest",0,0,{}}; ns.nodes[name]=d','local maps='+map_literal(maps),'ns.foreverNodes=ns.foreverNodes or {}; ns.foreverNodes[name]=union(ns.foreverNodes[name],maps)','d[4]=union(d[4],maps)']
 else:
  npc=name=='ForeverCommunity.lua'
  if npc:
   lines+=['ns.foreverSpawns=ns.foreverSpawns or {}; ns.foreverLoot=ns.foreverLoot or {}; ns.foreverSkinning=ns.foreverSkinning or {}','local function add(i,name,lo,hi,rank,maps) local b=ns.bundled[i] or {name,lo,hi,rank,nil,nil,{}}; ns.bundled[i]=b; ns.foreverSpawns[i]=union(ns.foreverSpawns[i],maps); b[7]=union(b[7],maps) end']
  else:
   lines+=['ns.foreverNodes=ns.foreverNodes or {}; ns.foreverItemNames=ns.foreverItemNames or {}','local function add(id,name,kind,maps) local d=ns.nodes[name]; if d and d[1]~=kind then name=name.." #"..id; d=ns.nodes[name] end; d=d or {kind,0,0,{}}; ns.nodes[name]=d; ns.foreverNodes[name]=union(ns.foreverNodes[name],maps); d[4]=union(d[4],maps) end']
  for line in ('add('+new.partition('\nadd(')[2]).splitlines():
   if line.startswith('add('):
    m=re.fullmatch(r'add\((\d+),('+STR+r'),(.+),(\{.*\})\)',line)
    if not m: raise ValueError('Invalid add record')
    i,label,meta,maps=m.groups()
    lines.append('add('+str(int(i))+','+label+','+meta+','+map_literal(parse_maps(maps))+')')
   elif LOOT.fullmatch(line):
    m=re.fullmatch(r'ns\.(foreverLoot|foreverSkinning)\[(\d+)\]=.*; ns\.\1\[\2\]\[(\d+)\]=\{(\d+),(\d+),(\d+)\}',line)
    table,item,npcid,*values=m.groups(); key=f'ns.{table}[{int(item)}]'; slot=f'{key}[{int(npcid)}]'
    lines.append(f'{key}={key} or {{}}; {slot}={slot} or {{'+','.join(str(int(v)) for v in values)+'}')
   elif ITEM.fullmatch(line):
    item,npcid=map(int,ITEM.fullmatch(line).groups())
    lines.append(f'link({item},{npcid})')
   elif line!='ns.foreverItemNames={}':
    m=re.fullmatch(r'ns\.foreverItemNames\[(\d+)\]=('+STR+r')',line); i,label=m.groups(); key=f'ns.foreverItemNames[{int(i)}]'; lines.append(f'{key}={key} or {label}')
 return old+'\n'+marker+'\ndo\n'+UNION+'\n'.join(lines)+'\nend\n'
def merge_directory(baseline,stage):
 for name in NAMES:
  p=stage/name; old=(baseline/name).read_text(encoding='utf-8'); new=p.read_text(encoding='utf-8'); validate_generated(old,new,name); p.write_text(merge(old,new,name),encoding='utf-8')
