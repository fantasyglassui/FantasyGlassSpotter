-- Exercise the real client entry points with the v36 projection.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
local function press(label)
 click(label);clean(n)
end
local function active()
 return assert(n.farmSession)
end
local function tick(count)
 for i=1,count do advance(5);n:CoachTick(active()) end
end
local function minutes(total,qty)
 for i=1,total do
  tick(5)
  if qty>0 then emit("CHAT_MSG_LOOT","You receive |Hitem:2589|h[Linen]|hx"..qty..".") end
  tick(7)
 end
end
local function byKey(key)
 for _,r in ipairs(n:CoachCompare()) do if r.key==key then return r end end
 error("missing row "..key)
end
cmd("coach")
assert(FantasyGlassSpotterFarmDashboard:IsShown())
clean(n)
assert(n:EnsureData() and n:FieldReady())
local c=n:FarmProfile().coach
assert(not c.key)
for _,bad in ipairs({"2589x0","2589x1000001","2589,2589","bogus","2589,","2589|c","2589x-4","0","2589,2592,4306,4338,14047,2318"}) do
 assert(not n:CoachPlan(bad,30,"Loot") and not c.key)
end
assert(not n:CoachPlan("2589",181,"Loot"))
assert(not n:CoachPlan("2589",4,"Loot"))
assert(not n:CoachPlan("2589",30,"Gather"))
cmd("coach 30 2589x999")
assert(c.key=="Loot/2589")
local rows,st=n:CoachCompare()
assert(#rows>1 and not st.suggest and st.left==1800)
for _,r in ipairs(rows) do assert(not r.rate and not r.expected and not r.qualified) end
local alt,home=rows[1],rows[2]
assert(alt.map==1429 and home.map==1429 and alt.travel and home.travel)
press("Switch");assert(not n.route)
advance(9);press("Switch");assert(not n.route)
press("Switch");assert(n.route.npc==alt.npc)
cmd("farm price 2589 10000")
cmd("farm start")
minutes(10,5)
assert(c.records[alt.key].seconds==600 and c.records[alt.key].units==50 and c.records[alt.key].best==300)
assert(active().loot[2589]==50)
cmd("farm stop")
assert(n:CoachSwitch(home.key))
cmd("farm start");minutes(10,3);cmd("farm stop")
assert(c.records[home.key].units==30)
cmd("farm start")
local original=n.route
minutes(4,1)
local _,status=n:CoachCompare()
assert(status.rate==60 and status.baseline==180 and not status.suggest)
local realPos=n.PlayerMapPos
local function locate(p)
 n.PlayerMapPos=function() return 1429,p.x,p.y end
end
local r=n.route
local oldStops=r.stops
r.stops={{x=.4,y=.5},{x=.43,y=.5},{x=.44,y=.5}}
r.idx=1
locate(r.stops[1])
assert(n:CoachEmpty():find("recorded"))
assert(n:CoachEmpty():find("Already"))
r.idx=2;locate(r.stops[2]);assert(n:CoachEmpty():find("recorded"))
r.idx=1;locate(r.stops[1])
minutes(1,1)
local compare,a=n:CoachCompare()
assert(a.pressure and a.slow and a.reports==2 and a.suggest and a.suggest.key==alt.key)
assert(math.abs(a.suggest.expected-300*(a.left-a.suggest.travel)/3600)<.001)
assert(a.gain>0 and a.suggest.gold and n.route==original)
c.minutes=6
local _,short=n:CoachCompare()
assert(not short.suggest)
c.minutes=30
n:FarmProfile().cost=1e9
local _,costly=n:CoachCompare();assert(not costly.suggest)
n:FarmProfile().cost=0
local prev=n.MapYards;n.MapYards=function()end
local _,unknown=n:CoachCompare();assert(not unknown.suggest)
n.MapYards=prev
for _,k in ipairs({"List","Heat","Heat","Timers","Records","Compare"}) do press(k) end
press("Stay")
local _,stay=n:CoachCompare();assert(stay.muted and not stay.suggest)
assert(n.route==original)
assert(#n:CoachHeat(false)>0 and n:CoachHeat(true)[1].score>0)
local u=active().loot[2589]
n:RecordFarmLoot("You receive |Hitem:2589|h[Linen]|hx2.",912)
n:RecordFarmLoot("You receive |Hitem:2589|h[Linen]|hx2.",912)
assert(active().loot[2589]==u+2 and active().coach.units==2)
assert(n:SaveRoute("Fixed"))
local saved=n.db.savedRoutes.Fixed
assert(n:CoachRerank():find("updated"))
assert(r.stops[1].x==.44 and saved.stops[1].x==.4)
local point=r.stops[1]
n.db.kills[r.npc]={{x=point.x,y=point.y,m=1429,t=n.Now()-60,verified=true}}
n.db.localRespawn[r.npc]={}
for i,v in ipairs({295,300,305}) do n.db.localRespawn[r.npc][i]={m=1429,x=point.x,y=point.y,v=v} end
local timers=n:CoachTimers()
assert(#timers>=1 and timers[1].delay==240 and timers[1].tag=="Respawn")
n.db.kills[r.npc][1].verified=false
assert(#n:CoachTimers()==0)
n.PlayerMapPos=realPos
n:PauseFarmRoute();tick(12);assert(not active().coach)
n:ResumeFarmRoute();tick(1);assert(active().coach)
n.PlayerMapPos=function()return 1440,.4,.5 end
tick(1);assert(not active().coach)
n.PlayerMapPos=realPos
tick(1);advance(80);n:CoachTick(active());assert(active().coach.secs==0)
n.db.settings.record=false;tick(2);assert(not active().coach)
n.db.settings.record=true
local session=active()
assert(n:CoachSwitch(alt.key) and active()==session and session.loot[2589]==u+2)
cmd("farm stop")
assert(n:CoachPlan("2592x5,2589x20",30,"Loot"))
assert(c.key=="Loot/2589,2592")
rows=n:CoachCompare();assert(rows[1].coverage==2)
cmd("farm start");active().loot[2589]=20
local done,_,ids=n:CoachProgress();assert(done==1 and #ids==1 and ids[1]==2592)
rows=n:CoachCompare();assert(rows[1].details[1].item==2592)
active().loot[2592]=5
assert(#n:CoachCompare()==0 and not n:CoachSwitch(rows[1].key))
cmd("farm stop")
assert(n:CoachPlan("765x20,2447x10",15,"Gather"))
rows=n:CoachCompare()
assert(rows[1].coverage==2 and #rows[1].nodes>=2)
assert(n:CoachSwitch(rows[1].key) and n.route.kind=="node")
cmd("coach 15 gather 765x10")
rows=n:CoachCompare()
assert(n:CoachSwitch(rows[1].key))
local p=n.route.stops[1]
n:FarmProfile().finds={{x=p.x,y=p.y,map=n.route.mapID,at=time()-10,gaps={100,110,120},n=4,node=n.route.node}}
local hints=n:CoachTimers()
assert(hints[1].tag=="Revisit" and hints[1].delay==100)
assert(n:CoachPlan("2318x10",20,"Skin") and #n:CoachCompare()>0)
cmd("coach 30 2589x999")
assert(byKey(home.key).qualified)
logout(n,emit)
n,cmd,emit,advance,click=boot("../")
assert(n:EnsureData())
c=n:FarmProfile().coach
assert(c.key=="Loot/2589" and c.records[alt.key].units==50 and next(c.cells))
assert(#n:CoachHeat(false)>0 and n.db.savedRoutes.Fixed)
assert(not n.farmSession)
cmd("coach off");assert(not c.key and next(c.records))
clean(n)
FantasyGlassSpotterFarmDB={coach={items={{id=0,qty=1}},minutes=0/0,mode="bad",cells={b=false},records={bad={seconds=math.huge}}}}
FantasyGlassSpotterDB=nil
n,cmd,emit,advance,click=boot("../","disabled")
c=n:FarmProfile().coach
assert(not c.key and not next(c.records) and not next(c.cells) and c.minutes==30)
assert(not n:CoachPlan("2589x10",30,"Loot"))
cmd("coach");clean(n)
print("3.1 Coach passed   live rates, trip decisions, basket, heat, timers, route safety, reload and fallback")
