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
cmd("reminders");check();click("Mini tracker   /   Off");assert(opt.miniTracker)
click("Back to Interface");click("Mini and reminders");assert(b("Goal notifications   /   On"))
cmd("quick");click("Copper Ore");click("Start farm")
local r,s=n.route,n.farmSession
local f=assert(FantasyGlassSpotterMini)
assert(f.shown and not FantasyGlassSpotterRouteBar.shown and f.w==340)
local function hit(w)assert(w:IsEnabled());w.scripts.OnClick(w)end
hit(f.pause);assert(r.paused);hit(f.pause);assert(not r.paused)
local i=r.idx;hit(f.next);assert(r.idx~=i)
f.next.scripts.OnMouseDown();n:RouteStep(1);i=r.idx;hit(f.next);assert(r.idx==i)
WorldMapFrame=CreateFrame("Frame",nil,UIParent)
function WorldMapFrame:SetMapID(m)self.id=m end
local moved=0
OpenMapAPI={major=1,IsStitched=function()return true end,WorldFromMap=function(_,x,y)return x,y end,ShowWorld=function(x,y,z)moved=moved+1;return true end}
opt.worldmap=true;hit(f.map);advance(.1);assert(moved==1)
local sounds=0
n.FreeBagSlots=function()return 2 end
opt.sound=true;opt.goalChime=true;PlaySound=function()sounds=sounds+1 end
n:FieldReminders(s);assert(s.fieldNote:find("bag slots"))
advance(181);n:FieldReminders(s);assert(s.fieldNote:find("No target loot"))
s.loot[2770]=100;advance(2);n:FieldReminders(s);assert(s.fieldNote:find("Goal reached") and sounds==1)
advance(2);n:FieldReminders(s);assert(sounds==1)
local pins=0
n.WaypointAt=function()pins=pins+1;return true end
opt.alert=true;opt.fguiToasts=false
local function sight(x)n:Alert(nil,123,"Spotted",{name="Wolf",kind="tracked",mapID=1429,x=x,y=.4})end
sight(.3)
local card
for _,v in ipairs(frames) do if v.alert and v.way then card=v end end
assert(card and #n:AlertCards()==1)
hit(card.map);advance(.1);assert(moved==2 and pins==0)
card.way.scripts.OnMouseDown();sight(.31);hit(card.way);assert(card.way:GetText()=="Pin" and pins==0)
hit(card.way);assert(pins==0 and card.way:GetText()=="Confirm")
advance(6);hit(card.way);assert(pins==0);hit(card.way);assert(pins==1 and #n:AlertCards()==0)
sight(.4);hit(card.map);n:ClearAlerts();advance(.1);assert(moved==2)
sight(.4);advance(61);hit(card.way);assert(pins==1)
cmd("reminders");click("Show tracked cards   /   On");sight(.5);assert(#n:AlertCards()==0)
cmd("mini off");assert(not f.shown and FantasyGlassSpotterRouteBar.shown)
cmd("mini on");hit(f.swap);assert(b("Preview") and n.route==r and n.farmSession==s)
hit(f.finish);advance(6);hit(f.finish);assert(n.farmSession==s);hit(f.finish)
assert(not n.farmSession and n.route==r and f.shown)
n:StopRoute();assert(not f.shown)
clean(n)
print("DEV07 mini, stale clicks, reminders, sound, route actions, OpenMap, sightings and confirm passed")
