-- Rehearse the live surface with both real TOCs and simulated position,
-- pricing, loot events, manual steps, timing and map projection.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local widget=getmetatable(UIParent)
local writes,reads,names=0,0,0
local function write()writes=writes+1 end
function widget:SetPoint(point,a,b,c,d)
 if point=="TOPLEFT" and type(a)=="number" then self.x,self.y=a,-b end
 if self.kind=="Texture" and self.fx then write() end
end
function widget:SetTexCoord(left,right,top,bottom,...)
 if self.kind=="Texture" and self.parent.w==465 and self.parent.h==224 and bottom then
  assert(left>=-.000001 and top>=-.000001 and right<=1.000001 and bottom<=1.000001)
  assert(self.w>0 and self.h>0 and self.w<=465 and self.h<=224)
 end
end
function widget:GetSize() return self.w,self.h end
function widget:SetScale(v)self.scale=v end
function widget:CreateLine()return CreateFrame("Line",nil,self)end
widget.SetStartPoint=write;widget.SetEndPoint=write;widget.SetThickness=write
function Minimap:GetZoom()return 0 end
function Minimap:IsVisible()return true end
UIParent:SetSize(590,410)
local map,x,y=1429,.4,.5
n.PlayerMapPos=function()return map,x,y end
n.MapYards=function()return 4000,3000 end
local cfg=n.db.settings
cfg.minimap=true;cfg.worldmap=true;cfg.glassPins=true;cfg.edgeArrow=true
cfg.record=true;cfg.routeAutoAdvance=true;cfg.nodeMinimap=false;cfg.nodeWorldmap=false
math.atan2=math.atan2 or math.atan
local p=n:FarmProfile()
local function on(w,root)
 while w and w.shown do
  if w==root then return true end
  w=w.parent
 end
end
local function match(root,label,kind)
 for _,w in ipairs(frames) do
  if w.kind==(kind or "Button") and on(w,root) then
   if kind and w:GetText():find(label,1,true) or not kind and w:GetText()==label then return w end
  end
 end
end
local function has(root,text)return match(root,text,"FontString")end
local function bounds(root)
 if not root.shown then return end
 assert(root.scale*root.w<=UIParent.w and root.scale*root.h<=UIParent.h)
 local buttons={}
 for _,w in ipairs(frames) do
  if w.kind=="Button" and w.x and on(w,root) then
   local a,l,t=w,0,0
   while a~=root do l=l+(a.x or 0);t=t+(a.y or 0);a=a.parent end
   local r,b=l+w.w,t+w.h
   assert(l>=0 and t>=0 and r<=root.w and b<=root.h,w:GetText().." exceeds frame")
   for _,q in ipairs(buttons) do
    assert(l>=q[3] or t>=q[4] or b<=q[2] or r<=q[1],w:GetText().." overlaps "..q[5])
   end
   buttons[#buttons+1]={l,t,r,b,w:GetText()}
  end
 end
end
cmd("live")
local f=FantasyGlassSpotterFarmDashboard
local function press(root,label)
 local b=assert(match(root,label),"missing "..label)
 assert(b:IsEnabled(),label);b.scripts.OnClick(b);clean(n);bounds(root)
end
local function tick(dt)
 advance(dt or 1);f.scripts.OnUpdate(f,1);clean(n)
end
local function loot(id,num,i)
 return n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..num..".",i)
end
press(f,"Start session")
local bar=assert(FantasyGlassSpotterRouteBar)
local s=assert(n.farmSession)
assert(has(f,"ITEMS LOOTED PER MINUTE") and bar.standalone)
bounds(bar);press(bar,"Fold");assert(bar.h==74 and not bar.run.shown)
press(bar,"Expand")
p.compact=false;n:RefreshFarmTracker();assert(not bar.shown)
p.compact=true;n:RefreshFarmTracker()
n.db.farmPrices={[2589]=10000}
n.db.farmAuctionFee=5
assert(loot(2589,2,1) and not loot(2589,2,1) and loot(2592,3,2))
local quote=n.FarmUnitPrice
n.FarmUnitPrice=function(...)names=names+1;return quote(...)end
tick();n:RefreshFarmTracker()
assert(has(f,"5 items") and has(f,"3 unpriced") and has(f,"1.90g"))
assert(has(bar,"1.90g est.") and has(bar,"3 unpriced") and names==2)
assert(n:RunChart(s)[1]==5)
press(f,"Live loot");press(f,"Dashboard");assert(has(f,"5 items"))
names=0
for i=1,6 do tick();n:RefreshFarmTracker() end
assert(names==0)
n.FarmUnitPrice=quote
assert(n:SetRunPlan("2589x10,2592x5","30","Loot"))
local route={mapID=map,kind="item",label="North field",
 stops={{x=.425,y=.5},{x=.4,y=.45},{x=.375,y=.5},{x=.4,y=.55}}}
assert(n:LoadRoute(route,true));tick()
local r=n.route
assert(has(f,"100 yd  E") and bar.range:GetText()=="100 yd  E")
assert(bar.h==187 and bar.active and not bar.standalone)
bounds(f);bounds(bar)
press(bar,"Fold");assert(not match(bar,"Pause") and match(bar,"Dashboard"))
press(bar,"Expand");press(f,"Tracker");assert(bar.h==146 and not bar.active)
bounds(bar);press(f,"Tracker")
-- Cache map assets while changing between a full circuit and the cropped view.
C_Map.GetMapArtLayers=function()
 reads=reads+1;return {{tileWidth=256,tileHeight=256,layerWidth=512,layerHeight=512}}
end
C_Map.GetMapArtLayerTextures=function()return {1,2,3,4} end
tick(11);press(f,"Focus")
assert(has(f,"Local view  6x") and match(f,"Full map") and reads==1)
local warm=#frames
writes=0
for i=1,8 do tick() end
assert(#frames==warm and reads==1 and writes==0)
press(f,"Full map");press(f,"Focus");assert(reads==1)
local nextButton=match(f,"Next stop")
n:RouteStep(1)
nextButton.scripts.OnClick(nextButton)
assert(r.idx==2 and has(f,"route changed") and has(f,"150 yd  N"))
press(f,"Next stop");assert(r.idx==3 and has(f,"100 yd  W"))
press(f,"Next stop");assert(r.idx==4 and has(f,"150 yd  S"))
press(f,"Next stop");assert(r.idx==1 and r.laps==1)
press(f,"Pause");assert(not nextButton.enabled and bar.range:GetText()=="Paused")
press(f,"Resume");assert(n:StartLapClock());tick()
local timer=n.lapClock
assert(not nextButton.enabled and match(f,"Timing"))
nextButton.scripts.OnClick(nextButton);assert(timer==n.lapClock and r.idx==1)
n:StopLapClock()
local scale=n.MapYards
n.MapYards=function()end;tick();assert(has(f,"No map scale"))
n.MapYards=scale
map=1440;tick();assert(has(f,"Travel to zone"))
map=nil;tick();assert(has(f,"No position"))
map=1429;tick()
local watcher=n.perfFrames["farming route"].scripts.OnUpdate
x=.41;watcher(nil,.51);assert(bar.range:GetText()=="60 yd  E")
x=.4
local sizes=0
n.MapYards=function(...)sizes=sizes+1;return scale(...) end
for i=1,20 do n:TrackerRange(map,x,y) end
assert(sizes==1);n.MapYards=scale
-- Ring follows the ordered successor. It must disappear when congested,
-- out of range, paused, editing, hidden, or following a plain pin.
local poll=n.perfFrames["minimap pins"].scripts.OnUpdate
poll(nil,.2);clean(n)
local sp=assert(FantasyGlassSpotterRouteStop)
assert(sp.shown and sp.follow and sp.follow.shown and sp.follow.py<80)
n:RefreshMinimap(map,x,y,0,160,false,true,math.pi/2)
assert(sp.follow.px>80 and math.abs(sp.follow.py-80)<.001)
n:RouteStep(1);poll(nil,.11);clean(n)
assert(sp.shown and sp.dist==150 and sp.follow.px<80)
cfg.glassPins=false;n:RefreshMinimap()
assert(sp.tex.shown and not sp.follow.shown)
cfg.glassPins=true;n.routeEditing=true;n:RefreshMinimap();assert(not sp.follow.shown)
n.routeEditing=nil
n:PauseFarmRoute();poll(nil,.11)
assert(not sp.shown and not sp.follow.shown)
n:ResumeFarmRoute()
local canvas=CreateFrame("Frame");canvas:SetSize(1000,700)
WorldMapFrame=CreateFrame("Frame")
function WorldMapFrame:GetCanvas()return canvas end
function WorldMapFrame:GetMapID()return map end
for _,event in ipairs(frames) do
 local fn=event.scripts.OnUpdate
 if fn and debug.getinfo(fn,"S").source:match("MapPins.lua$") then fn(nil,.3);break end
end
clean(n)
local world
for _,w in ipairs(frames) do if w.parent==canvas and w.number then world=w end end
assert(world and world.number:GetText()=="2 / 4" and world.follow.shown)
n:PauseFarmRoute();n:RefreshWorldMap()
assert(world.number:GetText()=="Paused  2 / 4" and not world.follow.shown)
n:ResumeFarmRoute();cfg.glassPins=false;n:RefreshWorldMap()
assert(not world.number.shown and not world.follow.shown)
cfg.glassPins=true
n:RouteMoveStop(3,.401,.451);n:RefreshWorldMap();n:RefreshMinimap()
assert(not world.follow.shown and not sp.follow.shown)
n:StopRoute();tick();n:RefreshWorldMap();n:RefreshMinimap()
assert(not world.shown and not world.follow.shown and not sp.shown and bar.standalone)
-- No fabricated pace, no stale time estimates, no hidden route actions.
assert(n:SetRunPlan("2589x20,2592x15,4306x30,4338x20,14047x40","30","Loot"))
tick();bounds(f)
assert(match(f,"Target pace") and not match(f,"Next stop"))
assert(n:LoadRoute({mapID=map,kind="item",label="Single",stops={{x=.4,y=.5}}},true))
tick();assert(has(f,"0 yd  Near") and not match(f,"Next stop"))
-- With focus selected, even a dense route requires only two outbound legs.
local long={mapID=map,kind="item",label="Dense",stops={}}
for i=1,400 do long.stops[i]={x=.35+i*.0005,y=.5} end
assert(n:LoadRoute(long,true));tick()
local count=0
for _,v in ipairs(frames) do if v.kind=="Line" and on(v,f) then count=count+1 end end
assert(count==4 and match(f,"Full map"))
local warmFrames=#frames;writes=0
for i=1,25 do tick() end
assert(writes==0 and #frames==warmFrames)
press(f,"Tracker");assert(not bar.active)
n:StopRoute();assert(not bar.shown)
press(f,"Tracker");assert(bar.shown)
press(f,"Stop session")
assert(not n.farmSession and not bar.shown and has(f,"SESSION 1 OF"))
assert(p.runs[1].detail.chart[1]==5 and not p.folded and not p.focused)
logout(n,emit)
print("Reforged DEV03 live readouts, costs, free farming, fold, focus, timing, stale clicks, bearings and overlay lifecycle passed")
