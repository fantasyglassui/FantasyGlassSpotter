local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
local map=1429
n.PlayerMapPos=function()return map,.43,.5 end
n.CurrentMap=function()return map end
n.MapYards=function()return 4000,3000 end
local p=n:FarmProfile()
local function visible(w)
 while w and w.shown do
  if w==FantasyGlassSpotterFarmDashboard then return true end
  w=w.parent
 end
end
local function find(kind,value)
 for _,w in ipairs(frames) do
  if w.kind==kind and visible(w) and w:GetText()==value then return w end
 end
end
local function button(t)return find("Button",t)end
local function has(t)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and visible(w) and (w:GetText() or ""):find(t,1,true) then return true end
 end
end
local widget=getmetatable(UIParent)
function widget:SetPoint(k,x,y,dx,dy)
 if k=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y end
end
UIParent:SetSize(720,480)
local function check()
 local used={}
 for _,f in ipairs(frames) do
  if (f.kind=="Button" or f.kind=="EditBox") and visible(f) and f.x then
   local a,x,y=f,0,0
   while a~=FantasyGlassSpotterFarmDashboard do x=x+(a.x or 0);y=y+(a.y or 0);a=a.parent end
   local r,b=x+f.w,y+f.h
   assert(x>=0 and y>=0 and r<=840 and b<=562,f:GetText().." out of bounds")
   for _,v in ipairs(used) do assert(r<=v.x or x>=v.r or b<=v.y or y>=v.b,f:GetText().." overlaps "..v.name) end
   used[#used+1]={x=x,y=y,r=r,b=b,name=f:GetText()}
  end
 end
 clean(n)
end
cmd("plan")
local root=FantasyGlassSpotterFarmDashboard
assert(button("Advanced") and button("Picks") and not button("Start farm"):IsEnabled())
check()
local qty,mins=assert(find("EditBox","20")),assert(find("EditBox","30"))
local query=assert(find("EditBox",""))
local count,search=0,n.QuickMaterials
n.QuickMaterials=function(...)count=count+1;return search(...)end
click("Linen Cloth")
assert(count==1 and button("Start farm"):IsEnabled() and has("Here"))
assert(not p.coach.key and not n.route and not n.farmSession)
check()
local warm=#frames
for i=1,5 do root.scripts.OnUpdate(root,1) end
assert(count==1 and warm==#frames)
click("Another spot")
qty:SetText("0");click("Start farm");assert(has("whole quantity"))
qty:SetText("12");mins:SetText("3");click("Start farm");assert(has("5 to 180"))
mins:SetText("25")
map=1411;click("Start farm");assert(not n.route and not p.coach.key and has("zone, targets"))
map=1429
query:SetText("not a real material");click("Search");assert(not button("Start farm"):IsEnabled())
cmd("quick Linen")
assert(has("Linen Cloth"))
click("Linen Cloth");click("Start farm")
assert(n.route and n.farmSession and p.coach.key=="Loot/2589" and n.route.mapID==1429)
assert(p.coach.items[1].qty==12 and p.coach.minutes==25 and n.route.coachPlan==p.coach.key)
local s,r=n.farmSession,n.route
s.loot[2589]=3
cmd("quick");click("Copper Ore")
assert(has("Copper Vein"))
click("Use in current session")
assert(n.route==r and button("Confirm change"))
advance(9);root.scripts.OnUpdate(root,1);assert(not button("Confirm change"))
click("Use in current session");click("Confirm change")
assert(n.route~=r and n.route.node and p.coach.key=="Gather/2770" and n.farmSession==s and s.loot[2589]==3)
cmd("quick");click("Peacebloom");assert(has("Peacebloom"))
local active=n.route
n.lapClock={};click("Use in current session");assert(n.route==active and has("timed lap"));n.lapClock=nil
click("Advanced");assert(button("Find sources"));click("Quick plan")
p.coach.checkpoint={}
click("Peacebloom");assert(not button("Use in current session"):IsEnabled() and n.route==active)
p.coach.checkpoint=nil
assert(#n:QuickMaterials("|Hitem:2589|h[Cloth]|h")>0)
assert(#n:QuickMaterials("|Hspell:2589|h[Cloth]|h")==0)
n.db.settings.bundled=false
click("Search");assert(has("Data addon") and n.route==active)
check()
print("DEV02 quick planning, draft isolation, local loot, profession example, session continuity, expiry, bounds, data off and stale actions passed")
