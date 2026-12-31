-- Exercise only the controls a player can see, including nested tools.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local sent={}
C_ChatInfo={RegisterAddonMessagePrefix=function()return true end,SendAddonMessage=function(...)sent[#sent+1]={...};return true end}
local n,cmd,emit,advance,_,frames=boot("../")
local widget=getmetatable(UIParent)
local top
function widget:SetPoint(p,x,y,dx,dy)
 if p=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y
 elseif p=="TOPLEFT" and x==self.parent and y=="TOPLEFT" then self.x,self.y=dx,-dy end
end
function widget:SetScale(v)self.scale=v end
UIParent:SetSize(720,480)
local function on(w)
 while w and w.shown do
  if w==top then return true end
  w=w.parent
 end
 return false
end
local function find(kind,name)
 for _,w in ipairs(frames) do
  if w.kind==kind and on(w) and w:GetText()==name then return w end
 end
end
local function button(name) return find("Button",name) end
local function has(part)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and on(w) and tostring(w.text):find(part,1,true) then return true end
 end
end
local function check()
 clean(n)
 local visible={}
 for _,w in ipairs(frames) do
  if (w.kind=="Button" or w.kind=="EditBox") and w.x and on(w) then
   local a,x,y=w,0,0
   while a~=top do x=x+(a.x or 0);y=y+(a.y or 0);a=a.parent end
   local r,b=x+w.w,y+w.h
   assert(x>=0 and y>=0 and r<=840 and b<=562,w:GetText().." out of bounds")
   for _,v in ipairs(visible) do
    assert(r<=v.x or x>=v.r or b<=v.y or y>=v.b,w:GetText().." overlaps "..v.title)
   end
   visible[#visible+1]={x=x,y=y,r=r,b=b,title=w:GetText()}
  end
 end
 assert(button("Plan") and button("Farm") and button("Review") and button("Tools") and button("Browse"))
end
local function click(w)
 if type(w)=="string" then w=assert(button(w),"missing "..w) end
 assert(on(w) and w:IsEnabled(),w:GetText())
 w.scripts.OnClick(w)
 check()
end
local function tick()
 advance(1);top.scripts.OnUpdate(top,1);clean(n)
end
function widget:HighlightText()end
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do widget[m]=function()end end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end
-- Compatibility probes read live capabilities only. No startup scan or pin.
local checkCalls,original,sendCount=0,n.FieldCheck,#sent
n.FieldCheck=function(...)checkCalls=checkCalls+1;return original(...) end
local tried,started=n.dataTried,n.farmSession
cmd("compat");top=FantasyGlassSpotterFarmDashboard;check()
assert(has("CLIENT COMPATIBILITY") and has("16001") and has("Direct kills") and has("Use tracker"))
assert(button("Client checks"):IsSelected() and not button("Installation check"):IsSelected())
local warm=#frames
for i=1,12 do tick() end
assert(#frames==warm and n.dataTried==tried and n.farmSession==started and checkCalls==0 and #sent==sendCount)
local build=GetBuildInfo
GetBuildInfo=function()return "other","1","test",11000 end
click("Run again");assert(has("Different") and has("Review needed"))
GetBuildInfo=function()error("unavailable")end
click("Run again");assert(has("Unknown"))
GetBuildInfo=build
n.farmPartyKillAvailable=false
COMBATLOG_OBJECT_TYPE_NPC=2048
C_CombatLog={GetCurrentEventInfo=function()error("probe must not read combat")end}
click("Run again");assert(has("No usable event source") and has("Review needed"))
C_CombatLog=nil;n.farmLootEventAvailable=false
click("Run again");assert(has("No usable event source") and has("Review needed"))
n.farmPartyKillAvailable=true;n.farmLootEventAvailable=true
local map=C_Map
C_Map=nil
click("Run again");assert(has("Route planning still works") and has("Review needed"))
assert(checkCalls==0 and #frames==warm)
click("Installation check");assert(checkCalls==1 and has("Checks passed") and has("79 functions"))
click("Client checks");assert(checkCalls==1 and has("Review needed"))
click("Back to settings");click("Check install");assert(checkCalls==2 and has("Checks passed"))
n.FieldCheck=original
-- A namespaced stub must not hide usable legacy metadata. A real mismatch wins.
local get=C_AddOns.GetAddOnMetadata
GetAddOnMetadata=get
C_AddOns.GetAddOnMetadata=function()error("not implemented")end
assert(n:CheckInstallation().title=="Checks passed")
C_AddOns.GetAddOnMetadata=function(_,field)if field=="X-Build" then return "Reforged DEV11" end end
assert(n:CheckInstallation().rows[1].status=="Mismatch")
C_AddOns.GetAddOnMetadata=get;GetAddOnMetadata=nil
-- A shorter, older core test may pass all of its own checks.
local test=n.SelfTest
n.SelfTest=function(self,quiet)local _,_,a=test(self,quiet);return 80,80,a end
assert(n:CheckInstallation().rows[5].status=="Review")
n.SelfTest=test
cmd("farm Kobold Vermin");assert(n.route and n.route.npc==6 and not n.farmPin)
cmd("live");tick();check()
cmd("route stop");assert(not n.route)
C_Map={GetBestMapForUnit=function()error("loading")end,GetMapInfo=function()return false end}
assert(n.GetMapName(1429)=="Map 1429" and not n.PlayerMapPos())
cmd("farm Kobold Vermin");assert(n.route);cmd("route stop")
C_Map=map
local position=map.GetPlayerMapPosition
map.GetPlayerMapPosition=function()return {x=.31,y=.82}end
local zone,x,y=n.PlayerMapPos()
assert(zone==1429 and x==.31 and y==.82)
for _,bad in ipairs({{x=0,y=0},{x=0/0,y=.2},{x=-.1,y=.2},{x=.2,y=2},{GetXY=function()error("loading")end}}) do
 map.GetPlayerMapPosition=function()return bad end
 assert(not n.PlayerMapPos())
end
map.GetPlayerMapPosition=position

-- The native API may be partial, return nil on success or refuse an arrow.
local pin,writes=nil,0
UiMapPoint={CreateFromCoordinates=function(m,a,b)return {uiMapID=m,position={x=a,y=b}}end}
map.SetUserWaypoint=function(p)pin=p;writes=writes+1 end
map.CanSetUserWaypointOnMap=function()return true end
assert(n.WaypointProvider(false)=="built-in" and not n.WaypointProvider(true))
assert(not n:FarmWaypoint(1429,.4,.5,"route",true) and writes==0)
map.GetUserWaypoint=function()return pin end
map.HasUserWaypoint=function()return false end
map.ClearUserWaypoint=function()pin=nil end
local user=UiMapPoint.CreateFromCoordinates(1429,.5,.6)
pin=user
assert(not n:FarmWaypoint(1429,.4,.5,"route",true) and writes==0 and pin==user)
pin=nil
C_SuperTrack={SetSuperTrackedUserWaypoint=function()error("unavailable")end}
assert(n:FarmWaypoint(1429,.4,.5,"route",true) and n.farmPin and writes==1)
n:ClearFarmWaypoint();assert(not pin)
assert(n:FarmWaypoint(1429,.4,.5,"route",true))
pin=user;n:ClearFarmWaypoint();assert(pin==user)
assert(not n:WaypointAt(1429,1.1,.1,"invalid") and pin==user)
map.CanSetUserWaypointOnMap=function()return false end
assert(not n:WaypointAt(1429,.4,.5,"blocked") and pin==user)
TomTom={AddWaypoint=function()error("incomplete provider")end}
assert(n.WaypointProvider(true)=="built-in" and n.WaypointProvider(false)=="TomTom")
assert(not n:FarmWaypoint(1429,.4,.5,"route",true) and pin==user)
TomTom=nil;C_SuperTrack=nil;UiMapPoint=nil
assert(n:WaypointAt(1429,.4,.5,"coordinates")==false)
clean(n)

-- A corrupt marker must neither hide a good one nor get recorded itself.
local s=n.db.settings
s.record=false;s.rareAlerts="off";s.vignettes=true
C_VignetteInfo={GetVignettes=function()return {"error","bad","rare"}end,
 GetVignetteInfo=function(k)
  if k=="error" then error("expired") end
  return {name="Wolf",objectGUID="Creature-0-1-2-3-900009-0000000001"}
 end,GetVignettePosition=function(k)return {x=k=="bad" and 1.1 or .4,y=.6}end}
n:ScanVignettes()
assert(n.liveRares.rare and not n.liveRares.bad and not n.liveRares.error and not n.db.mobs[900009])
C_VignetteInfo.GetVignettes=function()error("map changed")end
n:ScanVignettes();assert(not next(n.liveRares))
C_VignetteInfo.GetVignetteInfo=nil;n:ScanVignettes();assert(not n.HasMarkerAPI())
C_VignetteInfo=nil
GetProfessions=function()return nil,2 end
GetProfessionInfo=function(i)assert(i==2);return "Skinning",nil,95,150,nil,nil,393 end
assert(n:CanSkin() and n:GatherSkill("skin")==95)
GetProfessions=function()error("disabled")end
IsPlayerSpell=function(id)return id==8613 end
assert(n:CanSkin());IsPlayerSpell=nil
assert(not n:CanSkin())
clean(n)

-- The permission preview and the actual character scope must agree,
-- including damaged values. Cancel is read-only and valid fields survive.
s.record=true;s.network=true;s.shareParty=true;s.acceptShared=true;s.shareGuild=false
local key="Tester-Test"
local own={windowScale="bad",pinSize=-4,rareCooldown=0/0,network="false",acceptShared=1,
 nodes={Silverleaf=true},alertSounds="old",goldCount={herb=false},futureOption={value=42}}
n.db.charSettings={[key]=own}
cmd("settings");click("Use character settings")
assert(has("Send to nobody    /    Receive off    /    Record off"))
click("Cancel");assert(own.shareParty==nil and own.network=="false" and n.db.settings==s)
click("Use character settings")
own.shareGuild=true;click("Confirm switch")
assert(n.db.settings==s and has("Switch canceled"))
own.shareGuild=false
click("Use character settings");click("Confirm switch")
assert(n.db.settings==own and not own.shareParty and not own.acceptShared and not own.record and not own.network)
assert(own.windowScale==1 and own.pinSize==14 and own.rareCooldown==10)
assert(type(own.alertSounds)=="table" and own.goldCount.herb==false and own.goldCount.ore)
assert(own.nodes.Silverleaf and own.futureOption.value==42)
assert(s.network and s.shareParty and s.acceptShared and s.record)
assert(n:SaveInterfaceProfile("After upgrade"))
own.bundled=false
assert(n:ReportText():find("off in settings",1,true))
local gs=n.GoldSession
n.GoldSession=function()error("broken optional module")end
assert(n:ReportText():find("Diagnostic section unavailable",1,true))
n.GoldSession=gs
clean(n);logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../","legacy")
assert(n.ReforgedBuild=="Reforged" and n:UsesCharacterSettings())
assert(not n.db.settings.network and n.db.settings.nodes.Silverleaf and not n.db.settings.bundled)
assert(n.db.interfaceProfiles[1].name=="After upgrade")
assert(n:CheckInstallation().title=="Local mode")
n:UseCharacterSettings(false)
assert(n.db.settings.network and n.db.settings.shareParty and n.db.settings.record)
assert(n:CheckInstallation().title=="Checks passed" and n.foreverPack.version==41)
clean(n)
print("DEV13 compatibility, fallback APIs, client snapshot, waypoint ownership, markers, profile permissions and legacy reload passed")
