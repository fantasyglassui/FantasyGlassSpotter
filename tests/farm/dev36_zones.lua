-- Exercise the actual v36 routes and compare the selector with exhaustive
-- search on small independent fixtures. Run from FantasyGlassSpotter.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map=1425
n.PlayerMapPos=function()return map,.4,.5 end
local function button(label)
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   return b
  end
 end
end
local function click(label)
 local b=assert(button(label),label)
 b.scripts.OnClick(b);clean(n)
end
local function zones()
 local a,b,c=n:CoachZones()
 assert(#a>0,b)
 local seen,found={},{}
 local routes={}
 for _,r in ipairs(n:CoachCompare()) do routes[r.key]=r end
 for i,r in ipairs(a) do
  assert(not seen[r.map] and r.origin==(i==1 and map or a[i-1].map))
  seen[r.map]=true
  assert(#r.ids>0 and routes[r.key] and #n:CoachPoints(r.route)>0)
  assert(#r.info<=8)
  for _,id in ipairs(r.ids) do
   assert(not found[id])
   local ok=false
   if r.route.nodes then
    for _,name in ipairs(r.route.nodes) do if n.nodes[name][3]==id then ok=true end end
   else
    local db=r.route.skin and n.foreverSkinning or n.foreverLoot
    for _,npc in ipairs(r.route.npcs) do if db[id][npc] then ok=true end end
   end
   assert(ok);found[id]=true
  end
 end
 for _,id in ipairs(select(3,n:CoachProgress())) do assert(found[id]) end
 return a,c
end
assert(#n:CoachZones()==0)
cmd("coach 30 gather 8838x5,8839x5,13464x5")
local a,t=zones()
assert(#a==2 and a[1].map==1425 and a[2].map==1435 and t.unknown==1)
assert(#a[1].ids==2 and a[2].ids[1]==8839 and not a[2].cost)
assert(n:SetCoachTrip(1435,2.5,750))
a,t=zones()
assert(a[2].travel==150 and a[2].cost==750 and t.unknown==0 and t.cost==750)
assert(t.seconds==a[1].travel+150 and a[2].info[3]:find("750c"))
local prints={}
local print0=n.Print
n.Print=function(_,s) prints[#prints+1]=s end
cmd("coach zones")
assert(#prints==3 and prints[1]:find("2 zones") and prints[3]:find("8839"))
n.Print=print0
click("Zones");assert(button("View") and button("Refresh") and not button("Switch") and not button("Replan"))
click("Refresh");click("View");assert(not n.route)
click("Switch");assert(not n.route)
click("Switch");assert(n.route and n.route.mapID==1425)
local original=n.route
cmd("farm start")
click("Zones")
-- The zone solver must stay off the dashboard timer path.
local run=n.CoachZones
n.CoachZones=function() error("unexpected scan") end
for i=1,8 do advance(5) end
n.CoachZones=run
emit("CHAT_MSG_LOOT","You receive |Hitem:8838|h[Sungrass]|hx5.")
emit("CHAT_MSG_LOOT","You receive |Hitem:13464|h[Golden Sansam]|hx5.")
click("Refresh")
a,t=zones()
assert(#a==1 and a[1].map==1435 and t.seconds==150)
assert(original==n.route)
local profile=n:FarmProfile().coach
local digest=n.ForeverGatheringDigest
n.ForeverGatheringDigest=nil
assert(#n:CoachZones()==0)
n.ForeverGatheringDigest=digest
map=1423
a,t=zones()
assert(t.unknown==1 and not a[1].travel)
local _,summary=n:CoachZones()
assert(summary:find("fares unknown") and not summary:find("0.00g"))
assert(n:SetCoachTrip(1435,35,0))
assert(#n:CoachZones()==0)
assert(n:SetCoachTrip(1435,0,0))
profile.trips["1423/1435/w/gBlindweed"]={at=time(),times={112,121,119}}
a,t=zones()
assert(t.seconds==119 and t.unknown==0)
n.db.settings.record=false
a,t=zones()
assert(t.unknown==1)
n.db.settings.record=true
emit("CHAT_MSG_LOOT","You receive |Hitem:8839|h[Blindweed]|hx5.")
click("View");assert(n.route==original and #n:CoachZones()==0)
cmd("farm stop")
for _,plan in ipairs({{"Skin","2318,2319"},{"Loot","2589,2592,4306,4338,14047"},
 {"Gather","765,2447,8839,13464,10620"},{"Loot","2589"},{"Gather","8839"}}) do
 assert(n:CoachPlan(plan[2],30,plan[1]))
 a,t=zones()
 assert(#a<=5)
end
cmd("farm start")
n:CoachCheckpoint(n.farmSession)
assert(profile.checkpoint)
local saved=n.farmSession
n.farmSession=nil
local blocked,why=n:CoachZones()
assert(#blocked==0 and why:find("Resume"))
n.farmSession=saved
clean(n)
print("DEV06 v36 coverage, travel, partial progress, history, confirmation and UI passed")

-- Compare the exact order with brute force. Each row has one route per map.
local seed=183
local function rnd(n)
 seed=seed*16807%2147483647
 return seed%n
end
local function before(a,b)
 if not b then return true end
 for i=1,5 do if a[i]~=b[i] then return a[i]<b[i] end end
 return false
end
local function fixture(N,K,limit)
 local trip,rows,ids={},{},{}
 for id=1,K do ids[id]=id end
 for i=0,N do
  trip[i]={}
  for j=1,N do
   local q=rnd(6)
   trip[i][j]=q>0 and {q*10,rnd(3)} or {}
  end
 end
 local obj={CoachTripEstimate=function(_,origin,r)
  local pair=trip[origin][r.map]
  return pair[1],pair[2]
 end}
 for m=1,N do
  local r={map=m,details={},origin=0,travel=trip[0][m][1],cost=trip[0][m][2]}
  for i=1,K do
   r.details[i]={item=i,units=rnd(3)==1 and 1 or 0}
  end
  rows[m]=r
 end
 local winner
 local function visit(last,done,count,unknown,seconds,cost,order)
  if count==K then
   local path={#order,unknown,seconds,cost,order}
   if before(path,winner) then winner=path end
   return
  end
  if winner and #order>=winner[1] then return end
  for j,r in ipairs(rows) do
   local nextDone,nAdded={},0
   for i=1,K do
    nextDone[i]=done[i] or r.details[i].units>0
    if nextDone[i] and not done[i] then nAdded=nAdded+1 end
   end
   local e=trip[last][j]
   if nAdded>0 and seconds+(e[1] or 0)<limit then
    visit(j,nextDone,count+nAdded,unknown+(e[1] and 0 or 1),seconds+(e[1] or 0),cost+(e[2] or 0),order..j)
   end
  end
 end
 visit(0,{},0,0,0,0,"")
 local path,tot=n.CoachZoneOrder(obj,rows,ids,limit)
 if not winner then assert(not path);return end
 assert(path and winner[1]==#path and winner[2]==tot.unknown and winner[3]==tot.seconds and winner[4]==tot.cost)
 local order=""
 for _,q in ipairs(path) do order=order..q.map end
 assert(order==winner[5])
end
for i=1,500 do fixture(3+rnd(5),1+rnd(5),20+rnd(15)*10) end
print("DEV06 zone order matched 500 exhaustive checks")
