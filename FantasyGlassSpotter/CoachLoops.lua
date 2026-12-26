-- Local alternatives for one tracked leg. No work on update or loot events.
local _,ns=...
local fmt,floor,sqrt=string.format,math.floor,math.sqrt
local SIDE,LIMIT=600,12
local function byKey(a,b) return a.key<b.key end
local function dist(a,b)
 return (a.u-b.u)^2+(a.v-b.v)^2
end

-- Coordinates in the community pack are percentages to two decimals.
-- Keep all supported targets at a shared pin but count the pin only once.
function ns.CoachLoopPins(mode,map,w,h,wanted,player,avoid,keep)
 local pins,seen={},{}
 local function add(flat,id,source)
  if not flat then return end
  for i=1,#flat-1,2 do
   local x,y=flat[i]/100,flat[i+1]/100
   if ns.ValidCoordinate(x) and ns.ValidCoordinate(y) and (x~=0 or y~=0) then
    local key=floor(x*10000+.5)*10001+floor(y*10000+.5)
    if not keep or keep[key] then
     local p=seen[key]
     if not p then
      p={key=key,x=x,y=y,u=x*w,v=y*h,ids={},sources={}}
      seen[key]=p
      if player then p.range=dist(player,p) end
      if not avoid or p.range>150^2 then pins[#pins+1]=p end
     end
     p.ids[id]=true;p.sources[source]=true
    end
   end
  end
 end
 if mode=="Gather" then
  for name,maps in pairs(ns.foreverNodes) do
   local id=ns.nodes[name] and ns.nodes[name][3]
   if wanted[id] then add(maps[map],id,name) end
  end
 else
  local data=mode=="Skin" and ns.foreverSkinning or ns.foreverLoot
  for id in pairs(wanted) do
   for npc,d in pairs(data[id] or {}) do
    if d[1]>0 and d[1]<=d[2] and ns.foreverSpawns[npc] then
     add(ns.foreverSpawns[npc][map],id,npc)
    end
   end
  end
 end
 table.sort(pins,byKey)
 return pins
end

-- Four half-cell shifts reduce grid boundary misses. Prefer dense patches
-- and break ties by distance. Sorted input keeps equivalent results stable.
local function patch(pins,ids,maxSq)
 local best
 for dx=0,1 do for dy=0,1 do
  local cells,order={},{}
  for _,p in ipairs(pins) do
   if not p.used then
    local k=floor(p.u/SIDE+dx*.5).."/"..floor(p.v/SIDE+dy*.5)
    local g=cells[k]
    if not g then
     g={items={},count=0,near=math.huge,u=0,v=0}
     cells[k]=g;order[#order+1]=g
    end
    g[#g+1]=p;g.u=g.u+p.u;g.v=g.v+p.v
    if p.range and p.range<g.near then g.near=p.range;g.first=p end
    for id in pairs(p.ids) do
     if not g.items[id] then g.items[id]=true;g.count=g.count+1 end
    end
   end
  end
  for _,g in ipairs(order) do
   if g.count==#ids and (not maxSq or g.near<maxSq) and
    (not best or #g>#best or (#g==#best and g.near<best.near)) then best=g end
  end
 end end
 if not best then return end
 best.u,best.v=best.u/#best,best.v/#best
 for _,p in ipairs(best) do p.center=dist(p,best) end
 table.sort(best,function(a,b)
  if a.center~=b.center then return a.center<b.center end
  return a.key<b.key
 end)
 local chosen,covered={},{}
 local function take(p)
  if p.used then return end
  chosen[#chosen+1]=p;p.used=true
  for id in pairs(p.ids) do covered[id]=true end
 end
 if best.first then take(best.first) end
 for _,id in ipairs(ids) do
  if not covered[id] then
   for _,p in ipairs(best) do if p.ids[id] then take(p);break end end
  end
 end
 for _,p in ipairs(best) do if #chosen>=LIMIT then break end;take(p) end
 for _,p in ipairs(pins) do
  if not p.used then
   for _,q in ipairs(chosen) do if dist(p,q)<=100^2 then p.used=true;break end end
  end
 end
 table.sort(chosen,byKey)
 return chosen,best.first and sqrt(best.near)
end

local function describe(r,c,mask,chosen,need)
 local sources,keys,names={},{},{}
 r.points={}
 for i,p in ipairs(chosen) do
  keys[i]=fmt("%09d",p.key)
  r.points[i]={x=p.x,y=p.y,nativeForever=true}
  for k in pairs(p.sources) do
   if not sources[k] then sources[k]=true;names[#names+1]=k end
  end
 end
 table.sort(names)
 if c.mode=="Gather" then r.nodes=names
 else r.npcs=names;if #names==1 then r.npc=names[1] end end
 -- An exact pin set plus the plan's material mask isolates personal rates.
 r.source=fmt("l%d,",mask)..table.concat(keys)
 r.key=c.key.."/"..r.map.."/"..r.source
 local p=chosen[1]
 r.title=fmt("Local %s  %.2f, %.2f",c.mode,p.x*100,p.y*100)
 local name=r.nodes and names[1] or ns:NpcName(names[1]) or ("NPC "..names[1])
 if #names>1 then name=name.." +"..(#names-1) end
 r.label=fmt("%s   /   %d pin%s",ns.GetMapName(r.map) or ("Map "..r.map),#chosen,#chosen==1 and "" or "s")
 r.sub=fmt("%s   /   %.2f, %.2f",name,p.x*100,p.y*100)
 r.info={name}
 for _,id in ipairs(r.ids) do
  r.info[#r.info+1]=fmt("%d left   %s (%d)",need[id],ns:ItemName(id) or "Item",id)
 end
end

function ns:CoachLoops(index,avoid,sweep,keep,reports)
 local s=self.farmSession
 if not s or s.closed or not s.zoneRun then return {},"Track a run in Coach > Zones first." end
 if not self.db.settings.record or not self.db.settings.bundled or not self:FieldReady()
  or self.fieldIndex.digest~=s.zoneRun.digest then return {},"Check recording and the matching Data addon." end
 local profile=self:FarmProfile()
 local c=profile.coach
 local left=c.minutes*60-self.CoachElapsed(s)
 if left<=0 then return {},"Time budget reached." end
 if not index then index=select(3,self:CoachRunRows()) end
 local leg=s.zoneRun.legs[index]
 if not leg then return {},"No unfinished zone selected." end
 local assigned,ids,need,mask={},{},{},0
 for _,id in ipairs(leg.ids) do assigned[id]=true end
 for i,q in ipairs(c.items) do
  local n=q.qty-self.CoachHave(s,q.id)
  if assigned[q.id] and n>0 then
   ids[#ids+1]=q.id;need[q.id]=n;mask=mask+2^(i-1)
  end
 end
 if #ids==0 then return {},"Zone targets met. Review your checklist." end
 local map=leg.map
 local w,h=self.MapYards(map)
 if not w or not h then return {},"Map scale unavailable. Use Compare." end
 local here,x,y=self.PlayerMapPos()
 local player
 if here==map and self.ValidCoordinate(x) and self.ValidCoordinate(y) then player={x=x,y=y,u=x*w,v=y*h} end
 if avoid and not player then return {},"Avoid here needs your position in this zone." end
 if here==map and not player then return {},"Player position unavailable. Refresh in a moment." end
 local pins=self.CoachLoopPins(c.mode,map,w,h,need,player,avoid,keep)
 if reports then
  local usable,why=self:CoachDetourPins(pins,ids,reports,w,h)
  if not usable then return {},why end
  pins=usable
 end
 local rows={}
 local speed=self.FarmSpeed(profile)
 local sets
 if keep then
  local covered={}
  for _,p in ipairs(pins) do for id in pairs(p.ids) do covered[id]=true end end
  for _,id in ipairs(ids) do
   if not covered[id] then return {},"A target needs a different source. Review a new sweep." end
  end
  if #pins>LIMIT then return {},"Too many retained pins." end
  sets={pins}
 elseif sweep then sets=self:CoachSweepSets(pins,ids,player) end
 for i=1,sets and #sets or 3 do
  local chosen,yards
  if sweep then chosen=sets[i]
  else chosen,yards=patch(pins,ids,player and (left*speed)^2) end
  if not chosen then break end
  local r={run=s.zoneRun,index=index,map=map,origin=here,ids=ids,avoid=avoid,sweep=sweep,
   speed=speed,mounted=profile.mounted,unitCost=profile.cost,minutes=c.minutes}
  describe(r,c,mask,chosen,need)
  if yards then
   r.travel,r.cost,r.tripType=yards/speed,yards*profile.cost/1000,"Direct"
  elseif here and not player then r.travel,r.cost,r.tripType=self:CoachTripEstimate(here,r) end
  if sweep then r.need=need;self:MeasureCoachSweep(r,chosen,player,w,h,speed) end
  if (r.firstPass or r.travel or r.walk or 0)<left then
   r.active=self.route and not self.route.paused and self.route.mapID==map and
    self.route.coachPlan==c.key and self.route.coachSource==r.source
   if r.active then r.rowAction="Active" end
   if not sweep then
    r.metric=r.travel and fmt("~%.1f min",r.travel/60) or "Trip unknown"
    r.info[#r.info+1]=r.travel and fmt("%s   %s   %.0fc",r.tripType,r.metric,r.cost) or "Travel time and cost unknown"
    local record=c.records[r.key]
    r.info[#r.info+1]=record and record.seconds>=600 and time()-record.at<=30*86400
     and fmt("Your pace   %.1f/h",record.units*3600/record.seconds) or "Mapped pins only. Pace unknown."
   end
   rows[#rows+1]=r
  end
 end
 if sweep then
  if #sets==0 then return {},avoid and "A target has no pins left. Clear Avoid here." or "No mapped source for every target. Try Compare." end
  if #rows==0 then return {},"No sweep fits the remaining time. Review travel or extend the plan." end
  self:RankCoachSweeps(rows)
  return rows,avoid and "150 yd excluded. Times cover travel to the last stop only." or "Travel to last stop only. Switch twice to start a sweep."
 end
 if #rows==0 then return {},avoid and "No local match. Clear Avoid here or try Sweep." or "No complete local match in budget. Try Sweep." end
 return rows,avoid and "Pins within 150 yd excluded. Times are travel only." or "Travel estimates only. Switch twice to start a local farm."
end

function ns:StartCoachLoop(row)
 local s=self.farmSession
 if not s or not row or not s.zoneRun or s.zoneRun~=row.run or self.routeEditing or
  row.origin~=self.PlayerMapPos() then return false,"Tracking, editing or location changed. Refresh first." end
 local rows,msg
 if row.fallback then rows,msg=self:CheckCoachFallback(row)
 elseif row.detour then rows,msg=self:CheckCoachDetour(row)
 elseif row.trim then
  local fresh,why=self:PreviewCoachTrim()
  if not fresh then return false,why end
  local a,b=row.trim,fresh.trim
  if a.route~=b.route or a.source~=b.source or a.order~=b.order or a.idx~=b.idx then
   return false,"The active route changed. Review the trim again."
  end
  for id,qty in pairs(fresh.need) do
   if row.need[id]~=qty then return false,"Targets changed. Review the trim again." end
  end
  rows={fresh}
 else rows,msg=self:CoachLoops(row.index,row.avoid,row.sweep) end
 for _,r in ipairs(rows) do
  if r.key==row.key and r.order==row.order and r.minutes==row.minutes and r.mounted==row.mounted and r.speed==row.speed and r.unitCost==row.unitCost
   and r.tripType==row.tripType and (r.tripType=="Direct" or (r.travel==row.travel and r.cost==row.cost)) then
   if r.sweep and r.firstPass and math.abs(r.firstPass-row.firstPass)>10 then
    return false,"Travel changed. Refresh and review the sweep."
   end
   if r.active then return false,"Already on this local farm." end
   local ok,note=self:StartCoachSource(r,r.points)
   if ok and s.coachReturns then s.coachReturns[row.index]=nil end
   if ok and row.fallback then
    self.route.fallbackZone=row.index
    local reminder="No reminder within the remaining time."
    if not row.fallback.noReminder then
     local _,msgReturn=self:SetCoachReturn(row.run,row.fallback.from,row.fallback.untilTime)
     reminder=msgReturn
    end
    note="Checklist kept. "..reminder
   end
   return ok,note
  end
 end
 return false,#rows==0 and msg or "Loop or trip changed. Refresh and review it again."
end

function ns.CoachLoopTooltip(b,r)
 local tip=GameTooltip
 if not tip or not tip.SetOwner or not tip.SetText or not tip.AddLine or not tip.Show then return end
 tip:SetOwner(b,"ANCHOR_RIGHT");tip:SetText(r.label)
 if r.sweep then
  for i,leg in ipairs(r.legs) do
   local p=r.preview[i]
   tip:AddLine(fmt("%d. %.2f, %.2f",i,p.x*100,p.y*100),1,.88,.55)
   local names,items={},{}
   for j=1,math.min(4,#leg.sources) do
    local k=leg.sources[j]
    names[j]=r.nodes and k or fmt("%s (%d)",ns:NpcName(k) or "NPC",k)
   end
   if #leg.sources>4 then names[5]="+"..(#leg.sources-4) end
   for j,id in ipairs(leg.ids) do items[j]=fmt("%d left   %s (%d)",r.need[id],ns:ItemName(id) or "Item",id) end
   tip:AddLine(table.concat(names,", "),.65,.85,1,true)
   tip:AddLine(table.concat(items,", "),.72,1,.75,true)
  end
  tip:AddLine((r.legBasis or "Direct").." travel. Excludes farming and waits.",1,.88,.55,true)
  tip:Show();return
 end
 local names=r.nodes or r.npcs
 for i=1,math.min(12,#names) do
  local k=names[i]
  tip:AddLine(r.nodes and k or fmt("%s (%d)",ns:NpcName(k) or "NPC",k),.65,.85,1,true)
 end
 if #names>12 then tip:AddLine(fmt("+%d other sources",#names-12)) end
 tip:AddLine("Mapped observations. Availability varies.",1,.88,.55,true)
 tip:Show()
end

function ns:MakeCoachLoops(ui,v,edited,confirm,back)
 local avoid,sweep=false,false
 local nearby,update,cancel,toggle,live
 local function close()
  avoid=false;sweep=false;toggle:Hide();live:Hide();nearby:Hide();update:Hide();cancel:Hide()
 end
 local function refresh(index,requested)
  if requested~=nil then sweep=requested end
  if edited() then close();back();return ui:message("Apply your edits before previewing loops.") end
  local rows,msg=ns:CoachLoops(index,avoid,sweep)
  local route=ns.route
  live:SetShown(route and type(route.coachSource)=="string" and route.coachSource:sub(1,1)=="l" or false)
  toggle:SetSelected(sweep);toggle:Show()
  nearby:SetSelected(avoid);nearby:Show();update:Show();cancel:Show()
  local function show(r) ui:detail(r.title,r.label,r.info,r.map,r.preview or r.points) end
  local function start(r)
   if r.active then return ui:message("Already on this farm when previewed. Refresh after changes.") end
   if edited() then return ui:message("Apply your edits before switching.") end
   local question=r.sweep and "Start this sweep?" or "Start this local farm?"
   if not confirm(r.key,r.travel and question or "Travel unknown. Start anyway?") then return end
   local ok,note=ns:StartCoachLoop(r)
   if ok then v:refresh() end
   ui:message(note)
  end
  ui:list(rows,msg,"Switch",start,show,ns.CoachLoopTooltip)
  if #rows==0 then ui:detail(sweep and "Zone sweep" or "Local loops","No preview available",{"Back returns to zone backups."}) end
 end
 live=v:button("Live",532,41,function()ns:ShowLiveStops()end,true)
 toggle=v:button("Sweep",575,51,function()sweep=not sweep;v:refresh()end,true)
 nearby=v:button("Avoid here",628,73,function()avoid=not avoid;v:refresh()end,true)
 update=v:button("Refresh",703,55,function()v:refresh()end,true)
 cancel=v:button("Back",760,44,back,true)
 close()
 return {refresh=refresh,close=close}
end
