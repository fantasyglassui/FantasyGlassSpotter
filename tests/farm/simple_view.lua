local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,click,frames=boot("../")
if FantasyGlassSpotterWelcome then FantasyGlassSpotterWelcome:Hide() end
local widget=getmetatable(UIParent)
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do widget[m]=function()end end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end
function widget:SetPoint(k,x,y)if k=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y end end
UIParent:SetSize(720,480)
local function visible(w)
 while w do if not w.shown then return false end;w=w.parent end
 return true
end
local function button(t)
 for _,f in ipairs(frames) do if f.kind=="Button" and f:GetText()==t and visible(f) then return f end end
end
local function check()
 local rect={}
 for _,w in ipairs(frames) do
  if w.x and (w.kind=="Button" or w.kind=="EditBox") and visible(w) then
   local x,y,f=0,0,w
   while f and f~=FantasyGlassSpotterFarmDashboard do x=x+(f.x or 0);y=y+(f.y or 0);f=f.parent end
   if f then
    local r,b=x+w.w,y+w.h
    assert(x>=0 and y>=0 and r<=840 and b<=562,w:GetText())
    for _,a in ipairs(rect) do assert(r<=a.x or a.r<=x or b<=a.y or a.b<=y,w:GetText().." overlaps "..a.name) end
    table.insert(rect,{x=x,y=y,r=r,b=b,name=w:GetText()})
   end
  end
 end
 clean(n)
end
local p=n:FarmProfile()
local settings=n.db.settings
local permissions=n:SharingSummary()
n.PlayerMapPos=function()return 1429,.4,.5 end
n.MapYards=function()return 4000,3000 end
cmd("live");check();assert(not n:SimpleView())
click("Simple view");check()
assert(n:SimpleView() and button("Choose a material") and not button("Tracker"))
click("Settings");check();assert(button("Switch to full view"))
click("Maps");check();click("Basics");check()
click("Switch to full view");assert(not n:SimpleView())
click("Switch to simple view");assert(n:SimpleView())
click("Farm");click("Choose a material");click("Linen Cloth");check()
click("Preview");check();assert(not n.route and not n.farmSession and not p.coach.key)
click("Save favorite");assert(p.quickFavorite.id==2589 and button("My farm"))
click("Back to results");click("Copper Ore");click("My farm");click("Start farm")
assert(n.farmSession and n.route and n.route.mapID==p.quickFavorite.map and n.route.npc==p.quickFavorite.npc)
local r,s=n.route,n.farmSession
local bar=FantasyGlassSpotterRouteBar
assert(bar.simple and bar.h==106 and bar.pause.shown and not bar.routeControls[5].shown)
click("Expand");assert(not bar.simple and bar.routeControls[5].shown)
click("Fold");assert(bar.simple)
cmd("full");check();assert(not n:SimpleView() and not bar.simple and not settings.trackerFolded)
cmd("simple");check()
assert(n.route==r and n.farmSession==s and permissions==n:SharingSummary())
cmd("browse 2589");assert(button("Quick plan") and button("All"))
click("All");assert(button("Farmable"));click("Farmable")
click("Quick plan");check()
assert(button("Preview") and n.route==r and n.farmSession==s)
cmd("plan advanced");assert(button("Find sources"))
cmd("basics");assert(button("Switch to full view"))
cmd("farm stop");n:StopRoute();clean(n)
logout(n,emit)
n,cmd,emit,advance,click,frames=boot("../")
assert(n:SimpleView() and n:FarmProfile().quickFavorite.id==2589)
cmd("full");assert(not n:SimpleView());clean(n)
print("DEV03 view switching, layout, basics, tracker, library, route preview, favorite, reload and permissions passed")
