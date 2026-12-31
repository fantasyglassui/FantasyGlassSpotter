-- Full TOC with the real theme. Locate only controls with a visible ancestor
-- chain, so a stale button from an advanced page cannot pass a click test.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map,x,y=1425,.2,.2
n.PlayerMapPos=function()return map,x,y end
n.MapYards=function()return 4000,3000 end
n.db.settings.record=true
local p=n:FarmProfile()
local widget=getmetatable(UIParent)
local artReads,writes=0,0
local function write()writes=writes+1 end
widget.SetStartPoint=write;widget.SetEndPoint=write;widget.SetThickness=write
function widget:CreateLine() return CreateFrame("Line",nil,self) end
function widget:SetPoint(point,a,b,c,d)
 if point=="TOPLEFT" then
  if type(a)=="number" then self.x,self.y=a,-b
  elseif a==self.parent and b=="TOPLEFT" then self.x,self.y=c,-d end
 end
end
function widget:SetScale(v)self.scale=v end
UIParent:SetSize(740,500)
local function visible(w,root)
 while w do
  if not w:IsShown() then return false end
  if w==root then return true end
  w=w.parent
 end
 return false
end
local panel
local function find(kind,label,root)
 for _,w in ipairs(frames) do
  if w.kind==kind and visible(w,root or panel) and w:GetText()==label then return w end
 end
end
local function message(s)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and visible(w,panel) and tostring(w:GetText()):find(s,1,true) then return true end
 end
end
local function bounds()
 local controls={}
 for _,w in ipairs(frames) do
  if (w.kind=="Button" or w.kind=="EditBox") and w.x and visible(w,panel) then
   local xx,yy,q=0,0,w
   while q~=panel do xx,yy=xx+(q.x or 0),yy+(q.y or 0);q=q.parent end
   local right,bottom=xx+w.w,yy+w.h
   assert(xx>=0 and yy>=0 and right<=840 and bottom<=562,"outside "..w:GetText())
   for _,b in ipairs(controls) do
    assert(xx>=b[3] or right<=b[1] or yy>=b[4] or bottom<=b[2],"overlap "..w:GetText().." and "..b[5])
   end
   controls[#controls+1]={xx,yy,right,bottom,w:GetText()}
  end
 end
end
local function click(label)
 local w=assert(find("Button",label),"button "..label)
 assert(w.enabled,label);w.scripts.OnClick(w);clean(n)
 if find("Button","Tools") then bounds() end
end
local function tick(sec)
 advance(sec or 1);panel.scripts.OnUpdate(panel,1);clean(n)
end
local function loot(id,num,seq)
 return n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..num..".",seq)
end
local function key()return n:FieldAdvice(n:RunTargets(n.farmSession)).key end
cmd("");panel=FantasyGlassSpotterFarmDashboard
assert(panel.shown and panel.scale*840<=740 and panel.scale*562<=500)
bounds();assert(message("Ready to farm") and key()=="plan")
click("Review");assert(message("No runs yet"))
click("Plan");click("Advanced")
local input=assert(find("EditBox",""))
input:SetText("2589x2,2589x5");click("Find sources");assert(not p.coach.key)
input:SetText("Linen Cloth x20");click("Find sources")
assert(p.coach.key and p.coach.items[1].qty==20 and not n.route)
click("Use source");assert(not n.route)
click("Confirm source");assert(n.route and n.route.coachPlan==p.coach.key)
assert(message("Pins only"))
click("Pause");assert(key()=="paused");click("Resume")
click("Tools");click("Gather");click("Dashboard");assert(message(n.route.label))
click("Tracker");assert(not p.compact);click("Tracker");assert(p.compact)
n:StopRoute()
local function route(a,b)
 return {mapID=map,kind="item",label="Test",stops={{x=a,y=.2},{x=b,y=.2}}}
end
local base,better=route(.2,.25),route(.35,.235)
local function save(d,label)
 assert(n:LoadRoute(d,true));assert(n:SaveFarmRoute(label))
end
save(better,"Orchard");save(base,"Home")
local function sample(d,num)
 local v={times={},at=time()}
 for i=1,3 do
  v.times[i]=600
  n:SaveLapYield({mode="Gather",counts={[8838]=num,[13464]=num}},v,600)
 end
 p.lapHistory[n.LapCircuitKey(d,0)]=v
end
assert(n:SetRunPlan("8838x10, 13464x10","30","Gather"))
click("Start session");local s=assert(n.farmSession)
assert(key()=="learn" or key()=="steady")
click("Plan");click("Compare routes");assert(not find("Button","Preview switch"))
sample(base,1);sample(better,2);tick(16);click("Farm")
assert(key()=="switch" and message("Consider Orchard"))
local previous=n.route
click("Compare routes");click("Preview switch")
assert(n.route==previous and message("Confirm within"))
assert(loot(8838,1,10));assert(not loot(8838,1,10))
click("Confirm switch");assert(n.route==previous and s.loot[8838]==1)
click("Preview switch");tick(9);assert(not find("Button","Confirm switch"))
click("Preview switch");p.switchBuffer=not p.switchBuffer;tick()
assert(not find("Button","Confirm switch").enabled)
click("Refresh");click("Preview switch");click("Confirm switch")
assert(n.route.saved=="Orchard" and n.farmSession==s and s.loot[8838]==1)
click("Undo switch");assert(n.route.saved=="Home" and n.farmSession==s and key()=="quiet")
n.route.paused=true;assert(key()=="paused");n.route.paused=nil
n.route.offMap=true;assert(key()=="travel");n.route.offMap=nil
s.breakActive="afk";assert(key()=="break");s.breakActive=nil
local start=s.start
s.start=GetTime()-1700;assert(key()=="deadline")
s.start=GetTime()-1820;assert(key()=="expired")
s.start=start
tick(60);assert(loot(8838,9,11));assert(loot(13464,10,12))
n.route.paused=true;assert(key()=="done");n.route.paused=nil
tick();click("Review run")
assert(message("Peak   19") and message("10 / 10"))
click("Farm");click("Stop session")
assert(not n.farmSession and p.runs[1].detail.chart[1]==1 and p.runs[1].detail.chart[2]==19)
assert(#p.runs[1].detail.goals==2 and message("Peak   19"))
click("Samples");click("Dashboard");assert(message("Peak   19"))
click("Farm");click("Plan");click("Load route");tick(9);assert(not find("Button","Confirm load"))
click("Load route");click("Confirm load");assert(n.route.saved=="Home")
-- Real zone art is reused even if the route advances. Never scan the
-- community index or rebuild 400 positions on an idle one-second tick.
C_Map.GetMapArtLayers=function()
 artReads=artReads+1;return {{tileWidth=256,tileHeight=256,layerWidth=512,layerHeight=512}}
end
C_Map.GetMapArtLayerTextures=function()return {1,2,3,4}end
local big={mapID=1429,label="Long route",stops={}}
for i=1,400 do big.stops[i]={x=i/401,y=.5} end
map=1429;assert(n:LoadRoute(big,true))
tick();assert(not message("Pins only"))
local created,reads,lines=#frames,artReads,writes
local old=n.CoachCompare
n.CoachCompare=function()error("Idle redraw must not scan farm sources")end
for i=1,30 do tick() end
assert(#frames==created and reads==artReads and writes==lines)
for i=1,12 do n:RouteStep(1);tick() end
assert(#frames==created and reads==artReads and writes==lines)
n.CoachCompare=old
assert(FantasyGlassSpotterRouteBar.pin:GetText():find("50.0",1,true))
click("Start session")
for i=1,14 do assert(loot(8838,1,100+i));advance(60) end
local bins=n:RunChart(n.farmSession)
assert(#bins==12 and bins[1]==1 and bins[12]==0)
local checkpoint=n.route.idx
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
p=n:FarmProfile();assert(p.coach.checkpoint and p.runs[2].detail.chart[2]==19)
assert(not n.route and n.db.farmResume.idx==checkpoint)
cmd("live");panel=FantasyGlassSpotterFarmDashboard;assert(message("Continue your run"))
click("Resume run")
assert(n.farmSession and n.CoachHave(n.farmSession,8838)==14 and not p.coach.checkpoint)
assert(not n:ReadRunDetail({goals={},chart={-1},net=0,missing=0}))
cmd("review");click("Older");assert(message("SESSION 2 OF"))
cmd("live");cmd("");assert(not panel.shown);cmd("");assert(panel.shown)
-- The original library also uses sliders and checkboxes.
widget=getmetatable(UIParent)
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do
 widget[m]=function()end
end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end
click("Browse")
assert(FantasyGlassSpotterFrame.shown and not panel.shown)
local back=assert(find("Button","Dashboard",FantasyGlassSpotterFrame))
back.scripts.OnClick(back);assert(panel.shown and not FantasyGlassSpotterFrame.shown)
clean(n)
-- Without the data addon, free farming, history, and the plain item goal still work.
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
n,cmd,emit,advance,_,frames=boot("../","disabled")
cmd("plan advanced");panel=FantasyGlassSpotterFarmDashboard
input=assert(find("EditBox",""));input:SetText("2589x5");click("Find sources")
assert(not n:FarmProfile().coach.key and message("Data addon"))
n:FarmSetGoal(2589,5)
cmd("live");click("Start session")
assert(loot(2589,5,27));tick()
assert(key()=="done" and message("5 / 5"))
click("Stop session");assert(message("Peak   5"))
clean(n)
print("Reforged DEV02 navigation, plan, live advice, stale switches, undo, review, reload and pooled 400-stop map passed")
