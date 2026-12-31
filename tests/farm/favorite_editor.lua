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
local function row(i)
 local a={}
 for _,v in ipairs(frames) do if v.kind=="Button" and v.w==493 and visible(v) then a[#a+1]=v end end
 local button=assert(a[i]);button.scripts.OnClick(button)
end
local p=n:FarmProfile()
for i=1,6 do assert(n:ChangeFavorite({id=2770,kind="Gather",map=1429,node="Copper Vein",qty=i,minutes=15})) end
local first=p.quickFavorite
cmd("favorites");check();click("Next");click("Organize");check();row(1);check()
local field=assert(find("EditBox",""))
field:SetText("Copper |H");click("Save changes");assert(b("Save changes") and p.quickFavorite==first)
field:SetText("  Copper loop  ");click("Make first");click("Save changes")
assert(p.quickFavorite.qty==2 and p.quickFavorite.label=="Copper loop")
click("Organize");row(1);field:SetText("Discard");click("Move down");click("Cancel")
assert(p.quickFavorite.qty==2 and p.quickFavorite.label=="Copper loop")
click("Organize");row(1);click("Move down");click("Save changes");assert(p.quickFavorite==first)
local f=p.quickFarms[2]
assert(not n:EditFavorite(f,string.rep("a",41),1) and not n:EditFavorite(f,"abc",7))
assert(not n:EditFavorite({id=f.id,map=f.map,node=f.node,kind=f.kind,qty=f.qty,minutes=f.minutes},"stale",1))
assert(not n.route and not n.farmSession)
cmd("quick");click("Copper Ore");click("Start farm")
local s,r=n.farmSession,n.route
cmd("notifications");check();click("Low bag space   /   On");click("Time left and time up   /   On")
click("No target loot for 3 min   /   On");click("Copy notices to chat   /   On")
local reads,prints=0,0
local printOld=n.Print
n.Print=function()prints=prints+1 end
n.FreeBagSlots=function()reads=reads+1;return 1 end
advance(1900);n:FieldReminders(s);assert(reads==0 and not n.recentNotices)
click("Low bag space   /   Off");advance(2);n:FieldReminders(s)
assert(reads==1 and #n.recentNotices==1 and prints==0)
click("Time left and time up   /   Off");advance(2);n:FieldReminders(s)
assert(#n.recentNotices==2 and n.recentNotices[1].msg:find("Time budget"))
click("Smart reminders   /   On");assert(not b("Low bag space   /   Muted"):IsEnabled())
click("Clear notices");assert(not n.recentNotices);click("Tracker and reminders");check()
assert(n.farmSession==s and n.route==r)
n.Print=printOld
function widget:SetScale(v)self.testScale=v end
UIParent:SetSize(300,180)
local opt=n.db.settings
opt.alert=true;opt.fguiToasts=false;opt.sightScale=1.3
for i=1,3 do n:Alert(nil,100+i,"Wolf",{kind="tracked",name="Wolf",mapID=1429,x=.4,y=.5}) end
local holder=FantasyGlassSpotterAlerts
assert(holder.h==168 and holder.h*holder.testScale<=180 and holder.w*holder.testScale<=300)
WorldMapFrame=CreateFrame("Frame",nil,UIParent);opt.worldmap=true
cmd("mapfilters");local tray=FantasyGlassSpotterMapFilters
assert(tray.testScale*tray.h<=180 and tray.testScale*tray.w<=300)
UIParent:SetSize(1920,1080);emit("UI_SCALE_CHANGED")
assert(holder.testScale==1.3 and tray.testScale==opt.windowScale)
clean(n);logout(n,emit);n=boot("../")
p=n:FarmProfile();assert(#p.quickFarms==6 and p.quickFarms[2].label=="Copper loop")
assert(not n.db.settings.chatNotices and not n.recentNotices)
assert(n:EditFavorite(p.quickFarms[2],"",2) and not p.quickFarms[2].label)
clean(n)
print("DEV12 favorite rename, cancel, paging, stale edits, notifications, scaling and reload passed")
