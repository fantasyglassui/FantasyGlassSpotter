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
cmd("coach samples");draw()
assert(message("Complete a switch") and not button("Use farm").enabled)
local afk,dead=false,false
UnitIsAFK=function(unit) assert(unit=="player");return afk end
UnitIsDeadOrGhost=function(unit) assert(unit=="player");return dead end
local function mark(value)
 afk=value
 emit("PLAYER_FLAGS_CHANGED","player")
end
run(30,360);run(30,360)
begin()
afk=true;emit("PLAYER_FLAGS_CHANGED","party1")
assert(not s.switchTrial.data.tripBreak)
mark(true);advance(30);mark(false);enter();advance(360);done()
local d=list[1]
assert(d.tripBreak=="afk" and not d.farmBreak and d.elapsed==390 and d.entry==30)
assert(s.loot[8838]==10 and s.loot[13464]==10 and n.CoachElapsed(s)==390)
local r=home()
assert(r.forecast.farms==3 and r.forecast.trips==2)
near(r.forecast.added,60)
local report=n:SwitchAccuracy()
assert(report[1].n==2 and report[2].n==2 and report[3].n==3 and report[1].skipped==1)
cmd("coach results");assert(message("3 of 3 beat"))
click("Samples");assert(message("Excluded  /  AFK") and message("Farm only"))
click("Use travel");assert(n:SampleAllowed(d) and d.useTrip==true)
near(byName("Orchard").forecast.added,70)
assert(not n:ApplyYieldSwitch(r))
click("Skip farm");assert(not d.useFarm and n:SampleAllowed(d,"trip"))
near(byName("Orchard").forecast.added,10)
click("Auto");assert(d.useFarm==nil and d.useTrip==nil and not n:SampleAllowed(d))
assert(not n:SetSampleUse({state="done"},"auto") and not n:SetSampleUse(d,"bad"))
-- A post-arrival interruption leaves the trip usable.
begin();advance(30);enter();dead=true;emit("PLAYER_DEAD");advance(300)
dead=false;emit("PLAYER_ALIVE");advance(60);done()
assert(list[1].farmBreak=="death" and n:SampleAllowed(list[1],"trip") and not n:SampleAllowed(list[1],"farm"))
r=home();assert(r.forecast.farms==3 and r.forecast.trips==3)
-- Staying still is not an AFK signal. A late event must work without status APIs.
begin();advance(30);enter()
for i=1,90 do advance(5);n:CoachTick(s,true) end
done();assert(n:SampleAllowed(list[1]))
begin();UnitIsDeadOrGhost=nil;emit("PLAYER_DEAD");mark(true)
advance(15);mark(false);advance(15);enter();advance(360);done()
assert(list[1].tripBreak=="both" and n:SampleAllowed(list[1],"farm"))
-- Check poll fallback, API failures, discarded lap, live trip and interrupted leg.
UnitIsAFK=function()error("unavailable")end
assert(not n:FarmBreakReason())
UnitIsAFK=function()return true end
issecretvalue=function(v)return v==true end
assert(not n:FarmBreakReason())
issecretvalue=nil
UnitIsAFK=function()return afk end
begin();assert(n:StartLapClock())
local hist=n:FarmProfile().lapHistory[s.switchTrial.key]
local first=hist.times[1]
n.route.travelSample={};s.coachTrip={interrupted=false}
afk=true;n:CoachTick(s,true)
assert(not n.lapClock and not n.route.travelSample and s.coachTrip.interrupted)
assert(first==hist.times[1] and not n:StartLapClock())
s.coachTrip=nil;assert(not n:StartLapClock())
advance(30);mark(false);enter();advance(50);mark(true);advance(310);mark(false);done()
assert(list[1].tripBreak=="afk" and list[1].farmBreak=="afk")
-- Row selection on second page, undo and retention.
for i=1,6 do run(30,360) end
assert(#list==12)
cmd("coach samples");click("Next");click("View",2);click("Skip farm")
assert(list[11].useFarm==false)
click("Auto");assert(list[11].useFarm==nil)
cmd("coach results");click("Samples",7)
assert(button("Use travel") and button("Use farm"))
click("Use farm");assert(list[7].useFarm==true)
local removed=list[12]
begin();assert(n:UndoYieldSwitch())
assert(not n:SetSampleUse(removed,"farm") and not n:SetSampleUse(list[1],"trip"))
local keep=list[8];assert(keep.useFarm)
assert(n:SetSampleUse(list[2],"trip"))
cmd("farm stop");logout(n,emit)
local old=FantasyGlassSpotterFarmDB.results
old[3].useFarm="false";old[3].tripBreak="invalid";old[4].useTrip={};old[4].farmBreak=123
n,cmd,emit,advance,_,frames=boot("../")
list=n:FarmProfile().results
assert(list[8].useFarm==true and list[8].tripBreak=="afk" and list[8].farmBreak=="afk")
assert(not n:SampleAllowed(list[8],"trip") and n:SampleAllowed(list[8],"farm"))
assert(list[2].useTrip==false and list[3].useFarm==nil and list[3].tripBreak==nil and list[4].useTrip==nil and list[4].farmBreak==nil)
cmd("coach samples");local prior=list[2]
cmd("coach results clear confirm");click("Use travel");draw()
assert(prior.useTrip==false and #n:FarmProfile().results==0)
clean(n);logout(n,emit)
print("DEV22 AFK, death, separate phase filtering, manual controls, timer, selection, retention and reload passed")
