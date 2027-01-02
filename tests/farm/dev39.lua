-- Drive all six views using the real v44 tables and mock frame controls.
local ns={L=setmetatable({},{__index=function(_,k) return k end})}
local now,map=0,1429
local function noop() end
GetTime=function() return now end
GetMoney=function() return 5000 end
GetLocale=function() return "enUS" end
time=function()return 1797900000 end
date=function()return "22 Dec 00:00" end
local all,fields={},{}
local function visible(w) return w.shown and (not w.parent or visible(w.parent)) end
local function frame(parent,role)
 local w={parent=parent,role=role,shown=true,enabled=true,text=""}
 all[#all+1]=w
 w.RegisterEvent=noop; w.SetClipsChildren=noop; w.SetAllPoints=noop
 w.SetWordWrap=noop; w.SetJustifyH=noop; w.SetMaxLetters=noop; w.ClearFocus=noop
 w.SetColorTexture=noop; w.EnableMouseWheel=noop; w.ClearAllPoints=noop
 function w:SetTexture(id) self.texture=id end
 function w:SetSize(a,b)self.width=a; self.height=b end
 function w:SetWidth(a)self.width=a end
 function w:SetScale(a)self.scale=a end
 function w:SetPoint(_,x,y,px,py)self.x=px or x; self.y=-(py or y) end
 function w:SetText(t)
  self.text=t
  if self.OnTextChanged then self:OnTextChanged() end
 end
 function w:GetText()return self.text end
 function w:SetSelected(v) self.selected=v end
 function w:SetScript(k,f)self[k]=f end
 w.HookScript=w.SetScript
 function w:CreateTexture()return frame(self,"texture") end
 function w:SetEnabled(v)self.enabled=v end
 function w:SetShown(v)
  if self.shown~=v then
   self.shown=v
   local cb=self[v and "OnShow" or "OnHide"]
   if cb then cb(self) end
  end
 end
 function w:Show() self:SetShown(true) end
 function w:Hide() self:SetShown(false) end
 function w:IsShown()return self.shown end
 return w
end
CreateFrame=function(_,_,p)return frame(p,"frame") end
local root
UIParent={GetWidth=function()return 740 end,GetHeight=function()return 500 end}
ns.Theme={Fill=noop,
 Window=function(_,width,height)
  root=frame(nil,"window");root:SetSize(width,height);return root
 end,
 Button=function(parent,title,width,height)
  local w=frame(parent,"button");w:SetSize(width,height);w:SetText(title);return w
 end,
 SearchBox=function(parent,width,height,hint)
  local w=frame(parent,"field");w:SetSize(width,height);fields[hint]=w;return w
 end,
 Text=function(parent,size)local w=frame(parent,"label");w.height=size;return w end}
local function rect(w)
 local x,y=w.x or 0,w.y or 0
 local p=w.parent
 while p do x=x+(p.x or 0);y=y+(p.y or 0);p=p.parent end
 return x,y,x+w.width,y+w.height
end
local function layout()
 local controls={}
 for _,w in ipairs(all) do
  if visible(w) and (w.role=="button" or w.role=="field" or w.role=="label") then
   local x,y,right,bottom=rect(w)
   assert(x>=0 and y>=0 and right<=840 and bottom<=562,"control outside window "..w.text)
   if w.role~="label" then
    for _,v in ipairs(controls) do
     local a,b,c,d=rect(v)
     assert(x>=c or right<=a or y>=d or bottom<=b,"control overlap "..w.text.." / "..v.text)
    end
    controls[#controls+1]=w
   end
  end
 end
end
local function find(text,role)
 for _,w in ipairs(all) do if w.role==(role or "button") and w.text==text and visible(w) then return w end end
end
local function click(label)
 local b=assert(find(label),"missing button "..label)
 assert(b.enabled,label);b:OnClick();layout()
end
local function field(label,value)
 local b=assert(fields[label]);assert(visible(b))
 if value then b:SetText(value) end
 return b
end
for _,path in ipairs({"Core","Route","RouteControl","FarmNavigation","FarmTelemetry","Farming","FarmLearning","FarmCircuit","FarmEconomy","FarmField","FarmReview","FarmPlanner","FarmViews","FarmDashboard"}) do
 assert(loadfile(path..".lua"))("test",ns)
end
local data="../FantasyGlassSpotter_Data/"
for file in io.lines(data.."FantasyGlassSpotter_Data.toc") do
 file=file:gsub("%s+$",""); if file:match("%.lua$") then assert(loadfile(data..file))("test",{}) end
end
ns.Print=noop;ns.Notify=noop;ns.ShowRouteBar=noop;ns.FormatDuration=tostring
ns.db={mobs={},settings={windowScale=1},savedRoutes={},farmPrices={}}
ns.PlayerMapPos=function()return map,.5,.4 end
ns.MapYards=function()return 5000,3300 end
ns.GetMapName=function(m)return "Zone "..m end
local art=true
C_Map={GetMapArtLayers=function()
 if not art then error("art unavailable") end
 return {{layerWidth=1024,layerHeight=768,tileWidth=256,tileHeight=256}}
 end,GetMapArtLayerTextures=function()return {1,2,3,4,5,6,7,8,9,10,11,12} end}
for kind,total in pairs({herb=594,ore=521,chest=77}) do
 local n=0
 for _,r in ipairs(ns:FarmGatherRows("",kind,false)) do
  local points=ns:FarmPlanPoints(r)
  assert(#points==r.spots)
  n=n+#points
  for _,p in ipairs(points) do assert(p.nativeForever and ns.ValidCoordinate(p.x) and ns.ValidCoordinate(p.y)) end
 end
 assert(n==total)
end
ns:ToggleFarmDashboard(); layout()
assert(root.scale*840<=740 and root.scale*562<=500)
assert(find("Use"))
local input=field("Item names or IDs","Linen Cloth")
root:OnUpdate(.3);click("Use");assert(input.text=="2589")
assert(find("Route"))
root:OnMouseWheel(-1);root:OnMouseWheel(1)
click("Sort: Yield");click("Set price")
assert(field("Item ID").text=="2589")
field("Copper / unit","-10");click("Set price");assert(not ns.db.farmPrices[2589])
field("Copper / unit","375");click("Set price");assert(ns.db.farmPrices[2589]==375)
field("Fee %","101");click("Set fee");assert(ns:FarmAuctionFee()==5)
field("Fee %","8");click("Set fee");assert(ns:FarmAuctionFee()==8)
click("Planner");assert(find("Route"))
click("Gather");click("Ore");click("Route");assert(ns.route.kind=="node")
art=false;click("Chests")
local r=ns:FarmGatherRows("","chest",false)[1]
assert(find(ns.GetMapName(r.map).."  /  Pins only","label"))
click("This zone");assert(find("Route") and r.spots==10)
map=99999;click("Chests");assert(not find("Route"));map=1429;click("This zone")
click("Route");click("Routes")
field("Saved route name","My run");click("Save")
local first=assert(ns.db.savedRoutes["My run"])
field("Saved route name","my RUN")
click("Save");assert(ns.db.savedRoutes["My run"]==first)
click("Save");assert(ns.db.savedRoutes["My run"]~=first)
assert(not ns.db.savedRoutes["my RUN"])
click("Load");assert(ns.route.label=="My run")
field("Saved route name","MY RUN")
click("Delete");now=now+9;click("Delete");assert(ns.db.savedRoutes["My run"])
click("Delete");assert(not ns.db.savedRoutes["My run"] and not ns.route.saved)
field("Saved route name",string.rep("A",81));click("Save");assert(not next(ns.db.savedRoutes))
click("Sessions");click("Start session");ns.farmSession.loot[2589]=4
click("Live loot");click("Price");click("Remove");assert(not ns.db.farmPrices[2589])
click("Sessions");click("Bag gains");now=now+360;click("Stop session")
click("History");assert(#ns.db.farmHistory==1 and ns.db.farmHistory[1].finished==time())
click("Details");click("Planner")
ns:ToggleFarmDashboard();assert(not root.shown)
ns:ToggleFarmDashboard();assert(root.shown)
art=true
click("Gather");click("Herbs");click("Ore");click("Chests")
local count=#all
for i=1,50 do click("Herbs");click("Ore");click("Chests") end
assert(#all==count,"unbounded frame allocation")
print("DEV39 five views, window bounds, gathering points, price edits, route confirmation, history and frame reuse passed")
click("Planner");click("Recommend");assert(find("Sort: Smart"))
click("Alternate");click("Sort: Smart");assert(find("Sort: Sale"))
click("Route");assert(ns.route and ns.route.npc)
map=ns.route.mapID
click("Review");click("Circuit");click("Toggle");assert(ns:FarmProfile().adaptive)
field("c / 1k yd","200");click("Set rate");assert(ns:FarmProfile().cost==200)
click("Goals");field("Goal ID","2589");field("Units","50");click("Set")
assert(ns:FarmProfile().goal==2589)
click("Start session");click("Runs");field("Trip cost (c)","400");click("Set cost")
local s=ns.farmSession;assert(s.expense==400)
ns:FarmCommand("price 2589 250");s.loot[2589]=10;s.personalKills=2;s.routeKills=2;now=now+180
click("Goals");root:OnUpdate(1);click("Stop session")
click("Runs");click("Details");click("Best");assert(#ns:FarmBestRuns()==1)
click("Market");click("Edit");assert(find("Set price"))
local p=ns:FarmProfile()
local npc=ns.route.npc
p.sources[map.."/"..npc.."/l"]={map=map,npc=npc,skin=false,at=time(),n=20,items={[2589]={hits=1,units=3}}}
click("Review");click("Sources");click("Find");assert(find("Sort: Smart"))
click("Routes");click("Replan");click("Empty stop")
click("Gather");click("Add to active loop")
for _,skin in ipairs({true,false}) do
 local data=skin and ns.foreverSkinning or ns.foreverLoot
 for id in pairs(data) do
  for _,mode in ipairs({"Sale","Smart"}) do
   local results=ns:BuildFarmPlan(tostring(id),skin,mode)
   assert(#results>0)
   for _,row in ipairs(results) do assert(row.smartScore>=0 and row.profitGrade) end
  end
 end
end
print("DEV43 six tabs, layout, trip cost, quote history, best route, drill-down, goals and full v44 sort coverage passed")
ns.db.settings.record=true;ns.db.watchlist={};ns.db.rareLog={}
ns.Now=time;ns.RespawnEstimate=function()return nil,0 end
ns.ToggleWatch=function(self,id) self.db.watchlist[id]=true end
map=1429;click("Gather");click("Chests");click("Density");assert(p.heat)
click("Favorite");assert(#p.presets==1)
click("Mark here");assert(#p.finds==1)
click("Pools");assert(not find("Route"))
click("Field");click("Favorites");click("Start");assert(ns.farmSession)
click("Remove");assert(#p.presets==0)
click("My finds");click("Favorite");assert(p.presets[1].mine)
click("Rares");click("Watch");assert(next(ns.db.watchlist))
click("Favorite");click("Data");assert(ns:FieldCheck().chest==77)
click("Stop session");click("Planner");click("Recommend");click("Favorite")
click("Field");click("Favorites");click("Start");assert(ns.route.npc)
click("Stop session")
print("DEV45 all seven tabs, heatmap, favorites, watch, personal finds and quick start passed")
