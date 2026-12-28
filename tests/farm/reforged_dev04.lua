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
local map,x,y=1424,.4,.5
n.PlayerMapPos=function()return map,x,y end
n.MapYards=function()return 4000,3000 end
local p=n:FarmProfile()
local c=p.coach
n.db.settings.record=true
local function field(width)
 for _,w in ipairs(frames) do
  if w.kind=="EditBox" and w.w==width and on(w) then return w end
 end
 error("No field of width "..width)
end
local function row(i)
 for _,w in ipairs(frames) do
  if w.kind=="Button" and w.w==436 and w.y==70+(i-1)*51 and on(w) then return w end
 end
 error("Missing visible row "..i)
end
local function sources()
 local rows,state=n:CoachCompare()
 return n:PlanBook("sources",rows,state),rows
end
-- Exercise actual community coverage, including nodes, specialist farms
-- and combined sources. No timed data means no finish or hourly promise.
for _,spec in ipairs({{"Skin","2318,2319"},{"Gather","765x20,2447x10"},{"Loot","2589,2592,4306,4338,14047"}}) do
 assert(n:SetRunPlan(spec[2],30,spec[1]))
 local book,all=sources()
 assert(#all>1 and not book.active)
 local localRows=n:PlanFilter(book,2,true,false)
 local full=n:PlanFilter(book,1,false,true)
 for _,r in ipairs(localRows) do assert(r.map==map) end
 for _,r in ipairs(full) do assert(r.coverage==book.stat.remaining) end
 for _,r in ipairs(all) do
  assert(r.intel.total==nil and r.intel.net==nil and r.intel.score==nil)
  local matches=0
  for i=1,#book.goals do
   local need,info=n:PlanMaterial(book,r,i)
   assert(need and not info:find("per hour"))
   if not info:find("No mapped") then matches=matches+1 end
  end
  assert(matches==r.coverage)
 end
end
assert(n:SetRunPlan("2589x100,2592x30",30,"Loot"))
local book,all=sources()
local here,far
for _,r in ipairs(all) do
 if r.map==map and r.coverage==2 then here=r end
 if r.map==1442 and r.coverage==2 then far=r end
end
assert(here and far and not far.intel.travel)
n.db.farmPrices={[2589]=10000,[2592]=20000}
c.records[far.key]={counts={[2589]=20,[2592]=10},timed=600,seconds=600,units=30,at=time(),plan=c.key,
 source=far.source,map=far.map,label=far.title,best=180}
local function foreign()
 local b,choices=sources()
 for _,r in ipairs(choices) do if r.key==far.key then return b,r end end
end
local sample,b=foreign()
assert(not b.intel.total and not b.intel.net and b.intel.travel==nil)
assert(n:SetCoachTrip(1442,5,10000,map))
sample,b=foreign()
assert(b.intel.travel==300 and b.intel.total==3300 and b.intel.cost==10000 and b.intel.budget=="25:00 over")
assert(b.intel.score>0 and b.intel.net>0)
local original=sample.rows[1]
for _,k in ipairs({2,3}) do
 local sorted=n:PlanFilter(sample,k,false,false)
 local field=k==2 and "travel" or "total"
 local prev=-1
 for _,r in ipairs(sorted) do
  local v=r.intel[field] or math.huge
  assert(v>=prev);prev=v
 end
 assert(sample.rows[1]==original)
end
-- Open a single remote source through the UI. Check the trip editor,
-- including validation and an origin change between preview and Save.
assert(n:SetCoachTrip(1442,0,0,map))
map=1411
assert(n:SetRunPlan("8839x5",30,"Gather"))
cmd("plan");top=FantasyGlassSpotterFarmDashboard;check()
click("Find sources");assert(has("MATCHING SOURCES") and button("Trip").enabled)
click("Trip")
local duration,cost=field(131),field(151)
duration:SetText("181");cost:SetText("100")
click("Save trip");assert(has("0 to 180"))
duration:SetText("2.5");cost:SetText("350")
map=1429;click("Save trip");assert(not next(c.fares))
map=1411;click("Save trip")
local key,fare=next(c.fares)
assert(fare and fare.origin==map and fare.cost==350 and fare.seconds==150 and not n.route)
assert(has("Trip saved"))
click("Use source");assert(button("Confirm source"))
fare.seconds=250
click("Confirm source")
assert(not n.route and has("Travel changed"))
click("Trip");field(131):SetText("0");click("Save trip");assert(not next(c.fares))
click("Local only");assert(button("Reset filters"))
click("Reset filters")
click("Materials");assert(has("Mapped node"))
click("Map");assert(has("Pins only"))
-- Same goal refreshes must not replace the Coach record or recompute
-- comparisons on filter, tab, page, pin or idle interactions.
map=1424
assert(n:SetRunPlan("2589x40,2592x5",30,"Loot"))
cmd("plan")
local items=c.items
click("Find sources");assert(c.items==items)
local scan=n.CoachCompare
n.CoachCompare=function()error("Planner reran Coach on local interaction")end
click("Use source");click("Pin")
assert(not button("Confirm source") and has("B pinned") and has("Trip cost"))
click("More");assert(has("B pinned"))
click("Local only");click("Full list");click("Coach order");click("Shortest trip")
assert(button("Fastest finish") and button("Reset").enabled)
click("Reset");click("Materials");assert(has("per 100 attempts"))
click("Side by side");assert(button("Unpin"));click(row(2));assert(has("B pinned"))
for i=1,15 do tick() end
assert(not n.route and not n.farmSession)
n.CoachCompare=scan
click("Tools");click("Dashboard")
assert(has("B pinned"))
click("Map");click(row(2));click("Use source")
field(196):SetText("2589x60");tick()
assert(not button("Confirm source") or not button("Confirm source").enabled)
assert(not n.route and c.items==items)
click("Find sources");assert(c.items[1].qty==60)
-- Saved order matching uses the exact route, current speed, target set and
-- mode. The library must load at stop 1 even when stop 2 is closer.
assert(n:SetRunPlan("8838x10,13464x10",30,"Gather"))
local function save(name,ax,bx,qty)
 local d={mapID=map,kind="item",label=name,stops={{x=ax,y=.5},{x=bx,y=.5}}}
 assert(n:LoadRoute(d,true));assert(n:SaveFarmRoute(name))
 if qty then
  local v={times={},at=time()}
  for i=1,3 do
   v.times[i]=600
   n:SaveLapYield({mode="Gather",counts={[8838]=qty,[13464]=qty}},v,600)
  end
  p.lapHistory[n.LapCircuitKey(d,0)]=v
 end
end
save("A",.575,.4,2);save("B",.4,.575);save("C",.42,.3,1)
for i=4,8 do save("D"..i,.35+i*.01,.45) end
local active=n.route
local quote=n.FarmSale
n.FarmSale=function()error("Price lookup in library")end
cmd("plan");click("Saved routes")
assert(has("Stop 1   57.5, 50.0") and has("1:40"))
click("Timed only");assert(has("2/8 routes"))
click("Materials");assert(has("3/3 laps"))
click("Pin");assert(has("B pinned") and has("Dry laps"))
click("Reset");click("More");assert(has("B pinned"))
click("Map");click("Load route");click("Name order");assert(not button("Confirm load"))
assert(n.route==active)
n.FarmSale=quote
assert(n:LoadFarmRoute("C"));cmd("farm start")
local live=n.route
click("Compare routes");assert(button("Preview switch"))
click("Side by side")
assert(has("Buffer") and has("Worth switching") and has("Stay on this circuit"))
click("Preview switch");click("Materials")
assert(not button("Confirm switch") and has("3/3 laps") and n.route==live)
click("Preview switch");click("Confirm switch")
assert(n.route.saved=="A" and n.route.idx==2)
click("Undo switch");assert(n.route.saved=="C")
cmd("plan");click("Saved routes");click("Load route");click("Confirm load")
assert(n.route.saved=="A" and n.route.idx==1)
cmd("plan");click("Find sources")
local session=n.farmSession
assert(n:RecordFarmLoot("You receive |Hitem:8838|h[Material]|hx1.",301))
tick();assert(has("progress changed"))
click("Refresh");assert(session==n.farmSession and session.loot[8838]==1)
assert(not p.pinned and not n.db.pinned and not c.pinned)
logout(n,emit)
print("DEV04 saved orders, trip costs, full coverage, comparison pins, filters, insufficient data, stale actions and timed switches passed")
