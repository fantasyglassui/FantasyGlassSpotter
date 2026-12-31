local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
assert(n:EnsureData())
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
local widget=getmetatable(UIParent)
function widget:SetPoint(p,x,y,dx,dy)
 if p=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y
 elseif p=="TOPLEFT" and x==self.parent and y=="TOPLEFT" then self.x,self.y=dx,-dy end
end
UIParent:SetSize(720,480)
local function check()
 local top=FantasyGlassSpotterFarmDashboard
 local visible={}
 for _,f in ipairs(frames) do
  if f.kind=="Button" and f.x then
   local a,x,y=f,0,0
   while a and a.shown and a~=top do x=x+(a.x or 0);y=y+(a.y or 0);a=a.parent end
   if a==top then
    local r,b=x+f.w,y+f.h
    assert(x>=0 and y>=0 and r<=840 and b<=562,f:GetText().." out of bounds")
    for _,other in ipairs(visible) do
     assert(r<=other.x or x>=other.r or b<=other.y or y>=other.b,f:GetText().." overlaps "..other.name)
    end
    visible[#visible+1]={x=x,y=y,r=r,b=b,name=f:GetText()}
   end
  end
 end
 clean(n)
end
local p=n:FarmProfile()
local function run(sec,cost,value,unknown,auto,id)
 return {map=1429,elapsed=sec,expense=cost,value=value,unknown=unknown,auto=auto,detail={goals={{id=id or 2589,have=3}}}}
end
p.runs={run(60,200,1000,0),run(540,100,0,0),run(60,0,9000,1),run(59,0,9000,0),run(60,0,9000,0,true),run(70,500,100,0,false,727)}
p.runs[1].detail.goals[1].have=17
p.runs[1].detail.sales={items={{id=2589,n=3}},kinds=1}
p.runs[2].detail.sales={items={},kinds=0}
n.CurrentMap=function()return 1429 end
n.PlayerMapPos=function()return 1429,.4,.5 end
local r,msg=n:FarmReturnRanks(true)
assert(#r==2 and r[1].rate==4200 and r[1].units==3 and r[1].n==2 and r[2].rate<0)
assert(not r[1].incomplete and r[2].incomplete and p.runs[1].detail.goals[1].have==17)
assert(msg:find("1 unpriced") and msg:find("1 short"))
local old=n.GatherSkill
n.GatherSkill=function(_,kind)if kind=="ore" then return 1 end end
local sites=n:FarmPicks("ore",false)
assert(#sites>0)
for _,v in ipairs(sites) do assert(n.nodes[v.title][2]<=1 and v.known and v.score>0) end
n.GatherSkill=old
local loot=n:FarmPicks("loot",true)
assert(#loot>=1)
for _,v in ipairs(loot) do assert(v.map==1429 and v.d[2]>=20) end
n.db.settings.bundled=false
assert(#n:FarmPicks(nil,true)==0 and #n:FarmReturnRanks(false)==2)
n.db.settings.bundled=true
local calls,read=0,n.FarmPicks
n.FarmPicks=function(...)calls=calls+1;return read(...)end
cmd("plan");click("Picks");assert(calls==1);click("Gathering");click("Herbs");click("Mining")
assert(calls==4)
local root=FantasyGlassSpotterFarmDashboard
for i=1,5 do root.scripts.OnUpdate(root,1) end
assert(calls==4)
click("Rankings");click("Draft in Plan")
local found
for _,f in ipairs(frames) do if f.kind=="EditBox" and f:GetText()=="2589x1" then found=true end end
assert(found and not p.coach.key and not n.farmSession and not n.route)
click("Restore draft");cmd("picks rank");check()
local function cycle()
 click("Suggestions");check()
 click("Rankings");check()
 if n.FieldRouteView then click("Route");check() end
 if n.FarmTrends then click("Trends");check();click("Evidence");check() end
end
cycle()
local warmed=#frames
cycle();assert(warmed==#frames)
click("Back to Plan")
clean(n)
print("4.1 ranking math, loss, incomplete coverage, professions, locality, idle behavior and reversible drafts passed")
