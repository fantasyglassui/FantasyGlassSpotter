-- Run through the real TOCs and the same shell opened by Browse.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local function controls()
local widget=getmetatable(UIParent)
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do widget[m]=function()end end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:SetMinMaxValues(lo,hi)self.min,self.max=lo,hi end
function widget:GetMinMaxValues()return self.min or 0,self.max or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end

 function widget:SetScale(s)self.scale=s end
 function widget:SetPoint(a,x,y,dx,dy)
  if a=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y
  elseif a=="TOPLEFT" and x==self.parent and y=="TOPLEFT" then self.x,self.y=dx,-dy end
 end
end
controls()
local root,lib,search
local function on(w,top)
 while w and w.shown do
  if w==top then return true end
  w=w.parent
 end
 return false
end
local function find(kind,name,top)
 for _,w in ipairs(frames) do
  if w.kind==kind and on(w,top or root) and w:GetText()==name then return w end
 end
end
local function has(part)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and on(w,root) and w:GetText():find(part,1,true) then return true end
 end
end
local function init()
 root=FantasyGlassSpotterFrame
 for _,w in ipairs(frames) do
  if w.kind=="EditBox" and on(w,root) then search=w;lib=w.parent end
 end
 assert(search and on(search,root))
end
local function check()
 clean(n)
 if root~=FantasyGlassSpotterFrame or not lib or not on(lib,root) then return end
 local width=root.w-(n.db.settings.compact and 88 or 200)
 local height=root.h-84
 local rect={}
 for _,w in ipairs(frames) do
  if w.kind=="Button" and w.x and on(w,lib) then
   local x,y,t=0,0,w
   while t~=lib do x=x+(t.x or 0);y=y+(t.y or 0);t=t.parent end
   local right,bottom=x+w.w,y+w.h
   assert(x>=0 and y>=0 and right<=width and bottom<=height,w:GetText().." outside panel")
   for _,v in ipairs(rect) do
    assert(v.r<=x or v.b<=y or right<=v.x or bottom<=v.y,w:GetText().." overlaps "..v.name)
   end
   rect[#rect+1]={x=x,y=y,r=right,b=bottom,name=w:GetText()}
  end
 end
end
local function click(w)
 if type(w)=="string" then w=assert(find("Button",w),"missing "..w) end
 assert(on(w,root) and w:IsEnabled(),"disabled "..w:GetText())
 w.scripts.OnClick(w);check()
end
local function typeText(q)
 search:SetText(q);search.scripts.OnTextChanged(search,true)
end
local function row(name)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and w:GetText()==name and w.parent.kind=="Button" and on(w,lib) then return w.parent end
 end
 error("missing row "..name)
end
local map,px,py=1413,.4,.5
n.PlayerMapPos=function()return map,px,py end
C_Map.GetMapInfo=function(id)return {name="Zone "..id}end
C_Map.GetBestMapForUnit=function()return map end
local function tick()
 advance(1);lib.scripts.OnUpdate(lib,1);check()
end
local function open(q)
 cmd(q);init();check()
end
n.db.settings.windowW=860;n.db.settings.windowH=540
n.db.settings.rareAlerts="off"
UIParent:SetSize(720,480)
assert(n:EnsureData())
local marked
n.WaypointAt=function(self,m,x,y,label,quiet)
 if not quiet then marked={m,x,y,label} end
end
map=1429
local herb,ore=5,30
local a,b=1,2
GetProfessions=function()return a,b end
GetProfessionInfo=function(i)
 if i==1 then return "Herb",nil,herb,150,nil,nil,182 end
 if i==2 then return "Ore",nil,ore,150,nil,nil,186 end
 if i==3 then return "Skin",nil,88,150,nil,nil,393 end
 error("unavailable")
end
-- Preserve the existing map policy for unknown ranks. Never report an
-- unverified requirement as a positive match to the character's rank.
a=nil
assert(n:GatherSkill("ore")==30 and n:GatherSkill("herb")==nil and n:CanGather("Earthroot"))
a=4;assert(n:GatherSkill("ore")==30)
a=1;assert(n:GatherSkill("herb")==5 and not n:CanGather("Earthroot"))
local herbs,info=n:GatherCatalog("herb","",true,false,true)
assert(info.nextRank==15 and info.nextName=="Earthroot" and #herbs==2 and herbs[1].name=="Peacebloom")
for _,r in ipairs(n:GatherCatalog("ore","",false,false,true)) do assert(r.need>0 and r.need<=ore) end
local copper="Copper Vein"
for _,q in ipairs({"Copper Ore","1731","3763","2770","|Hitem:2770|h[Copper Ore]|h"}) do
 local rows=n:GatherCatalog("ore",q,true)
 assert(#rows==1 and rows[1].name==copper and rows[1].plan=="Gather")
 local pins=n:GatherPins(rows[1],rows[1].places[1])
 assert(#pins==113 and pins.native==22 and pins.cool==0)
end
local zones=n:GatherCatalog("herb","Zone 1429")
assert(#zones==3 and #zones[1].places==1)
assert(#n:GatherCatalog("herb","|bad")==0)
-- Both dashboard entry points return to the dashboard. The advanced
-- Gather list retains the original actions beside Professions.
cmd("live");root=FantasyGlassSpotterFarmDashboard
click("Browse gathering");init();check();assert(has("Peacebloom"))
click("Dashboard");root=FantasyGlassSpotterFarmDashboard
click("Tools");click("Gather");click("Professions");init();check()
assert(find("Button","Preview route"))
-- Old bulk commands remain intact, and bare /gather no longer toggles
-- the first alphabetical match. The original menu is still accessible.
cmd("gather herbs");assert(n:NodeShown("Earthroot") and not n:NodeShownNow("Earthroot"))
cmd("gather none");assert(not n:AnyNodesShown())
cmd("nodes copper vein");assert(n:NodeShown(copper))
cmd("nodes off");open("gather")
assert(not n:AnyNodesShown() and has("Next at 15"))
click("Next");click("Prev");click("Here");assert(has("3 found"))
click("In skill");assert(has("2 found") and not has("Earthroot"))
click("In skill");click(row("Earthroot"));click("Track pins")
assert(n:NodeShown("Earthroot") and not n:NodeShownNow("Earthroot") and has("Hidden by skill"))
click("Map skill filter");assert(n:NodeShownNow("Earthroot"))
click("Preview route");assert(not find("Button","Confirm route"):IsEnabled() and has("skill is too low"))
click("Cancel");click("Map skill filter");click("Tracked only");assert(has("1 found"))
herb=15;tick();assert(n:NodeShownNow("Earthroot") and not has("Hidden by skill"))
click("Hide pins");assert(has("No tracked matches"))
herb=5;open("nodes");click("Chests");assert(has("key or lockpicking"))
assert(not find("Button","In skill"):IsEnabled())
click("Evidence");click("Locations");click("Preview route");click("Cancel")
click("List view");assert(not on(lib,root))
click("Gathering");init();check()
-- Player and network spot records on maps absent from the database.
map,px,py=1453,.31,.39
local one=n:AddNodeSpot(copper,map,px,py)
local two=n:AddNodeSpot(copper,map,.71,.24,{others=true})
assert(one and two and n:NodeCount(copper,map)==0)
open("mining 1731")
assert(has("Your record") and has("0 yd") and has("1 found"))
click("Waypoint");assert(marked[1]==map and marked[2]==one.x)
click("Pin >");assert(has("Shared record"))
click("Nearest");assert(has("Your record"))
local hit
for _,w in ipairs(frames) do
 if w.kind=="Button" and w.parent and w.parent.w==258 and w.parent.h==172 and on(w,lib) then hit=w end
end
assert(hit)
function hit:GetLeft()return 11 end
function hit:GetTop()return 245 end
GetCursorPosition=function()return 11+two.x*258,245-two.y*172 end
click(hit);assert(has("Shared record"))
marked=nil;n:PickSpot(copper,map,two,true)
click("Waypoint");assert(not marked and has("Pin or skill changed"))
click("Nearest");click("Evidence");assert(has("2 recorded") and has("Default"))
assert(not find("Button","Favorite"):IsEnabled())
local before=#n:FarmProfile().finds
click("Log here");assert(#n:FarmProfile().finds==before+1 and n:FarmProfile().finds[1].x==px and #n:NodePoints(copper,map)==2)
click("Log here");assert(#n:FarmProfile().finds==before+1)
click("Locations")
local node,p=n:MarkPicked("ore")
assert(node==copper and p.x==one.x and one.n==2)
tick();assert(has("Check in ~") and has("2 on timer") and not find("Button","Waypoint"):IsEnabled())
click("Preview route");assert(has("Every eligible") and not find("Button","Confirm route"):IsEnabled())
click("Cancel")
advance(900);tick();assert(has("Estimate passed") and has("0 on timer"))
local original=n.communityNodeRespawn
n.communityNodeRespawn={[copper]=130}
local function timer(seconds,expected,amount)
 local back,_,label,num=n:NodeRespawnEvidence(copper)
 assert(seconds==back and expected==label and amount==num)
end
timer(300,"Community")
n.db.net.nodeRespawn={[copper]={A={370},B={700},C={590}}}
timer(590,"Peer median",3)
n.db.nodeRespawn[copper]={525,840,410,730}
timer(410,"Pick intervals",4)
assert(n.db.nodeRespawn[copper][1]==525)
n.communityNodeRespawn=original
-- Same zone, mixed tracked professions. No tracking, session or route
-- change before a fresh confirmation. Detect stale skill and pickup data.
local herbOne=n:AddNodeSpot("Peacebloom",map,.15,.71)
local herbTwo=n:AddNodeSpot("Silverleaf",map,.58,.52)
local locked=n:AddNodeSpot("Earthroot",map,.83,.82)
assert(herbOne and herbTwo and locked)
for _,k in ipairs({"Peacebloom","Earthroot",copper}) do n:SetNodeShown(k,true) end
local q=n:GatherRoutePreview("Peacebloom",map,"Profession")
assert(#q.included==2 and #q.points==2 and q.blocked==1)
local mixed=n:GatherRoutePreview(copper,map,"Tracked")
assert(#mixed.included==2 and #mixed.points==3 and mixed.blocked==1)
n:SetNodeShown("Peacebloom",false)
assert(not n:UseGatherRoute(mixed,copper,map))
n:SetNodeShown("Peacebloom",true)
ore=35;assert(not n:UseGatherRoute(q,"Peacebloom",map))
ore=30
n:FarmCommand("start");local session=n.farmSession;assert(session)
n:LoadRoute({mapID=map,label="Original",stops={{x=.1,y=.1},{x=.3,y=.5}}},true)
local old=n.route
click("Preview route");click("Profession");click("Cancel")
assert(n.route==old and n.farmSession==session)
click("Preview route");click("Tracked loop");n:PickSpot(copper,map,one,true)
click("Confirm route");assert(has("Nodes or skill changed") and n.route==old)
click("Preview route");advance(13);tick();assert(not find("Button","Confirm route"):IsEnabled())
click("Cancel");click("Preview route");n:RouteStep(1);click("Confirm route");assert(n.route==old and has("Route changed"))
click("Preview route");click("Tracked loop");click("Confirm route")
local route=n.route
assert(route~=old and route.kind=="node" and route.mapID==map and #route.node==2 and #route.stops==2)
assert(n.farmSession==session and FantasyGlassSpotterFarmDashboard.shown and not n:NodeShown("Silverleaf"))
-- Skinning uses measured mob hits, no node timers. Favorite, tracking,
-- waypoint and planner reference only the chosen method and material.
map=1413;b=3
open("skinning 2318")
assert(has("Light Leather") and has("Skinning   88") and has("64.4%") and has("n=59") and not has("timer"))
click("Track mob");assert(n.db.tracked[3244])
click("Tracked only");assert(has("Greater Plainstrider"))
click("Evidence");click("Favorite")
local preset=n:FarmProfile().presets[1]
assert(preset.skin and preset.items[1]==2318 and preset.npcs[1]==3244)
click("Locations");click("Waypoint");assert(marked[1]==1413)
click("Mob details");init();assert(has("Greater Plainstrider") and find("Button","Drops"))
open("browse 2318");click("Skin");click("Inspect");init();check()
assert(has("Light Leather") and find("Button","Mob details"))
open("skinning Light Leather");click("Mob >");click("< Mob");click("Plan skin")
root=FantasyGlassSpotterFarmDashboard
assert(find("EditBox","2318x1") and n.route==route and n.farmSession==session)
map,b=1429,2
open("browse 1731");click("Inspect");init();check()
assert(has(copper) and has("1429"))
click("Evidence");click("Favorite");assert(n:FarmProfile().presets[1].node==copper)
click("Plan gather");root=FantasyGlassSpotterFarmDashboard
assert(find("EditBox","2770x1") and n.route==route and n.farmSession==session and not n:FarmProfile().coach.key)
-- No idle catalog scans, route solving, coordinate expansion or repricing.
open("mining")
local calls={}
for _,key in ipairs({"GatherCatalog","GatherPins","GatherRoutePreview","FarmSale"}) do
 local fn=n[key];calls[key]=0
 n[key]=function(self,...)calls[key]=calls[key]+1;return fn(self,...)end
end
typeText("Cop");typeText("Copper");typeText("1731");advance(.2)
local frameCount=#frames
for i=1,20 do n:Notify();tick() end
assert(calls.GatherCatalog==1 and calls.GatherPins==1 and calls.FarmSale==1 and calls.GatherRoutePreview==0 and #frames==frameCount)
root:SetSize(1500,1050);root.scripts.OnSizeChanged(root);check()
n.db.settings.compactH=360;n:SetCompact(true);check()
click(row(copper));click("Evidence");click("Locations");click("Preview route");click("Cancel");click("Back")
n:SetCompact(false);check()
map=nil;tick();click("Here");assert(has("Position unavailable"));click("Here")
typeText("nonsense");click("Library");advance(.3);assert(not on(lib,root))
map=1429
n.db.settings.bundled=false;open("gather");assert(has("Enable bundled data"))
n.db.settings.bundled=true;tick();assert(has("Peacebloom"))
assert(n.route==route and n.farmSession==session)
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../");controls()
assert(n.db.settings.nodes[copper] and n.db.settings.nodesMySkill and n.db.tracked[3244])
assert(n.db.nodeSpots[copper][1453][1].mine and n.db.nodeSpots[copper][1453][2].others)
assert(n:FarmProfile().finds[1].node==copper and n:FarmProfile().presets[1].node==copper)
assert(n.db.farmResume and #n.db.farmResume.stops==2)
open("mining 1731");assert(has(copper));clean(n)
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
n,cmd,emit,advance,_,frames=boot("../","disabled");controls()
open("gather");assert(has("Enable bundled data"))
click("Skinning");assert(not n.route and not n:AnyNodesShown())
clean(n)
print("Reforged DEV08 skills, node sources, pickup estimates, route safety, professions, compact UI, idle reuse and reload passed")
