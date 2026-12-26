-- Cover up to five unfinished materials with routes that Compare can open.
-- A mapped source establishes availability only. Nothing here projects yield.
local _,ns=...
local fmt=string.format
local function fare(cost)
 if cost<10000 then return fmt("%.0fc",cost) end
 return fmt("%.2fg",cost/10000)
end
local function zone(id)
 return id and (ns.GetMapName(id) or ("Map "..id)) or "Unknown origin"
end

-- Bit sets use only arithmetic so the code also works on Lua 5.1.
local function has(mask,bit) return mask%(2*bit)>=bit end
local function union(a,b)
 local power=1
 while power<=b do
  if has(b,power) and not has(a,power) then a=a+power end
  power=power*2
 end
 return a
end
local function coverage(self,row,bits)
 local mask=0
 if row.nodes then
  for _,name in ipairs(row.nodes) do
   local d=self.nodes[name]
   local bit=d and bits[d[3]]
   if bit and not has(mask,bit) then mask=mask+bit end
  end
 else
  for _,q in ipairs(row.details or {}) do
   local bit=bits[q.item]
   if bit and q.units>0 and not has(mask,bit) then mask=mask+bit end
  end
 end
 return mask
end
local function better(a,b)
 if not b then return true end
 if a.unknown~=b.unknown then return a.unknown<b.unknown end
 if a.seconds~=b.seconds then return a.seconds<b.seconds end
 if a.cost~=b.cost then return a.cost<b.cost end
 return a.order<b.order
end

-- The combined route from Compare covers every listed target in that zone.
-- Keep equally complete alternatives, since learned travel is route-specific.
local function edge(self,group,origin,first)
 local cached=first and 0 or origin
 if group.edges[cached] then return group.edges[cached] end
 local best
 for _,r in ipairs(group.options) do
  local seconds,cost,kind
  if first then seconds,cost,kind=r.travel,r.cost,r.tripType
  else seconds,cost,kind=self:CoachTripEstimate(origin,r) end
  if not best or (seconds and (not best.travel or seconds<best.travel
     or (seconds==best.travel and cost<best.cost))) then
   best={route=r,origin=origin,travel=seconds,cost=cost,kind=kind}
  end
 end
 group.edges[cached]=best
 return best
end

-- Quote a fixed checklist in the order the player selected. Each incoming
-- estimate must reach a route covering all unfinished items assigned here.
function ns:CoachZoneQuote(rows,legs)
 local origin=rows[1] and rows[1].origin
 local t={seconds=0,cost=0,unknown=0,legs={}}
 for i,leg in ipairs(legs) do
  local bits,all={},0
  for _,id in ipairs(leg.ids) do bits[id]=all+1;all=all*2+1 end
  local g={options={},edges={}}
  for _,r in ipairs(rows) do
   if r.map==leg.map and coverage(self,r,bits)==all then g.options[#g.options+1]=r end
  end
  local e=edge(self,g,origin,i==1)
  if e and e.travel then t.seconds=t.seconds+e.travel;t.cost=t.cost+e.cost
  else t.unknown=t.unknown+1 end
  t.legs[i]={options=#g.options,route=e and e.route,seconds=e and e.travel,cost=e and e.cost}
  origin=leg.map
 end
 return t
end

function ns:CoachZoneOrder(rows,ids,left,knownOnly)
 if #rows==0 or #ids==0 or #ids>5 or left<=0 then return end
 local bits,all={},0
 for _,id in ipairs(ids) do bits[id]=all+1;all=2*all+1 end
 local groups,available,masks={},0,{}
 for _,r in ipairs(rows) do
  local mask=coverage(self,r,bits)
  if mask>0 then
   masks[r]=mask
   local g=groups[r.map]
   if not g then
    g={mask=0,options={},edges={},order=fmt("%010d",r.map)}
    groups[r.map]=g
   end
   g.mask=union(g.mask,mask)
   g.options[#g.options+1]=r
   available=union(available,mask)
  end
 end
 if available~=all then return nil,"Some targets have no mapped route. Check your plan and Data." end
 for map,g in pairs(groups) do
  local options={}
  for _,r in ipairs(g.options) do
   if masks[r]==g.mask then options[#options+1]=r end
  end
  g.options=options
  if #options==0 then groups[map]=nil end
 end

 -- At each depth, retain the fastest path for each set, last map and
 -- number of unknown legs. A longer known path can exhaust the budget.
 -- A transition must add a new target, so no zone can be visited twice.
 local start={mask=0,seconds=0,cost=0,unknown=0,order="",map=rows[1].origin}
 local frontier={start}
 for depth=1,#ids do
  local nextLayer,winner={}
  for _,s in pairs(frontier) do
   for map,g in pairs(groups) do
    local mask=union(s.mask,g.mask)
    if mask~=s.mask then
     local e=edge(self,g,s.map,depth==1)
     local seconds=s.seconds+(e.travel or 0)
     if seconds<left and (not knownOnly or e.travel~=nil) then
      local unknown=s.unknown+(e.travel and 0 or 1)
      local k=(map*32+mask)*6+unknown
      local old=nextLayer[k]
      if not old or seconds<=old.seconds then
       local path={map=map,mask=mask,unknown=unknown,seconds=seconds,
         cost=s.cost+(e.cost or 0),order=s.order..g.order,prev=s,leg=e}
       if better(path,old) then
        nextLayer[k]=path
        if mask==all and better(path,winner) then winner=path end
       end
      end
     end
    end
   end
  end
  if winner then
   local steps={}
   local cursor=winner
   for i=depth,1,-1 do
    local e=cursor.leg
    local step={map=cursor.map,origin=e.origin,route=e.route,key=e.route.key,ids={},
                travel=e.travel,cost=e.cost,kind=e.kind}
    for _,id in ipairs(ids) do
     if has(cursor.mask,bits[id]) and not has(cursor.prev.mask,bits[id]) then
      step.ids[#step.ids+1]=id
     end
    end
    steps[i]=step
    cursor=cursor.prev
   end
   return steps,{seconds=winner.seconds,cost=winner.cost,unknown=winner.unknown,left=left}
  end
  if not next(nextLayer) then break end
  frontier=nextLayer
 end
 if knownOnly then return nil,"No complete run with known travel fits. Set Trip or clear Known only." end
 return nil,"No complete zone plan fits the known travel times. Check Trip or extend the run."
end

-- A backup scan shares a single Compare snapshot across all omissions.
function ns:CoachZones(excluded,knownOnly,snapshot)
 local rows,msg
 if snapshot then rows=snapshot else
  local options,_,note=self:CoachCompare()
  rows,msg=options,note
 end
 if #rows==0 then return {},msg end
 local c=self:FarmProfile().coach
 if c.checkpoint and not self.farmSession then
  return {},"Resume your saved run or start a fresh session before planning zones."
 end
 local _,_,ids,left=self:CoachProgress()
 if excluded and next(excluded) then
  local filtered,bits,mask={}, {},0
  for i,id in ipairs(ids) do bits[id]=2^(i-1) end
  for _,r in ipairs(rows) do
   if not excluded[r.map] then
    filtered[#filtered+1]=r
    mask=union(mask,coverage(self,r,bits))
   end
  end
  local missing={}
  for _,id in ipairs(ids) do if not has(mask,bits[id]) then missing[#missing+1]=id end end
  if #missing>0 then return {},"Restore a zone for item IDs "..table.concat(missing,", ")..".",nil,missing end
  rows=filtered
 end
 local steps,t=self:CoachZoneOrder(rows,ids,left,knownOnly)
 if not steps then return {},t end
 local remaining={}
 for _,q in ipairs(c.items) do remaining[q.id]=q.qty-self.CoachHave(self.farmSession,q.id) end
 for i,r in ipairs(steps) do
  r.label=fmt("%d. %s",i,zone(r.map))
  r.metric=r.travel and fmt("~%.1f min",r.travel/60) or "Time unknown"
  r.sub=fmt("From %s   /   Items %s",zone(r.origin),table.concat(r.ids,", "))
  r.info={r.route.title,fmt("Map %d   /   %d positions",r.map,r.route.spots),
   r.travel and fmt("%s   ~%.1fm   %s",r.kind or "Trip",r.travel/60,fare(r.cost)) or "Travel and fare unknown"}
  for _,id in ipairs(r.ids) do
   r.info[#r.info+1]=fmt("%d left   %s",remaining[id],self:ItemName(id) or ("Item "..id))
  end
 end
 local count=#steps..(#steps==1 and " zone" or " zones")
 local text
 if t.unknown==#steps then
  text=count.."   /   Travel times and fares unknown. Set Trip in Compare."
 elseif t.unknown>0 then
  text=fmt("%s   /   Known legs ~%.1fm, %s   /   %d unknown",count,t.seconds/60,fare(t.cost),t.unknown)
 else
  text=fmt("%s   /   Travel ~%.1fm, %s   /   ~%.1fm left to farm",count,t.seconds/60,fare(t.cost),(t.left-t.seconds)/60)
 end
 return steps,text,t
end
function ns:PrintCoachZones()
 local steps,msg
 if self.farmSession and self.farmSession.zoneRun then steps,msg=self:CoachRunRows()
 else steps,msg=self:CoachZones() end
 self:Print(msg)
 for _,r in ipairs(steps) do
  self:Print(r.label.."   "..r.sub.."   "..r.metric)
 end
end
