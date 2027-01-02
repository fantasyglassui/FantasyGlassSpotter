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
-- Direct mob selection bypasses the list filters without changing them.
local id=909090
n:AddSighting(id,1413,.4,.5,{name="River watcher",class="rare",q=1})
n:AddSighting(id,1413,.2,.1,{name="River watcher",class="rare",fromOthers=true})
n:AddSighting(id,1429,.87,.66,{name="River watcher",class="rare"})
n.db.settings.filters.elite=true
n:OpenSpawnBook("nearby",id,1429);init();check()
assert(has("River watcher") and has("87.0, 66.0") and has("Personal"))
click("Waypoint");assert(marked[1]==1429 and marked[2]==.87 and marked[3]==.66)
click("Zone >");assert(has("40.0, 50.0") and has("0 yd"))
click("Pin >");assert(has("Shared") and has("20.0, 10.0"))
click("Waypoint");assert(marked[1]==1413 and marked[2]==.2)
assert(n.db.settings.filters.elite)
n.db.settings.filters.elite=false
-- Click on the preview itself. No active route or tracking change.
local hit
for _,w in ipairs(frames) do
 if w.kind=="Button" and w.parent and w.parent.w==258 and w.parent.h==172 and on(w,lib) then hit=w end
end
assert(hit)
function hit:GetLeft()return 100 end
function hit:GetTop()return 300 end
GetCursorPosition=function()return 100+.4*258,300-.5*172 end
click(hit);assert(has("40.0, 50.0") and not n.route and not n.db.tracked[id])
click("Track");click("Watch");assert(n.db.tracked[id] and n.db.watchlist[id])
click("Tracked");assert(has("Tracked mobs"))
click("Here");assert(has("River watcher"))
click("Rares");click("Watched");assert(has("River watcher"))
click("Unwatch");assert(not n.db.watchlist[id] and n.db.tracked[id])
open("tracked");click("Untrack");assert(not n.db.tracked[id] and not n.db.watchlist[id])
-- A shared kill is displayed as a report only. Local variability and
-- insufficient data suppress the countdown. Past estimates are not live.
local target={x=.4,y=.5,order=2}
n:RecordKill(id,1413,.4,.5,time()-15,nil,true)
assert(n:SpawnClock(id,1413,target).text:find("Group") and not n.db.kills[id])
n:RecordKill(id,1413,.4,.5,time()-30)
local list={}
n.db.localRespawn=n.db.localRespawn or {}
n.db.localRespawn[id]=list
local function sample(t)list[#list+1]={m=1413,x=.4,y=.5,v=t,verified=true} end
sample(30);sample(120)
assert(not n:SpawnClock(id,1413,target).left)
sample(300)
assert(n:SpawnClock(id,1413,target).text:find("Variable"))
list[1].v=119;list[3].v=121
assert(n:SpawnClock(id,1413,target).left==90 and not n:SpawnClock(id,1429,target).left)
n.db.kills[id][1].verified=nil
assert(not n:SpawnClock(id,1413,target).left)
n.db.kills[id][1].verified=true
open("hunt 909090");click("Timing");assert(has("Local median") and has("n=3"))
advance(100);tick();assert(has("Estimate passed") and not has("LIVE"))
-- Vignettes move and disappear between frames. Historical party reports
-- stay separate from personal data, including with recording disabled.
local m=900001
local x=.33
n.db.settings.record=false;n.db.settings.vignettes=true
C_VignetteInfo={
 GetVignettes=function()return {"rare-1"} end,
 GetVignetteInfo=function()return {name="Forest stalker",objectGUID="Creature-0-1-2-3-900001-0000000001"} end,
 GetVignettePosition=function()return {GetXY=function()return x,.32 end} end}
n:ScanVignettes()
open("hunt");assert(has("Forest stalker") and has("Live marker") and not n.db.mobs[m])
marked=nil;x=.51;n:ScanVignettes();click("Waypoint")
assert(not marked and has("Pin changed"))
click("Waypoint");assert(marked[2]==.51)
n.db.settings.vignettes=false;n:ScanVignettes();tick()
assert(not has("LIVE") and has("Marker sighting") and not find("FontString","Live marker"))
n:RareSeen(m,"Forest stalker",1413,.22,.12,nil,"party:Tester")
tick();assert(has("Group sighting"))
click("Recent");assert(has("Group sighting"))
click("Waypoint");assert(marked[2]==.22 and not n.db.kills[m])
click("Preview route");assert(not find("Button","Confirm route"):IsEnabled());click("Cancel")
n.db.settings.record=true
-- v44 source list, confirmed routes and stale action protection.
open("hunt");click("v44");assert(has("29 mobs"))
click("Next");assert(has("Page 2"));click("Prev")
open("hunt 3270");assert(has("Elder Mystic") and has("Database"))
click("Watch");assert(n.db.watchlist[3270] and not n.db.tracked[3270])
n:ToggleWatch(3398)
n:FarmCommand("start");local session=assert(n.farmSession)
assert(n:LoadRoute({mapID=1413,label="Home",stops={{x=.1,y=.2},{x=.5,y=.7}}},true))
local original=n.route
click("Preview route");click("Watch route")
assert(has("2 watched rares") and n.route==original)
n:ToggleWatch(3398);click("Confirm route")
assert(n.route==original and has("watchlist changed"))
n:ToggleWatch(3398)
click("Preview route");click("Zone");advance(13);tick()
assert(not find("Button","Confirm route"):IsEnabled());click("Cancel")
click("Preview route");n:RouteStep(1);click("Confirm route")
assert(n.route==original and has("route changed"))
click("Preview route");click("Watch route");click("Confirm route")
assert(n.route~=original and n.route.mapID==1413 and #n.route.stops==4 and not n.route.npc)
assert(n.farmSession==session and not root.shown and FantasyGlassSpotterFarmDashboard.shown)
local route=n.route
open("spawns 475");assert(has("Kobold Tunneler"))
click("Drops");assert(has("Linen Cloth") and has("n=48") and has("35.4%"))
click("Loot >");click("< Loot")
click("Plan loot");root=FantasyGlassSpotterFarmDashboard
assert(find("EditBox","2589x1") and not n:FarmProfile().coach.key and n.route==route)
local skins=n:SpawnDrops(248299,true)
assert(#skins>0 and skins[1].mode=="Skin")
open("spawns 248299");click("Drops");click("Skinning");assert(find("Button","Plan skin"))
click("Find item");init();assert(has("Farming library"))
-- Type-ahead and idle refresh must not scan spawns or prices repeatedly.
open("spawns")
local reads,scans,priceReads=0,0,0
local points,scan,prices=n.PointsFor,n.SpawnRoster,n.FarmUnitPrice
function n:PointsFor(...)reads=reads+1;return points(self,...)end
function n:SpawnRoster(...)scans=scans+1;return scan(self,...)end
function n:FarmUnitPrice(...)priceReads=priceReads+1;return prices(self,...)end
typeText("Kob");typeText("Kobold");typeText("475");advance(.2)
assert(scans==1 and reads==1)
local count=#frames
for i=1,20 do n:Notify();tick() end
assert(count==#frames and reads==1 and scans==1 and priceReads==0)
click("Drops");assert(priceReads==1)
for i=1,10 do tick() end
assert(reads==1 and scans==1 and priceReads==1)
click("Pins")
root:SetSize(1500,1050);root.scripts.OnSizeChanged(root);check()
n.db.settings.compactH=360;n:SetCompact(true);check()
click(row("Kobold Tunneler [5-6]"));click("Timing");click("Drops");click("Pins");click("Back")
n:SetCompact(false);check()
click("List view");assert(not on(lib,root) and has("Kobold Tunneler") and has("Zone 1429"))
click("Library")
assert(n.farmSession==session and n.route==route)
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
controls()
assert(n.db.watchlist[3270] and n.db.watchlist[3398] and not n.db.tracked[3270])
assert(n.db.farmResume and #n.db.farmResume.stops==4)
open("hunt 3270");assert(has("Elder Mystic"))
clean(n)
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
n,cmd,emit,advance,_,frames=boot("../","disabled")
controls()
assert(n:AddSighting(id,1429,.1,.7,{name="Watcher",class="rare"}))
open("hunt");assert(has("Watcher"))
click("Watch");click("Track");click("Timing");click("Drops");assert(has("No recorded drops"))
click("Pins");click("Preview route");click("Watch route");assert(not find("Button","Confirm route"):IsEnabled())
click("Cancel");click("v44");assert(has("Enable matching v44"))
assert(not n.route and n.db.watchlist[id] and n.db.tracked[id])
clean(n)
print("Reforged DEV07 tracking, local timing, live markers, route previews, rare circuits, drops, idle reuse and reload passed")
