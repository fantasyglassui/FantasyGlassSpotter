local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
assert(n:EnsureData() and n:CheckInstallation().title=="Checks passed")
local get=C_AddOns.GetAddOnMetadata
C_AddOns.GetAddOnMetadata=function(folder,key)
 if key=="Version" then return "4.0" end
 return get(folder,key)
end
assert(n:CheckInstallation().issues>0)
C_AddOns.GetAddOnMetadata=get
local map=1429
n.PlayerMapPos=function()return map,.4,.5 end
n.MapYards=function()return 4000,3000 end
cmd("quick");click("Copper Ore");click("Preview")
map=1411;click("Save favorite")
assert(not n:FarmProfile().quickFavorite)
local report,bug
n.ToggleFarmDashboard=function(_,page,tab)report=page=="Summary" and tab=="report" end
n.ToggleReport=function()bug=true end
cmd("report");assert(report and not bug);cmd("bug");assert(bug)
n.farmPin={map=1429,x=.3,y=.5}
local t={a={kind="tracked",name="Wolf",npcID=123,mapID=1429,x=.3,y=.5},pin=n.farmPin,untilTime=GetTime()+120,update=GetTime()+5}
n.sightFollow=t
local tried=false
C_Map.GetUserWaypoint=function()return {uiMapID=1429,position={GetXY=function()tried=true;error("map unavailable")end}} end
n:TickSight()
assert(tried and n.sightFollow==t and n.farmPin==t.pin)
C_Map.GetUserWaypoint=function()return {uiMapID=1429,position={x=.3}} end
n:TickSight();assert(n.sightFollow==t and n.farmPin==t.pin)
clean(n)
print("RC1 build identity, stale favorite, slash routing and waypoint checks passed")
