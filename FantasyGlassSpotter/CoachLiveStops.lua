-- Recover exact v36 pins from a local route's existing Coach tag. Rebuild
-- only on explicit review. No source scans on movement, loot or idle ticks.
local _,ns=...
local fmt=string.format
local function xy(p) return fmt("%.8f,%.8f",p.x,p.y) end
local function order(route)
 local keys={}
 for i,p in ipairs(route.stops) do keys[i]=xy(p) end
 return table.concat(keys,"/")
end
local function moved(route,state)
 if route.idx~=state.idx or #route.stops~=#state.preview then return true end
 for i,p in ipairs(route.stops) do
  local old=state.preview[i]
  if p.x~=old.x or p.y~=old.y then return true end
 end
 return false
end
local function changedLoot(ns,s,state)
 if state.revision==s.lootRevision then return false end
 state.revision=s.lootRevision
 for _,q in ipairs(ns:FarmProfile().coach.items) do
  if state.needs[q.id]~=math.max(0,q.qty-ns.CoachHave(s,q.id)) then return true end
 end
 return false
end
local function check(self,memo)
 local s,r=self.farmSession,self.route
 local c=self:FarmProfile().coach
 if not s or s.closed or not s.zoneRun then return "Track a zone run first." end
 if not r or type(r.stops)~="table" or not r.stops[r.idx] or not c.key or r.coachPlan~=c.key or type(r.coachSource)~="string"
  or not r.coachSource:match("^l%d+,%d+$") or #r.coachSource>112 or #r.stops>12 then
  return "Start a tracked local loop or sweep first."
 end
 if self.routeEditing then return "Finish route editing and refresh." end
 if r.paused then return "Resume the route and refresh." end
 if not self.db.settings.record or not self.db.settings.bundled or not self:FieldReady()
  or self.fieldIndex.digest~=s.zoneRun.digest then return "Check recording and the matching Data addon." end
 if memo and (memo.run~=s.zoneRun or memo.route~=r or memo.source~=r.coachSource or memo.session~=s) then
  return "Route or checklist changed. Refresh."
 end
end
local function read(self)
 local s,r=self.farmSession,self.route
 local c=self:FarmProfile().coach
 local at,leg
 for i,row in ipairs(s.zoneRun.legs) do
  if row.map==r.mapID then at,leg=i,row;break end
 end
 if not leg then return nil,"This zone is outside the current checklist." end
 local bits,keys=r.coachSource:match("^l(%d+),(%d+)$")
 bits=tonumber(bits)
 local bad="Pins no longer match this plan. Review a new sweep."
 if not bits or bits<1 or bits>=2^#c.items or #keys%9~=0 or #keys>108 then return nil,bad end
 local assigned,wanted,keep={},{},{}
 for _,id in ipairs(leg.ids) do assigned[id]=true end
 for i,q in ipairs(c.items) do
  if math.floor(bits/2^(i-1))%2==1 then
   if not assigned[q.id] then return nil,bad end
   wanted[q.id]=true
  elseif assigned[q.id] and self.CoachHave(s,q.id)<q.qty then return nil,bad end
 end
 local prev=-1
 for i=1,#keys,9 do
  local k=tonumber(keys:sub(i,i+8))
  if k<=prev then return nil,bad end
  keep[k]=true;prev=k
 end
 local w,h=self.MapYards(r.mapID)
 if not w or not h then return nil,"Map scale unavailable." end
 local pins=self.CoachLoopPins(c.mode,r.mapID,w,h,wanted,nil,false,keep)
 if #pins*9~=#keys then return nil,bad end
 local members,byPos,found={},{},{}
 local groups=self.RouteSolver.cluster(pins,self.RouteSolver.yardsFn(r.mapID),w,h,members)
 if #groups~=#r.stops then return nil,bad end
 for _,p in ipairs(groups) do
  local ids,names,sources={},{},{}
  for _,j in ipairs(members[p]) do
   for id in pairs(pins[j].ids) do ids[id]=true;found[id]=true end
   for k in pairs(pins[j].sources) do names[k]=true end
  end
  for k in pairs(names) do sources[#sources+1]=k end
  table.sort(sources)
  byPos[xy(p)]={ids=ids,names=sources}
 end
 for id in pairs(wanted) do if not found[id] then return nil,bad end end
 return {run=s.zoneRun,session=s,route=r,index=at,source=r.coachSource,
  byPos=byPos,keep=keep,pins=pins,w=w,h=h}
end

-- Reconcile the actual stop order, including terrain and adaptive changes.
function ns:CoachLiveStops(cache)
 local why=check(self,cache)
 if why then return nil,why end
 if not cache then
  cache,why=read(self)
  if not cache then return nil,why end
 end
 local c,r,s=self:FarmProfile().coach,self.route,self.farmSession
 local model={memo=cache,rows={},preview={sweep=true},index=cache.index,
  order=order(r),idx=r.idx,revision=s.lootRevision,map=r.mapID,done=0,removable=0}
 local seen,needs={},{}
 model.needs=needs
 for _,q in ipairs(c.items) do needs[q.id]=math.max(0,q.qty-self.CoachHave(s,q.id)) end
 for i,p in ipairs(r.stops) do
  local k=xy(p)
  local data=cache.byPos[k]
  if not data or seen[k] then return nil,"The stops changed. Review a new sweep." end
  seen[k]=true
  local names=data.names
  local name=c.mode=="Gather" and names[1] or self:NpcName(names[1]) or ("NPC "..names[1])
  local label=fmt("%d. %s",i,name)
  if #names>1 then label=label.." +"..(#names-1) end
  local info={fmt("%.2f, %.2f   /   %d source%s",100*p.x,100*p.y,#names,#names==1 and "" or "s")}
  local left=0
  for _,q in ipairs(c.items) do
   if data.ids[q.id] then
    left=left+needs[q.id]
    info[#info+1]=fmt("%d left   %s (%d)",needs[q.id],self:ItemName(q.id) or "Item",q.id)
   end
  end
  if left==0 then model.done=model.done+1 end
  local status=left==0 and "Covered" or fmt("%d left",left)
  model.preview[i]={x=p.x,y=p.y}
  model.rows[i]={index=i,label=label,sub=fmt("%.2f, %.2f   /   %s",p.x*100,p.y*100,status),
   metric=i==r.idx and "Current" or left==0 and "Done" or "Needed",info=info,left=left,names=names}
 end
 for k in pairs(cache.byPos) do if not seen[k] then return nil,"A stop is missing. Review a new sweep." end end
 for _,p in ipairs(cache.pins) do
  local needed=false
  for id in pairs(p.ids) do if needs[id]>0 then needed=true;break end end
  if not needed then model.removable=model.removable+1 end
 end
 model.finished=model.done==#r.stops
 model.expired=self.CoachElapsed(s)>=c.minutes*60
 self:CoachDetourState(model)
 return model
end

function ns:PreviewCoachTrim()
 local model,why=self:CoachLiveStops()
 if not model then return nil,why end
 if model.finished then return nil,"This zone is complete. Review the next farm." end
 if model.removable==0 then return nil,"Every pin still covers a needed item." end
 if model.expired then return nil,"Time budget reached." end
 local rows,msg=self:CoachLoops(model.index,false,true,model.memo.keep)
 local row=rows[1]
 if not row then return nil,msg end
 if #row.points~=#model.memo.pins-model.removable then return nil,"Source pins changed. Refresh first." end
 local distance=self.RouteSolver.yardsFn(model.map)
 row.trim={before=self.RouteSolver.loopLength(model.preview,distance),after=self.RouteSolver.loopLength(row.preview,distance),
  route=model.memo.route,source=model.memo.source,order=model.order,idx=model.idx,
  count=model.removable,old=#model.rows}
 row.title="Trim preview"
 return row
end

function ns:MakeLiveStops(ui,v,edited,confirm,back,openFarm)
 local state,draft
 local trim,refresh,nextFarm,cancel,detour
 local function close()
  state,draft=nil,nil
  detour:Hide();trim:Hide();refresh:Hide();nextFarm:Hide();cancel:Hide()
 end
 local function empty(msg)
  close();ui:empty(msg)
  refresh:Show();cancel:SetText("Back");cancel:Show()
  ui:detail("Live stops","No active preview",{"Refresh after resuming a route.","Back opens the zone checklist."})
 end
 local function hover(button,row)
  local tip=GameTooltip
  if not tip or not tip.SetOwner or not tip.SetText or not tip.AddLine or not tip.Show then return end
  tip:SetOwner(button,"ANCHOR_RIGHT");tip:SetText(row.label)
  for i=1,math.min(#row.names,12) do
   local k=row.names[i]
   tip:AddLine(type(k)=="number" and fmt("%s (%d)",ns:NpcName(k) or "NPC",k) or k,.65,.85,1,true)
  end
  for _,line in ipairs(row.info) do tip:AddLine(line,1,.88,.55,true) end
  if row.untilTime then
   local seconds=math.max(0,math.ceil(row.untilTime-GetTime()))
   tip:AddLine(fmt("Detour exclusion   %ds left",seconds),1,.88,.55,true)
  end
  tip:Show()
 end
 local function draw(model)
  state,draft=model,nil
  cancel:SetText("Back");cancel:Show();refresh:Show()
  detour:SetShown(model.blocked>0 and not model.expired)
  trim:SetText("Trim");trim:SetShown(not model.finished and not model.expired and model.removable>0)
  nextFarm:SetShown(model.finished and not model.expired and select(3,ns:CoachRunRows())<=#model.memo.run.legs)
  local msg=fmt("Stop %d/%d   /   %d complete   /   %d pin%s to trim",model.idx,#model.rows,model.done,model.removable,model.removable==1 and "" or "s")
  if model.blocked>0 then msg=fmt("%d avoided   /   Detour checks other pins. Allow clears nearby exclusions.",model.blocked) end
  if model.finished then msg="Zone targets met. Your route stays active."
  elseif model.expired then msg="Time budget reached. Extend your plan to trim." end
  local function show(row)
   local points=model.preview
   points.selected=row.index
   ui:detail(row.label,row.sub,row.info,model.map,points)
  end
  local function report(row)
   if row.rowAction=="View" then return end
   if edited() then return ui:message("Apply your plan edits first.") end
   if row.rowAction=="Empty" and not confirm(row,"Mark stop "..row.index.." empty for 5 min?") then return end
   local note=ns:CoachStopReport(model,row)
   local updated,why=ns:CoachLiveStops(model.memo)
   if not updated then return empty(why) end
   draw(updated);ui:selectFarm(row.index);ui:message(note)
  end
  ui:list(model.rows,msg,"View",report,show,hover)
  ui:selectFarm(model.idx)
 end
 local function update()
  local model,why=ns:CoachLiveStops()
  if model then draw(model) else empty(why) end
 end
 local function preview()
  if not state or check(ns,state.memo) then return update() end
  if edited() then return ui:message("Apply your plan edits first.") end
  local row,why=ns:PreviewCoachTrim()
  if not row then update();return ui:message(why) end
  draft=row
  local q=row.trim
  local summary=fmt("%d to %d stops   /   %d pin%s removed",q.old,#row.preview,q.count,q.count==1 and "" or "s")
  local info={fmt("Lap   %.0f yd to %.0f yd",q.before,q.after),
   row.firstPass and ("Travel to last stop   "..row.metric) or "Travel to first stop unknown",
   "Lap distance is straight-line only."}
  for _,id in ipairs(row.ids) do
   info[#info+1]=fmt("%d left   %s (%d)",row.need[id],ns:ItemName(id) or "Item",id)
  end
  local function show() ui:detail("Trim preview",summary,info,row.map,row.preview) end
  local function apply()
   if edited() then return ui:message("Apply your plan edits first.") end
   if not confirm(draft,draft.travel and "Apply the trimmed route?" or "Travel unknown. Apply trim?") then return end
   local ok,msg=ns:StartCoachLoop(row)
   update();ui:message(ok and "Route trimmed. Session progress kept." or msg)
  end
  detour:Hide();trim:Hide();cancel:SetText("Cancel")
  ui:list({row},"Review the pins. Apply twice within 8 seconds to start.","Apply",apply,show)
 end
 local function reroute()
  if edited() then return ui:message("Apply your plan edits first.") end
  if not state or check(ns,state.memo) then return update() end
  local rows,msg,blocked=ns:PreviewCoachDetour()
  if blocked then
   state=blocked
   rows=ns:CoachFallbacks(blocked)
   local waiting=rows[1]
   local missing=msg:match("No unmarked pin for item (%d+)")
   waiting.info[#waiting.info+1]=missing and ("No local pin left for "..missing) or "No local replacement fits."
   msg=#rows>1 and "No local detour. Work on another zone or wait here." or "No other tracked farm fits. Keep the current route."
  elseif #rows==0 then update();return ui:message(msg) end
  draft=rows
  local function show(row)
   if row.waiting then
    ui:detail(row.label,"Your checklist stays in order",row.info)
   else ui:detail(row.title,row.label,row.info,row.map,row.preview) end
  end
  local function tip(b,row)
   if not row.waiting then ns.CoachLoopTooltip(b,row) end
  end
  local function apply(row)
   if edited() then return ui:message("Apply your plan edits first.") end
   if row.waiting then
    if row.rowAction=="View" then return end
    if check(ns,state.memo) or moved(ns.route,state) or state.expires<=GetTime()
     or state.reportRevision~=ns.farmSession.reportRevision or changedLoot(ns,ns.farmSession,state) then
     update();return ui:message("Progress changed. Review again.")
    end
    local _,note=ns:SetCoachReturn(state.memo.run,state.index,row.due)
    update();return ui:message(note)
   end
   local question="Switch to this detour?"
   if row.fallback then
    if row.fallback.noReminder then
     question=row.travel and "Switch zones without a reminder?" or "Trip unknown. Switch without reminder?"
    else
     question=row.travel and "Switch zones and set a return reminder?" or "Travel unknown. Switch zones and set reminder?"
    end
   end
   if not confirm(row,question) then return end
   local ok,note=ns:StartCoachLoop(row)
   update();ui:message(ok and not row.fallback and "Detour started. Session progress kept." or note)
  end
  trim:Hide();detour:Hide();nextFarm:Hide();cancel:SetText("Cancel")
  ui:list(rows,msg,"Apply",apply,show,tip)
 end
 local function tick()
  if not state then return end
  local why=check(ns,state.memo)
  if why then return empty(why) end
  local r,s=ns.route,ns.farmSession
  if state.reportRevision~=s.reportRevision or (state.expires and GetTime()>=state.expires) or
    moved(r,state) or changedLoot(ns,s,state) or
    state.expired~=(ns.CoachElapsed(s)>=ns:FarmProfile().coach.minutes*60) then
   local model,msg=ns:CoachLiveStops(state.memo)
   if not model then return empty(msg) end
   local reviewing=draft
   draw(model)
   if reviewing then ui:message("Progress or exclusions changed. Review again.") end
  end
 end
 detour=v:button("Detour",659,78,reroute,true)
 trim=v:button("Trim",532,54,preview,true)
 refresh=v:button("Refresh",589,67,function()v:refresh()end,true)
 nextFarm=v:button("Next farm",659,78,function()openFarm()end,true)
 cancel=v:button("Back",740,64,function()if draft then v:refresh() else back() end end,true)
 close()
 return {close=close,refresh=update,tick=tick,reroute=reroute}
end
