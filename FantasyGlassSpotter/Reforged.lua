-- Shared read model for the three farming pages and the existing route bar.
-- No timers, world queries or waypoint changes on module load.
local _,ns=...
local fmt=string.format
function ns.RunTime(seconds)
 if not seconds then return "--" end
 local t=math.max(0,math.floor(seconds+.5))
 if t>=3600 then return fmt("%dh %02dm",math.floor(t/3600),math.floor(t/60)%60) end
 return fmt("%d:%02d",math.floor(t/60),t%60)
end

function ns:RunTargets(s)
 local p=self:FarmProfile()
 local c=p.coach
 local rows,done={},0
 local function add(id,qty,have)
  rows[#rows+1]={id=id,qty=qty,have=have}
  if have>=qty then done=done+1 end
 end
 local left
 if c.key then
  local checkpoint=not s and c.checkpoint
  for _,v in ipairs(c.items) do
   add(v.id,v.qty,checkpoint and checkpoint.have[v.id] or self.CoachHave(s,v.id))
  end
  left=math.max(0,c.minutes*60-(checkpoint and checkpoint.elapsed or self.CoachElapsed(s)))
 elseif p.goal then
  add(p.goal,p.count,s and s.loot[p.goal] or 0)
 end
 return rows,done,left
end

-- Twelve fixed buckets, updated only after a confirmed, deduplicated personal
-- loot event. Units need no extra price lookup and include unpriced drops.
function ns:RunLoot(s,qty,id)
 if not self.db.settings.record then s.skipLootDetails=true;return end
 if not s.start then return end
 local minute=math.floor(math.max(0,GetTime()-s.start)/60)
 local index=minute%12+1
 local bins=s.unitMinutes
 if not bins then bins={};s.unitMinutes=bins end
 local cell=bins[index]
 if not cell or cell.minute~=minute then cell={minute=minute,n=0};bins[index]=cell end
 cell.n=cell.n+qty
 -- Only keep quantities for the last twelve minutes. Price at review or
 -- close, never on the chat event. An overflow omits the value series.
 if cell.overflow then return end
 if not cell.units then cell.units={};cell.kinds=0 end
 if not id or (not cell.units[id] and cell.kinds>=64) then
  cell.overflow=true;cell.units=nil;return
 end
 if not cell.units[id] then cell.kinds=cell.kinds+1 end
 cell.units[id]=(cell.units[id] or 0)+qty
end
function ns:RunChart(s)
 local last=math.floor(math.max(0,GetTime()-s.start)/60)
 local out={}
 for minute=math.max(0,last-11),last do
  local cell=s.unitMinutes and s.unitMinutes[minute%12+1]
  out[#out+1]=cell and cell.minute==minute and cell.n or 0
 end
 return out
end

-- Optional detail on the existing character run. Malformed extensions never
-- invalidate the underlying run or any of its pricing and source evidence.
function ns:ReadRunDetail(d,run)
 if type(d)~="table" or type(d.goals)~="table" or type(d.chart)~="table" or
    #d.goals>5 or #d.chart>12 or not (type(d.net)=="number" and d.net>=0 and d.net<=1e28)
    or not self.FarmUInt(d.missing,1e12) then return end
 local out={goals={},chart={},net=d.net,missing=d.missing}
 if type(d.label)=="string" and #d.label<=180 and not d.label:find("[%c|]") then out.label=d.label end
 for i=1,#d.goals do
  local g=d.goals[i]
  if type(g)~="table" or not self.ValidID(g.id) or not self.FarmUInt(g.qty,1e6) or g.qty==0
   or not self.FarmUInt(g.have,1e12) then return end
  out.goals[i]={id=g.id,qty=g.qty,have=g.have}
 end
 for i=1,#d.chart do
  if not self.FarmUInt(d.chart[i],1e12) then return end
  out.chart[i]=d.chart[i]
 end
 local t=d.plan
 if #out.goals==1 and type(t)=="table" and self.ValidID(t.map) and self.FarmUInt(t.minutes,180) and t.minutes>=5 then
  if t.kind=="Gather" and type(t.node)=="string" and #t.node>0 and #t.node<=160 and not t.node:find("[|%c]") then
   out.plan={kind=t.kind,map=t.map,node=t.node,minutes=t.minutes}
  elseif (t.kind=="Loot" or t.kind=="Skin") and self.ValidID(t.npc) then
   out.plan={kind=t.kind,map=t.map,npc=t.npc,minutes=t.minutes}
  end
 end
 if run and self.ReadReviewLedger and d.sales then
  out.sales=self:ReadReviewLedger(d.sales,run,out)
 end
 return out
end
function ns:SaveRunDetail(s,q,ledger)
 if not self.db.settings.record then return end
 local c,r=self:FarmProfile().coach,self.route
 local plan
 if c.key and r and r.coachPlan==c.key and type(r.coachSource)=="string" and not s.skipLootDetails then
  local key=r.coachSource
  if (c.mode=="Gather" and key:sub(1,1)=="g") or (c.mode~="Gather" and key:match("^m%d+$")) then
   plan={kind=c.mode,map=r.mapID,minutes=c.minutes,node=key:sub(2),npc=tonumber(key:sub(2))}
  end
 end
 local out=self:ReadRunDetail({plan=plan,label=self.route and self.route.label,goals=self:RunTargets(s),
  net=q.auctionNetEstimate,missing=q.unknown,chart=self:RunChart(s)})
 if out and ledger then out.sales=self:FreezeReviewLedger(s,q,ledger,out) end
 return out
end

-- Match the existing plan parser, including its source and quantity checks.
-- Resolve names only on an explicit submission, never in the update loop.
function ns:SetRunPlan(raw,minutes,mode)
 if type(raw)~="string" or #raw>200 or raw:find("[%c]") then return false,"Use item names, IDs or one item link." end
 if raw:find("|",1,true) or raw:match("^%s*item:") then
  local ref,amount=raw:match("^%s*(.-)%s*[xX*]%s*(%d+)%s*$")
  local id=self.FarmLinkID(ref or raw)
  if not id then return false,"Paste one complete item link or use plain IDs." end
  raw=tostring(id).."x"..(amount or "1")
 end
 local ids={}
 for token in (raw..","):gmatch("([^,]*),") do
  if #ids==5 then return false,"Choose up to five items." end
  local name,count=token:match("^%s*(.-)%s*[xX*]%s*(%d+)%s*$")
  name=name or token:match("^%s*(.-)%s*$")
  if name=="" then return false,"Enter an item name or ID, with an optional amount." end
  local id=tonumber(name)
  if not id and mode=="Gather" and self:EnsureData() then
   for node in pairs(self.foreverNodes or {}) do
    local info=self.nodes[node]
    if info and info[3] and (node:lower()==name:lower() or
     (self:ItemName(info[3]) or ""):lower()==name:lower()) then
     if id and id~=info[3] then return false,"Several items match. Use the item ID." end
     id=info[3]
    end
   end
  elseif not id then id=self:ResolveFarmItem(name,mode=="Skin") end
  if not self.ValidID(id) then return false,"No unique match for "..name..". Try an item ID." end
  ids[#ids+1]=id.."x"..(count or "1")
 end
 return self:CoachPlan(table.concat(ids,","),minutes,mode)
end

local function advice(key,title,note,button,action,row)
 return {key=key,title=title,note=note,button=button,action=action,row=row}
end
local clock=ns.RunTime
-- Higher priority conditions are deliberately cheap. Never send suggestions
-- to chat. Reuse the exact Decide ranking, including filtered forecast buffers.
function ns:FieldAdvice(goals,done,left,destination)
 local s,r,p=self.farmSession,self.route,self:FarmProfile()
 local c=p.coach
 if s and #goals>0 and done==#goals then
  return advice("done","Targets reached","All planned quantities are in. Review this session before stopping.","Review run","Review")
 end
 if not s and c.checkpoint then
  if r and c.checkpoint.route then
   return advice("checkpoint","A run is saved","Save or stop this route before restoring the previous circuit and targets.","Manage routes","Routes")
  end
  return advice("checkpoint","Continue your run","Restore your targets and remaining time. Gold totals start fresh.","Resume run","continue")
 end
 if r and r.paused then
  return advice("paused","Route paused",s and "Guidance is paused. Your session clock keeps running." or "Resume guidance at the current stop.","Resume route","resume")
 end
 if self.routeEditing then
  return advice("editing","Editing the circuit","Finish moving stops on the world map before comparing routes.","Route controls","menu")
 end
 if s and (s.breakActive or self:FarmBreakReason()) then
  return advice("break","Timing interrupted","AFK or death can affect samples. Your time budget continues.","View samples","samples")
 end
 if r and (r.offMap or (s and s.coachTrip) or (destination and not destination.x) or (not destination and self.PlayerMapPos()~=r.mapID)) then
  return advice("travel","Head to "..self.GetMapName(r.mapID),"Reach the entry pin before timing a lap or comparing circuits.","Travel details","travel")
 end
 if s and left and left<=math.max(60,c.minutes*6) then
  if left<=0 then return advice("expired","Time is up","Review your totals or extend the time limit in Plan.","Review run","Review") end
  return advice("deadline","Finish this stretch",clock(left).." left. Check the remaining quantities before taking a detour.","Check targets","Plan")
 end
 if not r then
  if self.db.farmResume then
   return advice("restore","Pick up at your last stop","Restore the saved order and waypoint without resetting progress.","Resume route","resume")
  end
  return advice("plan",c.key and "Choose a source" or "Choose what to farm",
   c.key and "Compare sources for your remaining items or load a saved circuit in Plan." or "Set material targets, browse gathering spots or load a saved circuit.",
   c.key and "Find sources" or "Plan a run",c.key and "Coach" or "Plan")
 end
 if not s then return advice("start","Ready to farm","Start a session to count personal loot, kills and estimated value.","Start session","start") end
 if r.stalled then return advice("stalled","Rejoin the circuit","No recent progress. Rejoin at the closest stop. Partial lap timing will end.","Rejoin route","rejoin") end
 if not self.db.settings.record then
  return advice("off","Recording is off","Personal loot still counts. Enable recording for lap history and comparisons.","Recording settings","settings")
 end
 if not c.key then
  return advice("goals",p.goal and "Tracking your item goal" or "Set a shopping list","Choose up to five materials and a time limit to compare circuits.","Set targets","Plan")
 end
 if self.farmLoop or (r.terrainStatus=="pending" and self.farmLeg) then
  return advice("terrain","Finding the next leg","Keep following the route while the terrain calculation finishes.","Route details","Routes")
 end
 local now=GetTime()
 if now<(s.coachMute or 0) or now<(s.fieldQuiet or 0) then
  return advice("quiet","Stay on this circuit","Switch suggestions are muted. You can still compare routes in Plan.","Compare routes","compare")
 end
 local cache=s.fieldComparison
 -- Bound expensive route/history work even if loot arrives on every tick.
 -- Reject obsolete rows immediately. Only explicit comparisons bypass the cap.
 local valid=cache and cache.route==r and cache.serial==r.lapSerial and cache.idx==r.idx and cache.stops==r.stops
  and cache.items==c.items and cache.minutes==c.minutes and cache.loot==s.lootRevision
  and cache.samples==self.sampleRevision and cache.buffer==p.switchBuffer and cache.head==p.results[1]
  and cache.last==self.lastTimedLap and cache.speed==self.FarmSpeed(p) and cache.cost==p.cost
  and cache.clock==self.lapClock and now-cache.at<15
 if not valid and (not cache or now-cache.at>=5) then
  local rows={}
  if next(p.lapHistory) then rows=self:YieldSwitchRows() end
  cache={route=r,serial=r.lapSerial,idx=r.idx,stops=r.stops,items=c.items,minutes=c.minutes,
   loot=s.lootRevision,samples=self.sampleRevision,buffer=p.switchBuffer,head=p.results[1],
   last=self.lastTimedLap,speed=self.FarmSpeed(p),cost=p.cost,clock=self.lapClock,at=now,
   stay=rows[1],other=rows[2]}
  s.fieldComparison=cache
  valid=true
 end
 local best=valid and cache.other
 if best and best.eligible and best.total<=left and self.db.savedRoutes[best.name]==best.def then
  local f=best.forecast
  return advice("switch","Consider "..best.name,
   fmt("Finish in ~%s including travel%s. Save ~%s based on %d timed laps.",clock(best.total),
    f.added>0 and (" and a "..clock(f.added).." buffer") or "",clock(best.gain),best.q.n),
   "Compare routes","compare",best)
 end
 if not valid and p.lapHistory and next(p.lapHistory) then
  return advice("updating","Follow the next pin","Your progress changed. Compare again for a fresh estimate.","Compare routes","compare")
 end
 if valid and cache.stay then
  return advice("stay","Stay on this circuit","Estimated finish in "..clock(cache.stay.total)..". "..(best and "No clear gain from a switch." or "Time another saved circuit to compare."),"Compare routes","compare")
 end
 if #r.stops>=2 and not self.lapClock and self.db.settings.routeAutoAdvance then
  return advice("learn","Time a full lap","Compare after three timed laps per route with enough drops for each target.","Time a lap","time")
 end
 return advice("steady","Follow the next pin",self.lapClock and "Timing this circuit. Finish full laps for a reliable comparison." or
  "A comparison needs two or more stops and automatic advancement.","Lap details","laps")
end
