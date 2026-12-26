-- Use the full client harness, real v36 routes and synthetic loot events.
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
assert(not n:PreviewCoachRevision() and not n:UndoCoachRevision())
cmd("coach 30 gather 8838x5,8839x5,13464x5")
click("Zones");click("Start session");click("Track run")
local c,s=n:FarmProfile().coach,n.farmSession
local original=s.zoneRun
assert(original.legs[1].map==1425 and original.legs[2].map==1435)
click("Next farm");click("Switch");click("Switch")
local route=n.route
assert(route and route.mapID==1425)
local start=s.start
click("Zones");click("Revise")
assert(button("Avoid") and button("Known only") and not button("Apply"))
-- Blindweed can only be farmed in 1435 in this projection.
click("Avoid",2)
assert(button("Restore") and not button("Apply") and message("8839"))
assert(original==s.zoneRun and n.route==route)
click("Restore")
click("Known only")
assert(not button("Avoid") and message("known travel"))
click("Known only")
click("Avoid")
assert(button("Apply") and button("Restore") and original==s.zoneRun)
click("Back")
assert(original==s.zoneRun and not s.zoneUndo and button("Revise"))
local skip={[1425]=true}
local blocked,msg=n:PreviewCoachRevision({[1435]=true})
assert(not blocked.changed and #blocked.steps==0 and msg:find("8839") and not n:ApplyCoachRevision(blocked))
local draft=assert(n:PreviewCoachRevision(skip))
assert(draft.changed and draft.moved==2)
for _,leg in ipairs(draft.steps) do assert(leg.map~=1425) end
-- Directional trips must be estimated from the prior stop for Known only.
assert(n:SetCoachTrip(1444,2,1300))
map=1444;assert(n:SetCoachTrip(1435,3,2200));map=1425
local known=assert(n:PreviewCoachRevision(skip,true))
assert(#known.steps==2 and known.steps[1].map==1444 and known.steps[2].map==1435)
assert(known.steps[1].cost==1300 and known.steps[2].cost==2200)
assert(n:SetCoachTrip(1444,2,1350))
local ok,why,updated=n:ApplyCoachRevision(known)
assert(not ok and updated.steps[1].cost==1350 and s.zoneRun==original)
map=1423
assert(not n:ApplyCoachRevision(updated) and s.zoneRun==original)
map=1425
n.db.settings.record=false
assert(not n:ApplyCoachRevision(updated) and not n:PreviewCoachRevision())
n.db.settings.record=true
local hash=n.ForeverCommunityDigest;n.ForeverCommunityDigest=nil
assert(not n:ApplyCoachRevision(updated));n.ForeverCommunityDigest=hash
loot(8838,2)
assert(not n:ApplyCoachRevision(updated) and s.zoneRun==original)
cmd("coach revise")
if button("Restore") then click("Restore") end
-- Compare may have selected a fully known farm already. Force the alternative explicitly.
click("Back")
assert(s.zoneRun==original)
local live=assert(n:PreviewCoachRevision(skip,true))
assert(n:ApplyCoachRevision(live))
assert(s.zoneUndo==original and s.zoneRun.legs[1].map==1444)
assert(s==n.farmSession and s.start==start and n.route==route and s.loot[8838]==2)
assert(not n:ApplyCoachRevision(live))
loot(8839,5)
cmd("coach undo")
assert(not s.zoneUndo and s.zoneRun.legs[1].map==1425 and n:CoachRunRows()[2].done)
assert(not n:UndoCoachRevision() and s.loot[8839]==5 and n.route==route)
-- The on-screen draft must not rescan on the dashboard timer.
cmd("coach revise")
local solve=n.CoachZoneOrder
n.CoachZoneOrder=function() error("timer started zone solver") end
for i=1,35 do tick() end
n.CoachZoneOrder=solve
if not button("Apply") then click("Avoid") end
assert(button("Apply"))
local before=s.zoneRun
loot(8838,1)
click("Apply");assert(s.zoneRun==before and message("Progress or travel changed"))
click("Apply")
assert(s.zoneRun~=before and s.zoneUndo==before and s.loot[8838]==3)
assert(button("Revise") and n.route==route)
click("Revise");click("Undo")
assert(s.zoneRun.legs[1].map==1425 and s.loot[8838]==3 and s.loot[8839]==5)
local final=assert(n:PreviewCoachRevision(skip,true))
assert(n:ApplyCoachRevision(final))
assert(s.zoneRun.legs[1].map==1444 and not s.zoneRun.legs[2])
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
n.PlayerMapPos=pos
assert(n:CoachResume() and not n.route)
s=n.farmSession
assert(s.zoneRun.legs[1].map==1444 and not s.zoneUndo)
assert(n.CoachHave(s,8838)==3 and n.CoachHave(s,8839)==5)
assert(not n:UndoCoachRevision())
local old=n:PreviewCoachRevision()
assert(n:UntrackCoachRun() and not n:ApplyCoachRevision(old))
assert(n:TrackCoachRun() and not n:ApplyCoachRevision(old))
cmd("coach revise");cmd("farm stop");tick()
assert(not button("Apply") and not button("Avoid") and not button("Undo"))
clean(n)
print("DEV08 revision UI, travel filters, missing items, freshness, apply, undo and reload passed")
