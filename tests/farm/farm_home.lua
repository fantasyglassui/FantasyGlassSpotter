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
local p=n:FarmProfile()
local s=n:SharingSummary()
local reads,orig=0,n.FarmPicks
n.FarmPicks=function(...)reads=reads+1;return orig(...)end
cmd("");assert(b("Show me how") and reads==0);check()
local root=FantasyGlassSpotterFarmDashboard
click("Herbs");check();click("Only this zone");check();click("All zones")
click("Ore");check()
click("Creatures and leather");click("Skinning");check();click("Show drops")
local built,count=#frames,reads
for i=1,10 do root.scripts.OnUpdate(root,1) end
assert(built==#frames and count==reads)
click("Gold");check();assert(b("Review runs"))
click("My favorite farms");check();assert(b("Saved routes"))
click("Show me how");check();click("Copper Ore");check()
local q=assert(find("EditBox","10"))
q:SetText("0");click("Preview route");assert(b("Preview route"))
q:SetText("27");click("Preview route");check();click("Back");assert(q:GetText()=="27")
click("Preview route");click("Try the last step");check()
click("Stop route");assert(not b("Open practice draft"))
click("Stop session");click("Open practice draft")
assert(find("EditBox","27") and b("Preview") and not n.route and not n.farmSession and not p.coach.key)
click("Start farm");assert(n.route and n.farmSession and p.coach.key=="Gather/2770")
local route,session=n.route,n.farmSession
assert(n:FarmLanding()=="Farm")
click("Tutorial");click("Linen Cloth");click("Preview route");click("Try the last step")
click("Stop session");click("Exit tutorial");click("Open dashboard");check()
assert(route==n.route and session==n.farmSession and s==n:SharingSummary())
local tip=GameTooltip
GameTooltip={SetOwner=function(t,o)t.owner=o end,IsOwned=function(t,o)return t.owner==o end,Show=function(t)t.on=true end,Hide=function(t)t.on=false end,AddLine=function(t,v)t.last=v end}
local h=assert(b("Home"));h.scripts.OnEnter(h);assert(GameTooltip.on and GameTooltip.last)
h.scripts.OnLeave(h);assert(not GameTooltip.on);GameTooltip=tip
cmd("home");click("Herbs")
local row
for _,w in ipairs(frames) do if w.kind=="Button" and w.w==493 and visible(w) then row=w;break end end
assert(row);row.scripts.OnClick(row);assert(b("Preview") and n.route==route)
n.db.settings.bundled=false;cmd("tutorial");click("Linen Cloth");assert(b("Exit tutorial") and not b("Preview route"))
click("Exit tutorial");click("Creatures and leather");check();assert(b("Saved routes"))
clean(n)
print("DEV04 home, categories, walkthrough, validation, real draft, tooltips, layout, idle, offline and active-run isolation passed")
