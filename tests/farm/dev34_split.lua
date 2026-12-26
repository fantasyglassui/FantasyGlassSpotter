-- Real addon, mock game client. All farm coordinates come from bundled v36.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map=1411
n.PlayerMapPos=function()return map,.4,.5 end
local function click(label)
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   b.scripts.OnClick(b);clean(n);return
  end
 end
 error("No visible "..label)
end
local function ticks(k) for i=1,k do advance(5);n:CoachTick(n.farmSession) end end
local function loot(id,count)
 emit("CHAT_MSG_LOOT","You receive |Hitem:"..id.."|h[Material]|hx"..count..".")
end
local function farm(id,minutes)
 for i=1,minutes do ticks(6);loot(id,1);ticks(6) end
end
local function textHas(needle)
 for _,f in ipairs(frames) do if f.kind=="FontString" and tostring(f.text):find(needle,1,true) then return true end end
end
local function empty(why)
 local rows,msg=n:CoachSplits();assert(#rows==0 and msg:find(why,1,true),msg)
end
empty("two to five")
cmd("coach 25 gather 765x15,2447x10")
empty("Start a session")
local home,away,loop
local function find()
 local seen={}
 for _,r in ipairs(n:CoachCompare()) do
  assert(not seen[r.key]);seen[r.key]=true
  if r.map==map then
   if #r.nodes==4 then loop=r
   elseif r.nodes[1]=="Silverleaf" then home=r
   elseif r.nodes[1]=="Peacebloom" then away=r end
  end
 end
end
find()
assert(home and away and loop and home.coverage==1 and loop.coverage==2)
local function start(r)
 assert(n:CoachSwitch(r.key));cmd("farm start")
end
start(home);farm(765,4);empty("4/5")
farm(765,1);empty("10 min");cmd("farm stop")
start(away);farm(2447,10);cmd("farm stop")
start(home);farm(765,5)
local s=n.farmSession
local route=n.route
local plans,msg=n:CoachSplits()
assert(#plans==1,msg)
local p=plans[1]
assert(p.key==away.key and p.first==600 and p.second==600-p.travel)
assert(p.lowest>.95 and p.lowest<1 and p.score>98 and p.items[1].first==10)
assert(p.items[2].first==0 and p.items[2].second<10 and p.items[2].gap>0)
assert(n.route==route and not s.coach.split and not n:CoachRemind({key="stale"}))
local hist=n:FarmProfile().coach.records[away.key]
hist.timed=599;empty("10 min");hist.timed=600
local pos=n.PlayerMapPos
map=1424;empty("matching route");map=1411
n.db.settings.record=false;empty("recording");n.db.settings.record=true
n:FarmProfile().cost=1e8;empty("cost checks");n:FarmProfile().cost=0
click("Split");assert(textHas("Least covered"))
click("Remind");assert(s.coach.split and s.coach.split.due==GetTime()+600)
click("Cancel alert");assert(not s.coach.split)
click("Refresh");click("View farm");assert(n.route==route)
local prints={}
n.Print=function(_,m)prints[#prints+1]=m end
cmd("coach split");assert(#prints==5 and prints[1]:find("Peacebloom"))
cmd("coach remind");assert(s.coach.split)
cmd("coach cancel");assert(not s.coach.split)
cmd("coach remind");local due=s.coach.split.due
local raw=n.CoachCompare
n.CoachCompare=function()error("Split clock triggered farm scan")end
ticks(119);assert(s.coach.split and s.coach.split.due==due)
ticks(1);assert(not s.coach.split and prints[#prints]:find("Split reminder"))
local num=#prints;ticks(1);assert(#prints==num and n.route==route and n.farmSession==s and s.loot[765]==5)
n.CoachCompare=raw
cmd("farm stop")
start(home);farm(765,5)
assert(n:CoachRemind());n:CoachStay();empty("muted");assert(not n.farmSession.coach.split)
n.farmSession.coachMute=nil;assert(n:CoachRemind())
n.route.paused=true;ticks(1);assert(not n.farmSession.coach)
n.route.paused=nil;ticks(1);assert(not n.farmSession.coach.split)
farm(765,5);assert(n:CoachRemind());loot(765,5);ticks(1)
assert(not n.farmSession.coach.split and prints[#prints]:find("One target left"))
empty("Fewer than two")
cmd("farm stop")
-- Stable, distinct v36 sources for mixed Loot and Skin plans.
for _,spec in ipairs({{"Loot","2589,2592"},{"Skin","2318,2319"}}) do
 assert(n:CoachPlan(spec[2],30,spec[1]))
 local single,combined={},{}
 for _,r in ipairs(n:CoachCompare()) do
  if #r.npcs==1 then assert(not single[r.key]);single[r.key]=true
  else combined[#combined+1]=r end
 end
 assert(#combined>0)
 for _,r in ipairs(combined) do
  for _,id in ipairs(r.npcs) do assert(single[n:FarmProfile().coach.key.."/"..r.map.."/m"..id]) end
 end
end
clean(n)
print("DEV04 split planning, UI, costs, timing, cancellation and v36 source checks passed")
-- Model the same pricing, time and evidence rules for a second zone.
local c={items={{id=1,qty=10},{id=2,qty=10}}}
local a={paces={[1]=60}}
local prices={[1]=100,[2]=100}
local function check(duration,rate,travel,cost)
 local stay=n.CoachForecast(c.items,nil,a.paces,duration,prices)
 local row={key="destination",map=1424,title="Test",qualified=true,paces={[2]=rate},cost=cost,travel=travel}
 row.forecast=travel and n.CoachForecast(c.items,nil,row.paces,math.max(0,duration-travel),prices,a.paces)
 return n:RankCoachSplits(c,nil,a,{row},{stay=stay,coachPrices=prices,left=duration})
end
local r=check(1800,60,120,100)
assert(#r==1 and r[1].first==600 and r[1].second==600 and r[1].finish==1320)
assert(r[1].lowest==1 and r[1].gold==.19 and r[1].score==100)
assert(#check(1800,60,120,1000)==0)
assert(#check(1800,60,nil,0)==0 and #check(359,60,120,0)==0)
prices[2]=nil
assert(#check(1800,60,120,100)==0)
local unpriced=check(1800,60,120,0)
assert(#unpriced==1 and not unpriced[1].gold)
a.paces[2]=60
assert(#check(1800,60,120,0)==0)
print("DEV04 paid trips, unknown travel, price gaps, early finishes and staying passed")
