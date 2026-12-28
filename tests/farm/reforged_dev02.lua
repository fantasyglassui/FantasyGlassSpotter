-- Exercise only the controls a player can see, including nested tools.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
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
local function search(s)
 local input
 for _,w in ipairs(frames) do
  if w.kind=="EditBox" and on(w) then assert(not input);input=w end
 end
 assert(input);input:SetText(s);input.scripts.OnTextChanged(input,true)
 return input
end
-- A cold search should not touch loaded data, price history or comparisons.
local original,scans={},0
for _,k in ipairs({"CoachCompare","YieldSwitchRows","FarmBrowse","FarmGatherRows","FieldCheck","FarmUnitPrice"}) do
 local key=k;original[key]=n[key]
 n[key]=function(...)scans=scans+1;return original[key](...)end
end
cmd("tools AFK")
top=assert(FantasyGlassSpotterFarmDashboard)
check()
assert(top.scale*840<=720 and top.scale*562<=480)
assert(button("Timing samples") and has("1 tool"))
local before=#frames
for i=1,30 do
 search(".*[");assert(has("No matching tools"))
 search("a");assert(button("More tools"));top.scripts.OnMouseWheel(top,-1)
 assert(has("Page 2 of"));top.scripts.OnMouseWheel(top,1)
 search("  DEATH  afk ");assert(button("Timing samples"));tick()
end
assert(before==#frames and scans==0 and not n.farmSession and not n.route)
local input=search("AFK")
input.scripts.OnEnterPressed(input);check()
assert(has("Timing samples") and button("Auto") and scans==0)
click("Tools");assert(button("Back to Timing samples"))
click("Back to Timing samples");assert(button("Auto"))
for _,k in ipairs({"travel","lap","laps","yield","decide","results","forecast","samples"}) do
 cmd("coach "..k);check()
end
-- No intermediate Coach comparison is allowed on direct timing links.
local temporary=n.CoachCompare
n.CoachCompare=function()error("unexpected Coach scan")end
cmd("coach results");cmd("coach samples");cmd("coach laps");tick()
n.CoachCompare=temporary
for k,v in pairs(original) do n[k]=v end

local expected={
 {"Find resources","Planner","Gather","Favorites","Rares","Finds","Sources","Data"},
 {"Routes and zones","Routes","Compare","Zones","Split","Backups","Loops","Revise","Circuit"},
 {"Live session","Live","Pace","LiveLoot","BagGains","Goals","Heat","Timers"},
 {"Laps and timing","Travel","Lap","Splits","Yield","Switch","Results","Forecast","Samples"},
 {"Loot and value","History","Runs","Best","Records","Prices","Market"}
}
local function tile(id)
 for _,w in ipairs(frames) do
  if on(w) and w.kind=="Button" and w.destination==id and w.h==80 then return w end
 end
end
local function use(id)
 local w=assert(tile(id),id)
 local title=w:GetText()
 click(w)
 assert(has(title) or has("Track a zone run first"),title)
 assert(button("Dashboard") and not has("Farming tools"))
end
local total=0
for _,g in ipairs(expected) do
 for i=2,#g do
  click("Tools");click(g[1]);use(g[i]);total=total+1
  tick();assert(not n.route and not n.farmSession and not n.lapClock)
 end
end
assert(total==36)
-- A tracked run opens the four restricted zone screens directly.
n.PlayerMapPos=function()return 1435,.5734,.5652 end
n.db.settings.record=true
cmd("coach 30 gather 8839x5");click("Zones");click("Start session");click("Track run")
local s=n.farmSession;local run=assert(s.zoneRun)
for _,k in ipairs({"Live","Loops","Revise","Backups"}) do
 click("Tools");click(k=="Live" and "Live session" or "Routes and zones");use(k)
 assert(not has("Track a zone run first") and run==s.zoneRun and s==n.farmSession and not n.route)
end
click("Farm");click("Tools");assert(tile("Live"))
use("LiveLoot");assert(has("Live loot"))
click("Review");click("Live loot");assert(button("Bag gains"))
click("Tools");click("Loot and value");use("Runs")
local cost=assert(find("EditBox","0"));cost:SetText("600")
click("Set live cost");assert(s.expense==600)
click("Stop session")
assert(not button("Set live cost"))
assert(not n.farmSession)

-- Resolve the selected character run, including a second page, by identity.
local p=n:FarmProfile()
for i=1,13 do
 n:FarmCommand("start");n.farmSession.expense=i*10000;advance(65);n:FarmCommand("stop")
end
cmd("review")
for i=1,10 do click("Older") end
assert(has("SESSION 11 OF"))
click("Run costs")
assert(has("3.000g travel expense") and has("2 / 2"))
click("Dashboard");assert(has("SESSION 11 OF"))
click("Tools");assert(tile("Market")==nil and tile("Results"))
click("Dashboard");assert(has("SESSION 11 OF"))
-- Re-entry keeps the selected saved circuit and invalidates a pending load.
for i=1,7 do
 assert(n:LoadRoute({mapID=1435,label="Route "..i,kind="node",stops={{x=.2,y=.2},{x=.4,y=.3}}},true))
 assert(n:SaveFarmRoute("Loop "..i))
end
local active=n.route
cmd("plan");click("More");click("Load route")
assert(has("Confirm within"))
click("Tools");use("Routes");click("Dashboard")
assert(has("2 of 2") and button("Load route") and not button("Confirm load") and n.route==active)
local draft=assert(find("EditBox","8839x5"))
draft:SetText("8839x15")
click("Tools");click("Dashboard")
assert(find("EditBox","8839x15") and p.coach.items[1].qty==5)
click("Find sources")
assert(has("MATCHING SOURCES") and p.coach.items[1].qty==15)
draft:SetText("8839x20")
click("Tools");use("Gather");click("Dashboard")
assert(has("Targets edited") and not has("MATCHING SOURCES"))
assert(find("EditBox","8839x20") and p.coach.items[1].qty==15)
click("Find sources");click("Tools");click("Dashboard")
assert(has("MATCHING SOURCES") and p.coach.items[1].qty==20)
-- Tool usage is local to the window and never migrates into either save.
assert(not p.recentTools and not n.db.recentTools)
logout(n,emit)
print("DEV02 directory, 36 tool links, compact controls, no idle scans, tracked zones, history focus and cancellation passed")
