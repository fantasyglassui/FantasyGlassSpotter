-- Use the full client harness, real v36 routes and synthetic loot events.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map,x,y=1425,.2,.2
local function pos() return map,x,y end
n.PlayerMapPos=pos
local function button(label,which)
 local found=0
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   found=found+1
   if found==(which or 1) then return b end
  end
 end
end
local function click(label,which)
 local b=assert(button(label,which),label)
 b.scripts.OnClick(b);clean(n)
end
local function loot(id,amount)
 assert(n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..amount.."."))
end
local function message(text)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(text,1,true) then return true end
 end
end
n.MapYards=function()return 4000,3000 end
local function draw()
 local f=FantasyGlassSpotterFarmDashboard
 f.scripts.OnUpdate(f,1)
 clean(n)
end
local p=n:FarmProfile()
n.db.settings.record=true
cmd("coach decide");clean(n)
assert(#n:YieldSwitchRows()==0 and button("Undo switch"))
cmd("coach 30 gather 8838x10,13464x10")
local function route(m,a,b)
 return {mapID=m,label="Test",kind="item",stops={{x=a,y=.2},{x=b,y=.2}}}
end
local function sample(d,a,b,c,h)
 local v={times={},at=time()}
 for i,num in ipairs({a,b,c}) do
  v.times[i]=600
  n:SaveLapYield({mode="Gather",counts={[8838]=num,[13464]=h or num}},v,600)
 end
 p.lapHistory[n.LapCircuitKey(d,0)]=v
end
local base=route(map,.2,.25)
local better=route(map,.35,.235)
local remote=route(1435,.1,.15)
local function save(d,name)
 assert(n:LoadRoute(d,true))
 assert(n:SaveFarmRoute(name))
end
save(better,"Orchard")
save(remote,"Marsh")
save(base,"Home")
cmd("farm start")
local s=n.farmSession
s.expense=470
local started=s.start
assert(#n:YieldSwitchRows()==0)
sample(base,1,1,1);sample(better,2,2,2);sample(remote,5,5,5)
p.cost=1000
local function byName(name)
 for _,r in ipairs(n:YieldSwitchRows()) do if r.name==name then return r end end
end
local function begin()
 map,x,y=1425,.2,.2
 cmd("farm stop")
 cmd("coach 30 gather 8838x10,13464x10")
 cmd("coach speed 0")
 assert(n:LoadSavedRoute("Home"))
 cmd("farm start")
 local b=n:YieldSwitchRows()[2]
 assert(b.name=="Orchard" and b.eligible)
 assert(n:ApplyYieldSwitch(b))
 s=n.farmSession
 assert(s.switchTrial and s.switchTrial.data.stay==600)
end
local function enter()
 x=.235
 n:CheckFarmArrival(map,x,y)
 assert(s.switchTrial and s.switchTrial.data.entry)
end
local function done()
 loot(8838,10);loot(13464,10)
 assert(not s.switchTrial)
end
local list=p.results
local function near(a,b)assert(math.abs(a-b)<.001,tostring(a).." vs "..tostring(b))end
local function home()
 map,x,y=1425,.2,.2
 cmd("farm stop")
 assert(n:LoadSavedRoute("Home"))
 cmd("farm start")
 return assert(byName("Orchard"))
end
local function run(travel,farm)
 begin()
 advance(travel);enter();advance(farm);done()
 assert(list[1].state=="done")
end
cmd("coach forecast");clean(n)
assert(p.switchBuffer and button("Disable buffer") and message("No completed switches"))
click("Results");click("Forecast");click("Refresh")
run(30,360);run(30,360)
assert(home().forecast.added==0)
run(20,300)
local row=home()
assert(row.forecast.farms==3 and row.forecast.trips==3)
near(row.forecast.trip,10);near(row.forecast.farm,60)
near(row.total,390);near(row.safe,210);near(row.room,1410);near(row.gain,210)
local accuracy=n:SwitchAccuracy()
assert(accuracy[1].n==3 and accuracy[1].late==2)
near(accuracy[1].error,70);near(accuracy[2].drift,10);near(accuracy[3].drift,60)
cmd("coach forecast");click("View",4);assert(message("Travel buffer   +0:10"))
click("Disable buffer");assert(not p.switchBuffer and button("Enable buffer"))
assert(not n:ApplyYieldSwitch(row));near(byName("Orchard").total,320)
click("Enable buffer");assert(p.switchBuffer)
click("Decide");click("View",1)
cmd("coach buffer off");draw();assert(byName("Orchard").forecast.added==0)
cmd("coach buffer on");draw()
-- The extra time must affect the decision, not just the text.
advance(1450)
assert(byName("Orchard").reason=="Over budget")
cmd("coach buffer off");assert(byName("Orchard").eligible);cmd("coach buffer on")
-- Repeated adjusted runs must compare against the original estimates.
for i=1,5 do run(30,360);near(list[1].total,390);near(list[1].travel,30) end
row=home()
near(row.forecast.added,70)
assert(row.forecast.farms==5 and row.forecast.trips==5)
near(list[1].sample.trip,20);near(list[1].sample.farm,300)
-- Travel and farming can qualify independently.
local key=row.q.key
row.q.key=key.."000001000001";assert(n:SwitchForecast(row).added==0)
row.q.key=key;row.entry=1;assert(n:SwitchForecast(row).added==0)
row.entry=2;row.ctx.map=1435;near(n:SwitchForecast(row).added,60)
row.ctx.map=1425;row.basis="Entered";near(n:SwitchForecast(row).added,60)
row.basis="Direct";row.q.items[1].need=2;near(n:SwitchForecast(row).added,10)
row.q.items[1].need=10;row.travel=80;near(n:SwitchForecast(row).added,60)
row.travel=20;row.q.eta=600;near(n:SwitchForecast(row).added,10)
row.q.eta=300
-- Check five-row window, capped medians, late thresholds and unrelated runs.
local saved=p.results
p.results={saved[1],saved[2],saved[3]}
local function change(d,trip,farm) d.entry=trip;d.elapsed=trip+farm end
change(saved[1],180,1500);change(saved[2],20,300);change(saved[3],20,300)
assert(n:SwitchForecast(row).added==0)
change(saved[2],180,1500);near(n:SwitchForecast(row).added,160)
change(saved[1],29,329);change(saved[2],29,329);assert(n:SwitchForecast(row).added==0)
local t=saved[1].at
saved[1].at=time()-2592001;assert(n:SwitchForecast(row).farms==2)
saved[1].at=t;saved[1].state="undo";assert(n:SwitchForecast(row).trips==2)
saved[1].state="done";saved[1].sample=nil
assert(n:SwitchForecast(row).farms==2 and n:SwitchAccuracy()[1].n==3)
p.results=saved
-- Persist the opt-out, retain legacy results and reject bad evidence on reload.
cmd("coach buffer off");cmd("farm stop")
logout(n,emit)
local old=FantasyGlassSpotterFarmDB.results
old[2].sample.farm=0/0
old[3].sample.needs[8838]=-1
old[4].sample.entry=999
old[5].sample.key="1425/0/999999"..string.rep("0",18)
n,cmd,emit,advance,_,frames=boot("../")
n.PlayerMapPos=pos;n.MapYards=function()return 4000,3000 end
p=n:FarmProfile()
assert(not p.switchBuffer and #p.results==8)
for i=1,5 do assert(p.results[i].sample==nil) end
assert(n:SwitchAccuracy()[1].n==8)
cmd("coach buffer on")
local after=home()
assert(after.forecast.farms==3);near(after.forecast.added,70)
cmd("coach results clear confirm")
assert(not n:ApplyYieldSwitch(after))
assert(byName("Orchard").forecast.added==0)
clean(n);logout(n,emit)
print("DEV21 median errors, separate buffers, deadlines, caps, sample isolation, stale clicks, settings and reload passed")
