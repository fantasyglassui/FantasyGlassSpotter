local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
n.PlayerMapPos=function()return 1429,.4,.5 end
n.MapYards=function()return 4000,3000 end
local widget=getmetatable(UIParent)
function widget:SetPoint(k,x,y)if k=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y end end
UIParent:SetSize(720,480)
local function visible(f)
 while f and f.shown do
  if f==FantasyGlassSpotterFarmDashboard then return true end
  f=f.parent
 end
end
local function find(kind,s)
 for _,v in ipairs(frames) do if v.kind==kind and visible(v) and v:GetText()==s then return v end end
end
local function b(s)return find("Button",s)end
local rawClick=click
local function click(s)
 local label=find("FontString",s)
 if label and label.parent.kind=="Button" and label.parent:IsEnabled() then
  return label.parent.scripts.OnClick(label.parent)
 end
 return rawClick(s)
end
local function check()
 local rect={}
 for _,w in ipairs(frames) do
  if w.x and (w.kind=="Button" or w.kind=="EditBox") and visible(w) then
   local x,y,f=0,0,w
   while f~=FantasyGlassSpotterFarmDashboard do x=x+(f.x or 0);y=y+(f.y or 0);f=f.parent end
   local r,bt=x+w.w,y+w.h
   assert(x>=0 and y>=0 and r<=840 and bt<=562,w:GetText())
   for _,a in ipairs(rect) do assert(r<=a.x or a.r<=x or bt<=a.y or a.b<=y,w:GetText().." overlaps "..a.name) end
   rect[#rect+1]={x=x,y=y,r=r,b=bt,name=w:GetText()}
  end
 end
 clean(n)
end
local opt=n.db.settings
opt.alert=true;opt.fguiToasts=false
local pin
C_Map.HasUserWaypoint=function()return pin~=nil end
C_Map.GetUserWaypoint=function()return pin end
C_Map.ClearUserWaypoint=function()pin=nil end
C_Map.SetUserWaypoint=function(p)pin=p end
C_Map.CanSetUserWaypointOnMap=function()return true end
UiMapPoint={CreateFromCoordinates=function(m,x,y)return {uiMapID=m,position={x=x,y=y}}end}
cmd("quick");click("Copper Ore");click("Start farm")
local r,s=n.route,n.farmSession
assert(pin and n.farmPin)
local function sight(i)
 n:Alert(nil,i,"Wolf",{kind="tracked",name="Wolf "..i,guid="wolf"..i,mapID=1429,x=.51,y=.4})
end
local function card(i)
 for _,v in ipairs(frames) do if v.alert and v.alert.npcID==i and v.shown then return v end end
end
local function hit(v)v.scripts.OnClick(v)end
local marker={guid="wolf123",id=123,x=.52,y=.45,m=1429}
n.liveRares={marker}
local function start()
 sight(123);local c=assert(card(123));hit(c.way);assert(not n.sightFollow);hit(c.way);assert(n.sightFollow)
end
start();assert(pin.position.x==.52)
local same=pin
marker.x=.62;advance(2);n:TickSight();assert(pin~=same and pin.position.x==.62)
n:RouteWaypoint(true);assert(pin.position.x==.62)
n.liveRares={};n:TickSight();advance(6);n:TickSight()
assert(not n.sightFollow and pin.position.x==r.stops[r.idx].x and r==n.route and s==n.farmSession)
start();local manual=UiMapPoint.CreateFromCoordinates(1429,.24,.2);pin=manual
n:TickSight();assert(pin==manual and not n.sightFollow)
sight(123);hit(card(123).way);hit(card(123).way);assert(pin==manual and not n.sightFollow)
pin=nil;n:RouteWaypoint(true);start()
InCombatLockdown=function()return true end
cmd("return");assert(n.sightFollow)
InCombatLockdown=function()return false end
n:TickSight();assert(not n.sightFollow and pin.position.x==r.stops[r.idx].x)
start();advance(121);n:TickSight();assert(not n.sightFollow)
start()
local oldGUID,oldDead=UnitGUID,UnitIsDead
UnitGUID=function(unit)if unit=="target" then return "wolf123" end end
UnitIsDead=function()return true end
n:TickSight();assert(not n.sightFollow and pin.position.x==r.stops[r.idx].x)
UnitGUID,UnitIsDead=oldGUID,oldDead
for i=200,224 do sight(i) end
assert(#n:SightHistory()==20 and n:SightHistory()[1].npcID==224)
n:ClearAlerts();cmd("sightings");check()
local row=assert(find("FontString","Wolf 224   /   Last known"))
hit(row.parent);assert(card(224))
click("Older");click("Newer")
click("Size   /   100%");assert(opt.sightScale==1.15)
click("Opacity   /   100%");assert(opt.sightAlpha==.6)
click("Tracked duration   /   20 seconds");assert(opt.sightSeconds==30)
click("Tracked sound   /   Default");assert(opt.sightSound=="Ping")
click("Preview");assert(card(0))
click("Clear history");assert(#n:SightHistory()==0)
click("Back to reminders");check()
sight(225);logout(n,emit);n=boot("../")
assert(#n:SightHistory()==0 and n.db.settings.sightSeconds==30)
clean(n)
print("DEV08 movement, route restoration, manual pins, combat, expiry, history, layout and style passed")
