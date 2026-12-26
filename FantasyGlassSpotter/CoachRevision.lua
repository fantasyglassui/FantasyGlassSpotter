-- On-demand alternatives for the unfinished part of a tracked run.
-- Drafts and the one-step undo stay in memory. Only a normal tracked run
-- can enter the existing character checkpoint.
local _,ns=...
local fmt=string.format
local function active(self)
 local s=self.farmSession
 if not s or s.closed or not s.zoneRun then return nil,"Track a run in Coach > Zones first." end
 if not self.db.settings.record or not self.db.settings.bundled or not self:FieldReady()
  or s.zoneRun.digest~=self.fieldIndex.digest then
  return nil,"Check recording and the matching Data addon first."
 end
 local c=self:FarmProfile().coach
 if self.CoachElapsed(s)>=c.minutes*60 then return nil,"Time budget reached." end
 return s,c
end

local function current(self,c,s)
 local have,remaining={},{}
 for _,q in ipairs(c.items) do
  have[q.id]=self.CoachHave(s,q.id)
  if have[q.id]<q.qty then remaining[q.id]=q.qty-have[q.id] end
 end
 return have,remaining
end

-- Compare zone assignments only. A different mob on the same map is a
-- Compare choice, not a change to the saved checklist.
local function changes(run,remaining,steps)
 local old,order={},{}
 for _,leg in ipairs(run.legs) do
  local used=false
  for _,id in ipairs(leg.ids) do
   if remaining[id] then old[id]=leg.map;used=true end
  end
  if used then order[#order+1]=leg.map end
 end
 local moved,reordered=0,false
 for i,row in ipairs(steps) do
  local count=0
  for j,id in ipairs(row.ids) do
   if old[id]~=row.map then
    count=count+1
    row.info[3+j]="> "..row.info[3+j]
   end
  end
  moved=moved+count
  if order[i]~=row.map then reordered=true end
  row.change=count>0 and fmt("%d reassigned here",count) or "Same assignments"
 end
 return moved,reordered
end

function ns:PreviewCoachRevision(excluded,knownOnly)
 local s,c=active(self)
 if not s then return nil,c end
 local avoid={}
 for map,skip in pairs(excluded or {}) do
  if skip and self.ValidID(map) then avoid[map]=true end
 end
 local _,remaining=current(self,c,s)
 if not next(remaining) then return nil,"All zone targets met." end
 local rows,msg=self:CoachZones(avoid,knownOnly)
 local draft={base=s.zoneRun,excluded=avoid,known=knownOnly==true,origin=self.PlayerMapPos(),
  minutes=c.minutes,remaining=remaining,steps=rows,summary=msg}
 if #rows>0 then
  local moved,reordered=changes(s.zoneRun,remaining,rows)
  draft.changed=moved>0 or reordered
  draft.moved=moved
 end
 return draft,msg
end

local function matches(old,new)
 if not new or old.base~=new.base or old.origin~=new.origin or old.minutes~=new.minutes
  or #old.steps~=#new.steps or not new.changed then return false end
 for id,need in pairs(old.remaining) do if new.remaining[id]~=need then return false end end
 for i,a in ipairs(old.steps) do
  local b=new.steps[i]
  if a.key~=b.key or a.origin~=b.origin or a.kind~=b.kind or
     table.concat(a.ids,",")~=table.concat(b.ids,",") then return false end
  -- Compare the visible cost/time precision for a moving player within a
  -- zone. Entered and measured trips must still match exactly.
  if a.kind=="Direct" then
   if a.metric~=b.metric or a.info[3]~=b.info[3] then return false end
  elseif a.travel~=b.travel or a.cost~=b.cost then return false end
 end
 return true
end

local function replace(self,s,c,source,undo)
 local have,remaining=current(self,c,s)
 if not next(remaining) then return false,"All zone targets met." end
 local run=self:CopyCoachRun(c,source,have,true)
 if not run then return false,"Unable to verify every outstanding item. Your checklist is unchanged." end
 s.zoneUndo=undo
 s.zoneRun=run;s.coachReturns=nil
 local _,_,at=self:CoachRunRows()
 s.zoneStep=at
 if s.coach then s.coach.split=nil;s.coach.nextCheck=GetTime()+300 end
 return true,undo and "Checklist updated. Route unchanged. Use /fgs coach undo to restore." or
  "Previous checklist restored. Progress and active route kept."
end

function ns:ApplyCoachRevision(draft)
 local s,c=active(self)
 if not s then return false,c end
 if not draft or draft.base~=s.zoneRun then return false,"Tracking changed. Reopen Revise." end
 if not draft.changed then return false,"Choose a different complete plan before applying." end
 local fresh,why=self:PreviewCoachRevision(draft.excluded,draft.known)
 if not fresh then return false,why end
 if not matches(draft,fresh) then
  return false,"Progress or travel changed. Review the updated preview.",fresh
 end
 return replace(self,s,c,{digest=self.fieldIndex.digest,legs=fresh.steps},s.zoneRun)
end

function ns:UndoCoachRevision()
 local s,c=active(self)
 if not s then return false,c end
 if not s.zoneUndo then return false,"No earlier checklist in this session." end
 return replace(self,s,c,s.zoneUndo,nil)
end

-- This page shares the Coach pane. It performs no planning on a timer.
function ns:MakeCoachRevision(ui,v,edited,back)
 local draft
 local apply,known,cancel,undo
 local function close()
  draft=nil
  apply:Hide();known:Hide();cancel:Hide();undo:Hide()
 end
 local function render()
  if not draft then return end
  local rows,avoided={},{}
  for _,r in ipairs(draft.steps) do rows[#rows+1]=r end
  for map in pairs(draft.excluded) do avoided[#avoided+1]=map end
  table.sort(avoided)
  for _,map in ipairs(avoided) do
   rows[#rows+1]={label=ns.GetMapName(map),map=map,rowAction="Restore",excluded=true,
    metric="Avoided",sub="Excluded from this preview only"}
  end
  local function show(r)
   if r.excluded then
    ui:detail(r.label,"Map "..r.map,{"Excluded from this preview.",
      "Restore to allow this zone again.","Back keeps the current checklist."})
   else
    ui:detail(r.label,r.change.."   /   > moved item",r.info,r.map,ns:CoachPoints(r.route))
   end
  end
  local function toggle(r)
   if not draft then return end
   if r.excluded then draft.excluded[r.map]=nil else draft.excluded[r.map]=true end
   v:refresh()
  end
  local msg=draft.summary
  if #draft.steps>0 and not draft.changed then msg="Same zone order. Avoid a zone to look for another farm." end
  ui:list(rows,msg,"Avoid",toggle,show)
  if #rows==0 then
   ui:detail("No matching plan","Checklist unchanged",{msg,"Try a different travel filter.","Back keeps your current run."})
  end
  known:SetSelected(draft.known)
  known:Show();cancel:Show()
  apply:SetShown(not not draft.changed)
  undo:SetShown(ns.farmSession.zoneUndo~=nil)
 end
 local function refresh(exclude,strict)
  local s=ns.farmSession
  if edited() or not s or not s.zoneRun or (draft and draft.base~=s.zoneRun) then
   close();back();return ui:message("Check the current targets and tracking before revising.")
  end
  local excluded,knownOnly=draft and draft.excluded,draft and draft.known
  if exclude then excluded={[exclude]=true};knownOnly=strict end
  local updated,msg=ns:PreviewCoachRevision(excluded,knownOnly)
  if not updated then close();back();return ui:message(msg) end
  draft=updated
  render()
 end
 known=v:button("Known only",532,85,function()
  if draft then draft.known=not draft.known;v:refresh() end
 end,true)
 apply=v:button("Apply",620,54,function()
  if edited() then return ui:message("Targets edited. Apply the plan before revising.") end
  local _,msg,fresh=ns:ApplyCoachRevision(draft)
  if fresh then draft=fresh;render()
  else close();back() end
  ui:message(msg)
 end,true)
 undo=v:button("Undo",677,54,function()
  if edited() then return ui:message("Apply or discard edited targets before undoing.") end
  local ok,msg=ns:UndoCoachRevision()
  if ok then close();back() end
  ui:message(msg)
 end,true)
 cancel=v:button("Back",734,56,function() close();back() end,true)
 close()
 return {refresh=refresh,close=close}
end
