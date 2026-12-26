-- DEV03. Two real TOCs and v36 data with simulated player events.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
local map=1424
n.PlayerMapPos=function()return map,.4,.5 end
local function contains(s)
 for _,f in ipairs(frames) do
  if f.kind=="FontString" and tostring(f.text):find(s,1,true) then return true end
 end
end
local function press(name)
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==name and b.scripts.OnClick then
   b.scripts.OnClick(b);clean(n);return
  end
 end
 error("missing button "..name)
end
local function ticks(z)
 for i=1,z do advance(5);n:CoachTick(n.farmSession) end
end
local function loot(id,amount)
 emit("CHAT_MSG_LOOT","You receive |Hitem:"..id.."|h[Material]|hx"..amount..".")
end
local function live()
 local rows,msg,left,f,samples=n:CoachPace()
 assert(rows and msg)
 return rows,f,samples,left,msg
end
local goals={{id=3,qty=10},{id=2,qty=5},{id=1,qty=40},{id=4,qty=25},{id=5,qty=100}}
local sim={loot={[1]=2,[5]=101},coachCarry={[1]=6,[4]=5}}
local f=n.CoachForecast(goals,sim,{[1]=30,[2]=5,[3]=10,[4]=50},1800)
assert(f.byItem[1]==15 and f.byItem[4]==20 and not f.byItem[5] and f.byItem[2]==2.5)
assert(f.focus==1 and f.lowest==15/32)
assert(not n.CoachForecast(goals,sim,nil,1800))
assert(not n.CoachForecast({goals[5]},sim,{},3600))
f=n.CoachForecast(goals,sim,{[1]=64,[2]=5,[3]=10,[4]=50},1800)
assert(f.focus==2 and f.lowest==.5 and f.eta==3600)
f=n.CoachForecast(goals,sim,{},1800)
assert(f.focus==1 and f.lowest==0 and not f.eta and f.units==0)
assert(n.CoachGapText(1,.7,5)=="<1 short" and n.CoachGapText(1,nil,5)=="1 left")
assert(n.CoachGapText(5,nil,0)=="5 short" and n.CoachGapText(0,nil,0)=="Done")
-- Measure the worst remaining target after travel. Do not recommend a
-- higher mean when it would deepen the largest individual shortage.
local c={items={{id=2589,qty=100},{id=2592,qty=100}},records={}}
local function option(key,x,y,travel)
 c.records[key]={at=time(),timed=3600,counts={[2589]=x,[2592]=y}}
 return {key=key,travel=travel or 0,cost=0,label=key}
end
local function compare(rows,x,y,muted)
 local stat={current="here",left=3600,slow=true,muted=muted}
 n:CoachBasket(stat,c,nil,{paces={[2589]=x,[2592]=y}},rows)
 return stat.suggest,stat.stay
end
local bad=option("bad",100,19)
local rec,stay=compare({bad},20,30)
assert(not rec and bad.forecast.score>stay.score*1.15+5 and bad.reason:find("largest gap"))
local slow=option("slow",30,140,1500)
assert(not compare({slow},20,30) and slow.reason:find("largest gap"))
local high=option("high",99,32)
local balanced=option("balanced",55,54)
assert(compare({high,balanced},20,30)==balanced)
assert(compare({balanced,high},20,30)==balanced)
assert(compare({option("a",40,60),option("b",45,40)},20,30).key=="a")
assert(compare({option("b",60,60),option("a",60,60)},20,30).key=="a")
assert(not compare({option("x",100,100)},20,30,true))
assert(not compare({option("x",100,100)},100,100))
assert(not compare({option("x",25,25)},20,20))
assert(compare({option("x",28,28)},20,20))
assert(not compare({option("x",100,0)},10,5))
assert(not compare({option("x",100,100,3500)},0,0))
cmd("coach pace");clean(n)
cmd("coach 11 2589x22,2592x10")
n:FarmProfile().compact=true
local route
for _,r in ipairs(n:CoachCompare()) do
 if r.map==map and r.npc and r.coverage==2 then route=r;break end
end
assert(route and n:CoachSwitch(route.key));cmd("farm start")
local rows,current=live()
assert(not current and not rows[1].rate and not rows[1].gap)
ticks(6);loot(2589,2);ticks(6)
local samples,left
rows,current,samples,left=live()
assert(samples==1 and left==600 and current.focus==2592)
assert(rows[1].rate==120 and rows[1].required==120 and rows[1].eta==600 and rows[1].status=="On pace")
assert(rows[2].rate==0 and rows[2].gap==10 and rows[2].focus and not rows[2].eta)
local saved=n.CoachCompare
n.CoachCompare=function()error("Pace must not rebuild route comparisons")end
local output={}
local printSaved=n.Print
n.Print=function(_,v)output[#output+1]=v end
cmd("coach pace");clean(n)
n.Print=printSaved
assert(#output==3 and output[1]:find("Largest gap") and output[3]:find("Now 0.0/h",1,true))
n:RefreshFarmTracker();assert(contains("~10 short"))
press("List");assert(contains("Required pace") and contains("~10 short"))
n.CoachCompare=saved
press("Compare");press("Items")
assert(contains("Largest gap") and contains("Trip"))
n.route.paused=true;assert(not select(2,live()));n.route.paused=false
map=1442;assert(not select(2,live()));map=1424
n.db.settings.record=false;assert(not select(2,live()));n.db.settings.record=true
advance(16);assert(not select(2,live()));n:CoachTick(n.farmSession,true)
ticks(6);loot(2592,11);ticks(6)
rows,current=live()
assert(rows[2].status=="Done" and not rows[2].required and current.focus==2589)
loot(2589,20);rows,current=live()
assert(not current and rows[1].status=="Done" and rows[2].status=="Done")
cmd("farm stop")
assert(n:CoachPlan("2589x5",5,"Loot"))
local q
for _,r in ipairs(n:CoachCompare()) do if r.map==map then q=r;break end end
assert(q and n:CoachSwitch(q.key));cmd("farm start")
ticks(6);loot(2589,2);ticks(6)
local active
for _,r in ipairs(n:CoachCompare()) do if r.active then active=r end end
assert(active and active.expected==3 and active.eta==90)
ticks(48);rows,current,samples,left=live()
assert(left==0 and not current and rows[1].status=="3 short" and not rows[1].required)
cmd("farm stop")
clean(n)
print("DEV03 coverage, pricing cap, pace, tracker, controls, route state and expiry passed")
