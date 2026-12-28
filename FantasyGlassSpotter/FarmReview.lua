local _,ns=...
local L=ns.L
local fmt=string.format
-- page and action names stay English in code; the window translates them where drawn
local _={L["Sources"],L["Runs"],L["Best"],L["Market"],L["Circuit"],L["Goals"],L["Toggle"],L["Clear"]}
local function name(id) return ns:ItemName(id) or (L["Item "]..id) end
local function stamp(t)
 if date then
  local ok,s=pcall(date,"%d %b %H:%M",t)
  if ok and type(s)=="string" then return s end
 end
 return tostring(t)
end
local function byDate(a,b)
 if a.at~=b.at then return a.at>b.at end
 if a.rank and b.rank and a.rank~=b.rank then return a.rank<b.rank end
 if a.label~=b.label then return a.label<b.label end
 return a.sub<b.sub
end
local function sourceRows(p)
 local rows={}
 if not next(p.sources) or not ns:EnsureData() then return rows end
 -- Include items with zero hits, without expanding the saved profile.
 if not ns.reviewIndex then
  ns.reviewIndex={}
  for _,kind in ipairs({"loot","skin"}) do
   local index={}
   local data=kind=="loot" and ns.foreverLoot or ns.foreverSkinning
   for id,links in pairs(data or {}) do
    for npc,sample in pairs(links) do
     index[npc]=index[npc] or {}
     index[npc][id]=sample
    end
   end
   ns.reviewIndex[kind]=index
  end
 end
 for _,s in pairs(p.sources) do
  local mob=ns:NpcName(s.npc) or (L["NPC "]..s.npc)
  local zone=ns.GetMapName(s.map)
  for id,sample in pairs(ns.reviewIndex[s.skin and "skin" or "loot"][s.npc] or {}) do
   local e=ns:FarmEvidence(s.map,s.npc,id,s.skin,sample)
   rows[#rows+1]={label=name(id).." / "..mob,sub=zone.."   /   "..(s.skin and L["Skin"] or L["Loot"]).."   /   n="..e.n,
    metric=e.below and L["Below trend"] or fmt(L["%.1f%% hits"],100*e.hits/e.n),id=id,s=s,e=e,at=s.at}
  end
 end
 table.sort(rows,byDate)
 return rows
end

function ns:MakeFarmReview(ui)
 local v=ui:view("Review")
 local page="Sources"
 function v.current()return page end
 function v:enter(section)
  page=section;self.sampleFocus=nil;self.previousLap=false;self.timing=nil
 end
 function ns:ShowSwitchSamples(d) v.sampleFocus=d;page="Samples";ui:open("Review") end
 function ns:ShowSwitchForecast() page="Forecast";ui:open("Review") end
 function ns:ShowSwitchResults() v.timing=nil;page="Results";ui:open("Review") end
 function ns:ShowYieldSwitch() page="Switch";ui:open("Review") end
 function ns:ShowLapYield() page="Yield";ui:open("Review") end
 function ns:ShowLapClock() page="Splits";v.previousLap=false;ui:open("Review") end
 function ns:ShowFarmLap() page="Lap";ui:open("Review") end
 function ns:ShowFarmTravel() page="Travel";ui:open("Review") end
 local buttons,controls={},{}
 -- Only show siblings of the active task. An estimate, a switch result and
 -- a sample are distinct pages, instead of all being highlighted as Travel.
 local tabs={}
 local function family(items)
  for _,t in ipairs(items) do tabs[t[1]]=items end
 end
 family({{"Sources","Drops"},{"Runs","Run costs"},{"Best","Best farms"},{"Market","Price history"}})
 family({{"Circuit","Settings"},{"Goals","Item goal"},{"Travel","Travel"},{"Lap","Lap plan"},{"Splits","Splits"},{"Yield","Yield"}})
 family({{"Switch","Decide"},{"Results","Results"},{"Forecast","Forecast"},{"Samples","Samples"}})
 local function tabRow()
  if ui.tool then
   local items=tabs[page]
   local w=math.floor(514/#items)
   for i,b in ipairs(buttons) do
    local t=items[i]
    b:SetShown(t~=nil)
    if t then
     b:ClearAllPoints();b:SetPoint("TOPLEFT",(i-1)*w,0);b:SetWidth(w-5)
     b.destination=t[1];b:SetText(t[2]);b:SetSelected(t[1]==page)
    end
   end
  else
   for k,b in pairs(buttons) do b:SetSelected(k==page) end
  end
 end
 local function field(label,x,w,n,k)
  local f=v:box(label,x,w,n,true)
  controls[f]=k
  return f
 end
 local function action(title,x,w,k,fn)
  local b=v:button(title,x,w,fn,true)
  controls[b]=k
  return b
 end
 local goal=field("Goal ID",0,110,10,"Goals")
 local amount=field("Units",115,86,7,"Goals")
 local trip=field("c / 1k yd",0,140,10,"Circuit")
 local expense=field(ns.MakeFarmTools and "Live trip cost (c)" or "Trip cost (c)",0,153,13,"Runs")
 local function number(f)
  local t=f:GetText()
  if t:match("^%d+$") then return tonumber(t) end
 end
 local function saveGoal()
  local msg=ns:FarmSetGoal(number(goal),number(amount))
  v:refresh(); ui:message(msg)
 end
 local function sampleButton(part,x,w)
  local b=v:button(part=="auto" and "Auto" or "Use",x,w,function()
   local row=ui.rows[ui.selected]
   if row and ns:SetSampleUse(row.d,part) then ns:DrawSwitchSamples(ui,v,row.d)
   else v:refresh();ui:message("Result changed. Select a completed switch.") end
  end,true)
  controls[b]="Samples"
  return b
 end
 v.tripButton=sampleButton("trip",0,124)
 v.farmButton=sampleButton("farm",130,115)
 v.autoButton=sampleButton("auto",251,77)
 action("Decide",226,104,"Yield",function()ns:ShowYieldSwitch()end)
 action("Timing",214,105,"Results",function()
  v.timing=not v.timing
  local row=ui.rows[ui.selected]
  if row then ui.describe(row) end
 end)
 action("Yield",0,95,"Results",function()ns:ShowLapYield()end)
 action("Refresh",102,105,"Results",function()v:refresh()end)
 action("Refresh",0,115,"Forecast",function()v:refresh()end)
 local buffer=v:button("Buffer",122,155,function()
  local p=ns:FarmProfile()
  p.switchBuffer=not p.switchBuffer
  v:refresh()
 end,true)
 controls[buffer]="Forecast"
 action("Yield",0,95,"Switch",function()ns:ShowLapYield()end)
 action("Refresh",102,96,"Switch",function()v:refresh()end)
 action("Undo switch",205,122,"Switch",function()
  local _,msg=ns:UndoYieldSwitch();v:refresh();ui:message(msg)
 end)
 action("Circuits",0,106,"Yield",function()v:refresh()end)
 action("Refresh",113,106,"Yield",function()ns:DrawLapYield(ui,v,v.yieldKey)end)
 action("Live",0,99,"Splits",function()v.previousLap=false;v:refresh()end)
 action("Last lap",106,111,"Splits",function()
  if not ns.lastTimedLap or not ns.db.settings.record then return ui:message("Complete a timed lap first.") end
  v.previousLap=true;v:refresh()
 end)
 action("Refresh",0,102,"Lap",function()v:refresh()end)
 action("Undo lap",109,117,"Lap",function()
  local _,msg=ns:UndoFarmLap();v:refresh();ui:message(msg)
 end)
 action("Refresh",0,85,"Travel",function()v:refresh()end)
 action("Bypass",90,84,"Travel",function()
  local r=ns.route
  if r~=v.travelRoute or (r and r.stops[r.idx]~=v.travelTarget) then
   v:refresh();return ui:message("Destination changed. Review the new stop before bypassing.")
  end
  local _,msg=ns:DeferFarmStop(r,true);v:refresh();ui:message(msg)
 end)
 action("Set",206,63,"Goals",saveGoal)
 action("Set rate",145,115,"Circuit",function()
  local n=number(trip)
  if not ns.FarmUInt(n,1e9) then return ui:message(L["Enter 0 to 1 billion copper per 1,000 yards."]) end
  ns:FarmProfile().cost=n; v:refresh()
 end)
 local setCost=action(ns.MakeFarmTools and "Set live cost" or "Set cost",158,125,"Runs",function()
  if not ns.farmSession then return ui:message("Start a session first.") end
  if v.costSession~=ns.farmSession then
   v:refresh();return ui:message("Session changed. Check the live cost and enter it again.")
  end
  local n=number(expense)
  if not ns.FarmUInt(n,1e12) then return ui:message(L["Enter a total cost in copper, up to 1 trillion."]) end
  ns.farmSession.expense=n; v:refresh()
 end)
 amount:SetScript("OnEnterPressed",saveGoal)
 function v:refresh()
  local p=ns:FarmProfile()
  v.switchContext=nil
  v.costSession=nil
  v.samplesList,v.samplesHead=nil,nil
  v.forecastList,v.forecastHead=nil,nil
  v.resultLive,v.resultHead,v.resultState=nil,nil,nil
  v.yieldKey,v.yieldState=nil,nil
  v.travelRoute,v.travelTarget=nil,nil
  v.splitClock,v.splitLast,v.splitRoute,v.splitStops=nil,nil,nil,nil
  tabRow()
  for f,k in pairs(controls) do f:SetShown(k==page) end
  for _,f in ipairs(self.fields) do f:ClearFocus() end
  local rows={}
  if page=="Sources" then
   rows=sourceRows(p)
   ui:list(rows,#rows==0 and L["Loot your own farm kills in a session. Only matched windows count."] or
    L["Personal results by mob and zone. Find compares alternative sources."],L["Find"],
    function(r) ui:open("Planner",{id=r.id,skin=r.s.skin}) end,function(r)
     local e=r.e
     ui:detail(r.label,r.sub,{
      fmt(L["%d hits in %d matched windows"],e.hits,e.n),
      fmt(L["Yours   %.2f units per 100"],e.units*100/e.n),
      fmt(L["Community   %.2f per 100"],e.expected*100),
      fmt(L["Smart   %.2f per 100"],e.blend*100),
      fmt(L["Your hit range   %.1f–%.1f%%"],100*e.personalLow,100*e.personalHigh),
      fmt(L["Community   %.1f–%.1f%%"],100*e.low,100*e.high),
      e.below and L["Below trend. Compare sources."] or L["95% Wilson hit intervals"],
      L["Last seen   "]..stamp(r.at)})
    end)
  elseif page=="Runs" then
   local active=ns.farmSession
   v.costSession=active
   if ui.tool then expense:SetShown(active~=nil);setCost:SetShown(active~=nil) end
   expense:SetText(active and tostring(active.expense or 0) or "")
   local function hourly(r)return (r.value-r.expense)*.36/r.elapsed end
   local seconds,total=0,0
   for i,s in ipairs(p.runs) do
    local prev=p.runs[i+1]
    seconds=seconds+s.elapsed; total=total+s.value-s.expense
    rows[i]={label=stamp(s.at)..(s.auto and L[" (auto)"] or "").." / "..(s.map and ns.GetMapName(s.map) or L["Unknown zone"]),
     sub=fmt(L["%.1f min   /   %d kills   /   %d unpriced"],s.elapsed/60,s.kills,s.unknown),
     metric=fmt("%.2fg/h",hourly(s)),s=s,delta=prev and hourly(s)-hourly(prev)}
   end
   local function show(r)
    local s=r.s
    ui:detail(r.label,r.sub,{r.metric.." estimated after costs",
     r.delta and fmt("%+.2fg/h vs prior run",r.delta) or "First recorded run",
     fmt("%.3fg best sale mix",s.value/10000),fmt("%.3fg travel expense",s.expense/10000),
     s.samples.." matched windows",s.unknown.." unpriced units",
     "Zone records the start only.","Cash is in Session history."})
   end
   ui:list(rows,(seconds>0 and fmt("Weighted %.2fg/h. ",total*.36/seconds) or "")..
    (active and "Cost edits apply to the live session only, in copper." or seconds>0 and "Completed runs include recorded expenses." or "Finish a session to compare sale estimates."),"Details",show,show)
  elseif page=="Best" then
   if ns:EnsureData() then rows=ns:FarmBestRuns() end
   for _,g in ipairs(rows) do
    g.label=ns:NpcName(g.npc) or (L["NPC "]..g.npc)
    g.metric=fmt("%.2fg/h",g.rate)
    g.sub=ns.GetMapName(g.map).."   /   "..fmt(L["%d runs"],g.n).."   /   "..L[g.quality]
   end
   ui:list(rows,#rows>0 and L["Ranked by estimated gold per hour after expenses. Includes all run loot."] or
    L["Use one mob route for 1+ min with a target kill and fully priced loot."],L["Route"],
    function(g) ns:RouteForFarmSource(g.npc,g.map); ui:message(fmt(L["Started %s in %s."],g.label,ns.GetMapName(g.map))) end,
    function(g) ui:detail(g.label,ns.GetMapName(g.map),{
     fmt(L["%s estimated after costs"],g.metric),L[g.quality],fmt(L["%.1f minutes in %d runs"],g.elapsed/60,g.n),
     fmt(L["%d personal kills"],g.kills),fmt(L["%.3fg total after expenses"],g.net/10000),
     L["All loot during this route counts."],L["Prices reflect each run's end."],L["Only fully priced runs qualify."]}) end)
  elseif page=="Market" then
   for id,t in pairs(p.markets) do
    for i,q in ipairs(t) do
     local prev=t[i+1]
     rows[#rows+1]={label=name(id),sub=stamp(q.at).."   /   "..L[q.source],metric=fmt("%.4fg",q.price/10000),
      id=id,at=q.at,q=q,prev=prev,rank=i}
    end
   end
   table.sort(rows,byDate)
   ui:list(rows,L["Quote changes observed here. Auction scan times may be unknown."],L["Edit"],
    function(r)ui:open("Prices",r.id)end,function(r)
     local q=r.q
     ui:detail(r.label,r.sub,{L["Item "]..r.id,fmt(L["%.0fc per unit"],q.price),
      r.prev and fmt(L["%+.0fc vs previous quote"],q.price-r.prev.price) or L["First retained quote"],
      L["Observed   "]..stamp(q.at),q.source=="manual" and L["Manual override"] or L["Auction scan age unknown"],
      L["Up to 12 changes per item."]})
    end)
  elseif page=="Samples" then
   local focus=v.sampleFocus
   v.sampleFocus=nil
   return ns:DrawSwitchSamples(ui,v,focus)
  elseif page=="Forecast" then
   buffer:SetText(p.switchBuffer and "Disable buffer" or "Enable buffer")
   return ns:DrawSwitchForecast(ui,v)
  elseif page=="Results" then
   return ns:DrawSwitchResults(ui,v)
  elseif page=="Switch" then
   return ns:DrawYieldSwitch(ui,v)
  elseif page=="Yield" then
   return ns:DrawLapYield(ui,v)
  elseif page=="Splits" then
   return ns:DrawLapClock(ui,v)
  elseif page=="Lap" then
   return ns:DrawFarmLap(ui,v)
  elseif page=="Travel" then
   return ns:DrawFarmTravel(ui,v)
  elseif page=="Circuit" then
   trip:SetText(tostring(p.cost))
   local r=ns.route
   local q=r and ns:FarmCircuitStats(r)
   rows={{label="Adaptive routing",sub="Defer cooldowns and retry a stalled leg",metric=p.adaptive and "On" or "Off"},
    {label="Travel speed",sub="Estimate only. Add a travel budget below.",metric=p.mounted and ("+"..p.mountBonus.."%") or "On foot",speed=true}}
   ui:list(rows,"Set the travel budget in copper per 1,000 yards. Zero assumes free travel.","Toggle",
    function(r)
     if r.speed then ns:SetTravelSpeed(p.mounted and 0 or p.mountBonus) else ns:CircuitAction("adaptive") end
     v:refresh()
    end,function()
     if not q then
      return ui:detail("Circuit estimates","Current character",{"Start a route on a scaled map.",p.cost.."c per 1,000 yd",
       "On foot   7 yd/s",fmt("Mounted   %.2f yd/s",7*(100+p.mountBonus)/100),"Allow 8 seconds per stop."})
     end
     ui:detail(r.label,ns.GetMapName(r.mapID),{
      fmt(L["~%s for one circuit"],ns.FormatDuration(q.seconds)),
      fmt(L["%.0f yd   /   %d stops"],q.yards,#r.stops),
      fmt(L["%.2f stops per minute"],q.efficiency),
      fmt(L["Travel budget   %.3fg"],q.cost/10000),
      fmt(L["%d potential waits"],q.delayed),q.terrain and L["Terrain costs where available"] or L["Straight-line legs"],
      L["Includes 8 seconds per stop."],L["Excludes travel to the first stop."]},r.mapID,r.stops)
    end)
  else
   goal:SetText(p.goal and tostring(p.goal) or "")
   amount:SetText(p.count and tostring(p.count) or "")
   if p.goal then rows[1]={label=name(p.goal),sub=L["Item "]..p.goal,metric=fmt(L["%d units"],p.count)} end
   ui:list(rows,L["Set a session target below. Progress uses personal loot messages."],L["Clear"],
    function()p.goal,p.count=nil,nil; v:refresh()end,function(r)
     ui:detail(r.label,r.sub,{ns:FarmGoalStatus(),L["ETA uses this session's pace."],
      L["The target stays after reload."],L["Each run starts at zero."]})
    end)
   if not p.goal then ui:detail(L["Session goal"],L["Current character"],{L["Enter an item ID and quantity."],L["Choose Set to track new loot."]}) end
  end
 end
 function v:tick()
  if page=="Runs" and v.costSession~=ns.farmSession then return v:refresh() end
  if page=="Samples" then
   local list=ns:FarmProfile().results
   local h=list[1]
   if v.samplesList~=list or v.samplesHead~=h or v.samplesState~=(h and h.state) or v.samplesRev~=ns.sampleRevision then
    local row=ui.rows[ui.selected]
    ns:DrawSwitchSamples(ui,v,row and row.d)
   end
   return
  end
  if page=="Forecast" then
   local p=ns:FarmProfile()
   local h=p.results[1]
   if v.forecastRev~=ns.sampleRevision or v.forecastList~=p.results or v.forecastHead~=h or v.forecastState~=(h and h.state) or v.forecastOn~=p.switchBuffer then v:refresh() end
   return
  end
  if page=="Results" then return ns:TickSwitchResults(ui,v) end
  if page=="Switch" then return ns:TickYieldSwitch(ui,v) end
  if page=="Yield" then return ns:TickLapYield(ui,v) end
  if page=="Splits" then return ns:TickLapView(ui,v) end
  if page=="Goals" and ns:FarmProfile().goal and ui.rows[1] then ui.describe(ui.rows[1]) end
 end
 if ns.MakeFarmTools then
  for i=1,6 do
   buttons[i]=v:button("",0,80,function(b)ui:tool(b.destination)end)
  end
  return
 end
 for i,title in ipairs({"Sources","Runs","Best","Market","Circuit","Goals","Travel"}) do
  local k=title
  buttons[k]=v:button(k,(i-1)*73,70,function()page=k; v:refresh()end)
 end
end
