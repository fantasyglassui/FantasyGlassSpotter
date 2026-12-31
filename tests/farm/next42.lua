local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
assert(n:EnsureData())
local map=1429
n.PlayerMapPos=function()return map,.4,.5 end
n.MapYards=function()return 4000,3000 end
local original={{x=.2,y=.4},{x=.8,y=.5},{x=.41,y=.5},{x=.45,y=.5}}
local r={mapID=1429,stops=original,idx=2,kind="node",node="Peacebloom",label="Example",laps=0}
n.route=r
local got=n:ReadyFarmStop(r)
assert(got.index==3 and math.abs(got.yards-40)<.01 and got.checked==3)
local old=n.StopPicked
n.StopPicked=function(_,name,m,p)return p==original[3]end
assert(n:ReadyFarmStop(r).index==4)
assert(not n:ApplyReadyStop(r))
r.readyOrder=true
assert(n:ApplyReadyStop(r) and r.stops~=original and r.stops[2]==original[4] and r.stops[1]==original[1])
assert(r.stops[3]==original[2] and r.idx==2 and r.laps==0)
n.StopPicked=function()return true end
assert(not n:ReadyFarmStop(r) and not n:ApplyReadyStop(r))
n.StopPicked=old
r.paused=true;assert(not n:ReadyFarmStop(r));r.paused=nil
n.lapClock={};assert(not n:ReadyFarmStop(r));n.lapClock=nil
n.routeEditing=true;assert(not n:ReadyFarmStop(r));n.routeEditing=nil
map=1440;assert(not n:ReadyFarmStop(r));map=1429
local oldCombat=InCombatLockdown
InCombatLockdown=function()return true end;assert(not n:ReadyFarmStop(r));InCombatLockdown=oldCombat
local pts=n:NodePoints("Peacebloom",1429)
assert(#pts>0)
local p=pts[1]
local real={mapID=1429,idx=1,node="Peacebloom",stops={p}}
assert(n:ReadyFarmStop(real))
n:PickSpot("Peacebloom",1429,p,true)
assert(not n:ReadyFarmStop(real))
local big={node="Copper Vein",mapID=1429,idx=1,stops={}}
for i=0,40 do for j=0,40 do table.insert(big.stops,{x=i/40,y=j/40}) end end
local cells,peak=n:FarmHeatCells(big)
assert(#cells==96 and peak>1)
local total=0
for _,c in ipairs(cells) do total=total+c.count end
assert(total==#big.stops)
local widget=getmetatable(Minimap)
function widget:GetSize()return self.w,self.h end
function widget:CreateLine()return CreateFrame("Line",nil,self) end
for _,m in ipairs({"SetStartPoint","SetEndPoint","SetThickness","SetColorTexture"}) do widget[m]=function()end end
local layer=CreateFrame("Frame")
local function identity(x,y)return x,y end
assert(n:DrawFarmHeat(big,layer,identity,1000,700,0,1,1)==96)
n:ClearFarmHeat()
local size=#frames
assert(n:DrawFarmHeat(big,layer,identity,1000,700,0,1,2)==96 and size==#frames)
n:ClearFarmHeat()
assert(n:DrawFarmHeat(big,layer,function()return nil end,1000,700,0,1,1)==0)
local calls=0
local canvas=CreateFrame("Frame");canvas:SetSize(1000,700)
WorldMapFrame=CreateFrame("Frame")
function WorldMapFrame:GetCanvas()return canvas end
function WorldMapFrame:SetMapID(m)self.id=m end
function WorldMapFrame:GetMapID()return self.id or 1429 end
OpenMapAPI={major=1,version=2,IsStitched=function()return true end,
 ArtTopLevel=function()error("missing layer")end,
 WorldFromMap=function(m,x,y)return x,y end,MapFromWorld=function(m,x,y)return x,y end,
 ShowWorld=function(x,y,z)assert(x>=.2 and x<=.8 and z>=2 and z<=40);calls=calls+1;return true end}
n.db.settings.worldmap=true
assert(n.OpenMap.PinLevel(canvas)==canvas:GetFrameLevel()+2000)
cmd("picks route");click("Disable ready order");assert(not r.readyOrder)
click("Show density");assert(r.density)
click("Frame route");advance(.1);assert(calls==1)
local drawn,draw=0,n.DrawFarmHeat
n.DrawFarmHeat=function(...)drawn=drawn+1;return draw(...) end
local tick
for _,e in ipairs(frames) do
 local fn=e.scripts.OnUpdate
 if fn and debug.getinfo(fn,"S").source:match("MapPins.lua$") then tick=fn end
end
assert(tick);tick(nil,.3);assert(drawn==1)
tick(nil,.3);assert(drawn==1)
click("Hide density");tick(nil,.3);assert(drawn==1)
click("Frame route");n.route=nil;advance(.2);assert(calls==1)
click("Show density");assert(not r.density)
OpenMapAPI=nil;assert(not n.OpenMap.FlyTo(1429,r.stops))
n.route=r;r.stops=original;r.idx=1
cmd("picks route");click("Enable ready order")
assert(r.readyOrder and r.stops[1]==original[3] and n.db.farmResume.stops[1].x==original[3].x)
local head=r.stops[1]
n:RouteStep(1)
assert(r.idx==2 and r.stops[1]==head and r.stops[2]==original[4] and r.laps==0)
assert(n.db.farmResume.idx==2 and n.db.farmResume.stops[2].x==original[4].x)
n.route=nil
clean(n)
print("4.2 nearby stop ordering, actual pickups, timing locks, stale requests, bounded heat pool, OpenMap and idle redraws passed")
