-- Data and presentation helpers for the farming window.
local _, ns = ...
local L = ns.L
local fmt=string.format
-- mode and tab names stay English in code; the window translates them where drawn
local _ = { L["History"], L["Live loot"], L["Bag gains"], L["Load"], L["Save"], L["Delete"], L["Details"], L["Price"], L["Edit"], L["Yield"], L["Value"], L["Nearby"], L["My spots"], L["Smart"], L["Sale"], L["Herbs"], L["Ore"], L["Chests"], L["Pools"] }
local function trim(s) return s:match("^%s*(.-)%s*$") end
local function matches(text,q) return text:lower():find(q,1,true)~=nil end
local function zone(map) return ns.GetMapName(map) or (L["Map "]..map) end
local function item(id) return ns:ItemName(id) or (L["Item "]..id) end
local function price(id)
 local p,source=ns:FarmUnitPrice(id)
 return p and fmt("%.4fg",p/10000) or L["No price"],source
end

-- Build a native item picker on demand. Source counts are distinct NPC IDs.
function ns:FarmBrowse(query,skin)
 local rows={}
 if not self:EnsureData() then return rows end
 local source=skin and (self.foreverSkinning or {}) or (self.foreverLoot or {})
 local tail=trim(query:match("([^,]*)$")):lower()
 local numeric=tail:match("^%d+$")
 for id,sources in pairs(source) do
  local name
  if not numeric or matches(tostring(id),tail) then name=item(id) end
  if name and (matches(name,tail) or matches(tostring(id),tail)) then
   local n=0
   for _ in pairs(sources) do n=n+1 end
   rows[#rows+1]={id=id,label=name,sub=L["Item "]..id,metric=fmt(L["%d mobs"],n),count=n,
     exact=name:lower()==tail or tostring(id)==tail}
  end
 end
 table.sort(rows,function(a,b)
  if a.exact~=b.exact then return a.exact end
  if a.count~=b.count then return a.count>b.count end
  if a.label~=b.label then return a.label<b.label end
  return a.id<b.id
 end)
 return rows
end

function ns:FarmGatherRows(query,kind,localOnly)
 local out={}
 if not self:EnsureData() then return out end
 local current=self.PlayerMapPos()
 local q=trim(query):lower()
 local id=tonumber(q:match("^%d+$") or "")
 local object=id and self.fieldIndex and self.fieldIndex.objects and self.fieldIndex.objects[id]
 for name,maps in pairs(self.foreverNodes or {}) do
  local node=self.nodes and self.nodes[name]
  if node and node[1]==kind then
   -- Several objects may share a node key. Return its normal combined routes.
   local byID=object==name or (id and id>0 and id==node[3])
   for map,flat in pairs(maps) do
    local title=zone(map)
    if #flat>=2 and (not localOnly or current==map) and
      (byID or matches(name,q) or matches(title,q) or tostring(map)==q) then
     out[#out+1]={node=name,label=name,sub=title,map=map,spots=#flat/2,metric=fmt(L["%d pins"],#flat/2)}
    end
   end
  end
 end
 table.sort(out,function(a,b)
  if (a.map==current)~=(b.map==current) then return a.map==current end
  if a.spots~=b.spots then return a.spots>b.spots end
  if a.node~=b.node then return a.node<b.node end
  return a.map<b.map
 end)
 return out
end

-- Full-zone projection. Pool map tiles and markers, including when map art is absent.
local function tiles(map)
 local layers=C_Map.GetMapArtLayers(map)
 local layer=layers and layers[1]
 if not layer or not (layer.tileWidth>0 and layer.tileHeight>0 and layer.layerWidth>0 and layer.layerHeight>0) then return end
 local ids=C_Map.GetMapArtLayerTextures(map,1)
 if not ids or #ids<1 or #ids>64 then return end
 return layer,ids
end
ns.FarmMapTiles=tiles
function ns:FarmPreview(parent,x,y)
 local canvas=CreateFrame("Frame",nil,parent)
 canvas:SetPoint("TOPLEFT",x or 548,-(y or 157)); canvas:SetSize(258,172); canvas:SetClipsChildren(true)
 local bg=canvas:CreateTexture(nil,"BACKGROUND",nil,-8); bg:SetAllPoints()
 bg:SetColorTexture(.045,.066,.09,1)
 local tilePool,dots,heat,labels,plates={},{},{},{},{}
 local function texture(pool,i,layer)
  if not pool[i] then pool[i]=canvas:CreateTexture(nil,layer) end
  local t=pool[i]; t:ClearAllPoints(); t:Show()
  return t
 end
 local function hide(pool) for _,t in ipairs(pool) do t:Hide() end end
 return function(map,points)
  hide(tilePool); hide(dots); hide(heat); hide(labels); hide(plates)
  canvas:SetShown(map~=nil)
  if not map then return end
  local ok,l,ids=pcall(tiles,map)
  if ok and l then
   local cols=math.ceil(l.layerWidth/l.tileWidth)
   local tw,th=258*l.tileWidth/l.layerWidth,172*l.tileHeight/l.layerHeight
   for i,id in ipairs(ids) do
    local t=texture(tilePool,i,"BACKGROUND")
    t:SetSize(tw,th); t:SetTexture(id)
    t:SetPoint("TOPLEFT",canvas,"TOPLEFT",(i-1)%cols*tw,-math.floor((i-1)/cols)*th)
   end
  end
  -- Sweeps have at most five stops. Keep the true pin visible and offset
  -- the adjacent number if another label already occupies that space.
  if points.sweep then
   local positions={}
   for i,p in ipairs(points) do
    local x,y=258*p.x,172*p.y
    local dot=texture(dots,i,"OVERLAY")
    dot:SetSize(6,6);dot:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
    dot:SetPoint("CENTER",canvas,"TOPLEFT",x,-y)
    local cx=x<236 and x+11 or x-11
    local cy=math.max(9,math.min(163,y))
    local chosen=cy
    for j=0,10 do
     local dy=math.ceil(j/2)*17*(j%2==1 and 1 or -1)
     local candidate=cy+dy
     if candidate>=9 and candidate<=163 then
      local free=true
      for _,q in ipairs(positions) do
       if math.abs(q.x-cx)<16 and math.abs(q.y-candidate)<16 then free=false;break end
      end
      if free then chosen=candidate;break end
     end
    end
    positions[i]={x=cx,y=chosen}
    local plate=texture(plates,i,"ARTWORK")
    plate:SetSize(15,15)
    if points.selected==i then plate:SetColorTexture(.56,.22,.03,1)
    else plate:SetColorTexture(.02,.08,.12,.94) end
    plate:SetPoint("CENTER",canvas,"TOPLEFT",cx,-chosen)
    if not labels[i] then
     labels[i]=ns.Theme.Text(canvas,12,"accent","OVERLAY")
     labels[i]:SetText(tostring(i))
    end
    labels[i]:ClearAllPoints();labels[i]:SetPoint("CENTER",canvas,"TOPLEFT",cx,-chosen);labels[i]:Show()
   end
   return ok and l~=nil
  end
  if points.coachHeat then
  for _,p in ipairs(points) do
   local t=texture(heat,p.bin+1,"OVERLAY")
   t:SetSize(16.2,16.2);t:SetPoint("TOPLEFT",canvas,"TOPLEFT",p.bin%15*17.2,-math.floor(p.bin/15)*17.2)
   if p.weight then
    local a=p.weight/math.max(.001,points.peak)
    t:SetColorTexture(.12+.88*a,.7-.32*a,1-.9*a,.8)
   else t:SetColorTexture(.5,.52,.53,.62) end
  end
  return ok and l~=nil
 end
 if ns.MakeFieldView and ns:FarmProfile().heat then
   local buckets,peak={},0
   for _,p in ipairs(points) do
    local key=math.min(14,math.floor(p.x*15))+15*math.min(9,math.floor(p.y*10))
    buckets[key]=(buckets[key] or 0)+1; peak=math.max(peak,buckets[key])
   end
   for key,n in pairs(buckets) do
    local t=texture(heat,key+1,"OVERLAY")
    local a=n/peak
    t:SetSize(16.2,16.2);t:SetPoint("TOPLEFT",canvas,"TOPLEFT",key%15*17.2,-math.floor(key/15)*17.2)
    t:SetColorTexture(.15+.85*a,.87-.44*a,.91-.76*a,.48+.4*a)
   end
   return ok and l~=nil
  end
  local used={}
  for i=1,math.min(#points,400) do
   local p=points[i]
   local cell=math.floor(p.x*129)*100+math.floor(p.y*86)
   if not used[cell] then
    used[cell]=true
    local d=texture(dots,i,"OVERLAY")
    d:SetSize(8,8); d:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcon_1")
    if points.cool and d.SetVertexColor then d:SetVertexColor(1,1,1,p.cooling and .26 or 1) end
    d:SetPoint("CENTER",canvas,"TOPLEFT",258*p.x,-172*p.y)
   end
  end
  return ok and l~=nil
 end
end

-- Each view owns its input controls. The window shares one list and one preview.
function ns:MakeFarmViews(ui)
 local function explain(r)
  local info={}
  if r.node then
   info={L["Community observations"],fmt(L["%d recorded positions"],r.spots),L["Nearby points may form one stop."],L["Availability can change."],L["Use Density to compare clusters."],L["Mark here saves your position."]}
  else
   info[1]=fmt(L["%s sample strength   /   min. %d"],self:FarmSampleStrength(r.samples),r.samples)
   info[2]=r.net and fmt(L["%.3fg after fees per 100"],r.net/10000) or L["Price missing for observed loot"]
   info[3]=fmt(r.skin and L["%.1f units per 100 skins"] or L["%.1f units per 100 loots"],r.units)
   if r.viewMode==5 then
    info[1]=r.weak and L["Below trend. Compare another."] or fmt(L["Personal max n = %d"],r.personalN)
    info[2]=fmt(L["%.1f Smart units per 100"],r.personalYield)
    info[3]=fmt(L["%.1f community units per 100"],r.units)
   elseif r.viewMode==6 then
    info[1]=L["Sale inputs   /   "]..L[r.profitGrade]
    info[2]=r.proceeds and fmt("%.3fg sale mix per 100",r.proceeds/10000) or L["Price missing"]
    info[3]=r.afterTrip and fmt(L["%.3fg after approach"],r.afterTrip/10000) or L["Approach cost unavailable"]
   end
   for _,d in ipairs(r.details) do
    info[#info+1]=(d.units>0 and fmt("%.1f  ",d.units) or L["No match  "])..item(d.item)
   end
  end
  ui:detail(r.node or (r.npc and (self:NpcName(r.npc) or tostring(r.npc))) or L["Combined route"],
   zone(r.map),info,r.map,self:FarmPlanPoints(r))
 end
 local plan=ui:view("Planner")
 local input=plan:box(L["Item names or IDs"],0,196,256)
 local skin,mode=false,1
 local modes={"Yield","Value","Nearby","My spots"}
 if self.FarmProfile then
  modes[5],modes[6]="Smart","Sale"
  if self:FarmProfile().smart then mode=5 end
 end
 local loot,leather,sort
 local function run(r)
  self:RouteForFarmPlan(r)
  ui:message(fmt(L["Route started in %s. Open Routes to save it."],zone(r.map)))
 end
 local function loadPrice(id)
  ui:open("Prices",id)
 end
 local function selectItem(r)
  local prefix=input:GetText():match("^(.*,)%s*[^,]*$") or ""
  if #prefix+#tostring(r.id)>256 then return ui:message(L["Shorten your query or use numeric item IDs."]) end
  input:SetText(prefix..r.id)
  plan:refresh()
 end
 local function showPicker(text)
  local rows=self:FarmBrowse(text,skin)
  ui:list(rows,#rows==0 and L["No matches. Try a shorter name or an item ID."] or L["Choose an item to see its sources. Add a comma to search for another."],
   "Use",selectItem,function(r)
    local value,source=price(r.id)
    ui:detail(r.label,L["Item "]..r.id,{skin and L["Skinning"] or L["Loot"],fmt(L["%s with recorded drops"],r.metric),fmt(L["%s per unit"],value),source,
      L["Choose Use to plan a route."],L["Enter up to five items at a time."]})
   end)
 end
 function plan:refresh(focus)
  if type(focus)=="table" then
   input:SetText(tostring(focus.id)); skin=focus.skin==true; mode=5; sort:SetText(fmt(L["Sort: %s"],L["Smart"]))
  end
  self.pending=nil
  loot:SetSelected(not skin); leather:SetSelected(skin)
  input:ClearFocus()
  local q=trim(input:GetText())
  local _,commas=q:gsub(",","")
  if commas>=5 then return ui:empty(L["Choose at most five items."]) end
  if q=="" or q:sub(-1)=="," then return showPicker(q) end
  local rows,msg,missing,browse=ns:BuildFarmPlan(q,skin,modes[mode])
  if missing then
   ui:list({{label=item(missing),sub=L["Item "]..missing,metric=L["Unpriced"],id=missing}},
    L["A price is needed to rank by value."],L["Set price"],function(r) loadPrice(r.id) end,
    function(r) ui:detail(r.label,L["No unit price"],{L["Set a copper price for this item"],L["or switch to a different sort."]}) end)
   return
  end
  if browse then return showPicker(q) end
  for _,r in ipairs(rows) do
   r.viewMode=mode
   local multi=r.targets>1
   r.label=multi and zone(r.map) or ns:NpcName(r.npc) or tostring(r.npc)
   local where=multi and fmt(L["%d/%d items"],r.coverage,r.targets) or zone(r.map)
   r.sub=where.."   /   "..(multi and fmt(L["%d mobs"],#r.npcs) or fmt(L["%.1f%% drop"],r.rate*100)).."   /   n="..r.samples
   if mode==2 then r.metric=fmt("%.3fg",r.net/10000)
   elseif mode==3 then r.metric=fmt("%.0f yd",r.range)
   elseif mode==4 then r.metric=fmt(L["%d close"],r.localCount)
   elseif mode==5 then r.metric=fmt(L["%.1f units"],r.personalYield); r.sub=where.." / "..(r.weak and L["Below trend"] or L["Smart"])..L[" / local max n="]..r.personalN
   elseif mode==6 then r.metric=r.proceeds and fmt("%.3fg",r.proceeds/10000) or L["Unpriced"]; r.sub=where.." / "..L[r.profitGrade]
   else r.metric=fmt(L["%.1f units"],r.units) end
  end
  local tips={L["Units per 100 attempts. Ranking discounts small samples."],L["Gold per 100 after fees. Ranking discounts small samples."],
   L["Current map only. Straight-line distance at search time."],L["Personal sighting clusters within 60 yards of a community pin."]}
  tips[5]=L["Units per 100, weighted by your observations. Hover to compare."]
  tips[6]=L["Best vendor or auction mix per 100. Hover for travel and price quality."]
  ui:list(rows,msg or tips[mode],"Route",run,explain,function(b,r) ns:FarmPlanTooltip(b,r) end)
 end
 loot=plan:button(L["Loot"],202,54,function() skin=false; plan:refresh() end)
 leather=plan:button(L["Skinning"],262,76,function() skin=true; plan:refresh() end)
 sort=plan:button(fmt(L["Sort: %s"],L[modes[mode]]),344,110,function()
  mode=mode%#modes+1; if ns.FarmProfile then ns:FarmProfile().smart=mode==5 end; sort:SetText(fmt(L["Sort: %s"],L[modes[mode]])); plan:refresh()
 end)
 plan:button(L["Find"],460,50,function() plan:refresh() end)
 if self.FarmProfile then
  plan:button(L["Recommend"],0,110,function()
   mode=5; ns:FarmProfile().smart=true; sort:SetText(fmt(L["Sort: %s"],L["Smart"])); plan:refresh()
  end,true)
  plan:button(L["Alternate"],116,95,function()
   if ui.action~="Route" or #ui.rows<2 then return ui:message(L["Find an item with multiple sources first."]) end
   local index=ui.selected%#ui.rows+1
   ui:selectFarm(index)
   ui:message(L["Alternative selected. Review its pins before choosing Route."])
  end,true)
 end
 input:SetScript("OnEnterPressed",function() plan:refresh() end)
 input:HookScript("OnTextChanged",function()
  plan.pending=.22
  ui:empty(L["Press Enter to search. Separate up to five items with commas."])
 end)

 function plan:update(dt)
  if not self.pending then return end
  self.pending=self.pending-dt
  if self.pending<=0 then
   self.pending=nil
   local q=input:GetText()
   local _,commas=q:gsub(",","")
   if commas>=5 then ui:empty(L["Choose at most five items."]) else showPicker(q) end
  end
 end

 local gather=ui:view("Gather")
 local search=gather:box(L["Node, zone or ID"],0,150,80)
 local kind,only="herb",false
 local options={}
 function gather:refresh()
  self.pending=nil
  for k,b in pairs(options) do b:SetSelected(k==kind) end
  local rows=ns:FarmGatherRows(search:GetText(),kind,only)
  if kind=="fish" and #rows==0 then return ui:empty(L["No verified fishing pools match this search in the installed pack."]) end
  ui:list(rows,#rows==0 and L["No community positions match. Try another zone or resource."] or
   L["Community positions by zone. Your current zone appears first."],"Route",run,explain)
 end
 for i,pair in ipairs({{"herb","Herbs"},{"ore","Ore"},{"chest","Chests"},{"fish","Pools"}}) do
  local k=pair[1]
  options[k]=gather:button(pair[2],156+(i-1)*69,63,function() kind=k; gather:refresh() end)
 end
 gather:button(L["This zone"],432,78,function(b) only=not only; b:SetSelected(only); gather:refresh() end)
 search:HookScript("OnTextChanged",function()
  gather.pending=.16; ui:empty(L["Filtering resources..."])
 end)
 function gather:update(dt)
  if not self.pending then return end
  self.pending=self.pending-dt
  if self.pending<=0 then self:refresh() end
 end
 search:SetScript("OnEnterPressed",function() search:ClearFocus(); gather:refresh() end)

 if self.MixFarmRoute then
  gather:button("Add to active loop",0,121,function()
   ui:message(ns:MixFarmRoute(ui.rows[ui.selected]))
  end,true)
 end
 gather:button("Professions",127,87,function()
  ns.libraryReturn=ui.home and ui.home.last or "Farm"
  local r=ui.rows[ui.selected]
  if r and r.node and not gather.pending then return ns:OpenGatherBook(r.node,r.map) end
  ns:OpenGatherBook(nil,nil,search:GetText(),kind~="fish" and kind or nil)
 end,true)
 local routes=ui:view("Routes")
 local name=routes:box(L["Saved route name"],0,199,ns.RouteLimits.name+1)
 local pending
 local function confirm(action,key,record)
  if pending and pending.action==action and pending.key==key and pending.record==record and GetTime()<pending.expires then
   pending=nil; return true
  end
  pending={action=action,key=key,record=record,expires=GetTime()+8}
  ui:message(fmt(L["Click %s again within 8 seconds to confirm for %s."],L[action],(key:gsub("|","||"))))
 end
 local function load(r)
  if ns:LoadFarmRoute(r.key) then routes:refresh(fmt(L["Loaded %s."],r.label))
  else ui:message(L["Could not load that route."]) end
 end
 local function choose(r)
  local saved=r.saved
  ui:detail(r.label,zone(saved.mapID),{r.metric,L["Select the name to edit it."],L["Load starts at the first stop."]},saved.mapID,saved.stops)
 end
 function routes:refresh(message)
  pending=nil
  local rows={}
  for key,saved in pairs(ns.db.savedRoutes or {}) do
   rows[#rows+1]={key=key,label=key:gsub("|","||"),saved=saved,sub=zone(saved.mapID),metric=fmt(L["%d stops"],#saved.stops)}
  end
  table.sort(rows,function(a,b)return a.key<b.key end)
  local active=ns.route or ns.db.farmResume
  local hint=active and fmt(L["%s   •   %s   •   Stop %d of %d"],ns.route and (active.paused and L["Paused"] or L["Active"]) or L["Resume available"],
   zone(active.mapID),active.idx,#active.stops) or L["Start a route in Planner or Gather, then save it here."]
  ui:list(rows,message or hint,"Load",load,choose,nil,function(r) name:SetText(r.key); name:ClearFocus() end)
  if #rows==0 and active then
   ui:detail(active.label,zone(active.mapID),{L["No named routes saved."],L["Enter a name and choose Save."]},active.mapID,active.stops)
  end
 end
 local function save()
  local key=ns.RouteName(name:GetText())
  if not key then return ui:message(L["Choose a plain route name up to 80 bytes long."]) end
  if not ns.route then return ui:message(L["Start or resume a route before saving."]) end
  local canonical,old=ns:FindSavedRoute(key)
  if old and not confirm("Save",canonical,old) then return end
  local ok,msg=ns:SaveFarmRoute(key)
  if ok then name:SetText(msg); name:ClearFocus(); routes:refresh(fmt(L["Saved %s."],msg))
  else ui:message(msg) end
 end
 name:HookScript("OnTextChanged",function() pending=nil end)
 name:SetScript("OnEnterPressed",save)
 routes:button(L["Save"],205,65,save)
 routes:button(L["Delete"],276,66,function()
  local key,old=ns:FindSavedRoute(name:GetText())
  if not old then return ui:message(L["Select a saved route name first."]) end
  if not confirm("Delete",key,old) then return end
  ns:DeleteSavedRoute(key,true); name:SetText(""); routes:refresh(L["Saved route removed."])
 end)
 routes:button(L["Resume"],348,80,function() ns:ResumeFarmRoute(); routes:refresh() end)
 routes:button(L["Rejoin"],434,76,function() ns:RejoinFarmRoute(); routes:refresh() end)

 if self.CircuitAction then
  routes:button(L["Replan"],0,99,function() routes:refresh(ns:CircuitAction("replan")) end,true)
  routes:button(L["Empty stop"],105,108,function() routes:refresh(ns:CircuitAction("empty")) end,true)
 end
 local sessions=ui:view("Sessions")
 local showing="History"
 function sessions.current()return showing end
 function sessions:enter(section) showing=section end
 local filters={}
 local function edit(r) loadPrice(r.id) end
 local function showSession(r)
  local s=r.saved
  ui:detail(r.label,r.sub,{fmt("%.1f minutes",s.elapsed/60),s.kills.." personal kills",
   s.cashUnavailable and "Cash unavailable" or fmt("%.2fg cash change",s.cash/10000),fmt("%.2fg priced loot after fees",s.estimate/10000),
   fmt("%.2fg per hour after fees",s.estimate*.36/s.elapsed),s.unknown.." unpriced units",
   "Cash and loot are separate.","Start zone is for reference only."})
 end
 function sessions:refresh(keep)
  for k,b in pairs(filters) do b:SetSelected(showing==k) end
  local rows={}
  if showing=="History" then
   local total,value,unknown=0,0,0
   for i,s in ipairs(ns.db.farmHistory or {}) do
    total=total+s.elapsed; value=value+s.estimate; unknown=unknown+s.unknown
    local tag=fmt(L["Session %d"],i)
    if s.finished and date then
     local ok,value=pcall(date,"%d %b %H:%M",s.finished)
     if ok and type(value)=="string" then tag=value end
    end
    if s.auto then tag=tag..L[" (auto)"] end
    rows[i]={label=tag.."   /   "..(s.map and zone(s.map) or L["Unknown zone"]),saved=s,
     sub=fmt(L["%.1f min   /   %d kills   /   %d unpriced"],s.elapsed/60,s.kills,s.unknown),
     metric=fmt("%.2fg/h",s.estimate*.36/s.elapsed)}
   end
   local hint=total>0 and fmt(L["%d runs   •   %.2fg/h priced loot after fees   •   %d unpriced"],#rows,value*.36/total,unknown)
    or L["No completed sessions. Start a session, then stop it to save totals."]
   ui:list(rows,hint,"Details",showSession,showSession)
   return
  end
  local s=ns.farmSession
  if not s then return ui:empty(L["Start a session to see new loot and bag gains."]) end
  local gains
  if showing=="Live loot" then gains=s.loot else gains=ns:FarmBagGains() end
  if not gains then return ui:empty(L["Bag data is unavailable for this session."]) end
  for id,n in pairs(gains) do
   rows[#rows+1]={id=id,count=n,label=item(id),sub=L["Item "]..id,metric="+"..n}
  end
  table.sort(rows,function(a,b) if a.count~=b.count then return a.count>b.count end return a.id<b.id end)
  local summary=ns:FarmSummary(s,true)
  local prompt=showing=="Live loot" and fmt(L["%.2fg after fees   /   %d unpriced   /   %s"],summary.auctionNetEstimate/10000,summary.unknown,
    ns.farmLootEventAvailable and L["Personal loot messages"] or L["Loot events unavailable"])
   or L["Positive bag changes can include trades and purchases."]
  ui:list(rows,prompt,
   "Price",edit,function(r)
    local p,source=price(r.id)
    ui:detail(r.label,r.sub,{fmt(L["%s units"],r.metric),fmt(L["%s each"],p),L[source],L["Choose Price to edit the value."]})
   end,nil,nil,keep)
 end
 for i,title in ipairs({"History","Live loot","Bag gains"}) do
  local key=title
  filters[key]=sessions:button(L[key],(i-1)*125,119,function() showing=key; sessions:refresh() end)
 end
 sessions:button(L["Refresh"],375,135,function() sessions:refresh(true) end)
 function sessions:tick()
  if showing=="Live loot" then
   -- The header refreshes the shared price snapshot immediately before this tick.
   local snapshot=ns.farmSession and ns.farmSession.displayValue
   local fee=ns:FarmAuctionFee()
   if self.lastDisplay~=snapshot or self.lastFee~=fee then
    self.lastDisplay=snapshot; self.lastFee=fee; sessions:refresh(true)
   end
  end
 end

 local prices=ui:view("Prices")
 local idBox=prices:box(L["Item ID"],0,113,10)
 local copper=prices:box(L["Copper / unit"],119,142,12)
 local fee=prices:box(L["Fee %"],0,108,6,true)
 local function showPrice(r)
  if ns.FarmSale then
   local q=ns:FarmSale(r.id)
   return ui:detail(r.label,r.sub,{r.metric.." per unit",q.source,q.freshness,
    q.vendor and fmt("Vendor   %dc",q.vendor) or "Vendor price unavailable",
    q.auction and fmt("Auction net   %.1fc",q.auction) or "No auction estimate",
    "Best available   "..q.choice,fmt("Fee   %.2f%%",ns:FarmAuctionFee()),"Tools > Price history"})
  end
  ui:detail(r.label,r.sub,{fmt(L["%s per unit"],r.metric),L[r.source],fmt(L["Auction fee   %.2f%%"],ns:FarmAuctionFee()),
   L["Enter the value of one item"],L["in copper. 10,000 copper = 1g."],L["Remove restores cached pricing"],L["from Spotter or Auctionator."]})
 end
 local function fill(r)
  idBox:SetText(tostring(r.id))
  local v=(ns.db.farmPrices or {})[r.id]
  copper:SetText(v and tostring(v) or "")
  showPrice(r)
 end
 function prices:refresh(focus)
  local rows={}
  local selected=focus or tonumber(idBox:GetText())
  local function add(id)
   local metric,source=price(id)
   local row={id=id,label=item(id),metric=metric,source=source,sub=L["Item "]..id.."   /   "..L[source]}
   rows[#rows+1]=row
   if focus==id then fill(row) end
  end
  if ns.ValidID(selected) then add(selected) end
  for id in pairs(ns.db.farmPrices or {}) do if id~=selected then add(id) end end
  table.sort(rows,function(a,b)
   if a.id==b.id then return false end
   if a.id==selected or b.id==selected then return a.id==selected end
   return a.id<b.id
  end)
  ui:list(rows,fmt(L["Manual prices override cached prices. Fee %.2f%%."],ns:FarmAuctionFee()),"Edit",fill,showPrice,nil,fill)
  if #rows==0 then
   ui:detail(L["Manual prices"],L["No overrides"],{L["Enter an item ID and unit price."],L["Use copper for one item."],L["10,000 copper equals one gold."],L["Set the auction fee below."]})
  end
 end
 local function validID()
  local raw=trim(idBox:GetText())
  if raw:match("^%d+$") and ns.ValidID(tonumber(raw)) then return tonumber(raw) end
  ui:message(L["Enter a valid numeric item ID."])
 end
 local function setPrice()
  local id=validID(); if not id then return end
  local raw=trim(copper:GetText())
  if not raw:match("^%d+$") or tonumber(raw)>=1e12 then return ui:message(L["Enter a whole copper price of 0 to 999999999999."]) end
  ns:FarmCommand("price "..id.." "..raw)
  copper:ClearFocus(); prices:refresh(id)
 end
 prices:button(L["Set price"],267,119,setPrice)
 prices:button(L["Remove"],392,118,function()
  local id=validID(); if not id then return end
  ns:FarmCommand("unprice "..id); prices:refresh(id)
 end)
 prices:button(L["Set fee"],114,94,function()
  local n=tonumber(fee:GetText())
  if not n or n~=n or n<0 or n>100 then return ui:message(L["Enter a fee between 0 and 100 percent."]) end
  ns:FarmCommand("fee "..n); fee:ClearFocus(); prices:refresh()
 end,true)
 idBox:HookScript("OnTextChanged",function() copper:SetText("") end)
 idBox:SetScript("OnEnterPressed",function() local id=validID(); if id then prices:refresh(id) end end)
 copper:SetScript("OnEnterPressed",setPrice)
end
