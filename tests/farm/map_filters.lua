local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
local widget=getmetatable(UIParent)
function widget:GetSize()return self.w,self.h end
function widget:CreateLine()return CreateFrame("Line",nil,self)end
local scale=1
local canvas=CreateFrame("Frame")
canvas:SetSize(1000,700)
function canvas:GetScale()return scale end
WorldMapFrame=CreateFrame("Frame")
WorldMapFrame:SetSize(1024,768)
function WorldMapFrame:GetCanvas()return canvas end
function WorldMapFrame:GetMapID()return 1429 end
local tick
for _,v in ipairs(frames) do
 local fn=v.scripts.OnUpdate
 if fn and debug.getinfo(fn,"S").source:match("MapPins.lua$") then tick=fn end
end
assert(tick)
local moved,pins=0,0
OpenMapAPI={major=1,IsStitched=function()return true end,
 WorldFromMap=function(_,x,y)return x,y end,MapFromWorld=function(_,x,y)return x,y end,
 ShowWorld=function(x,y,z)moved=moved+1;return true end}
n.WaypointAt=function()pins=pins+1 end
local s=n.db.settings
s.bundled=false;s.worldmap=true;s.routes=false;s.livePins=true;s.nodeWorldmap=true;s.nodesMySkill=false
n.nodes={Flower={"herb",0,0,{[1429]={40,50,41,50,42,50}}},Rock={"ore",0,0,{[1429]={50,60}}}}
n.bundled={};s.nodes={Flower=true,Rock=true}
n.ExternalSpawns=nil
n.db.mobs[1]={name="Wolf",class="normal",maps={[1429]={{x=.4,y=.5,n=1},{x=.41,y=.5,n=1},{x=.42,y=.5,n=1}}}}
n.db.tracked[1]=1
n.liveRares={{m=1429,x=.4,y=.5,id=9,name="Rare"}}
n.PointStatus=function(_,id,map,x)if x==.42 then return "Waiting",true,89 end end
local function visible(key,value)
 local out={}
 for _,v in ipairs(frames) do
  if v.parent==canvas and v.shown and v[key]==value then out[#out+1]=v end
 end
 return out
end
local function mobs()return visible("npcID",1)end
local function herbs()return visible("node","Flower")end
local function update()tick(nil,.25);clean(n)end
update()
assert(#mobs()==2 and #herbs()==2)
local get=WorldMapFrame.GetMapID
WorldMapFrame.GetMapID=function()error("changing maps")end
update();assert(#mobs()==0 and #herbs()==0)
WorldMapFrame.GetMapID=nil
update();assert(#mobs()==0)
local reads=0
WorldMapFrame.GetMapID=function()reads=reads+1;return 1429 end
update();assert(#mobs()==2 and #herbs()==2 and reads==1)
WorldMapFrame.GetMapID=get
local one=mobs()[1]
assert(one.group and #one.group==2 and one.farmBadge:GetText()=="2")
assert(mobs()[2].farmBadge:GetText()=="~2m")
one.scripts.OnClick(one,"LeftButton");assert(moved==1 and pins==0)
scale=4;update();assert(#mobs()==3 and #herbs()==3 and not one.farmBadge:IsShown())
one.scripts.OnClick(one,"LeftButton");assert(pins==1)
scale=1;update()
click("Farm pins");click("Herbs");update()
assert(#herbs()==0 and #visible("node","Rock")==1 and s.nodes.Flower)
click("Tracked");update();assert(#mobs()==0 and n.db.tracked[1]==1)
click("Reset filters");update();assert(#mobs()==2)
click("Live rares");update();assert(#visible("entry",n.liveRares[1])==0)
click("Route only");update();assert(#mobs()==0 and #herbs()==0)
cmd("mapfilters reset");update();assert(#herbs()==2)
n.NodeRespawn=function()return 30 end
n:PickSpot("Flower",1429,{x=.4,y=.5},false);update()
assert(#herbs()==3 and herbs()[1].backAt)
advance(31);update();assert(#herbs()==2 and not herbs()[1].backAt)
OpenMapAPI=nil;n:MarkMapDirty();update();assert(#mobs()==3)
cmd("mapfilters");click("Group pins   /   Auto");update();assert(#mobs()==2)
one.scripts.OnClick(one,"LeftButton");update();assert(#mobs()==3 and pins==1)
cmd("mapfilters reset");update()
local count=#frames
for i=1,10 do update() end
assert(#frames==count)
print("DEV09 grouping, scale, cooldown isolation and expiry, filters, OpenMap framing, fallback and pool reuse passed")
