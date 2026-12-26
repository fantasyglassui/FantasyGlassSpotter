-- On-demand lap timing. Visits are numbered from the current destination.
-- The editable window never wraps past the last stop into the completed prefix.
local _,ns=...
local fmt=string.format
local function copy(list)
 local out={}
 for i,p in ipairs(list) do out[i]=p end
 return out
end
local function move(t,i,j) table.insert(t,j,table.remove(t,i)) end
local function reverse(t,i,j)
 while i<j do
  t[i],t[j]=t[j],t[i]
  i=i+1;j=j-1
 end
end
local function stamp(r)
 local parts={}
 for i,p in ipairs(r.stops) do parts[i]=fmt("%.17g,%.17g",p.x,p.y) end
 return table.concat(parts,"/")
end
local function ready(self)
 local r=self.route
 if not r then return nil,"Start a route to plan one circuit." end
 if self.routeEditing or r.paused then return nil,"Finish editing and resume the route first." end
 if self.farmLoop then return nil,"Terrain is still being calculated. Refresh shortly." end
 if not self.ValidRouteStops(r.stops) or not r.stops[r.idx] then return nil,"Check the route stops." end
 local t,d,basis=self:TravelApproach(r)
 if not t then return nil,"Return to the route's map to estimate arrival times." end
 return r,t,d,basis
end

-- Keep arrival, time waiting and the eight-second allowance separate.
-- Resolving each directed edge once avoids running terrain queries or
-- rescanning player history for each trial order.
function ns:PreviewFarmLap(currentOnly)
 local r,approach,yards,source=ready(self)
 if not r then return nil,approach end
 local p,s=self:FarmProfile(),self.farmSession
 local c=p.coach
 local left=s and not s.closed and c.key and math.max(0,c.minutes*60-self.CoachElapsed(s)) or nil
 local n,idx=#r.stops,r.idx
 local limit=math.min(n-idx+1,13)
 local dist=self.RouteSolver.yardsFn(r.mapID)
 local edges,waits,reasons,order={},{},{},{}
 for i,pt in ipairs(r.stops) do
  edges[i]={}
  local delay=math.max(0,(pt.avoidUntil or 0)-GetTime())
  local reason=delay>0 and "Deferred" or nil
  if self.db.settings.record and (r.npc or type(r.node)=="string") then
   local sec,_,variable,label=self.CoachStopDelay(r,pt)
   if sec and not variable and sec>delay then delay,reason=sec,label end
  end
  waits[i],reasons[i]=delay,reason
  order[i]=(idx+i-2)%n+1
 end
 local function edge(i,j)
  if edges[i][j] then return edges[i][j] end
  local a,b=r.stops[i],r.stops[j]
  local k=r.edgeIndex
  local graph=k and r.edges and r.edges[k[a]] and r.edges[k[a]][k[b]]
  local t,d,kind=self:TravelEdge(r.mapID,a,b,dist(a,b),graph)
  local e={time=t,yards=d,kind=kind}
  edges[i][j]=e
  return e
 end
 local function evaluate(seq,full)
  local t,d,waiting,learned,direct,fit=approach,0,0,0,0,0
  local steps=full and {} or nil
  local inbound={time=approach,yards=yards,kind=source}
  for a=1,full and n or limit do
   local i=seq[a]
   local pause=math.max(0,waits[i]-t)
   local done=t+pause+8
   if not left or done<=left then fit=a end
   if full then
    steps[a]={original=i,point=r.stops[i],arrival=t,wait=pause,finish=done,
     reason=reasons[i],inbound=inbound,inside=not left or done<=left}
   end
   waiting=waiting+pause
   inbound=edge(i,seq[a+1] or seq[1])
   if inbound.kind=="Direct" then direct=direct+1 end
   if inbound.kind=="Learned" then learned=learned+1 end
   t=done+inbound.time
   d=d+inbound.yards
  end
  return {seconds=t,yards=d,wait=waiting,learned=learned,direct=direct,fit=fit,steps=steps,
   cost=(d+yards)*p.cost/1000,back=inbound}
 end
 local current=evaluate(order,true)
 local model={current=current,route=r,stops=r.stops,idx=idx,serial=r.lapSerial,signature=stamp(r),
  map=r.mapID,laps=r.laps,at=GetTime(),left=left,session=s,plan=c.key,minutes=c.minutes,
  speed=self.FarmSpeed(p),rate=p.cost,record=self.db.settings.record,n=n,approach=approach}
 if currentOnly or limit<3 or (left and left<=current.steps[1].finish) then return model end
 -- Two deterministic relocation and reversal passes over at most 12 future stops.
 -- Compare through the reconnecting edge. Everything beyond it is fixed.
 local baseline=evaluate(order,false)
 local best=baseline
 for pass=1,2 do
  local from,to,operation
  local function consider(op,i,j)
   op(order,i,j)
   local alt=evaluate(order,false)
   if op==move then move(order,j,i) else reverse(order,i,j) end
   if alt.learned>=baseline.learned and alt.direct<=baseline.direct and
     alt.fit>=baseline.fit and alt.cost<=baseline.cost+.001 and alt.seconds<best.seconds-.001 then
    best,from,to,operation=alt,i,j,op
   end
  end
  for i=2,limit do
   for j=2,limit do
    if i~=j then consider(move,i,j) end
    if j>i+1 then consider(reverse,i,j) end
   end
  end
  if not from then break end
  operation(order,from,to)
 end
 if best==baseline then return model end
 local proposal=evaluate(order,true)
 if proposal.seconds>current.seconds-5 or proposal.fit<current.fit then return model end
 if left and proposal.fit<2 then return model end
 -- Do not recommend a change whose entire benefit would come after
 -- the session cutoff. A gain must be visible before the player stops.
 if left and current.seconds>left and proposal.seconds>left and proposal.fit==current.fit and
    proposal.steps[proposal.fit].finish>current.steps[current.fit].finish-5 then return model end
 local changed=copy(r.stops)
 for i=2,limit do changed[idx+i-1]=r.stops[order[i]] end
 model.change=changed
 model.proposal=proposal
 model.gain=current.seconds-proposal.seconds
 return model
end

local function same(r,a)
 return a and r and (r==a.route or r.lapUndo==a) and a.stops==r.stops and a.idx==r.idx and r.laps==a.laps and
  r.mapID==a.map and r.lapSerial==a.serial and a.signature==stamp(r)
end
function ns:ApplyFarmLap(a)
 local r,why=ready(self)
 if not r then return false,why end
 local stale="Plan changed. Refresh and review the lap again."
 if not same(r,a) or not a.proposal or GetTime()-a.at>30 then return false,stale end
 local b=self:PreviewFarmLap()
 if not b or not b.proposal or a.speed~=b.speed or a.rate~=b.rate or a.record~=b.record or
   a.session~=b.session or a.plan~=b.plan or a.minutes~=b.minutes or
   a.proposal.fit~=b.proposal.fit or math.abs(a.gain-b.gain)>5 or
   math.abs(a.proposal.seconds-b.proposal.seconds)>10 or a.proposal.direct~=b.proposal.direct or
   a.proposal.learned~=b.proposal.learned then return false,stale end
 for i,v in ipairs(b.change) do if a.change[i]~=v then return false,stale end end
 local undo={before=r.stops,length=r.length,status=r.loopTerrainStatus,idx=r.idx,laps=r.laps,map=r.mapID}
 r.stops=b.change
 r.length=b.proposal.yards
 r.loopTerrainStatus="lap plan"
 self:RefreshFarmGuidance()
 undo.stops,undo.serial,undo.signature=r.stops,r.lapSerial,stamp(r)
 r.lapUndo=undo
 return true,"Order applied. Undo is available until the next route change."
end
function ns:UndoFarmLap()
 local r,why=ready(self)
 if not r then return false,why end
 local a=r.lapUndo
 if not same(r,a) then return false,"No lap order to undo at this stop." end
 r.stops,r.length,r.loopTerrainStatus=a.before,a.length,a.status
 self:RefreshFarmGuidance()
 return true,"Restored the previous order."
end

local function clock(t)
 t=math.floor(t+.5)
 if t>=3600 then return fmt("%dh %02dm",math.floor(t/3600),math.floor(t/60)%60) end
 return fmt("%dm %02ds",math.floor(t/60),t%60)
end
-- Only the five visits around the selection are numbered on the map.
local function pins(a,i)
 local group=math.floor((i-1)/5)*5
 local out={sweep=true,selected=i-group}
 for j=group+1,math.min(#a.steps,group+5) do out[#out+1]=a.steps[j].point end
 return out,group
end
function ns:DrawFarmLap(ui,v)
 local model,reason=self:PreviewFarmLap()
 if not model then
  ui:empty(reason)
  return ui:detail("Lap planner","Timing unavailable",{reason,"Choose Refresh when ready."})
 end
 local current,alt=model.current,model.proposal
 local rows={}
 local function summary(data,name,isAlt)
  local note=fmt("Travel %s   /   wait %s   /   %d stops",
   clock(data.seconds-data.wait-8*model.n),clock(data.wait),model.n)
  local info={
   "Approach   "..clock(model.approach),"Close the loop   "..clock(data.back.time),
   "Stops   "..clock(8*model.n).." at 8s each",
   fmt("%d learned   /   %d terrain   /   %d direct",data.learned,model.n-data.learned-data.direct,data.direct),
   fmt("Est. travel cost   %.3fg",data.cost/10000),
   model.left and fmt("%d of %d visits fit in %s",data.fit,model.n,clock(model.left)) or "No active session budget.",
   isAlt and ("Estimated saving   "..clock(model.gain)) or "Includes approach and return leg.",
   isAlt and "Current waypoint stays fixed." or "Pickups and reroutes may vary."}
  return {label=name,metric=clock(data.seconds),sub=note,info=info,data=data,
   rowAction=isAlt and "Apply" or "View",apply=isAlt}
 end
 rows[1]=summary(current,"Current circuit")
 if alt then rows[2]=summary(alt,"Suggested order",true) end
 local data=alt or current
 if model.left then
  local forecast=self:LapBudget(model)
  if forecast then
   local h=forecast
   rows[#rows+1]={label="Full laps at recent pace",metric=h.laps.." fit",
    sub="Current order   /   Median "..clock(h.median).." from "..h.n.." timed laps",
    data=current,info={"Uses the current order only.","Approach   "..clock(model.approach),
     "Median lap   "..clock(h.median),"Time left   "..clock(model.left),
     "After full laps   "..clock(h.slack),"Another lap needs +"..clock(h.shortfall),
     "Assumes a similar farming pace.","Excludes travel home."}}
  end
  local last=data.steps[data.fit]
  local nextVisit=data.steps[data.fit+1]
  local info={"Time left   "..clock(model.left),
   last and ("Finish visit "..data.fit.." in "..clock(last.finish)) or "No full visit fits.",
   last and ("Time then left   "..clock(model.left-last.finish)) or "Allow more time for this route.",
   nextVisit and ("Next visit needs +"..clock(nextVisit.finish-model.left)) or
    (data.seconds<=model.left and "The return leg fits." or "Return leg exceeds the budget."),
   "Counts each stop once.","Excludes travel home.","Loot and spawns can vary."}
  rows[#rows+1]={label="Session cutoff",metric=fmt("%d / %d fit",data.fit,model.n),
   sub=alt and "Visits that fit the suggested order" or "Visits that fit the current order",
   info=info,data=data,index=math.max(data.fit,1)}
 end
 for i,q in ipairs(data.steps) do
  local index=(model.idx+i-2)%model.n+1
  rows[#rows+1]={label=fmt("Visit %d   /   %.1f, %.1f",i,100*q.point.x,100*q.point.y),
   sub=fmt("%s   /   travel %s   /   wait %s%s",q.inbound.kind,clock(q.inbound.time),clock(q.wait),
    q.inside and "" or "   /   Over budget"),metric=clock(q.finish),data=data,index=i,
   info={fmt("Stop %d   /   original stop %d",index,q.original),
    "Arrive in   "..clock(q.arrival),fmt("%s   %.0f yd",q.inbound.kind,q.inbound.yards),
    q.wait>0 and (q.reason.." wait   "..clock(q.wait)) or "No predicted wait.",
    "Finish in   "..clock(q.finish),
    not model.left and "No active session budget." or q.inside and "Fits the remaining time." or "Exceeds the remaining time.",
    "Revisits cannot confirm a spawn."}}
 end
 local function show(row)
  local points,offset=pins(row.data,row.index or 1)
  local title=row.data==alt and "Suggested" or "Current"
  ui:detail(row.label,fmt("%s   /   visits %d-%d",title,offset+1,offset+#points),row.info,model.map,points)
 end
 local confirm
 local function choose(row)
  if not row.apply then confirm=nil;return show(row) end
  if not confirm or GetTime()>confirm then
   confirm=GetTime()+8
   return ui:message("Apply again within 8 seconds to change this run. Saved routes stay unchanged.")
  end
  confirm=nil
  local _,msg=self:ApplyFarmLap(model)
  v:refresh();ui:message(msg)
 end
 local msg=alt and ("Suggested visits below. Save about "..clock(model.gain)..". Apply twice to reorder.") or
  "Current visits below. No qualifying reorder. Times include 8 seconds per stop."
 ui:list(rows,msg,"View",choose,show,nil,function()confirm=nil end)
end
