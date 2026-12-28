-- On-demand timing comparison. Only an explicitly saved order can be loaded.
local _,ns=...
local fmt=string.format
local function duration(t)
 t=math.floor(t+.5)
 if t<60 then return t.."s" end
 if t<3600 then return fmt("%dm %02ds",math.floor(t/60),t%60) end
 return fmt("%.1fh",t/3600)
end

-- Repeat the whole-lap projection without each sample in turn. Use the
-- quickest plausible stay and the slowest alternative for a sensitivity check.
function ns:LapFinishRange(q)
 if not q.eta or q.n<3 then return end
 local low,high=q.eta,q.eta
 for _,sample in ipairs(q.rows) do
  local laps=0
  for _,f in ipairs(q.items) do
   if f.need>0 then
    local units=f.units-sample.items[f.id]
    if units<=0 then return end
    laps=math.max(laps,math.ceil(f.need*(q.n-1)/units))
   end
  end
  local estimate=laps*(q.seconds-sample.t/10)/(q.n-1)
  low,high=math.min(low,estimate),math.max(high,estimate)
 end
 return low,high
end

local function savedIndex(self,rows,bonus)
 local wanted,index={},{}
 for _,q in ipairs(rows) do
  if not q.active then
   local points=q.key:match("^%d+/%d+/(%d+)$")
   wanted[fmt("%d/%d/%s",q.map,q.stops,points:sub(1,12))]=true
  end
 end
 for name,d in pairs(self.db.savedRoutes or {}) do
  if type(name)=="string" and not name:find("[|%c]") and type(d)=="table" and self.ValidID(d.mapID)
   and type(d.stops)=="table" and type(d.stops[1])=="table" then
   local a=d.stops[1]
   if self.ValidCoordinate(a.x) and self.ValidCoordinate(a.y) then
    local prefix=fmt("%d/%d/%06d%06d",d.mapID,#d.stops,math.floor(a.x*1e5+.5),math.floor(a.y*1e5+.5))
    if wanted[prefix] and self.ValidRouteStops(d.stops) then
     local k=self.LapCircuitKey(d,bonus)
     if not index[k] or name<index[k].name then index[k]={name=name,def=d} end
    end
   end
  end
 end
 return index
end

local function approach(self,row,ctx)
 local q,d=row.q,row.def
 if not d then return end
 if d.mapID==ctx.map then
  local dist=self.RouteSolver.yardsFn(ctx.map)
  local best=math.huge
  for i,pt in ipairs(d.stops) do
   local yards=dist(ctx.here,pt)
   if yards<best then best,row.entry=yards,i end
  end
  row.travel=best/ctx.speed
  row.fare=best*ctx.cost/1000
  row.basis="Direct"
 else
  row.entry=1
  -- Trips are directional and tied to a source. Only a player-entered
  -- zone estimate may be used when the saved route lacks a matching tag.
  local source=d.coachPlan==ctx.plan and type(d.coachSource)=="string" and d.coachSource
  local t,cost,basis=self:CoachTripEstimate(ctx.map,{map=q.map,source=source or ""})
  if basis=="Entered" or source then
   row.travel,row.fare,row.basis=t,basis=="Entered" and cost or nil,basis
  end
 end
end

local function assess(self,row,ctx)
 local q=row.q
 if not row.def then return "No exact saved order" end
 if not q.eta then return q.ready and "Too few drops" or "Need more timed laps" end
 if not row.travel then return "Trip unknown" end
 row.forecast=self:SwitchForecast(row)
 local extra=row.forecast.added
 row.total=row.travel+q.eta+extra
 row.gain=ctx.stay-row.total
 row.room=ctx.left-row.total
 local _,slow=self:LapFinishRange(q)
 if slow then row.safe=ctx.fast-slow-row.travel-extra end
 if row.room<0 then return "Over budget" end
 if row.gain<=0 then return "Staying is faster or tied" end
 if row.gain<ctx.minimum then return "Small saving" end
 if not row.safe or row.safe<=0 then return "Depends on one lap" end
 if slow+row.travel+extra>ctx.left then return "Deadline at risk" end
 row.eligible=true
 return "Worth switching"
end

function ns:YieldSwitchRows()
 local s,r,p=self.farmSession,self.route,self:FarmProfile()
 local c=p.coach
 if not self.db.settings.record or not c.key then return {},"Enable recording and set a Coach plan first." end
 if not s or s.closed then return {},"Start a farming session first." end
 if not r or r.paused or self.routeEditing or self.farmLoop or s.coachTrip then
  return {},"Resume a local route and let travel or terrain work finish."
 end
 local map,x,y=self.PlayerMapPos()
 if r.mapID~=map or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) or not self.MapYards(map) then
  return {},"Return to the current route's map first."
 end
 local left=c.minutes*60-self.CoachElapsed(s)
 if left<=0 then return {},"Your Coach time is up. Extend the plan before comparing." end
 local complete=true
 for _,item in ipairs(c.items) do if self.CoachHave(s,item.id)<item.qty then complete=false;break end end
 if complete then return {},"All Coach targets reached." end
 local list=self:LapYieldRows()
 local active
 for _,q in ipairs(list) do if q.active then active=q;break end end
 if not active or not active.eta then return {},"Time more laps on this order with your current targets and speed." end
 local ctx={revisionSamples=self.sampleRevision,results=p.results,head=p.results[1],buffer=p.switchBuffer,at=GetTime(),s=s,r=r,serial=r.lapSerial,idx=r.idx,stops=r.stops,revision=s.lootRevision,
  plan=c.key,items=c.items,minutes=c.minutes,speed=self.FarmSpeed(p),cost=p.cost,last=self.lastTimedLap,
  clock=self.lapClock,origin=active.key,stay=active.eta,fast=self:LapFinishRange(active),
  map=map,here={x=x,y=y},left=left,minimum=math.max(30,.1*active.eta)}
 if not ctx.fast then return {},"Insufficient evidence for a reliable comparison." end
 local index=savedIndex(self,list,self.FarmBonus(p))
 local rows={}
 for _,q in ipairs(list) do
  if not q.active then
   local saved=index[q.key]
   local row={q=q,ctx=ctx,name=saved and saved.name,def=saved and saved.def}
   approach(self,row,ctx)
   row.reason=assess(self,row,ctx)
   rows[#rows+1]=row
  end
 end
 table.sort(rows,function(a,b)
  if a.eligible~=b.eligible then return a.eligible==true end
  if a.total~=b.total then return (a.total or math.huge)<(b.total or math.huge) end
  return a.q.key<b.q.key
 end)
 local best=rows[1]
 local msg=not best and "Only one timed circuit. Save and time another route with the same targets." or
  best.eligible and ("Fastest qualifying option saves ~"..duration(best.gain)..". Switch twice to confirm.") or
  "No clear switch. Select an option to see why."
 table.insert(rows,1,{q=active,ctx=ctx,reason="Current order",total=ctx.stay,room=left-ctx.stay})
 return rows,msg
end

local function restart(self,s)
 s.comparison=nil;s.coach=nil;s.coachMute=nil
 self:BeginCoachTrip(s)
 self:CoachTick(s,true)
 if self.RefreshFarmTracker then self:RefreshFarmTracker() end
end

function ns:ApplyYieldSwitch(row)
 local stale="Comparison changed. Refresh and review again."
 if not row or not row.eligible or GetTime()-row.ctx.at>30 then return false,stale end
 if self.farmSession and self.farmSession.breakActive or (self.FarmBreakReason and self:FarmBreakReason()) then
  return false,"Return from AFK or revive before switching routes."
 end
 local rows=self:YieldSwitchRows()
 local b
 for _,v in ipairs(rows) do if v.q.key==row.q.key then b=v;break end end
 if not b or not b.eligible or b.name~=row.name or b.def~=row.def or b.entry~=row.entry or
    not row.forecast or b.forecast.trip~=row.forecast.trip or b.forecast.farm~=row.forecast.farm or
    b.basis~=row.basis or b.q.eta~=row.q.eta or math.abs(b.travel-row.travel)>5 or
    (b.basis~="Direct" and (b.fare~=row.fare or b.travel~=row.travel)) then return false,stale end
 local a,c=row.ctx,b.ctx
 for _,field in ipairs({"s","r","serial","idx","stops","revision","plan","items","minutes","speed",
  "cost","last","clock","origin","stay","map","results","head","buffer","revisionSamples"}) do if a[field]~=c[field] then return false,stale end end
 local prior=self.CoachSnapshot(c.r)
 local target=self.CoachSnapshot({mapID=b.q.map,stops=b.def.stops,kind=b.def.kind,npc=b.def.npc,
  node=b.def.node,label=b.def.label,respawn=b.def.respawn,saved=b.name,idx=b.entry,
  coachPlan=b.def.coachPlan,coachSource=b.def.coachSource})
 if not prior or not target then return false,stale end
 for i,pt in ipairs(c.r.stops) do prior.stops[i].avoidUntil=pt.avoidUntil end
 if not self:RestoreFarmRoute(target) then return false,"Cannot open this saved circuit." end
 local r=self.route
 c.s.yieldUndo={route=r,serial=r.lapSerial,stops=r.stops,idx=r.idx,prior=prior,at=GetTime(),plan=c.plan}
 self:StartSwitchResult(c.s,b)
 restart(self,c.s)
 return true,"Switched. Undo is available for 60 seconds before the next route change."
end
function ns:UndoYieldSwitch()
 local s,r=self.farmSession,self.route
 local u=s and s.yieldUndo
 if not u or u.route~=r or u.serial~=r.lapSerial or r.stops~=u.stops or r.idx~=u.idx or
    self.routeEditing or self.lapClock or GetTime()-u.at>60 or u.plan~=self:FarmProfile().coach.key then
  return false,"No recent switch to undo. Stop any active timer first."
 end
 if not self:RestoreFarmRoute(u.prior) then return false,"Could not restore the previous route." end
 for i,pt in ipairs(u.prior.stops) do self.route.stops[i].avoidUntil=pt.avoidUntil end
 self:UndoSwitchResult(s,u)
 s.yieldUndo=nil
 restart(self,s)
 return true,"Previous route and waypoint restored. Session progress kept."
end

local function preview(row)
 local q=row.q
 local pts=q.key:match("^%d+/%d+/(%d+)$")
 local first=q.active and row.ctx.idx or row.entry or 1
 local out={sweep=true,selected=1}
 for i=0,math.min(4,q.stops-1) do
  local j=((first-1+i)%q.stops)*12+1
  out[i+1]={x=tonumber(pts:sub(j,j+5))/1e5,y=tonumber(pts:sub(j+6,j+11))/1e5}
 end
 return out
end
local function describe(ui,row)
 local a,q=row.ctx,row.q
 local lines
 if q.active then
  lines={"Stay   ~"..duration(a.stay),"Budget   "..duration(a.left),
   "No approach time for staying.","Minimum gain   "..duration(a.minimum),
   "Test gain excludes one lap","at a time from each history.",
   "Only exact saved orders can load.","/fgs route save <name>"}
 else
  local trip=row.travel and (row.basis.."   "..duration(row.travel)) or "No trip estimate"
  local cost=row.basis=="Direct" and "Approach budget" or "Fare"
  local f=row.forecast
  if f then
   trip=trip..(f.enabled and f.trip>0 and ("  +"..duration(f.trip)) or "")
  end
  local farm=q.eta and ("Farming   ~"..duration(q.eta)) or "Check Yield for drop coverage."
  if f and f.enabled and f.farm>0 then farm=farm.."  +"..duration(f.farm) end
  lines={row.reason,trip,
   row.fare and fmt("%s   %.3fg",cost,row.fare/10000) or "Fare unknown",
   farm,
   row.gain and ((row.gain>=0 and "Save   " or "Slower by   ")..duration(math.abs(row.gain))) or "No time comparison",
   row.room and ((row.room>=0 and "Spare   " or "Over by   ")..duration(math.abs(row.room))) or "No budget comparison",
   row.safe and ((row.safe>0 and "Test gain   " or "Test loss   ")..duration(math.abs(row.safe))) or "Time estimate unavailable",
   not row.def and "Save this order before switching." or
    not row.travel and ("/fgs coach trip "..q.map.." MINUTES") or
    f and f.added>0 and ("Buffer included   +"..duration(f.added)) or
    f and not f.enabled and "Buffers disabled." or "Fares shown separately."}
 end
 local pins=preview(row)
 ui:detail(row.label,fmt("%d laps   /   Entry %.1f, %.1f",q.n,pins[1].x*100,pins[1].y*100),lines,q.map,pins)
end
function ns:DrawYieldSwitch(ui,v)
 local rows,msg=self:YieldSwitchRows()
 v.switchContext=rows[1] and rows[1].ctx
 if #rows==0 then
  ui:empty(msg)
  return ui:detail("Stay or switch","Comparison unavailable",{"Set Coach targets and start","a session on a timed circuit.",
   "Use the same speed setting.","Each order needs 3 laps and","3 minutes of observations.",
   "Each needed item must drop","on at least two laps.","Use Yield to check your history."})
 end
 for _,row in ipairs(rows) do
  local q=row.q
  row.label=q.active and "Stay on current circuit" or row.name or q.label
  row.metric=row.total and duration(row.total) or "Unknown"
  row.sub=fmt("%s   /   %s   /   %d stops",row.reason,self.GetMapName(q.map),q.stops)
  if row.forecast and row.forecast.added>0 then row.sub=row.sub.."   /   +"..duration(row.forecast.added).." buffer" end
  row.rowAction=row.eligible and "Switch" or "View"
 end
 local pending,untilTime
 local function show(row)describe(ui,row)end
 local function click(row)
  if not row.eligible then pending=nil;return show(row) end
  if pending~=row or GetTime()>untilTime then
   pending,untilTime=row,GetTime()+8
   return ui:message(self.lapClock and "Switch again to end the partial lap and change routes. Session continues." or
    "Switch again within 8 seconds to change routes. Session progress stays.")
  end
  pending=nil
  local _,note=self:ApplyYieldSwitch(row)
  v:refresh();ui:message(note)
 end
 ui:list(rows,msg,"View",click,show,nil,function()pending=nil end)
end
function ns:TickYieldSwitch(ui,v)
 local a=v.switchContext
 if not a then return end
 local s,r,p=self.farmSession,self.route,self:FarmProfile()
 if a.revisionSamples~=self.sampleRevision or a.buffer~=p.switchBuffer or a.results~=p.results or a.head~=p.results[1] or not s or not r or a.r~=r or a.s~=s or a.serial~=r.lapSerial or a.stops~=r.stops or a.idx~=r.idx or
    not self.db.settings.record or a.items~=p.coach.items or a.plan~=p.coach.key or
    a.speed~=self.FarmSpeed(p) or a.last~=self.lastTimedLap or a.clock~=self.lapClock then
  v:refresh();return
 end
 if s.lootRevision~=a.revision or GetTime()-a.at>30 then
  ui:message("Snapshot expired or loot changed. Refresh before switching.")
 end
end
