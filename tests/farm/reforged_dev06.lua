-- Run through the real TOCs and the same shell opened by Browse.
local boot,logout,clean=assert(loadfile("../tests/farm/client.lua"))("harness")
local n,cmd,emit,advance,_,frames=boot("../")
local function controls()
local widget=getmetatable(UIParent)
for m in ("SetOrientation SetMinMaxValues SetVerticalScroll SetValueStep SetThumbTexture SetChecked Enable Disable SetFocus"):gmatch("%S+") do widget[m]=function()end end
function widget:SetValue(v)self.value=v end
function widget:GetValue()return self.value or 0 end
function widget:GetChecked()return false end
function widget:GetFont()return "Inter",self.size or 12,"" end

 function widget:SetScale(s)self.scale=s end
 function widget:SetPoint(a,x,y,dx,dy)
  if a=="TOPLEFT" and type(x)=="number" then self.x,self.y=x,-y
  elseif a=="TOPLEFT" and x==self.parent and y=="TOPLEFT" then self.x,self.y=dx,-dy end
 end
end
controls()
local root,lib,search
local function on(w,top)
 while w and w.shown do
  if w==top then return true end
  w=w.parent
 end
 return false
end
local function find(kind,name,top)
 for _,w in ipairs(frames) do
  if w.kind==kind and on(w,top or root) and w:GetText()==name then return w end
 end
end
local function has(part)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and on(w,root) and w:GetText():find(part,1,true) then return true end
 end
end
local function init()
 root=FantasyGlassSpotterFrame
 for _,w in ipairs(frames) do
  if w.kind=="EditBox" and on(w,root) then search=w;lib=w.parent end
 end
 assert(search and on(search,root))
end
local function check()
 clean(n)
 if root~=FantasyGlassSpotterFrame or not lib or not on(lib,root) then return end
 local width=root.w-(n.db.settings.compact and 88 or 200)
 local height=root.h-84
 local rect={}
 for _,w in ipairs(frames) do
  if w.kind=="Button" and w.x and on(w,lib) then
   local x,y,t=0,0,w
   while t~=lib do x=x+(t.x or 0);y=y+(t.y or 0);t=t.parent end
   local right,bottom=x+w.w,y+w.h
   assert(x>=0 and y>=0 and right<=width and bottom<=height,w:GetText().." outside panel")
   for _,v in ipairs(rect) do
    assert(v.r<=x or v.b<=y or right<=v.x or bottom<=v.y,w:GetText().." overlaps "..v.name)
   end
   rect[#rect+1]={x=x,y=y,r=right,b=bottom,name=w:GetText()}
  end
 end
end
local function click(w)
 if type(w)=="string" then w=assert(find("Button",w),"missing "..w) end
 assert(on(w,root) and w:IsEnabled(),"disabled "..w:GetText())
 w.scripts.OnClick(w);check()
end
local function typeText(q)
 search:SetText(q);search.scripts.OnTextChanged(search,true)
end
local function row(name)
 for _,w in ipairs(frames) do
  if w.kind=="FontString" and w:GetText()==name and w.parent.kind=="Button" and on(w,lib) then return w.parent end
 end
 error("missing row "..name)
end
local map=1429
n.PlayerMapPos=function()return map,.4,.5 end
C_Map.GetMapInfo=function(m)return {name=m==1429 and "Elwynn Forest" or ("Area "..m)} end
-- Installed localized names and English aliases, exact IDs across methods,
-- legacy items, object aliases, partial words in either order, links and zones.
assert(n:EnsureData() and not n.libraryIndex)
n.itemNames={[2589]="Tissu de lin"}
local results=n:LibrarySearch("linen cloth","Loot")
assert(results[1].name=="Tissu de lin" and results[1].id==2589 and results[1].count==138)
assert(n:LibrarySearch("lin tissu","Loot")[1].id==2589)
assert(n:LibrarySearch("cloth linen","Loot")[1].id==2589)
assert(n:LibrarySearch("|cffffffff|Hitem:2589:0|h[Linen Cloth]|h|r","Loot")[1].id==2589)
assert(n:LibrarySearch("2589","Mobs")[1].id==2589)
assert(n:LibrarySearch("2318","Loot")[1].plan=="Loot")
assert(n:LibrarySearch("2318","Skin")[1].plan=="Skin")
assert(n:LibrarySearch("2996","Loot")[1].reference)
assert(#n:LibrarySearch("2996","Loot",1429)==0)
assert(n:LibrarySearch("1731","Gather")[1].node=="Copper Vein")
assert(n:LibrarySearch("3763","Gather")[1].id==2770)
assert(n:LibrarySearch("ore copper","Gather",1429)[1].id==2770)
assert(n:LibrarySearch("forest elwynn","Zones")[1].id==1429)
assert(#n:LibrarySearch("0","All")==0 and #n:LibrarySearch("|bad","Loot")==0)
assert(#n:LibrarySearch("","Mobs")>6000)
assert(#n:LibrarySearch("","Loot")>2500)
n.libraryIndex=nil;n.itemNames=nil
local p=n:FarmProfile()
n.db.settings.windowW=860;n.db.settings.windowH=540
UIParent:SetSize(720,480)
cmd("plan advanced");root=FantasyGlassSpotterFarmDashboard
local draft=assert(find("EditBox",""))
draft:SetText("2592x7")
click("Browse");init();check()
assert(has("Farming library") and root.scale*860<720 and root.scale*540<480)
local calls,expands=0,0
local scan,expand=n.LibrarySearch,n.LibraryPoints
function n:LibrarySearch(...)calls=calls+1;return scan(self,...)end
function n:LibraryPoints(...)expands=expands+1;return expand(self,...)end
typeText("lin");typeText("linen");typeText("2589");advance(.1)
assert(calls==0 and has("Searching"))
advance(.1);check()
assert(calls==1 and expands==1 and has("1 / 138 locations") and has("Linen Cloth"))
click("More");assert(has("2 / 138 locations") and calls==1)
click("Prev");click("Here");assert(has("Elwynn Forest") and find("Button","All zones"))
click("All zones");click("Loot");assert(has("1 result"))
local size,a,b=#frames,calls,expands
for i=1,10 do n:Notify();advance(1) end
assert(size==#frames and a==calls and b==expands)
click("Plan loot");root=FantasyGlassSpotterFarmDashboard
assert(not p.coach.key and draft:GetText()=="2589x1" and has("Library draft"))
click("Restore draft");assert(draft:GetText()=="2592x7")
click("Browse");init()
assert(search:GetText()=="2589" and has("Linen Cloth"))
click("Plan loot");root=FantasyGlassSpotterFarmDashboard
click("Find sources");assert(p.coach.key=="Loot/2589")
n:FarmCommand("start")
local session=assert(n.farmSession)
cmd("browse 2318");init();click("Skin");click("Plan skin")
root=FantasyGlassSpotterFarmDashboard
assert(find("Button","Skin") and n.farmSession==session and p.coach.key=="Loot/2589")
click("Restore draft");assert(find("Button","Loot"))
cmd("browse 1731");init();check()
assert(has("Copper Vein") and not n:NodeShown("Copper Vein"))
click("Show pins");assert(n:NodeShown("Copper Vein"))
click("Hide pins");assert(not n:NodeShown("Copper Vein"))
click("Plan gather");root=FantasyGlassSpotterFarmDashboard
assert(find("Button","Gather") and draft:GetText()=="2770x1" and p.coach.key=="Loot/2589")
click("Restore draft")
cmd("browse 1429");init();click("By zone");click("Explore zone")
assert(has("Elwynn Forest") and search:GetText()=="")
click("Gather");assert(has("Copper Vein"))
map=1413;click("Mobs");assert(has("Elwynn Forest"))
map=nil;click("All zones");click("Here");assert(has("Position unavailable"))
map=1429
cmd("browse 475");click("Mobs");assert(has("Kobold Tunneler"))
click("Track mob");assert(n.db.tracked[475])
click("Untrack");assert(not n.db.tracked[475])
click("Mob details");assert(not on(lib,root))
click("Library");assert(search:GetText()=="475")
click("Recent");click(row("475"));assert(search:GetText()=="475")
typeText("2996");search.scripts.OnEnterPressed(search);advance(1);check()
assert(has("Listed drops only") and not find("Button","Plan loot"))
click("Droppers");assert(not on(lib,root))
click("Library");typeText("no such resource in this game");advance(.2)
assert(has("No matches") or has("Try another name"))
click("Reset search");click("Gather")
local hits=calls
click("Next");assert(has("Page 2 /") and calls==hits)
lib.scripts.OnMouseWheel(lib,1);assert(has("Page 1 /") and calls==hits)
-- Compact list and detail alternate. Min/max bounds and resizing must
-- keep every active button on screen without discarding the selection.
n.db.settings.compactH=360
n:SetCompact(true);check()
cmd("browse 2589");click(row("Linen Cloth"));check()
assert(find("Button","Back") and find("Button","Plan loot"))
lib.scripts.OnMouseWheel(lib,-1);assert(has("2 / 138 locations"))
click("Back");assert(not find("Button","Plan loot"))
n:SetCompact(false);check()
root:SetSize(1500,1050);root.scripts.OnSizeChanged(root);check()
root:SetSize(860,540);root.scripts.OnSizeChanged(root);check()
typeText("1731")
local before=calls
click("Dashboard");advance(1)
assert(calls==before and not n.libraryIndex and not root.shown)
assert(n.farmSession==session and p.coach.key=="Loot/2589")
logout(n,emit)
n,cmd,emit,advance,_,frames=boot("../")
controls()
assert(n.db.recentSearches[1]=="2589" and n.db.recentSearches[2]=="2996")
assert(n:EnsureData())
n.fieldIndex=nil
cmd("browse 2589");init()
assert(has("Community index unavailable") and not find("Button","Plan loot"))
clean(n)
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
n,cmd,emit,advance,_,frames=boot("../","disabled")
controls()
assert(n:AddSighting(987654,1429,.2,.3,{name="Spotted wolf"}))
cmd("browse wolf");init();check()
assert(has("Personal sightings only") and has("Spotted wolf") and find("Button","Track mob"))
assert(not n.libraryIndex and not find("Button","Plan loot"))
cmd("browse 1429");click("By zone");click("Explore zone");assert(has("Spotted wolf"))
clean(n)
print("Reforged DEV06 library, aliases, sources, zones, navigation, compact bounds, drafts, idle reuse, reload and missing data passed")
