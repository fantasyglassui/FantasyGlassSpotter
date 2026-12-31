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
n.db.settings.record=true
local p=n:FarmProfile()
local function has(s)
 for _,v in ipairs(frames) do if visible(v) and v.kind=="FontString" and v:GetText():find(s,1,true) then return true end end
end
cmd("report");check();assert(has("No recorded goal"))
local g={id=2770,qty=20,have=12}
local live={loot={[2770]=2},coachCarry={[2770]=10}}
assert(not n:GoalPace(live,g,59))
local eta,rate=n:GoalPace(live,g,120)
assert(eta==480 and rate==60)
live.loot[2770]=0;assert(not n:GoalPace(live,g,120))
local function saved(seconds,amount,value)
 local row={elapsed=seconds,kills=2,value=value,expense=100,unknown=0,at=time(),
  detail={goals={{id=2770,qty=20,have=amount}},sales={items={{id=2770,n=amount}},kinds=1},net=value,missing=0,chart={}}}
 table.insert(p.runs,1,row);return row
end
local a=saved(180,3,300)
saved(60,0,100)
saved(1,99,30000)
saved(60,100,4000).auto=true
saved(60,100,4000).detail.goals[1].id=2589
local truncated=saved(60,0,4000)
truncated.detail.sales.items={};truncated.unknown=1
local top=saved(120,6,500)
local function report(row)return n:SessionReport(n:ReviewSnapshot(row))end
local info=report(top)
assert(info.note:find("Personal best for pace and estimated net") and info.prior:find("45.0 /h") and info.pace:find("+300%%"))
assert(not report(a).note:find("Personal best"))
top.unknown=1;assert(report(top).note:find("collection speed"))
top.unknown=0
local tie=saved(120,6,500);assert(not report(tie).note:find("Personal best"))
p.runs={}
cmd("quick");click("Copper Ore");click("Start farm")
local s,r=n.farmSession,n.route
s.loot[2770]=2;s.lootRevision=1
advance(120)
cmd("live");assert(b("Session report"));check()
local goals,done,left=n:RunTargets(s)
local m=n:LiveRun(s,n:FarmSummary(s,true),goals,done,left)
assert(m.eta and m.targetRate>0 and has("ETA ~"))
click("Session report");check();assert(b("Compare another spot") and not b("Repeat this run"))
local run=n:ReviewSnapshot(nil,s)
local other=assert(n:OtherFarmSpot(run))
assert(other.map~=r.mapID and other.qty==goals[1].qty)
click("Compare another spot");assert(b("Preview") and r==n.route and s==n.farmSession)
click("Use in current session");assert(b("Confirm change") and r==n.route)
cmd("live");click("Stop session");click("Report");check();assert(b("Repeat this run"))
click("How records work");assert(has("Earlier saved runs"))
click("Repeat this run");assert(b("Preview") and not n.farmSession)
assert(not n:OtherFarmSpot(run))
n.db.settings.record=false;cmd("review report");check();assert(not b("Repeat this run") and not b("Compare another spot"))
clean(n)
print("DEV06 ETA carry, dry runs, weighted pace, ties, incomplete data, records, live and archived reports, alternatives and switch protection passed")
