"""Reproducible local mock client benchmark. Use only trusted addon trees."""
from pathlib import Path
import argparse, importlib, os, time, statistics

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("vm",choices=("51","54"))
parser.add_argument("addons",nargs="*",type=Path,help="FantasyGlassSpotter directories to compare")
args=parser.parse_args()
vm=importlib.import_module("lupa.lua"+args.vm).LuaRuntime
folders=[p.resolve() for p in args.addons] or [Path(__file__).resolve().parents[1]]
for folder in folders:
 if not (folder/"FantasyGlassSpotter.toc").is_file() or not (folder/"tests/client.lua").is_file():
  raise SystemExit("Missing merged addon or developer harness in "+str(folder))
 os.chdir(folder)
 build=folder
 for command in ('live','settings','plan','review','group','tools','coach samples','nearest'):
  m=[]
  for run in range(3):
   L=vm()
   L.execute('table.unpack=table.unpack or unpack;unpack=unpack or table.unpack')
   L.globals().command=command
   task,n=L.execute("""
local boot=assert(loadfile("tests/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
assert(n:EnsureData())
local start=#frames
if command=="nearest" then
 local points={}
 for i=1,25000 do points[i]={x=.43+(i*37%701)/1900,y=.26+(i*19%431)/1100} end
 n.FarmMobPoints=function()return points end
 local buffer={}
 n:NearbyFarmMobs(1,1429,.1,.3,.01,.012,true,5200,3400,buffer)
 return function()
  local total=0
  for i=1,180 do
   local _,p=n:NearbyFarmMobs(1,1429,.1+i*.0005,.3+i*.0007,.01,.012,true,5200,3400,buffer)
   total=total+p.x+p.y
  end
  return total
 end,function()return #frames-start end
end
return function()cmd(command);assert(#n.errorLog==0);return "ok" end,function()return #frames-start end
""")
   t=time.perf_counter();x=task();m.append(1000*(time.perf_counter()-t));count=n()
   del task,n,L
  print(build,command,count,'new UI objects',round(statistics.median(m),2),'ms median',x,flush=True)
