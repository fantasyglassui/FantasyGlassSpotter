-- A tracked run fixes zone assignments, never movement or an estimated yield.
-- Progress comes from the same session + carried personal counts as Coach.
local _,ns=...
local fmt=string.format
local function name(map)
 return ns.GetMapName(map) or ("Map "..map)
end
local function goal(c,id)
 for _,q in ipairs(c.items) do if q.id==id then return q.qty end end
end
local function first(c,s,run)
 for i,leg in ipairs(run.legs) do
  for _,id in ipairs(leg.ids) do
   if ns.CoachHave(s,id)<goal(c,id) then return i end
  end
 end
 return #run.legs+1
end

-- Validate checkpoints in two passes. Login must not force-load the Data addon.
-- Only map and item IDs survive the copy. Validate against v36 on explicit resume.
local function mapped(self,mode,map,id)
 if mode=="Gather" then
  for label,maps in pairs(self.foreverNodes) do
   local d=self.nodes[label]
   if d and d[3]==id and maps[map] and #maps[map]>=2 then return true end
  end
 else
  local data=mode=="Skin" and self.foreverSkinning or self.foreverLoot
  for npc in pairs(data[id] or {}) do
   local points=(self.foreverSpawns[npc] or {})[map]
   if points and #points>=2 then return true end
  end
 end
end
local function array(a)
 if type(a)~="table" then return false end
 local count=0
 for k in pairs(a) do
  if type(k)~="number" or k<1 or k>5 or k%1~=0 then return false end
  count=count+1
 end
 return count>0 and #a==count
end
function ns:CopyCoachRun(c,run,have,live)
 if type(run)~="table" or type(run.digest)~="string" or #run.digest~=64
  or run.digest:find("[^0-9a-f]") or not array(run.legs) then return end
 if live and (not self:FieldReady() or self.fieldIndex.digest~=run.digest) then return end
 local maps,seen={},{}
 local out={digest=run.digest,legs={}}
 for i,leg in ipairs(run.legs) do
  if type(leg)~="table" or not self.ValidID(leg.map) or maps[leg.map] or not array(leg.ids) then return end
  maps[leg.map]=true
  local row={map=leg.map,ids={}}
  for j,id in ipairs(leg.ids) do
   if not self.ValidID(id) or seen[id] or not goal(c,id) then return end
   if live and not mapped(self,c.mode,leg.map,id) then return end
   row.ids[j]=id;seen[id]=true
  end
  out.legs[i]=row
 end
 for _,q in ipairs(c.items) do
  if not seen[q.id] and (have[q.id] or 0)<q.qty then return end
 end
 return out
end

function ns:TrackCoachRun(preview)
 local c,s=self:FarmProfile().coach,self.farmSession
 if not s or s.closed then return false,"Start a session before tracking zones." end
 if s.zoneRun then return false,"Already tracking. Untrack first to change the order." end
 if not self.db.settings.record then return false,"Enable recording to track a run." end
 local steps,msg=self:CoachZones()
 if #steps==0 then return false,msg end
 if preview then
  local changed=#preview~=#steps
  for i,r in ipairs(steps) do
   local p=preview[i]
   if not p or p.key~=r.key or table.concat(p.ids,",")~=table.concat(r.ids,",") then changed=true;break end
  end
  if changed then return false,"The zone plan changed. Refresh and review it first." end
 end
 local have={}
 for _,q in ipairs(c.items) do have[q.id]=self.CoachHave(s,q.id) end
 local run=self:CopyCoachRun(c,{digest=self.fieldIndex.digest,legs=steps},have,true)
 if not run then return false,"Could not verify this checklist. Refresh Zones." end
 s.zoneRun=run;s.zoneStep=1
 return true,"Tracking "..name(run.legs[1].map)..". Next farm opens Compare."
end
function ns:UntrackCoachRun()
 local s=self.farmSession
 if not s or not s.zoneRun then return false,"No tracked run." end
 s.zoneRun=nil;s.zoneStep=nil;s.zoneUndo=nil;s.coachReturns=nil
 return true,"Zone tracking stopped. Your plan, route and session continue."
end

local function unavailable(self,c,s)
 if not self.db.settings.record or not self.db.settings.bundled or not self:FieldReady()
  or self.fieldIndex.digest~=s.zoneRun.digest then return "Tracking paused. Check recording and Data." end
 if self.CoachElapsed(s)>=c.minutes*60 then return "Time budget reached." end
end
function ns:CoachRunTick(c,s,t)
 local run=s.zoneRun
 if not run or unavailable(self,c,s) then return end
 local at=first(c,s,run)
 if at==s.zoneStep then return end
 s.zoneStep=at
 -- A completed leg supersedes a previous suggestion to divide time there.
 if s.coach then s.coach.split=nil;s.coach.nextCheck=t+300 end
 if t<(s.coachMute or 0) then return end
 local nextLeg=run.legs[at]
 if nextLeg then
  self:Print("Coach   Zone targets met. Next farm   "..name(nextLeg.map)..". Review with /fgs coach next.")
 else
  self:Print("Coach   All zone targets met. Your session is still running.")
 end
end
function ns:CoachRunHint(c,s)
 local run=s.zoneRun
 if not run then return end
 local at=first(c,s,run)
 local leg=run.legs[at]
 if not leg then return "All zones complete" end
 if unavailable(self,c,s) then return "Tracking paused" end
 local r=self.route
 local i=r and r.fallbackZone
 local working=i and run.legs[i]
 if working and r.mapID==working.map and r.coachPlan==c.key and not r.paused then
  for _,id in ipairs(working.ids) do
   if self.CoachHave(s,id)<goal(c,id) then return fmt("Farming %d/%d   %s",i,#run.legs,name(working.map)) end
  end
 end
 return fmt("Zone %d/%d   %s",at,#run.legs,name(leg.map))
end

-- Render at most five rows. Never run Compare or search for routes on loot.
function ns:CoachRunRows()
 local c,s=self:FarmProfile().coach,self.farmSession
 if not s or not s.zoneRun then return {},"Choose Track run in Coach > Zones." end
 local run=s.zoneRun
 local at=first(c,s,run)
 local blocked=unavailable(self,c,s)
 local rows={}
 for i,leg in ipairs(run.legs) do
  local detail,parts={},{}
  local done=0
  for _,id in ipairs(leg.ids) do
   local need=goal(c,id)
   local have=self.CoachHave(s,id)
   if have>=need then done=done+1 end
   parts[#parts+1]=fmt("%d  %d/%d",id,have,need)
   detail[#detail+1]=fmt("%d left   %s",math.max(0,need-have),self:ItemName(id) or id)
  end
  local complete=done==#leg.ids
  local status=complete and "Done" or blocked and "Paused" or i==at and "Up next" or "Later"
  detail[#detail+1]=complete and "Targets collected." or "View checks routes and travel."
  rows[i]={label=fmt("%d. %s",i,name(leg.map)),map=leg.map,index=i,metric=status,
   sub=table.concat(parts,"   /   "),info=detail,done=complete,ids=leg.ids}
 end
 local msg=blocked or (at>#run.legs and "All zone targets met. Stop session when ready." or
  fmt("Tracking %d/%d   /   %s   /   %s left",at,#rows,name(run.legs[at].map),self.FormatDuration(c.minutes*60-self.CoachElapsed(s))))
 return rows,msg,at
end

-- Resolve only the outstanding items in a leg against the current Compare
-- results. A route from an earlier preview may no longer contain them.
function ns:CoachRunChoice(rows,index)
 local c,s=self:FarmProfile().coach,self.farmSession
 if not s or not s.zoneRun then return nil,"Track a run in Coach > Zones first." end
 local blocked=unavailable(self,c,s)
 if blocked then return nil,blocked end
 local leg=s.zoneRun.legs[index or first(c,s,s.zoneRun)]
 if not leg then return nil,"All zone targets met." end
 local wanted,count={},0
 for _,id in ipairs(leg.ids) do
  if self.CoachHave(s,id)<goal(c,id) then wanted[id]=true;count=count+1 end
 end
 if count==0 then return nil,"Already collected. Use Next farm for the next unfinished zone." end
 local left=c.minutes*60-self.CoachElapsed(s)
 local unknown
 for i,r in ipairs(rows) do
  if r.map==leg.map then
   local seen,matched={},0
   local function add(id)
    if wanted[id] and not seen[id] then seen[id]=true;matched=matched+1 end
   end
   for _,label in ipairs(r.nodes or {}) do
    local d=self.nodes[label]
    if d then add(d[3]) end
   end
   for _,q in ipairs(r.details or {}) do if q.units>0 then add(q.item) end end
   if matched==count then
    if r.travel and r.travel<left then return i,"Review this farm. Switch still needs two clicks." end
    if not r.travel then unknown=unknown or i end
   end
  end
 end
 if unknown then return unknown,"Travel unknown. Set Trip before deciding whether to switch." end
 return nil,"No matching farm within budget. Check Trip or revise the run."
end
