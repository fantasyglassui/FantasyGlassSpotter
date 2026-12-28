-- The directory indexes short descriptions only. Search never opens a farm,
-- consults the community index, samples a price or arms a route change.
local _,ns=...
local groups={
 {"Quick access","star"},{"Find resources","leaf"},{"Routes and zones","map"},
 {"Live session","target"},{"Laps and timing","clock"},{"Loot and value","coin"}
}
local all,byID,byPage={},{},{}
local function add(group,id,view,page,title,hint,icon,tags,a,b)
 local t={id=id,view=view,page=page,group=group,title=title,hint=hint,icon=icon,links={a,b}}
 t.search=table.concat({title,hint,id,tags,groups[group][1]}," "):lower()
 all[#all+1]=t;byID[id]=t
 byPage[view.."/"..(page or "")]=t
end
add(2,"Planner","Planner",nil,"Drop planner","Find mobs by item or skin.","search","loot skinning id materials","Gather","Sources")
add(2,"Gather","Gather",nil,"Gather","Herbs, ore and chests by zone.","leaf","mining herbalism pools nodes","Favorites","Routes")
add(2,"Favorites","Field","Favorites","Favorites","Start a saved resource farm.","star","field favourite presets","Planner","Gather")
add(2,"Rares","Field","Rares","Rare mobs","Watch timers and map locations.","eye","field alerts rares","Timers","Favorites")
add(2,"Finds","Field","My finds","My finds","Revisit your gathering spots.","pin","field personal nodes","Gather","Heat")
add(2,"Sources","Review","Sources","Drop evidence","Compare your drops with v39.","chart","matched windows source samples","Planner","Best")
add(2,"Data","Field","Data","Community data","Check installed v39 records.","scroll","field database validate pack","Sources","Gather")

add(3,"Routes","Routes",nil,"Saved routes","Save, load, resume or rejoin.","route","delete circuit library edit","Circuit","Travel")
add(3,"Compare","Coach","Compare","Compare sources","Weigh travel and expected loot.","target","coach plan trip costs items","Zones","Switch")
add(3,"Zones","Coach","Zones","Zone plan","Order farms and track a run.","map","coach track checklist next","Live","Backups")
add(3,"Split","Coach","Split","Split a run","Compare two farms and set a reminder.","clock","split alert","Compare","Zones")
add(3,"Backups","Coach","Backups","Backup farms","Compare alternate zone plans.","map","fallback alternatives","Zones","Loops")
add(3,"Loops","Coach","Loops","Zone loops","Preview a loop or a sweep.","route","sweep avoid return","Live","Backups")
add(3,"Revise","Coach","Revise","Revise zones","Check changes before applying.","scroll","revision undo","Zones","Backups")
add(3,"Circuit","Review","Circuit","Route settings","Adjust speed, cost and adaptation.","gear","mount travel copper adaptive routing","Routes","Travel")

add(4,"Live","Coach","Live","Live stops","Check the next stop or a detour.","pin","trim bypass","Travel","Zones")
add(4,"Pace","Coach","List","Target pace","Check gaps in the shopping list.","target","coach progress materials","LiveLoot","Compare")
add(4,"LiveLoot","Sessions","Live loot","Live loot","See confirmed items and prices.","coin","drops session actual","Prices","Pace")
add(4,"BagGains","Sessions","Bag gains","Bag gains","Compare current bags to the start.","plus","inventory trade change","Prices","Runs")
add(4,"Goals","Review","Goals","Item goal","Track one item without a plan.","target","individual units quantity","Pace","Planner")
add(4,"Heat","Coach","Heat","Heat map","Find high-yield areas.","map","density gold cells","Timers","Records")
add(4,"Timers","Coach","Timers","Respawn timers","Check revisit times for this loop.","bell","cooldown node mobs","Rares","Records")

add(5,"Travel","Review","Travel","Travel","Inspect legs and bypass a stop.","route","journey distance estimates","Routes","Live")
add(5,"Lap","Review","Lap","Lap plan","Check order and deadline fit.","map","optimize order undo","Circuit","Zones")
add(5,"Splits","Review","Splits","Lap timer","Time laps and inspect split times.","clock","laps start stop clock","Pace","Routes")
add(5,"Yield","Review","Yield","Lap yield","Compare items from timed circuits.","leaf","lap output history","Switch","Records")
add(5,"Switch","Review","Switch","Route decision","Compare staying with switching.","route","decide change undo","Yield","Compare")
add(5,"Results","Review","Results","Switch results","Check actual trips against estimates.","chart","outcomes timing","Yield","Travel")
add(5,"Forecast","Review","Forecast","Forecast","Inspect delays and adjust buffers.","clock","prediction accuracy buffer","Travel","Lap")
add(5,"Samples","Review","Samples","Timing samples","Inspect AFK and death exclusions.","scroll","filter overrides interruptions","Splits","Pace")

add(6,"History","Sessions","History","Session history","Review kills, cash and loot totals.","scroll","account archive","Runs","Prices")
add(6,"Runs","Review","Runs","Run costs","Compare proceeds after expenses.","coin","character travel expense profit","History","Prices")
add(6,"Best","Review","Best","Best farms","Rank fully priced mob routes.","star","profit gold hourly","Records","Routes")
add(6,"Records","Coach","Records","Personal records","Review pace on previous farms.","chart","personal best averages","Best","Yield")
add(6,"Prices","Prices",nil,"Prices","Set unit prices and auction fees.","coin","copper fee manual auctionator quote","Market","LiveLoot")
add(6,"Market","Review","Market","Price history","Inspect local changes to quotes.","chart","market auction cached","Prices","LiveLoot")

local quick={
 Plan={"Planner","Gather","Favorites","Routes","Compare","Zones","Goals","Prices"},
 Farm={"Routes","Gather","Pace","Splits","LiveLoot","Travel","Switch","Favorites"},
 Summary={"History","Runs","Prices","Best","Yield","Results","Forecast","Samples"}
}
local needsRun={Backups=true,Loops=true,Revise=true,Live=true}
local function normalize(s)
 return s:lower():match("^%s*(.-)%s*$")
end
local function matches(t,query)
 for term in query:gmatch("%S+") do
  if not t.search:find(term,1,true) then return false end
 end
 return true
end

function ns:MakeFarmTools(root,ui,advanced,widgets)
 local T=self.Theme
 local button,text=widgets.button,widgets.text
 local function frame(parent,x,y,w,h)
  local f=CreateFrame("Frame",nil,parent)
  f:SetPoint("TOPLEFT",x,-y);f:SetSize(w,h)
  return f
 end
 local function label(parent,x,y,w,size,role,s,align)
  local t=text(parent,x,y,w,size,role,align)
  t:SetText(s or "");return t
 end
 local f=frame(root,0,54,840,508);f:Hide()
 local directory={frame=f}
 local section,index,results,query=1,1,{},""
 local recent,shortcuts,cards,groupsUI={},{},{},{}
 local refresh,selectGroup
 local last,previous

 -- Shared navigation, including deep Coach and Review subpages.
 function directory:openTool(id,focus)
  local t=byID[id]
  if not t then return ui:go("Tools") end
  local missing=needsRun[id] and not (ns.farmSession and ns.farmSession.zoneRun)
  if missing then t=byID.Zones end
  ui:open(t.view,nil,t.page)
  if missing then
   ui:message("Track a zone run first. Then open "..byID[id].title.." from Tools.")
  elseif focus and t.id=="Runs" then
   for i,row in ipairs(ui.rows) do
    if row.s==focus then return ui:selectFarm(i) end
   end
   ui:message("This run is no longer in your character history.")
  end
 end
 local function dashboard()
  ui:go(ui.home.last or "Farm")
 end
 -- Context strip replaces the old row of eight tabs. The header above it
 -- stays in place so every tool is one click from the three main pages.
 button(advanced,"Dashboard",16,59,101,28,dashboard)
 local crumb=label(advanced,132,65,213,14,"strong")
 for i=1,2 do
  local b=button(advanced,"",352+(i-1)*146,59,139,28,function(w)ui:tool(w.destination)end,"ghost")
  shortcuts[i]=b
 end
 function ui:present()
  local v=self.active
  if not v or self.location then return end
  local page=v.current and v.current() or ""
  local t=byPage[v.title.."/"..page]
  if not t or t==last then return end
  last=t
  crumb:SetText(t.title)
  for i,b in ipairs(shortcuts) do
   local link=byID[t.links[i]]
   b.destination=link.id
   b:SetText((link.id=="Timers" or link.id=="Records") and link.id or link.title)
  end
  for i=#recent,1,-1 do if recent[i]==t then table.remove(recent,i) end end
  table.insert(recent,1,t);recent[3]=nil
 end

 local tray=frame(f,20,69,194,418)
 T.Glass(tray,"inset")
 label(f,21,14,257,22,"title","Farming tools")
 local search=T.SearchBox(f,340,32,"Find a tool, e.g. ore, AFK, fees")
 search:SetPoint("TOPLEFT",296,-11);search:SetMaxLetters(64)
 local back=button(f,"Dashboard",651,11,167,32,function()
  if previous then return ui:tool(previous.id) end
  dashboard()
 end)
 local info=label(f,23,43,787,11,"dim")
 local groupTitle=label(f,232,71,395,12,"label")
 local resultCount=label(f,626,71,190,12,"accent","","RIGHT")
 local none=label(f,243,183,560,15,"dim","No matching tools. Try a shorter term or choose a category.","CENTER")
 for i,g in ipairs(groups) do
  local k=i
  local b=T.Button(tray,g[1],174,37,"nav",g[2])
  b:SetPoint("TOPLEFT",10,-11-(i-1)*41)
  b:SetScript("OnClick",function()selectGroup(k)end)
  groupsUI[k]=b
 end
 label(tray,17,275,160,11,"label","Recently used")
 local recents={}
 for i=1,2 do
  recents[i]=button(tray,"",10,301+(i-1)*42,174,36,function(w)ui:tool(w.destination)end,"ghost")
 end
 local noRecent=label(tray,17,308,164,12,"dim","No tools opened yet")
 local function openCard(b)
  if b.destination then ui:tool(b.destination) end
 end
 for i=1,8 do
  local col=(i-1)%2
  local b=button(f,"",231+col*298,96+math.floor((i-1)/2)*88,289,80,openCard)
  local icon=T.Icon(b,"star",20,"accent")
  icon:SetPoint("TOPLEFT",13,-15)
  local name=label(b,43,13,233,15,"strong")
  local description=label(b,43,35,231,12,"dim")
  description:SetHeight(38);description:SetWordWrap(true);description:SetJustifyV("TOP")
  cards[i]={button=b,icon=icon,name=name,description=description}
 end
 local pager=label(f,233,458,367,12,"dim")
 local function turn(d)
  if index+d>=1 and (index+d-1)*8<#results then index=index+d;refresh() end
 end
 local prev=button(f,"Earlier",622,449,92,31,function()turn(-1)end)
 local more=button(f,"More tools",721,449,97,31,function()turn(1)end)
 refresh=function()
  results={}
  query=normalize(search:GetText())
  local home=ui.home.last or "Farm"
  if query=="" and section==1 then
   for i,id in ipairs(quick[home]) do
    if home=="Farm" and ns.farmSession and ns.farmSession.zoneRun and i==2 then id="Live" end
    results[i]=byID[id]
   end
  else
   for _,t in ipairs(all) do
    if query~="" and matches(t,query) or query=="" and t.group==section then
     results[#results+1]=t
    end
   end
  end
  for i,b in ipairs(groupsUI) do b:SetSelected(query=="" and i==section) end
  local pages=math.max(1,math.ceil(#results/8))
  index=math.min(index,pages)
  groupTitle:SetText(query~="" and "Search results" or section==1 and ("Quick access   /   "..(home=="Summary" and "Review" or home)) or groups[section][1])
  resultCount:SetText(#results==1 and "1 tool" or #results.." tools")
  none:SetShown(#results==0)
  for i,card in ipairs(cards) do
   local t=results[(index-1)*8+i]
   card.button.destination=t and t.id
   card.button:SetShown(t~=nil)
   if t then
    card.button:SetText(t.title);card.button.label:Hide()
    card.name:SetText(t.title);card.description:SetText(t.hint)
    card.icon:SetTexture(T.UI.."i_"..t.icon)
   end
  end
  prev:SetShown(pages>1);more:SetShown(pages>1)
  prev:SetEnabled(index>1);more:SetEnabled(index<pages)
  pager:SetText(pages>1 and ("Page "..index.." of "..pages.."    /    Scroll to see more") or
   #results==1 and "Press Enter to open this tool." or "Select a tool to open its controls.")
 end
 local writing
 local function filter(s)
  writing=true;search:SetText(s);writing=nil;index=1;refresh()
 end
 selectGroup=function(i)
  section=i;search:ClearFocus();filter("")
 end
 search:HookScript("OnTextChanged",function()
  if not writing then index=1;refresh() end
 end)
 search:SetScript("OnEnterPressed",function()
  if #results==1 then return ui:tool(results[1].id) end
  for _,t in ipairs(results) do if t.title:lower()==query then return ui:tool(t.id) end end
 end)
 search:SetScript("OnEscapePressed",function()
  if search:GetText()~="" then filter("") else search:ClearFocus() end
 end)
 function directory:show(arg)
  previous=last
  if previous then back:SetText("Back to "..previous.title) else back:SetText("Dashboard") end
  info:SetText("Search all tools or choose a category. Opening a tool keeps your current route and session.")
  for i,b in ipairs(recents) do
   local t=recent[i];b:SetShown(t~=nil)
   if t then b.destination=t.id;b:SetText(t.title) end
  end
  noRecent:SetShown(#recent==0)
  f:Show()
  if arg and arg~="" then filter(arg)
  elseif previous then refresh()
  else selectGroup(1) end
 end
 function directory:reset() last=nil;previous=nil end
 function directory:hide() search:ClearFocus();f:Hide() end
 function directory:wheel(d) turn(d>0 and -1 or 1) end
 return directory
end
