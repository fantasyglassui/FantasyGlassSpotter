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
cmd("quick");click("Copper Ore");click("Preview");click("Save favorite")
assert(#p.quickFarms==1 and p.quickFavorite.id==2770)
click("Back to results");click("Presets");check()
click("Short    /    10 items in 15 min")
assert(find("EditBox","10") and find("EditBox","15"))
click("Presets");click("Save 1");check()
assert(p.quickGoals[1].qty==10)
find("EditBox","10"):SetText("33");click("Save 1")
assert(p.quickGoals[1].qty==10)
advance(7);click("Save 1");assert(p.quickGoals[1].qty==10)
click("Save 1");assert(p.quickGoals[1].qty==33)
click("Back to search");click("Linen Cloth");click("Preview");click("Save favorite")
assert(#p.quickFarms==2 and p.quickFavorite.id==2589)
click("Back to results");click("Favorites");check()
local function row(i)
 local rows={}
 for _,v in ipairs(frames) do
  if visible(v) and v.kind=="Button" and v.w==493 then rows[#rows+1]=v end
 end
 local t=assert(rows[i]);t.scripts.OnClick(t)
end
row(2);assert(find("EditBox","20") and find("EditBox","30"))
cmd("presets");check();click("Slot 1    /    33 items in 15 min")
assert(find("EditBox","33") and not n.farmSession and not n.route)
cmd("favorites");click("Remove");row(2);assert(#p.quickFarms==2);row(2);assert(#p.quickFarms==1)
local npc=n:SmartMaterials("mob:Kobold Tunneler")
assert(#npc>0)
for _,v in ipairs(npc) do
 for _,site in ipairs(n:QuickLocations(v)) do assert(v.matchMobs[site.npc]) end
end
local area=n:SmartMaterials("zone:1429")
assert(#area>0)
for _,v in ipairs(area) do for _,site in ipairs(n:QuickLocations(v)) do assert(site.map==1429) end end
cmd("quick mob:Kobold Tunneler");assert(b("Preview"))
click("Recent");check();click("mob:Kobold Tunneler");assert(b("Preview"))
assert(not n.farmSession and not n.route)
n.db.settings.bundled=false;assert(#n:QuickMaterials("wolf",true)==0)
n.db.settings.bundled=true
local first=p.quickFavorite
for i=2,16 do assert(n:ChangeFavorite({id=first.id,kind=first.kind,npc=first.npc,map=first.map,qty=i,minutes=25})) end
assert(not n:ChangeFavorite({id=first.id,kind=first.kind,npc=first.npc,map=first.map,qty=55,minutes=25}))
assert(not n:ChangeFavorite(first))
cmd("favorites");click("Next");check();click("Previous")
logout(n,emit)
n,cmd,emit=boot("../");p=n:FarmProfile()
assert(#p.quickFarms==16 and p.quickGoals[1].qty==33 and p.quickFavorite.qty==16)
logout(n,emit)
FantasyGlassSpotterFarmDB.quickFarms=nil
FantasyGlassSpotterFarmDB.quickGoals={"bad",{qty=-10,minutes=30}}
n,cmd,emit=boot("../");p=n:FarmProfile()
assert(#p.quickFarms==1 and p.quickFavorite.qty==16 and not next(p.quickGoals))
clean(n)
print("DEV10 favorite capacity, migration, paging, presets, overwrite expiry, recent, source search, disabled data, draft isolation and layout passed")
