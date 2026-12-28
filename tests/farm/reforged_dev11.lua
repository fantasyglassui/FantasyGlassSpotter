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
-- Verify cold construction and reuse through actual client entry points.
local baseline=#frames
local made={}
for _,name in ipairs({"MakeFarmViews","MakeFarmTools","MakeRunReview","MakeSettingsView","MakeGroupView","PerformanceView"}) do
 local method,original=name,n[name]
 n[name]=function(...)made[method]=(made[method] or 0)+1;return original(...)end
end
local reads,clocks,memory=0,0,0
debugprofilestop=function()clocks=clocks+1;return clocks*.25 end
UpdateAddOnMemoryUsage=function()memory=memory+1 end
GetAddOnMemoryUsage=function()return 768 end
local original=n.RunChart
n.RunChart=function(...)reads=reads+1;return original(...)end
cmd("live");top=FantasyGlassSpotterFarmDashboard;check()
local cold=#frames-baseline
assert(cold<350 and not next(made) and top.scale*562<=480)
local idle=#frames
for i=1,8 do tick() end
assert(#frames==idle and reads==0 and memory==0 and clocks==0)
-- A stale Start must never stop a run that began elsewhere.
cmd("farm start")
local session=n.farmSession
click("Start session");assert(n.farmSession==session and has("Session changed"))
assert(reads==1)
for i=1,20 do tick() end
assert(reads==1 and clocks==0)
assert(n:RecordFarmLoot("You receive |Hitem:2589|h[Linen Cloth]|hx3.",11))
tick();assert(reads==2 and has("3 items  /  Peak 3"))
assert(not n:RecordFarmLoot("You receive |Hitem:2589|h[Linen Cloth]|hx3.",11))
tick();assert(reads==2)
advance(40);tick()
assert(reads==3 and has("Last 2 minutes"))
click("Tools");assert(made.MakeFarmTools==1 and not made.MakeFarmViews)
click("Dashboard");assert(n.farmSession==session)
click("Settings");click("Performance")
assert(has("Ready to test") and not button("Print results"):IsEnabled())
assert(not made.MakeRunReview and not made.MakeFarmViews)
click("Capture 30 sec");assert(n:PerformanceState() and memory==1)
tick();tick();assert(has("28 sec left") and clocks>0)
local ok=n:ProfileCall("minimap",function()error("simulated")end)
assert(not ok);tick();assert(has("1 caught errors"))
click("Stop capture");assert(memory==2 and not n:PerformanceState() and has("1536.0 KiB at start"))
click("Print results")
-- A stale timer must not stop a newer manual capture.
cmd("farmperf start");advance(31);tick();assert(n:PerformanceState())
cmd("farmperf stop");tick();assert(not n:PerformanceState())
click("Capture 30 sec");click("Farm")
top:Hide();advance(31);assert(not n:PerformanceState())
cmd("performance");check();assert(has("CAPTURE STOPPED"))
local savedTimer=debugprofilestop
debugprofilestop=nil;click("Capture 30 sec");assert(has("timing API unavailable") and not n:PerformanceState())
debugprofilestop=savedTimer;click("Capture 30 sec")
debugprofilestop=function()error("timer provider fault")end
local ran=0
assert(n:ProfileCall("coach",function()ran=ran+1 end))
assert(ran==1 and not n:PerformanceState());tick();assert(has("Timing API lost"))
debugprofilestop=savedTimer
local frozen=clocks
click("Review");click("Plan");click("Group");click("Farm")
assert(not made.MakeFarmViews)
click("Live loot");assert(made.MakeFarmViews==1)
click("Dashboard");click("Tools");click("Dashboard")
click("Settings");click("Performance")
local built=#frames
for i=1,8 do
 click("Farm");click("Review");click("Plan");click("Group");click("Settings");tick()
end
assert(#frames==built and clocks==frozen)
for name,count in pairs(made) do assert(count==1,name) end
assert(made.MakeRunReview and made.MakeGroupView and made.PerformanceView)
assert(session==n.farmSession)
cmd("farm stop")
print("DEV11 dashboard",cold,"cold Farm widgets, 20 idle ticks without chart work, lazy pages and local capture passed")

-- Independent rectangle membership and global nearest oracle. Preserve
-- boundary points, ties, reused buffers and non-square map scales.
local points,buffer={},{}
local farmPoints=n.FarmMobPoints
n.FarmMobPoints=function()return points end
for i=1,2600 do points[i]={x=((i*1327)%2707)/2707,y=((i*1787)%2903)/2903} end
points[#points+1]={x=1,y=1};points[#points+1]={x=0,y=0}
points[#points+1]={x=0/0,y=.1};points[#points+1]={x=.1,y=1.1}
local function oracle(x,y,r,w,h)
 local nearby,best=n:NearbyFarmMobs(1,1429,x,y,r/w,r/h,true,w,h,buffer)
 assert(nearby==buffer)
 local seen,minD={},math.huge
 for _,p in ipairs(nearby) do assert(not seen[p]);seen[p]=true end
 local function d(p)local dx,dy=(p.x-x)*w,(p.y-y)*h;return dx*dx+dy*dy end
 for _,p in ipairs(points) do
  if n.ValidCoordinate(p.x) and n.ValidCoordinate(p.y) then
   assert((seen[p] or false)==(math.abs(p.x-x)<=r/w and math.abs(p.y-y)<=r/h))
   minD=math.min(minD,d(p))
  end
 end
 assert(best and minD==d(best))
end
for i=1,180 do
 oracle((i%31)/31,((i*17)%67)/67,i%3==0 and 0 or i%5==0 and 200 or 8,
  i%2==0 and 9800 or 600,i%2==0 and 510 or 8000)
end
oracle(1,1,0,4100,2000);oracle(0,0,100,4100,2000)
points={{x=.25,y=.5},{x=.75,y=.5}}
for i=1,120 do points[#points+1]={x=.04,y=.03} end
local _,closest=n:NearbyFarmMobs(1,1429,.5,.5,.001,.001,true,3000,2800,buffer)
assert(closest==points[1])
assert(not select(2,n:NearbyFarmMobs(1,1429,.4,.5,0/0,.1,true,3000,3000,buffer)))
-- Count data accesses rather than impose machine-dependent time thresholds.
local accesses=0
points={}
for i=1,25000 do
 local p={x=.43+(i*37%701)/1900,y=.26+(i*19%431)/1100}
 points[i]=setmetatable({},{__index=function(_,k)accesses=accesses+1;return p[k]end})
end
n:NearbyFarmMobs(1,1429,.1,.3,.01,.012,true,5200,3400,buffer)
accesses=0
local sum=0
for i=1,180 do
 local _,p=n:NearbyFarmMobs(1,1429,.1+i*.0005,.3+i*.0007,.01,.012,true,5200,3400,buffer)
 sum=sum+p.x+p.y
end
assert(math.abs(sum-142.83636363636444)<.000001 and accesses<400000)
print("DEV11 182 exhaustive nearest and range checks, ties and invalid inputs passed.",accesses,"point fields read over 180 dense queries")
n.FarmMobPoints=farmPoints
-- Real driver functions, coordinates lost and recovered without changing zone.
function widget:GetSize()return self.w,self.h end
function widget:CreateLine()return CreateFrame("Line",nil,self)end
function Minimap:GetZoom()return 0 end
function Minimap:IsVisible()return true end
local canvas=CreateFrame("Frame");canvas:SetSize(1000,680)
local scale=1
function canvas:GetScale()return scale end
WorldMapFrame=CreateFrame("Frame")
function WorldMapFrame:GetCanvas()return canvas end
function WorldMapFrame:GetMapID()return 1429 end
local mini=n.perfFrames["minimap pins"].scripts.OnUpdate
local world
for _,f in ipairs(frames) do
 local fn=f.scripts.OnUpdate
 if fn and debug.getinfo(fn,"S").source:match("MapPins.lua$") then world=fn end
end
assert(world)
local x,y=.4,.5
n.PlayerMapPos=function()return 1429,x,y end
n.MapYards=function()return 4500,3000 end
n.db.settings.bundled=false;n.db.settings.glassPins=false;n.db.settings.edgeArrow=true
n.db.settings.minimap=true;n.db.settings.worldmap=true;n.db.settings.routes=false
n.db.mobs[111111]={name="Sample",maps={[1429]={{x=.41,y=.5},{x=.42,y=.5}}}}
n.db.tracked={[111111]=1}
math.atan2=math.atan2 or math.atan
local function count(parent)
 local result=0
 for _,f in ipairs(frames) do
  if f.parent==parent and f.shown and f.npcID==111111 then result=result+1 end
 end
 return result
end
n:Notify();mini(nil,.2);world(nil,.2)
assert(count(Minimap)==2 and count(canvas)==2)
x,y=nil,nil;mini(nil,.2);assert(count(Minimap)==0)
x,y=.4,.5;mini(nil,.2);assert(count(Minimap)==2)
scale=0;world(nil,.2);assert(count(canvas)==0)
scale=1;world(nil,.2);assert(count(canvas)==2)
x=.1;mini(nil,.2);assert(count(Minimap)==1)
local writes=0
local oldPoint=widget.SetPoint
function widget:SetPoint(...)writes=writes+1;oldPoint(self,...)end
for i=1,6 do mini(nil,2.1) end
assert(writes==0)
x=.4;mini(nil,.2)
local place=n.PinArt.Place
local function broken()error("mock interrupted draw")end
n.PinArt.Place=broken;n:MarkMapDirty();n:MarkMinimapDirty()
mini(nil,.2);world(nil,.2)
assert(count(Minimap)==0 and count(canvas)==0 and #n.errorLog==2)
for _,v in ipairs(n.errorLog) do assert(v.msg:find("mock interrupted draw",1,true)) end
n.errorLog={}
n.PinArt.Place=place
world(nil,.2);mini(nil,.2);assert(count(Minimap)==0 and count(canvas)==0)
world(nil,1);mini(nil,1);assert(count(Minimap)==2 and count(canvas)==2)
clean(n)
print("DEV11 pin recovery, invalid geometry, position loss, unchanged arrow writes and retry passed")
