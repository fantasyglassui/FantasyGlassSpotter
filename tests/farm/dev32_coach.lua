-- DEV02 real TOCs and v33 data. All events and positions are simulated.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
local map,x,y=1424,.4,.5
local function pos() return map,x,y end
n.PlayerMapPos=pos
local function press(k) click(k);clean(n) end
local function ticks(nTicks)
 for i=1,nTicks do advance(5);n:CoachTick(n.farmSession) end
end
local function loot(id,qty)
 if qty>0 then emit("CHAT_MSG_LOOT","You receive |Hitem:"..id.."|h[Material]|hx"..qty..".") end
end
local function run(minutes,linen,wool)
 for i=1,minutes do
  ticks(6);loot(2589,linen);loot(2592,wool);ticks(6)
 end
end
local function pick(key)
 local rows,stat=n:CoachCompare()
 for _,row in ipairs(rows) do if row.key==key then return row,stat end end
 error("missing row "..key)
end
cmd("coach 45 2589x1000,2592x100")
local c=n:FarmProfile().coach
local rows=n:CoachCompare()
local home,alt,foreign,combined
for _,r in ipairs(rows) do
 assert(not r.forecast)
 if r.map==map and r.npc and r.coverage==2 then
  if not home then home=r elseif not alt then alt=r end
 elseif r.map==map and #r.npcs>1 then combined=r
 elseif r.map==1442 and r.coverage==2 then foreign=r end
end
assert(home and alt and foreign and combined)
-- All plans can be previewed without an active session or automatic switch.
press("Items");press("Items")
assert(n:CoachSwitch(alt.key))
cmd("farm start");run(10,10,5);cmd("farm stop")
assert(c.records[alt.key].counts[2592]==50 and c.records[alt.key].timed==600)
assert(n:CoachSwitch(home.key))
cmd("farm start");run(10,8,4);cmd("farm stop")
cmd("farm start");run(5,1,1)
local target,stat=pick(alt.key)
assert(stat.slow and stat.suggest and stat.suggest.key==alt.key and stat.points>5)
local f=target.forecast
assert(f.byItem[2592]==95 and f.byItem[2589]<995 and f.score<=100)
assert(math.abs(f.score-50*(f.byItem[2592]/95+f.byItem[2589]/995))<.001)
assert(target.eta and n.route.npc==home.npc)
-- A high volume of one item cannot hide abandoning a productive target.
local old=c.records[alt.key]
old.counts[2592]=0;old.counts[2589]=150
target,stat=pick(alt.key);assert(target.forecast.loses and not stat.suggest)
old.counts[2592]=50;old.counts[2589]=100
old.timed=599;target,stat=pick(alt.key);assert(not stat.suggest)
old.timed=600
-- Disabling recording hides personal projections.
n.db.settings.record=false
target,stat=pick(alt.key);assert(not target.forecast and not stat.suggest)
n.db.settings.record=true
cmd("coach stay");target,stat=pick(alt.key);assert(stat.muted and not stat.suggest)
cmd("farm stop")
-- Named and reload routes carry their basket provenance locally.
assert(n:CoachSwitch(combined.key));assert(n:SaveRoute("Basket"))
assert(n:LoadFarmRoute("basket") and n.route.coachPlan==c.key and n.route.coachSource==combined.source)
assert(n:LoadSavedRoute("Basket") and n.route.coachPlan==c.key)
cmd("farm start");run(2,3,2)
assert(n.farmSession.coach and n.farmSession.coach.key==combined.key)
local _,_,_,before=n:CoachProgress()
local stop=n.route.idx
logout(n,emit)
advance(900)
n,cmd,emit,advance,click,frames=boot("../");n.PlayerMapPos=pos
c=n:FarmProfile().coach
assert(not n.farmSession and not n.route and c.checkpoint and c.checkpoint.have[2589]==6)
assert(c.records[alt.key].timed==600 and c.records[alt.key].counts[2592]==50)
cmd("coach");clean(n)
-- Select the Coach button, not the hidden Routes button in the mock.
local function coachButton(label)
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   b.scripts.OnClick(b);clean(n);return
  end
 end
 error("Missing visible action "..label)
end
coachButton("Resume");assert(not n.farmSession)
coachButton("Resume")
assert(n.route.idx==stop and n.route.coachSource==combined.source and not c.checkpoint)
assert(n.farmSession and not next(n.farmSession.loot) and n.farmSession.personalKills==0)
assert(not n:CoachResume() and select(4,n:CoachProgress())==before)
assert(n.CoachHave(n.farmSession,2589)==6 and n:FarmSummary(n.farmSession).loot==0)
run(1,1,2)
assert(n.CoachHave(n.farmSession,2592)==6 and n.farmSession.loot[2592]==2)
logout(n,emit)
n,cmd,emit,advance,click,frames=boot("../");n.PlayerMapPos=pos
cmd("coach resume");clean(n)
assert(n.CoachHave(n.farmSession,2592)==6 and select(4,n:CoachProgress())==before-60)
cmd("farm stop")
c=n:FarmProfile().coach
assert(not c.checkpoint)
-- Cross-zone samples are directional. Zone entry alone is not arrival.
local function journey(sec)
 map,x,y=1424,.4,.5
 assert(n:CoachSwitch(foreign.key))
 cmd("farm start")
 assert(n.farmSession.coachTrip and not n.farmSession.coach)
 ticks(sec/5-2)
 map,x,y=foreign.map,0,0
 ticks(1);assert(n.farmSession.coachTrip and not n.farmSession.coach)
 x,y=n.route.stops[1].x,n.route.stops[1].y
 ticks(1)
 assert(not n.farmSession.coachTrip and n.farmSession.coach and n.farmSession.coach.secs==0)
 cmd("farm stop")
 map,x,y=1424,.4,.5
 n:StopRoute()
end
journey(60);journey(65)
assert(not pick(foreign.key).travel)
journey(55)
target=pick(foreign.key)
assert(target.travel==60 and target.tripType=="3 trips")
n:FarmProfile().mounted=true;assert(not pick(foreign.key).travel);n:FarmProfile().mounted=false
assert(not n:SetCoachTrip(map,2,1))
assert(not n:SetCoachTrip(foreign.map,0/0,1))
assert(not n:SetCoachTrip(foreign.map,1,-1))
assert(not n:SetCoachTrip(foreign.map,1,10,map+1))
cmd("coach trip 1442 2.5 750")
target=pick(foreign.key)
assert(target.travel==150 and target.cost==750 and target.tripType=="Entered")
assert(not n:CoachSwitch(target.key,map+1))
assert(n:SetCoachTrip(1442,60,0))
assert(not n:CoachSwitch(target.key))
cmd("coach trip 1442 0");assert(pick(foreign.key).travel==60)
journey(500)
target=pick(foreign.key);assert(target.tripType=="Variable" and not target.travel)
-- A manual trip requires a known cost benefit when a fare is set.
assert(n:SetCoachTrip(1442,2,500))
map=1442
assert(n:CoachSwitch(foreign.key))
cmd("farm start");run(10,20,9);cmd("farm stop")
map=1424
assert(n:CoachSwitch(home.key));cmd("farm start");run(5,1,1)
target,stat=pick(foreign.key)
assert(not target.gold and stat.suggest~=target)
cmd("farm price 2589 10000");cmd("farm price 2592 20000")
target,stat=pick(foreign.key)
assert(target.gold and stat.suggest==target)
assert(n:SetCoachTrip(1442,2,1e9));target,stat=pick(foreign.key);assert(stat.suggest~=target)
cmd("farm stop")
-- DEV01 mixed totals stay visible but never become per-item forecasts.
local legacy=c.records[alt.key]
legacy.counts,legacy.timed=nil,nil
logout(n,emit)
n,cmd,emit,advance,click,frames=boot("../");n.PlayerMapPos=pos;assert(n:EnsureData())
c=n:FarmProfile().coach
assert(c.records[alt.key].units==150 and not pick(alt.key).forecast)
assert(pick(foreign.key).cost==1e9)
cmd("coach off");assert(not c.key and not c.checkpoint)
clean(n)
print("DEV02 item coverage, same-zone options, travel, forecasts, provenance, reload and credit isolation passed")
-- Real dashboard controls, including the search box text insets.
map=1429
cmd("coach 45 2589x100,2592x20")
local current=n:CoachCompare()
assert(current[1].map~=map)
local function field(hint)
 for _,f in ipairs(frames) do
  if f.kind=="FontString" and f.text==hint and f.parent and f.parent.kind=="EditBox" and f.parent.shown and f.parent.parent.shown then return f.parent end
 end
 error("field "..hint)
end
assert(field("Min"):GetWidth()>=85)
coachButton("Trip")
field("Trip min"):SetText("3.5")
field("Copper"):SetText("375")
coachButton("Save trip")
local trip=c.fares[map.."/"..current[1].map]
assert(trip and trip.cost==375 and trip.seconds==210)
coachButton("Trip");coachButton("Cancel")
assert(n:CoachPlan("765x60,2447x60",45,"Gather"))
local plants=n:CoachCompare()
assert(#plants>0 and plants[1].nodes and #plants[1].nodes>=2)
local gear=plants[1]
map=gear.map
assert(n:CoachSwitch(gear.key))
cmd("farm start");ticks(5);loot(765,2);loot(2447,3);ticks(7)
local gr=c.records[gear.key]
assert(gr.counts[765]==2 and gr.counts[2447]==3)
cmd("farm stop")
-- Invalid and expired storage must never install guidance or spawn advice.
c.checkpoint={plan=c.key,at=time()-86401,elapsed=1,have={[765]=1,[2447]=1}}
c.fares.bad={origin=1,dest=2,seconds=0/0,cost=0,at=time()}
c.trips.bad={origin=1,dest=2,times={0/0},at=time()}
gr.counts[765]=1e17
logout(n,emit)
n,cmd,emit,advance,click,frames=boot("../");n.PlayerMapPos=pos
c=n:FarmProfile().coach
assert(not c.trips.bad and not c.fares.bad and not c.checkpoint and not n:CoachResume())
assert(c.records[gear.key].units==5 and not c.records[gear.key].counts)
assert(not n.route and not n.farmSession)
clean(n)
print("DEV02 dashboard trip editor, gathering basket and invalid saved profile recovery passed")
