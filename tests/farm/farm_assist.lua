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
local function first()
 for _,w in ipairs(frames) do if w.kind=="Button" and w.w==493 and visible(w) then return w end end
end
n.db.settings.record=true
local nearby=n:FarmAdvice("near")
assert(#nearby>1 and nearby[1].distance)
for i,v in ipairs(nearby) do assert(v.map==1429 and (i==1 or nearby[i-1].distance<=v.distance)) end
cmd("home");check();click("Farm near me");check();assert(first())
local count=#frames
for i=1,8 do local f=FantasyGlassSpotterFarmDashboard;f.scripts.OnUpdate(f,1) end
assert(count==#frames)
click("All choices");click("For you");check();click("All choices")
click("Repeat a run");check();assert(not first())
cmd("tutorial");click("Copper Ore");find("EditBox","10"):SetText("37");find("EditBox","15"):SetText("23")
click("Preview route");click("Try the last step");click("Stop session");click("Open practice draft")
click("Start farm");local s,route=n.farmSession,n.route
assert(s and route);advance(72)
n:ArchiveFarmRun(s,n:FarmSummary(s),false)
local r=p.runs[1]
assert(r.detail.plan and r.detail.plan.minutes==23 and r.detail.plan.node)
local plan=n:RepeatDraft(r)
assert(plan.qty==37 and plan.map==route.mapID)
local old=r.detail.plan;r.detail.plan=nil
assert(n:RepeatDraft(r).minutes==5)
r.detail.plan=old
local picks=n:FarmAdvice("personal")
assert(picks[1].id==2770 and picks[1].note:find("past goal"))
p.quickFavorite=plan
assert(n:FarmAdvice("personal")[1].fav==plan)
cmd("repeat");check();local row=assert(first());row.scripts.OnClick(row)
assert(find("EditBox","23") and find("EditBox","37"))
click("Use in current session");assert(b("Confirm change") and n.farmSession==s and n.route==route)
cmd("home");assert(b("Continue farming"));click("Continue farming");assert(b("Home"))
cmd("suggest");check();assert(first())
cmd("nearby");check();row=assert(first())
n.PlayerMapPos=function()end;n.CurrentMap=function()end
row.scripts.OnClick(row);assert(not first() and b("All choices"))
n.db.settings.record=false;assert(#n:FarmAdvice("repeat")==0 and not n:RepeatDraft(r))
n.db.settings.record=true;r.auto=true;assert(#n:FarmAdvice("repeat")==0);r.auto=nil
n.db.settings.bundled=false;cmd("nearby");assert(not first());check()
n.db.settings.bundled=true
logout(n,emit);n,cmd,emit=boot("../")
local runs=n:FarmAdvice("repeat")
assert(#runs==1 and n:RepeatDraft(runs[1].run).minutes==23)
clean(n)
print("DEV05 proximity, skills, history, repeat, reload, stale location, recording, compact layout and active session guards passed")
