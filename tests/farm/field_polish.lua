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
local bad={sightSeconds=-20,sightScale=0,sightAlpha=17,mapGrouping="oops",mapCooldown="On",sightSound="bad",alertPos={"bad","TOP",5,5},miniOffset={1,"x"},network=false,custom=true}
n.NormalizeSettings(bad)
assert(not bad.alertPos and not bad.miniOffset and bad.sightSeconds==20 and bad.sightAlpha==1 and bad.sightScale==1)
assert(bad.mapGrouping=="Auto" and bad.mapCooldown=="On" and bad.sightSound=="Default" and bad.custom and not bad.network)
opt.miniOffset={57,101}
cmd("mini on");cmd("quick");click("Copper Ore");click("Start farm")
local mini=assert(FantasyGlassSpotterMini)
assert(mini.scope==opt)
cmd("reminders");check();click("Reset mini position");assert(not opt.miniOffset and mini.shown)
opt.miniOffset={10,20};cmd("mini reset");assert(not opt.miniOffset and opt.miniTracker)
local writes=0
for _,b in ipairs({mini.pause,mini.next,mini.swap,mini.map,mini.finish}) do
 local old=b.SetEnabled
 b.SetEnabled=function(...)writes=writes+1;return old(...)end
end
for i=1,20 do n:RefreshFarmTracker() end
assert(writes==0)
n:FarmCommand("stop");n:StopRoute()
local reads=0
UnitGUID=function()return nil end
n.ReadUnitGUID=function()reads=reads+1;return nil end
opt.alert=true;opt.fguiToasts=false
for i=1,3 do n:Alert(nil,i,"Test",{kind="tracked",guid="g"..i,name="Test "..i,mapID=1429,x=.4,y=.5}) end
assert(#n:AlertCards()==3)
local poll
reads=0
for _,v in ipairs(frames) do
 local fn=v.scripts.OnUpdate
 if fn then
  local src=debug.getinfo(fn,"S").source
  if src:match("Alerts.lua$") then fn(v,.55) end
  if src:match("MapPins.lua$") then poll=fn end
 end
end
assert(reads==41,reads)
n:ClearAlerts()
function widget:GetSize()return self.w,self.h end
function widget:CreateLine()return CreateFrame("Line",nil,self)end
local canvas=CreateFrame("Frame");canvas:SetSize(1000,700)
WorldMapFrame=CreateFrame("Frame")
function WorldMapFrame:GetCanvas()return canvas end
function WorldMapFrame:GetMapID()return 1429 end
opt.mapCooldown="On";opt.worldmap=true;opt.routes=false;opt.nodeWorldmap=false;opt.showAll=false
n.db.tracked={[99999]=1}
n.MapsFor=function()return {[1429]=true} end
n.FarmMobPoints=function()return {{x=.45,y=.47,n=1}}end
local start=time()
n.PointStatus=function()
 local wait=135-(time()-start)
 if wait>0 then return "Test",true,wait end
end
local calls=0
local draw=n.RefreshWorldMap
n.RefreshWorldMap=function(...)calls=calls+1;return draw(...)end
poll(nil,.3)
local pin
for _,v in ipairs(frames) do if v.parent==canvas and v.npcID==99999 then pin=v end end
assert(pin and pin.farmBadge:GetText()=="~3m")
advance(16);poll(nil,.3);assert(calls==1 and pin.farmBadge:GetText()=="~2m")
advance(61);poll(nil,.3);assert(calls==1 and pin.farmBadge:GetText()=="<1m")
advance(60);poll(nil,.3);assert(calls==2 and not pin.farmBadge.shown)
clean(n)
print("DEV11 one shared scan, no idle button writes, position reset, settings repair and badge-only updates passed")
