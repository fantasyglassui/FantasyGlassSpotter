-- DEV02. Personal evidence stays on this character. Never restore session
-- revenue, kill counts, elapsed wall time or the previous trend window.
local _,ns=...
local L=ns.L
local fmt=string.format
local function bounded(v,max) return type(v)=="number" and v>=0 and v<=max end
local function text(v,len) return type(v)=="string" and #v>0 and #v<=len and not v:find("[|%c]") end
local function now() return math.floor(time()) end
local function validTag(plan,source)
 return text(plan,80) and (plan:match("^Loot/[%d,]+$") or plan:match("^Skin/[%d,]+$") or plan:match("^Gather/[%d,]+$"))
  and text(source,165) and (source:match("^m[%d,]+$") or source:match("^g.+$") or source:match("^l%d+,%d+$"))
end
function ns.CopyCoachTags(from,to)
 if validTag(from.coachPlan,from.coachSource) then
  to.coachPlan,to.coachSource=from.coachPlan,from.coachSource
 end
 return to
end
local function amounts(t)
 if type(t)~="table" then return end
 local out,count,total={},0,0
 for id,v in pairs(t) do
  count=count+1
  if count>5 or not ns.ValidID(id) or not ns.FarmUInt(v,1e12) then return end
  out[id]=v;total=total+v
 end
 return out,total
end
local function tripKey(origin,dest,source,mounted,bonus)
 return origin.."/"..dest.."/"..(mounted and (bonus and bonus~=60 and "r"..bonus.."/" or "r/") or "w/")..source
end
local function manualKey(origin,dest) return origin.."/"..dest end
function ns:CleanCoachPlanning(c,old)
 c.trips={};c.fares={}
 local stamp=now()
 for k,r in pairs(c.records) do
  local original=old.records[k]
  local counts,total=amounts(original.counts)
  if counts and total<=r.units and bounded(original.timed,r.seconds) and original.timed>=60 then
   r.counts,r.timed=counts,original.timed
  end
 end
 for _,manual in ipairs({true,false}) do
  local tbl=manual and old.fares or old.trips
  local n=0
  for k,t in pairs(type(tbl)=="table" and tbl or {}) do
   if type(t)=="table" and self.ValidID(t.origin) and self.ValidID(t.dest) and t.origin~=t.dest and
     self.FarmUInt(t.at,stamp) and stamp-t.at<=2592000 then
    local r={origin=t.origin,dest=t.dest,at=t.at}
    if manual and k==manualKey(t.origin,t.dest) and self.FarmUInt(t.cost,1e9) and self.FarmUInt(t.seconds,10800) and t.seconds>0 then
     r.cost,r.seconds=t.cost,t.seconds;c.fares[k]=r;n=n+1
    elseif not manual and text(t.source,165) and (t.bonus==nil or (self.FarmUInt(t.bonus,200) and (t.bonus>0)==(t.mounted==true)))
      and k==tripKey(t.origin,t.dest,t.source,t.mounted==true,t.bonus) and type(t.times)=="table" then
     r.bonus=t.bonus or (t.mounted==true and 60 or 0)
     r.source,r.mounted,r.times=t.source,t.mounted==true,{}
     for i=1,7 do
      local sec=t.times[i]
      if self.FarmUInt(sec,1800) and sec>=5 then r.times[#r.times+1]=sec end
     end
     if #r.times>0 then c.trips[k]=r;n=n+1 end
    end
   end
   if n>=(manual and 32 or 64) then break end
  end
 end
 local q=old.checkpoint
 if type(q)~="table" or not c.key or q.plan~=c.key or not self.FarmUInt(q.at,stamp) or stamp-q.at>86400 or
   not bounded(q.elapsed,c.minutes*60) or q.elapsed>=c.minutes*60 then return end
 local saved=amounts(q.have)
 if not saved then return end
 local cp={plan=c.key,elapsed=q.elapsed,at=q.at,have={}}
 local incomplete=false
 for _,entry in ipairs(c.items) do
  local id=entry.id
  if not saved[id] then return end
  cp.have[id]=saved[id]
  if saved[id]<entry.qty then incomplete=true end
 end
 if not incomplete then return end
 local route=self.CoachSnapshot(q.route)
 if route and route.coachPlan==c.key then
  if not text(route.saved,80) then route.saved=nil end
  local valid=true
  if type(route.node)=="table" then
   for _,name in ipairs(route.node) do if not text(name,160) then valid=false;break end end
  elseif route.node and not text(route.node,160) then valid=false end
  if valid then cp.route=route end
 end
 if self.CopyCoachRun then cp.zones=self:CopyCoachRun(c,q.zones,cp.have,false) end
 c.checkpoint=cp
end
function ns.CoachHave(s,id)
 if not s then return 0 end
 return (s.loot[id] or 0)+(s.coachCarry and s.coachCarry[id] or 0)
end
function ns.CoachElapsed(s)
 return s and math.max(0,GetTime()-s.start)+(s.coachElapsed or 0) or 0
end
function ns:CoachCheckpoint(s)
 if not s or s.closed or not self.db.settings.record or not self.db.settings.bundled then return end
 local c=self:FarmProfile().coach
 if not c.key then return end
 local q={plan=c.key,at=now(),have={},elapsed=self.CoachElapsed(s)}
 if q.elapsed>=c.minutes*60 then return end
 local incomplete=false
 for _,entry in ipairs(c.items) do
  q.have[entry.id]=self.CoachHave(s,entry.id)
  if q.have[entry.id]<entry.qty then incomplete=true end
 end
 if not incomplete then return end
 if self.route and not self.route.paused and not self.routeEditing then
  if self.route.coachPlan==c.key then q.route=self.CoachSnapshot(self.route)
  elseif s.coach and s.coach.route==self.route then
   q.route=self.CoachSnapshot(self.route)
   if q.route then q.route.coachPlan,q.route.coachSource=c.key,s.coach.source end
  end
 end
 if s.zoneRun and self.CopyCoachRun then
  q.zones=self:CopyCoachRun(c,s.zoneRun,q.have,true)
  -- Resume a tracked route only if the current checklist still needs its
  -- zone. Never change the independent manual route checkpoint here.
  if q.zones and q.route then
   local remaining=false
   for _,leg in ipairs(q.zones.legs) do
    if leg.map==q.route.mapID then
     for _,id in ipairs(leg.ids) do
      for _,g in ipairs(c.items) do
       if g.id==id and q.have[id]<g.qty then remaining=true end
      end
     end
     break
    end
   end
   if not remaining then q.route=nil end
  end
 end
 c.checkpoint=q
end
function ns:CoachResume()
 local c=self:FarmProfile().coach
 local q=c.checkpoint
 if self.farmSession then return false,L["A session is already running."] end
 if not q or q.plan~=c.key or now()-q.at>86400 then return false,L["No recent Coach run to resume."] end
 if not self.db.settings.record or not self.db.settings.bundled or not self:EnsureData() or not self:FieldReady() then
  return false,L["Enable recording and the matching Data addon first."]
 end
 if self.route and q.route then return false,L["Save or stop your active route before resuming the run."] end
 if q.route and not self:RestoreFarmRoute(q.route) then return false,L["Could not restore the route."] end
 self:FarmCommand("start")
 local s=self.farmSession
 if not s then return false,L["The session could not start."] end
 s.coachCarry,s.coachElapsed=q.have,q.elapsed
 if q.zones and self.CopyCoachRun then
  s.zoneRun=self:CopyCoachRun(c,q.zones,q.have,true)
  if s.zoneRun then
   local _,_,at=self:CoachRunRows()
   s.zoneStep=at
  end
 end
 c.checkpoint=nil
 self:RefreshFarmTracker()
 if s.zoneRun then return true,"Resumed targets, time and zone checklist. Review with /fgs coach next." end
 if q.zones then return true,"Resumed targets and time. Refresh Zones to replace the outdated checklist." end
 return true,"Resumed targets and budget. This session has fresh loot and gold totals."
end

-- Manual values are directional door-to-farm estimates. A manual value
-- supersedes measured samples until cleared, without deleting them.
function ns:SetCoachTrip(dest,minutes,cost,expectedOrigin)
 local origin=self.PlayerMapPos()
 dest,minutes,cost=tonumber(dest),tonumber(minutes),tonumber(cost or 0)
 if not self.ValidID(origin) or (expectedOrigin and expectedOrigin~=origin) or not self.ValidID(dest) or origin==dest then
  return false,L["Choose a different destination from your current zone."]
 end
 if not bounded(minutes,180) or (minutes>0 and minutes<1/60) or not self.FarmUInt(cost,1e9) then
  return false,L["Enter 0 to 180 minutes and a whole copper cost."]
 end
 local c=self:FarmProfile().coach
 local k=manualKey(origin,dest)
 if minutes==0 then c.fares[k]=nil;return true,L["Manual estimate cleared. Measured trips retained."] end
 self.FarmKeep(c.fares,k,32)
 c.fares[k]={origin=origin,dest=dest,seconds=math.floor(minutes*60+.5),cost=cost,at=now()}
 return true,string.format(L["Trip saved from %s to %s."],self.GetMapName(origin),self.GetMapName(dest))
end
function ns:CoachTripEstimate(origin,r)
 if not self.ValidID(origin) or origin==r.map then return end
 local p=self:FarmProfile()
 local c=p.coach
 local m=c.fares[manualKey(origin,r.map)]
 if m and now()-m.at<=2592000 then return m.seconds,m.cost,"Entered" end
 if not self.db.settings.record then return nil,nil,"Unknown" end
 local t=c.trips[tripKey(origin,r.map,r.source,p.mounted,self.FarmBonus(p))]
 if not t or now()-t.at>2592000 then return nil,nil,"Unknown" end
 local a={}
 for i,v in ipairs(t.times) do a[i]=v end
 local n=#a
 if n<3 then return nil,nil,fmt(L["%d/3 trips"],n) end
 table.sort(a)
 local med=(a[math.floor((n+1)/2)]+a[math.ceil((n+1)/2)])/2
 if a[n]-a[1]>med*.60 then return nil,nil,L["Variable"] end
 return med,0,fmt(L["%d trips"],n)
end
function ns:BeginCoachTrip(s)
 local r=self.route
 s.coachTrip=nil
 if not self.db.settings.record or not self.db.settings.bundled or not r or r.paused or
   not r.coachPlan or r.coachPlan~=self:FarmProfile().coach.key or not text(r.coachSource,165) then return end
 local origin=self.PlayerMapPos()
 if not self.ValidID(origin) or origin==r.mapID then return end
 s.coachTrip={origin=origin,dest=r.mapID,route=r,source=r.coachSource,mounted=self:FarmProfile().mounted,bonus=self.FarmBonus(self:FarmProfile()),
  start=GetTime(),last=GetTime()}
end
function ns:CoachInTransit(s,t)
 local q=s.coachTrip
 if not q then return false end
 local r=self.route
 if r~=q.route or r.paused or self.routeEditing or r.coachPlan~=self:FarmProfile().coach.key then
  s.coachTrip=nil;return false
 end
 local elapsed=t-q.start
 if t-q.last>15 or t<q.last or elapsed>1800 or q.bonus~=self.FarmBonus(self:FarmProfile()) then q.interrupted=true end
 q.last=t
 local map,x,y=self.PlayerMapPos()
 if map~=q.dest or not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return true end
 local w,h=self.MapYards(map)
 if not w or not h then s.coachTrip=nil;return false end
 for _,p in ipairs(r.stops) do
  if ((p.x-x)*w)^2+((p.y-y)*h)^2<=90^2 then
   if not q.interrupted and elapsed>=5 then
    local trips=self:FarmProfile().coach.trips
    local key=tripKey(q.origin,map,q.source,q.mounted,q.bonus)
    self.FarmKeep(trips,key,64)
    local entry=trips[key]
    if not entry or now()-entry.at>2592000 then
     entry={origin=q.origin,dest=map,source=q.source,mounted=q.mounted,bonus=q.bonus,times={}}
    end
    table.insert(entry.times,1,math.floor(elapsed+.5));entry.times[8]=nil
    entry.at=now();trips[key]=entry
   end
   s.coachTrip=nil;return false
  end
 end
 return true
end

-- Item evidence has its own denominator. DEV01 totals cannot reconstruct it.
local function rates(counts,seconds)
 if not seconds or seconds<=0 then return end
 local out={}
 for id,units in pairs(counts) do out[id]=units*3600/seconds end
 return out
end
function ns.CoachBaseRates(r)
 if r and r.timed and r.timed>=600 then return rates(r.counts,r.timed) end
end
function ns.CoachCloseWindow(a,r)
 local seconds=0
 local counts={}
 r.counts=r.counts or {}
 r.timed=(r.timed or 0)+a.secs
 for id,n in pairs(a.counts) do r.counts[id]=(r.counts[id] or 0)+n end
 for _,v in ipairs(a.windows) do
  seconds=seconds+v.secs
  for id,n in pairs(v.counts) do counts[id]=(counts[id] or 0)+n end
 end
 a.counts={};a.paces=rates(counts,seconds)
 if not a.basePaces and r.timed>=600 then
  a.basePaces=ns.CoachBaseRates(r);a.basketAfter=GetTime()+300
 end
end
local function forecast(items,s,pace,duration,prices,compare)
 if not pace then return end
 local score,n,quantity,eta,value,missing=0,0,0,0,0,false
 local f={byItem={},lowest=1}
 for _,goal in ipairs(items) do
  local id=goal.id
  local left=goal.qty-ns.CoachHave(s,id)
  if left>0 then
   local rate=pace[id] or 0
   local produced=math.min(left,rate*duration/3600)
   if rate>0 then eta=math.max(eta,left*3600/rate) else eta=math.huge end
   if compare and (compare[id] or 0)>0 and rate==0 then f.loses=true end
   -- Compare shares still needed so a large stack cannot mask a scarce item.
   local covered=produced/left
   if covered<f.lowest or (covered==f.lowest and f.focus and id<f.focus) then
    f.lowest,f.focus=covered,id
   end
   score=score+covered;n=n+1;quantity=quantity+produced
   f.byItem[id]=produced
   if prices and produced>0 then
    if prices[id] then value=value+produced*prices[id] else missing=true end
   end
  end
 end
 if n==0 then return end
 f.score=100*score/n;f.units=quantity
 if eta<math.huge then f.eta=eta end
 if prices and not missing then f.value=value end
 return f
end
ns.CoachForecast=forecast

-- Apply evidence and net gain gates before ranking alternatives.
local function better(r,other)
 if not other then return true end
 local a,b=r.forecast,other.forecast
 if a.lowest~=b.lowest then return a.lowest>b.lowest end
 if a.score~=b.score then return a.score>b.score end
 if r.travel~=other.travel then return r.travel<other.travel end
 return r.key<other.key
end
function ns.CoachSlow(c,s,a)
 if #a.windows<5 then return false end
 if #c.items==1 then return GetTime()>=(a.eligibleAt or 0) and a.baseline and a.rate<a.baseline*.75 end
 if not a.basePaces or GetTime()<(a.basketAfter or 0) then return false end
 local normal=forecast(c.items,s,a.basePaces,300)
 local current=forecast(c.items,s,a.paces,300)
 return normal and current and normal.score>0 and current.score<normal.score*.75
end
function ns:CoachBasket(stats,c,s,a,rows)
 local prices={}
 for _,q in ipairs(c.items) do prices[q.id]=self:FarmSale(q.id).best end
 local live=stats.current and a and a.paces
 local stay=forecast(c.items,s,live,stats.left,prices)
 stats.stay=stay
 stats.coachPrices=prices
 local top
 local stamp=now()
 for _,r in ipairs(rows) do
  local old=c.records[r.key]
  local history=self.db.settings.record and old and stamp-old.at<=2592000 and old.timed and rates(old.counts,old.timed)
  r.qualified=not not (history and old.timed>=600)
  r.minutes=history and old.timed/60 or nil
  if not history then r.rate=nil end
  r.expected,r.eta,r.gold=nil,nil,nil
  r.paces=history
  if r.active then r.paces=live end
  if r.travel and r.paces then
   local duration=math.max(0,stats.left-r.travel)
   local f=forecast(c.items,s,r.paces,duration,prices,live)
   r.forecast=f;r.expected=f.units
   r.metric=fmt("%d%% of list",math.floor(f.score))
   if f.eta then r.eta=f.eta+r.travel end
   if f.value then r.gold=(f.value-r.cost)/10000 end
   local costOK=r.cost==0 or (f.value and stay and stay.value and f.value-r.cost>stay.value)
   if r.active then r.reason="Your current route"
   elseif duration<120 then r.reason="Too little time after travel"
   elseif not r.qualified then r.reason="Needs 10 min of item data"
   elseif not stay then r.reason="Waiting for your current pace"
   elseif f.loses then r.reason="Would miss a productive item"
   elseif f.lowest+1e-10<stay.lowest then r.reason="Would widen the largest gap"
   elseif not costOK then r.reason="Trip cost not justified by prices"
   elseif not stats.slow then r.reason="No confirmed slowdown"
   elseif f.score<stay.score*1.15+5 then r.reason="Too little gain after travel"
   elseif better(r,top) then top=r end
  else
   r.metric=r.travel and "Learning" or "No trip time"
   r.reason=r.active and "Waiting for a full minute" or r.travel and "Collect a timed run here" or "Set a time using Trip"
  end
 end
 if not stats.muted and top then
  stats.suggest=top
  stats.points=top.forecast.score-stay.score
  top.label=L["Try  "]..top.label
 end
end

-- Keep the planner's combined zone loop. Also compare individual farms
-- that can supply every outstanding material from one mob type.
function ns:CoachAlternatives(c,ids,rows)
 if #ids<2 or c.mode=="Gather" then return end
 local seen={}
 for _,r in ipairs(rows) do
  if #r.npcs==1 then
   r.npc=r.npcs[1]
   seen[r.map.."/"..r.npc]=true
  end
 end
 local skin=c.mode=="Skin"
 local db=skin and self.foreverSkinning or self.foreverLoot
 for npc in pairs(db[ids[1]] or {}) do
  local all=true
  for _,id in ipairs(ids) do
   local t=db[id] and db[id][npc]
   if not t or not t[2] or t[2]<=0 or not t[3] or t[3]<=0 then all=false;break end
  end
  if all then
   for map,flat in pairs(self.foreverSpawns[npc] or {}) do
    if #flat>=2 and not seen[map.."/"..npc] then
     local r={map=map,npc=npc,npcs={npc},coverage=#ids,targets=#ids,spots=#flat/2,
       units=0,details={},skin=skin,samples=math.huge}
     for _,id in ipairs(ids) do
      local t=db[id][npc]
      local units=100*t[3]/t[2]
      r.details[#r.details+1]={item=id,units=units}
      r.units=r.units+units
      r.samples=math.min(r.samples,t[2])
     end
     self:PersonalizeFarmPlan(r)
     rows[#rows+1]=r
    end
   end
  end
 end
end
