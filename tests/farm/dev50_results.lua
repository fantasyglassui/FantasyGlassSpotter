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
cmd("coach results");clean(n)
assert(message("Switch results") and #list==0)
click("Decide");click("Results")
begin()
cmd("coach results");draw()
assert(message("Travelling"))
advance(25);enter()
advance(35);loot(8838,10);draw()
assert(message("1 of 2 targets"))
advance(270);loot(13464,10);draw()
local r=list[1]
assert(#list==1 and r.state=="done" and r.entry==25 and r.elapsed==330 and r.stay==600 and r.total==320)
click("Timing");assert(message("Reached entry in   0:25") and message("At farm   5:05"))
click("Timing")
assert(message("1 of 1 beat") and message("0:10 behind"))
loot(13464,5);advance(30);cmd("farm stop")
assert(#list==1 and r.elapsed==330)
begin();advance(45);enter();advance(1801);done()
assert(list[1].state=="done" and list[1].elapsed>list[1].left)
cmd("coach results");assert(message("1 of 2 beat") and message("1 met the deadline"))
begin();assert(n:UndoYieldSwitch());assert(list[1].state=="undo")
begin();n.db.settings.routeAutoAdvance=false;enter();done()
assert(n:UndoYieldSwitch() and list[1].state=="undo")
begin();loot(8838,2);assert(list[1].state=="away")
begin();n:RouteStep(1);assert(list[1].state=="skipped")
begin();enter();map=1435;loot(13464,1);assert(list[1].state=="away")
begin();enter();n:PauseFarmRoute();assert(list[1].state=="paused")
begin();enter();cmd("coach 30 gather 8838x12,13464x10");assert(list[1].state=="plan")
begin();enter();n.route.stops[1].x=.33;n:RefreshFarmGuidance();assert(list[1].state=="changed")
begin();enter();cmd("coach speed 60");n:CoachTick(s,true);assert(list[1].state=="speed")
begin();n:StopRoute();assert(list[1].state=="changed")
begin();enter();cmd("farm stop");assert(list[1].state=="ended")
begin();local top=list[1];cmd("record");cmd("record");assert(not s.switchTrial and list[1]==top)
-- Remote trip and partial starting progress. Extra units of an already
-- finished item do not affect an outstanding target.
begin();assert(n:UndoYieldSwitch())
loot(8838,10);cmd("coach trip 1435 1 500")
assert(n:ApplyYieldSwitch(byName("Marsh")))
assert(s.switchTrial.data.met==1)
loot(8838,1);advance(67);map,x,y=1435,.1,.2
n:CheckFarmArrival(map,x,y);advance(110);loot(13464,10)
assert(list[1].entry==67 and list[1].elapsed==177 and list[1].state=="done")
map=1425;cmd("coach trip 1435 0")
begin();enter();advance(80);done()
assert(#list==12 and list[1].state=="done")
cmd("coach results");click("Next");click("View");draw()
begin();advance(3);logout(n,emit)
local h=FantasyGlassSpotterFarmDB.results
assert(#h==12 and h[1].state=="reload" and h[1].elapsed==3 and h[2].state=="done")
h[3].entry=0/0;h[4].name="|Hbad";h[5].elapsed=-5;h[6].state="oops";h[7].at=time()+1000
n,cmd,emit,advance=boot("../")
local restored=n:FarmProfile().results
assert(#restored==7 and restored[2].state=="done" and restored[2].elapsed==80)
cmd("coach results");clean(n)
cmd("coach results clear");assert(#n:FarmProfile().results==7)
cmd("coach results clear confirm");assert(#n:FarmProfile().results==0)
logout(n,emit)
print("DEV20 switch forecasts, entry, deadlines, interruptions, undo, paging, privacy, retention and reload passed")
