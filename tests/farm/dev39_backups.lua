-- Use the full client harness, real v42 routes and synthetic loot events.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map=1425
local function pos() return map,.4,.5 end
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
local function tick()
 local f=FantasyGlassSpotterFarmDashboard
 advance(1);f.scripts.OnUpdate(f,1);clean(n)
end
local function loot(id,amount)
 assert(n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..amount.."."))
end
local function message(text)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(text,1,true) then return true end
 end
end
assert(#n:CoachBackups()==0)
cmd("coach 30 gather 8838x5,8839x5,13464x5")
click("Zones");click("Start session");click("Track run")
local s=n.farmSession
local old=s.zoneRun
assert(old.legs[1].map==1425 and old.legs[2].map==1435)
local initial=n.CoachCompare
local scans=0
n.CoachCompare=function(self,...) scans=scans+1;return initial(self,...) end
local rows,msg,base=n:CoachBackups()
assert(scans==1 and #rows==2 and base.unknown==1)
local skip,lock=rows[1],rows[2]
assert(skip.possible and skip.map==1425 and #skip.steps==2 and not skip.secondsSaved and not skip.costSaved)
assert(not lock.possible and lock.map==1435 and lock.missing[1]==8839 and lock.options>0)
click("Backups")
assert(scans==2 and button("Known only") and button("Back") and not button("Switch"))
assert(message("1 of 2 zones") and message("Travel difference unknown"))
for i=1,50 do tick() end
assert(scans==2)
click("Known only")
assert(message("0 of 2 zones") and scans==3)
click("Back")
assert(old==s.zoneRun and not n.route)
-- Measure current position to first farm, then the directed trip to Blindweed.
assert(n:SetCoachTrip(1435,9,500))
assert(n:SetCoachTrip(1444,1,350))
map=1444;assert(n:SetCoachTrip(1435,2,50));map=1425
rows,msg,base=n:CoachBackups(true)
skip=rows[1]
assert(skip.possible and base.unknown==0 and base.seconds==base.legs[1].seconds+540)
assert(skip.trip.seconds==180 and skip.trip.cost==400 and skip.costSaved==100)
assert(skip.secondsSaved==base.seconds-180 and skip.steps[1].map==1444)
cmd("coach backups")
click("Known only")
click("Preview")
assert(button("Restore") and button("Apply") and s.zoneRun==old)
click("Apply")
assert(s.zoneRun.legs[1].map==1444 and s.zoneUndo==old and s==n.farmSession and not n.route)
cmd("coach undo")
assert(s.zoneRun.legs[1].map==1425 and not n.route)
click("Backups")
click("View");assert(button("Switch") and not n.route)
-- Reviewing a stale result opens a fresh preview. Never auto-apply a change.
cmd("coach backups")
loot(8839,5)
click("Preview")
assert(button("Apply") and s.zoneRun.legs[1].map==1425)
click("Back")
rows,msg,base=n:CoachBackups()
assert(#rows==1 and rows[1].map==1425 and #base.legs==1 and rows[1].possible)
assert(rows[1].costSaved==-350)
local stamp=n.ForeverGatheringDigest
n.ForeverGatheringDigest=nil
assert(#n:CoachBackups()==0)
n.ForeverGatheringDigest=stamp
n.db.settings.record=false;assert(#n:CoachBackups()==0);n.db.settings.record=true
local t=s.start
s.start=GetTime()-1800;assert(#n:CoachBackups()==0);s.start=t
cmd("coach backups");cmd("farm stop");tick()
assert(not button("Known only") and not n.farmSession and not n.route)
clean(n)
-- Every item in each v42 source mode, grouped into deterministic lists.
local count,legs,possible,blocked=0,0,0,0
local catalog={}
for _,v in pairs(n.fieldIndex.materials) do catalog[v]=true end
for _,mode in ipairs({"Loot","Skin","Gather"}) do
 local ids={}
 local items=mode=="Gather" and catalog or mode=="Skin" and n.foreverSkinning or n.foreverLoot
 for id in pairs(items) do ids[#ids+1]=id end
 table.sort(ids)
 for start=1,#ids,5 do
  local group={}
  for j=start,math.min(start+4,#ids) do group[#group+1]=ids[j] end
  assert(n:CoachPlan(table.concat(group,","),60,mode))
  cmd("farm start")
  assert(n:TrackCoachRun())
  local session=n.farmSession
  local tracked=session.zoneRun
  scans=0
  local alternatives=n:CoachBackups()
  assert(scans==1 and #alternatives==#tracked.legs)
  for _,r in ipairs(alternatives) do
   legs=legs+1
   assert(tracked.legs[r.index].map==r.map and #r.info<=8)
   if r.possible then
    possible=possible+1
    local found={}
    for _,step in ipairs(r.steps) do
     assert(step.map~=r.map)
     for _,id in ipairs(step.ids) do
      assert(not found[id])
      found[id]=true
     end
    end
    for _,id in ipairs(group) do assert(found[id]) end
    if r.trip.unknown>0 or r.base.unknown>0 then assert(not r.secondsSaved and not r.costSaved) end
   else
    blocked=blocked+1
    assert(r.reason and (r.missing or r.metric=="Travel limit"))
   end
  end
  assert(tracked==session.zoneRun and not n.route)
  cmd("farm stop");count=count+1
 end
end
assert(count==239 and possible>0 and blocked>0 and legs==possible+blocked)
clean(n)
print("DEV09 backups passed",count,"plans",legs,"omissions",possible,"alternatives",blocked,"blocked")
