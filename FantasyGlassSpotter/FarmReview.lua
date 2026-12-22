local _,ns=...
local fmt=string.format
local function name(id) return ns:ItemName(id) or ("Item "..id) end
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
  local mob=ns:NpcName(s.npc) or ("Mob "..s.npc)
  local zone=ns.GetMapName(s.map)
  for id,sample in pairs(ns.reviewIndex[s.skin and "skin" or "loot"][s.npc] or {}) do
   local e=ns:FarmEvidence(s.map,s.npc,id,s.skin,sample)
   rows[#rows+1]={label=name(id).." / "..mob,sub=zone.."   /   "..(s.skin and "Skin" or "Loot").."   /   n="..e.n,
    metric=e.below and "Below trend" or fmt("%.1f%% hits",100*e.hits/e.n),id=id,s=s,e=e,at=s.at}
  end
 end
 table.sort(rows,byDate)
 return rows
end

function ns:MakeFarmReview(ui)
 local v=ui:view("Review")
 local page="Sources"
 local buttons,controls={},{}
 local function field(label,x,w,n,k)
  local f=v:box(label,x,w,n,true)
  controls[f]=k
  return f
 end
 local function action(title,x,w,k,fn)
  controls[v:button(title,x,w,fn,true)]=k
 end
 local goal=field("Goal ID",0,110,10,"Goals")
 local amount=field("Units",115,86,7,"Goals")
 local trip=field("c / 1k yd",0,140,10,"Circuit")
 local expense=field("Trip cost (c)",0,153,13,"Runs")
 local function number(f)
  local t=f:GetText()
  if t:match("^%d+$") then return tonumber(t) end
 end
 local function saveGoal()
  local msg=ns:FarmSetGoal(number(goal),number(amount))
  v:refresh(); ui:message(msg)
 end
 action("Set",206,63,"Goals",saveGoal)
 action("Set rate",145,115,"Circuit",function()
  local n=number(trip)
  if not ns.FarmUInt(n,1e9) then return ui:message("Enter 0 to 1 billion copper per 1,000 yards.") end
  ns:FarmProfile().cost=n; v:refresh()
 end)
 action("Set cost",158,105,"Runs",function()
  if not ns.farmSession then return ui:message("Start a session first.") end
  local n=number(expense)
  if not ns.FarmUInt(n,1e12) then return ui:message("Enter a total cost in copper, up to 1 trillion.") end
  ns.farmSession.expense=n; v:refresh()
 end)
 amount:SetScript("OnEnterPressed",saveGoal)
 function v:refresh()
  local p=ns:FarmProfile()
  for k,b in pairs(buttons) do b:SetSelected(k==page) end
  for f,k in pairs(controls) do f:SetShown(k==page) end
  for _,f in ipairs(self.fields) do f:ClearFocus() end
  local rows={}
  if page=="Sources" then
   rows=sourceRows(p)
   ui:list(rows,#rows==0 and "Loot your own farm kills in a session. Only matched windows count." or
    "Personal results by mob and zone. Find compares alternative sources.","Find",
    function(r) ui:open("Planner",{id=r.id,skin=r.s.skin}) end,function(r)
     local e=r.e
     ui:detail(r.label,r.sub,{
      fmt("%d hits in %d matched windows",e.hits,e.n),
      fmt("Yours   %.2f units per 100",e.units*100/e.n),
      fmt("Community   %.2f per 100",e.expected*100),
      fmt("Smart   %.2f per 100",e.blend*100),
      fmt("Your hit range   %.1f–%.1f%%",100*e.personalLow,100*e.personalHigh),
      fmt("Community   %.1f–%.1f%%",100*e.low,100*e.high),
      e.below and "Below trend. Compare sources." or "95% Wilson hit intervals",
      "Last seen   "..stamp(r.at)})
    end)
  elseif page=="Runs" then
   local active=ns.farmSession
   expense:SetText(active and tostring(active.expense or 0) or "")
   local function hourly(r)return (r.value-r.expense)*.36/r.elapsed end
   local seconds,total=0,0
   for i,s in ipairs(p.runs) do
    local prev=p.runs[i+1]
    seconds=seconds+s.elapsed; total=total+s.value-s.expense
    rows[i]={label=stamp(s.at)..(s.auto and " (auto)" or "").." / "..(s.map and ns.GetMapName(s.map) or "Unknown"),
     sub=fmt("%.1f min   /   %d kills   /   %d unpriced",s.elapsed/60,s.kills,s.unknown),
     metric=fmt("%.2fg/h",hourly(s)),s=s,delta=prev and hourly(s)-hourly(prev)}
   end
   local function show(r)
    local s=r.s
    ui:detail(r.label,r.sub,{r.metric.." estimated after costs",
     r.delta and fmt("%+.2fg/h vs prior run",r.delta) or "First recorded run",
     fmt("%.3fg best sale mix",s.value/10000),fmt("%.3fg travel expense",s.expense/10000),
     s.samples.." matched windows",s.unknown.." unpriced units",
     "Zone records the start only.","Actual cash is in Sessions."})
   end
   ui:list(rows,(seconds>0 and fmt("Weighted %.2fg/h. ",total*.36/seconds) or "")..
    (active and "Set this run's total travel cost in copper." or "Finish a session to compare sale estimates."),"Details",show,show)
  elseif page=="Best" then
   if ns:EnsureData() then rows=ns:FarmBestRuns() end
   for _,g in ipairs(rows) do
    g.label=ns:NpcName(g.npc) or ("Mob "..g.npc)
    g.metric=fmt("%.2fg/h",g.rate)
    g.sub=ns.GetMapName(g.map).."   /   "..g.n.." runs   /   "..g.quality
   end
   ui:list(rows,#rows>0 and "Ranked by estimated gold per hour after expenses. Includes all run loot." or
    "Use one mob route for 1+ min with a target kill and fully priced loot.","Route",
    function(g) ns:RouteForFarmSource(g.npc,g.map); ui:message("Started "..g.label.." in "..ns.GetMapName(g.map)..".") end,
    function(g) ui:detail(g.label,ns.GetMapName(g.map),{
     g.metric.." estimated after costs",g.quality,fmt("%.1f minutes in %d runs",g.elapsed/60,g.n),
     g.kills.." personal kills",fmt("%.3fg total after expenses",g.net/10000),
     "All loot during this route counts.","Prices reflect each run's end.","Only fully priced runs qualify."}) end)
  elseif page=="Market" then
   for id,t in pairs(p.markets) do
    for i,q in ipairs(t) do
     local prev=t[i+1]
     rows[#rows+1]={label=name(id),sub=stamp(q.at).."   /   "..q.source,metric=fmt("%.4fg",q.price/10000),
      id=id,at=q.at,q=q,prev=prev,rank=i}
    end
   end
   table.sort(rows,byDate)
   ui:list(rows,"Quote changes observed here. Auction scan times may be unknown.","Edit",
    function(r)ui:open("Prices",r.id)end,function(r)
     local q=r.q
     ui:detail(r.label,r.sub,{"Item "..r.id,fmt("%.0fc per unit",q.price),
      r.prev and fmt("%+.0fc vs previous quote",q.price-r.prev.price) or "First retained quote",
      "Observed   "..stamp(q.at),q.source=="manual" and "Manual override" or "AH scan age unknown",
      "Up to 12 changes per item."})
    end)
  elseif page=="Circuit" then
   trip:SetText(tostring(p.cost))
   local r=ns.route
   local q=r and ns:FarmCircuitStats(r)
   rows={{label="Adaptive routing",sub="Defer cooldowns and retry a stalled leg",metric=p.adaptive and "On" or "Off"},
    {label="Travel speed",sub="Estimate only. Add a travel budget below.",metric=p.mounted and "Mounted" or "On foot",speed=true}}
   ui:list(rows,"Set the travel budget in copper per 1,000 yards. Zero assumes free travel.","Toggle",
    function(r)
     if r.speed then p.mounted=not p.mounted else ns:CircuitAction("adaptive") end
     v:refresh()
    end,function()
     if not q then
      return ui:detail("Circuit estimates","Current character",{"Start a route on a scaled map.",p.cost.."c per 1,000 yd",
       "On foot   7 yd/s","Mounted   11.2 yd/s","Allow 8 seconds per stop."})
     end
     ui:detail(r.label,ns.GetMapName(r.mapID),{
      "~"..ns.FormatDuration(q.seconds).." for one circuit",
      fmt("%.0f yd   /   %d stops",q.yards,#r.stops),
      fmt("%.2f stops per minute",q.efficiency),
      fmt("Travel budget   %.3fg",q.cost/10000),
      q.delayed.." potential waits",q.terrain and "Terrain costs where available" or "Straight-line legs",
      "Includes 8 seconds per stop.","Excludes travel to the first stop."},r.mapID,r.stops)
    end)
  else
   goal:SetText(p.goal and tostring(p.goal) or "")
   amount:SetText(p.count and tostring(p.count) or "")
   if p.goal then rows[1]={label=name(p.goal),sub="Item "..p.goal,metric=p.count.." units"} end
   ui:list(rows,"Set a session target below. Progress uses personal loot messages.","Clear",
    function()p.goal,p.count=nil,nil; v:refresh()end,function(r)
     ui:detail(r.label,r.sub,{ns:FarmGoalStatus(),"ETA uses this session's pace.",
      "The target stays after reload.","Each run starts at zero."})
    end)
   if not p.goal then ui:detail("Session goal","Current character",{"Enter an item ID and quantity.","Choose Set to track new loot."}) end
  end
 end
 function v:tick()
  if page=="Goals" and ns:FarmProfile().goal and ui.rows[1] then ui.describe(ui.rows[1]) end
 end
 for i,title in ipairs({"Sources","Runs","Best","Market","Circuit","Goals"}) do
  local k=title
  buttons[k]=v:button(k,(i-1)*86,80,function()page=k; v:refresh()end)
 end
end
