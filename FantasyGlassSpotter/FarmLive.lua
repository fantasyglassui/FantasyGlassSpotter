-- Shared live readouts. Use the current order and the existing price and pace
-- snapshots. This module never starts navigation, a session or a market scan.
local _,ns=...
local fmt=string.format
local function bearing(east,north)
 local x,y=math.abs(east),math.abs(north)
 local v=north>0 and "N" or "S"
 local h=east>0 and "E" or "W"
 if x<y*.4142135624 then return v end
 if y<x*.4142135624 then return h end
 return v..h
end
-- Only a measured map can give distances in yards. The distance here is
-- straight to the destination, even if terrain guidance takes a detour.
function ns:FarmDestination(r,map,x,y)
 local pt=r.stops[r.idx]
 local d={pin=fmt("%.1f, %.1f",pt.x*100,pt.y*100),index=r.idx,n=#r.stops}
 if map==r.mapID and self.ValidCoordinate(x) and self.ValidCoordinate(y) then
  d.x,d.y=x,y
 end
 if r~=self.route then d.range="Saved stop"
 elseif r.paused then d.range="Paused"
 elseif self.routeEditing then d.range="Editing"
 elseif not map then d.range="No position"
 elseif map~=r.mapID then d.range="Travel to zone"
 elseif not d.x then d.range="No position"
 else
  local w,h=self.MapYards(map)
  if w and h and w>0 and h>0 then
   local dx,dy=(pt.x-x)*w,(y-pt.y)*h
   local yards=math.sqrt(dx*dx+dy*dy)
   d.yards=math.floor(yards+.5)
   d.range=fmt("%d yd  %s",d.yards,yards<=35 and "Near" or bearing(dx,dy))
  else d.range="No map scale" end
 end
 return d
end

function ns.LiveMoney(v)
 if not v then return "--" end
 if v>=100000000 then return fmt("%.1fk g",v/10000000) end
 if v>=10000 then return fmt("%.2fg",v/10000) end
 if v>=100 then return fmt("%.1fs",v/100) end
 return fmt("%dc",math.floor(v+.5))
end
function ns:LiveRun(s,q,goals,done,left)
 local p=self:FarmProfile()
 local m={time=self.RunTime(left or q and q.elapsed),rate="--",total="--",units=0}
 if q then
  m.units=q.priced+q.unknown
  if q.priced>0 then
   m.rate=self.LiveMoney(q.auctionNetHourly)
   m.total=self.LiveMoney(q.auctionNetEstimate)
  end
 end
 if not s then
  m.hint=p.coach.checkpoint and "Saved progress" or "Ready to start"
 elseif #goals==0 then
  m.hint="Free farming"
 elseif done==#goals then
  m.hint="Complete"
 elseif p.coach.key then
  local a=self:CoachLive(p.coach,s)
  local rates=a and a.paces
  local worst=0
  for i,g in ipairs(goals) do
   local need=g.qty-g.have
   if need>0 then
    m.focus=m.focus or i
    if rates and left>0 then
     local gap=need-(rates[g.id] or 0)*left/3600
     if gap/need>worst then worst,m.focus,m.gap=gap/need,i,gap end
    end
   end
  end
  m.hint=left==0 and "Time up" or s.coachTrip and "Traveling"
    or not self.db.settings.record and "Recording off"
    or not self.db.settings.bundled and "Community data off"
    or not rates and "Awaiting pace"
    or m.gap and self.CoachGapText(m.gap,0,left) or "On pace"
  if s.zoneRun and self.CoachRunHint and left>0 and self.db.settings.record then
   m.zoneHint=self:CoachRunHint(p.coach,s)
  end
 else
  m.focus=1
  m.hint=self:FarmGoalStatus():match("   (.+)$") or "Item goal"
 end
 if m.focus then
  local item=goals[m.focus]
  if self.GoalPace and s and q and not s.coachTrip then
   m.eta,m.targetRate,m.etaText=self:GoalPace(s,item,q.elapsed)
  end
  m.item=self:ItemName(item.id) or ("Item "..item.id)
  m.quantity=fmt("%d / %d",item.have,item.qty)
 end
 return m
end
