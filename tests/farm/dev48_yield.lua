-- Use the full client harness, real v36 routes and synthetic loot events.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local map,x,y=1425,.2,.2
local function pos() return map,x,y end
n.PlayerMapPos=pos
local function button(label,which)
 local found=0
 for _,b in ipairs(frames) do
  if b.kind=="Button" and b.shown and b.parent and b.parent.shown and b:GetText()==label and b.scripts.OnClick then
   found=found+1
   if found==(which or 1) then return b end
  end
 end
end
local function click(label,which)
 local b=assert(button(label,which),label)
 b.scripts.OnClick(b);clean(n)
end
local function loot(id,amount)
 assert(n:RecordFarmLoot("You receive |Hitem:"..id.."|h[Material]|hx"..amount.."."))
end
local function message(text)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and tostring(w.text):find(text,1,true) then return true end
 end
end
n.MapYards=function()return 4000,3000 end
local function draw()
 local f=FantasyGlassSpotterFarmDashboard
 f.scripts.OnUpdate(f,1)
 clean(n)
end
local function check()
 n:CheckFarmArrival(map,x,y)
 clean(n)
end
local function step(t)
 for i=1,t do advance(1);check() end
end
local function visit(q,t)
 step(t-1);x,y=q.x,q.y
 advance(1);check()
end
local function near(a,b)assert(math.abs(a-b)<.001,tostring(a).." vs "..b)end
local function load(stops)
 assert(n:LoadRoute({mapID=1425,label="Lap timer",kind="item",stops=stops},true))
 return n.route
end
local pts={{x=.2,y=.2},{x=.235,y=.2},{x=.235,y=.235}}
local p=n:FarmProfile()
n.db.settings.routeAutoAdvance=true
n.db.settings.record=true
cmd("coach yield");clean(n)
assert(#n:LapYieldRows()==0)
cmd("coach 30 gather 8838x100,13464x60")
cmd("farm start")
local function arm(stops)
 x,y=stops[1].x,stops[1].y
 load(stops)
 assert(n:StartLapClock())
 check()
end
local function lap(stops,t,a,b)
 if a>0 then loot(8838,a) end
 visit(stops[2],t)
 loot(765,55)
 if b>0 then loot(13464,b) end
 visit(stops[3],t);visit(stops[1],t)
end
local function current()
 for _,q in ipairs(n:LapYieldRows()) do if q.active then return q end end
end
arm(pts)
local line="You receive |Hitem:8838|h[Material]|hx2."
assert(n:RecordFarmLoot(line,471))
assert(not n:RecordFarmLoot(line,471))
lap(pts,20,2,2)
local q=current()
assert(q.n==1 and q.total==6 and not q.eta and not q.ready)
lap(pts,30,0,0)
lap(pts,25,6,0)
q=current()
assert(q.ready and q.n==3 and q.dry==1 and q.sparse and not q.eta)
lap(pts,25,2,4)
q=current()
assert(q.total==18 and q.n==4 and q.dry==1 and q.seconds==300)
assert(q.fit==20 and q.budget==1500 and q.items[2].short==24)
near(q.rate,216);near(q.items[1].rate,144)
assert(q.items[2].units==6 and q.items[2].hits==2)
assert(q.limit==13464 and q.laps==36 and q.eta==2700)
assert(q.rows[3].items[8838]==0 and q.rows[3].items[13464]==0)
cmd("farm fee 5");cmd("farm price 8838 10000");cmd("farm price 13464 20000")
q=current();near(q.gold,273.6)
local sale=n.FarmSale
n.FarmSale=function(self,id) if id==13464 then return {} end return sale(self,id) end
q=current();assert(q.unknown==6 and not q.gold and q.eta==2700)
n.FarmSale=sale
cmd("coach laps");click("Yield");draw()
assert(button("Details"));click("Details");assert(message("Dry lap") and message("Latest matching lap"))
loot(8838,10);draw();assert(message("Loot or prices changed"))
click("Circuits");assert(button("Details"))
-- Reject a partial lap. An identical item set in another order can reuse history.
n:RouteStep(1);assert(not n.lapClock and current().total==18)
cmd("coach 45 gather 13464x30,8838x24")
q=current();assert(q and q.limit==13464 and q.laps==16)
cmd("coach 45 gather 8838x100")
assert(not current())
arm(pts);lap(pts,22,3,0);cmd("coach laps stop")
assert(current().n==1)
cmd("coach 45 gather 13464x30,8838x24")
assert(current().n==4)
cmd("coach speed 60");assert(#n:LapYieldRows()==0)
cmd("coach speed 0")
local reverse={pts[1],pts[3],pts[2]}
arm(reverse)
for i=1,3 do lap(reverse,20,1,3) end
cmd("coach laps stop")
local rows=n:LapYieldRows()
assert(#rows==2 and rows[1].active and rows[1].eta<rows[2].eta)
cmd("farm stop")
rows=n:LapYieldRows()
assert(#rows==2 and rows[1].eta>0)
n.db.settings.record=false;draw();assert(#n:LapYieldRows()==0)
n.db.settings.record=true
-- Expired and malformed evidence never fills in missing item data.
local now=math.floor(time())
local function entry(t,cnt)
 return {at=t,mode="Gather",items=cnt,t=200}
end
local good=entry(now,{[8838]=0})
local list=n:CleanLapYields({entry(now+1,{[8838]=1}),entry(now-2592001,{[8838]=1}),
 entry(now,{[1]=-1}),entry(now,{[1]=0/0}),entry(now,{1,2,3,4,5,6}),{},good,good},now)
assert(#list==1 and list[1].items[8838]==0)
local v={at=now}
for i=1,9 do n:SaveLapYield({counts={[8838]=i},mode="Gather"},v,500) end
assert(#v.yields==7 and v.yields[7].items[8838]==3)
p.lapHistory["1425/0/000000000000000000000000"]={at=now,times={900,900,900}}
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
n.PlayerMapPos=pos
rows=n:LapYieldRows()
assert(#rows==2)
cmd("coach yield");draw();click("Details");clean(n)
for _,h in pairs(n:FarmProfile().lapHistory) do
 for _,r in ipairs(h.yields) do r.at=math.floor(time())-2592001 end
end
assert(#n:LapYieldRows()==0)
print("DEV18 completed yields, time weighting, dry laps, item coverage, ranking, prices, UI, cap and reload passed")
