-- Reuse the route heartbeat and live readout. No new update handler.
local _,ns=...
local fmt=string.format
local function locked()return InCombatLockdown and InCombatLockdown()end
local function write(t,v)if t:GetText()~=v then t:SetText(v) end end
local mini
local function notify(s,msg,goal)
 s.fieldNote=msg;s.fieldUntil=GetTime()+7
 local list=ns.recentNotices or {}
 ns.recentNotices=list
 table.insert(list,1,{at=GetTime(),msg=msg})
 list[6]=nil
 if ns.db.settings.chatNotices~=false then ns:Print(msg) end
 if goal and ns.db.settings.goalChime and ns.db.settings.sound then
  local play=(C_Sound and C_Sound.PlaySound) or PlaySound
  if play then pcall(play,SOUNDKIT and SOUNDKIT.MAP_PING or 3175,"Master") end
 end
end
function ns:FieldReminders(s)
 if not s or s.closed or s~=self.farmSession then return end
 local now=GetTime()
 if now<(s.fieldDue or 0) then return end
 s.fieldDue=now+1
 local opt=self.db.settings
 if not opt.goalNotices and not opt.farmReminders then return end
 local goals,done,left=self:RunTargets(s)
 local c=self:FarmProfile().coach
 local key=c.key or ""
 local amount=0
 for _,g in ipairs(goals) do
  key=key.."/"..g.id.."x"..g.qty
  amount=amount+(s.loot[g.id] or 0)
 end
 local t=s.fieldState
 if not t or t.key~=key or t.minutes~=c.minutes then
  t={key=key,minutes=c.minutes,last=now,amount=amount,met={}};s.fieldState=t
 end
 if amount~=t.amount or s.coachTrip or self.route and self.route.paused then
  t.last=now;t.amount=amount;t.slow=nil
 end
 if locked() then return end
 if opt.goalNotices then
  local names={}
  for _,g in ipairs(goals) do
   if g.have>=g.qty and not t.met[g.id] then
    t.met[g.id]=true
    if (s.loot[g.id] or 0)>0 then names[#names+1]=self:ItemName(g.id) or "Item "..g.id end
   end
  end
  if #names>0 then return notify(s,"Goal reached! "..table.concat(names,", "),true) end
 end
 if not opt.farmReminders then return end
 if done<#goals then
  if opt.timeNotices and left and left<=0 and not t.over then
   t.over=true;t.near=true
   return notify(s,"Time budget reached. Your session is still running.")
  elseif opt.timeNotices and left and left>0 and left<=120 and not t.near then
   t.near=true;return notify(s,self.RunTime(left).." left in your farm.")
  end
  if opt.slowNotices and not t.slow and now-t.last>=180 and self.db.settings.record then
   t.slow=true;return notify(s,"No target loot for 3 min. Compare spots in /fgs report.")
  end
 end
 if opt.bagNotices and now>=(s.nextBagRead or 0) and self.FreeBagSlots then
  s.nextBagRead=now+15
  local free=self:FreeBagSlots()
  if free and free>3 then s.lowSlots=nil
  elseif free and (not s.lowSlots or free==0 and s.lowSlots>0) then
   s.lowSlots=free
   return notify(s,free==0 and "Bags full. Check your inventory." or free.." bag slots left.")
  end
 end
end
local function position(f)
 f.scope=ns.db.settings
 f:ClearAllPoints()
 local pos=ns.db.settings.miniOffset
 if type(pos)=="table" and type(pos[1])=="number" and type(pos[2])=="number" and math.abs(pos[1])<10000 and math.abs(pos[2])<10000 then
  f:SetPoint("CENTER",UIParent,"CENTER",pos[1],pos[2])
 else f:SetPoint("TOP",UIParent,"TOP",0,-120) end
end
function ns:ResetMiniPosition()
 self.db.settings.miniOffset=nil
 if mini then position(mini) end
 self:Print("Mini tracker position reset.")
end
local function enabledIf(button,on)
 if (not not button:IsEnabled())~=on then button:SetEnabled(on) end
end
local function build()
 local T=ns.Theme
 local f=CreateFrame("Frame","FantasyGlassSpotterMini",UIParent)
 f:SetSize(340,100);f:SetFrameStrata("MEDIUM");f:SetMovable(true);f:EnableMouse(true)
 f:SetClampedToScreen(true);f:RegisterForDrag("LeftButton")
 position(f)
 f:SetScript("OnDragStart",function(b)if not ns.db.settings.trackerLocked then b:StartMoving() end end)
 f:SetScript("OnDragStop",function(b)
  b:StopMovingOrSizing()
  local x,y=b:GetCenter()
  local u,v=UIParent:GetCenter()
  if x and y and u and v then ns.db.settings.miniOffset={x-u/b:GetScale(),y-v/b:GetScale()} end
 end)
 T.Glass(f,"window")
 local function line(y,w,role,size)
  local t=T.Text(f,size,role)
  t:SetPoint("TOPLEFT",11,-y);t:SetWidth(w);t:SetWordWrap(false);t:SetJustifyH("LEFT")
  return T.FitLine(nil,t,10)
 end
 f.title=line(9,239,"strong",14);f.status=line(31,318,"accent",12);f.note=line(48,318,"dim",12)
 local function button(x,y,w,title,fn,hint)
  local b=T.Button(f,title,w,24,"ghost")
  b:SetPoint("TOPLEFT",x,-y)
  local snap
  b:SetScript("OnMouseDown",function()
   local r=ns.route;snap={r=r,s=ns.farmSession,i=r and r.idx,step=r and r.lapSerial,p=r and r.paused,pt=r and r.stops[r.idx]}
  end)
  b:SetScript("OnHide",function()snap=nil end)
  b:SetScript("OnClick",function()
   local a=snap;snap=nil
   local r=ns.route
   if not b:IsEnabled() or f.route~=r or f.session~=ns.farmSession or
     a and (a.r~=r or a.s~=ns.farmSession or r and (a.i~=r.idx or a.step~=r.lapSerial or a.p~=r.paused or a.pt~=r.stops[r.idx])) then return end
   fn(r,ns.farmSession)
  end)
  if ns.FarmHelp then ns:FarmHelp(b,title,hint) end
  return b
 end
 button(259,5,71,"Farm",function()ns:ToggleFarmDashboard("Farm")end,"Open the farming dashboard. Drag this tracker by its title.")
 f.pause=button(9,67,68,"Pause",function(r)
  if r and not ns.lapClock and not ns.routeEditing then
   if r.paused then ns:ResumeFarmRoute() else ns:PauseFarmRoute() end
   ns:RefreshFarmTracker()
  end
 end,"Pause or resume directions. Loot tracking continues.")
 f.next=button(81,67,48,"Next",function(r)
  if r and not (r.paused or ns.lapClock or ns.routeEditing) and #r.stops>1 then ns:RouteStep(1);ns:RefreshFarmTracker() end
 end,"Skip to the next stop.")
 f.map=button(133,67,50,"Map",function(r)
  if r and ns.FrameFarmRoute then ns.FrameFarmRoute(r) end
 end,"Frame this circuit in OpenMap or open its zone on the world map.")
 f.swap=button(187,67,63,"Spots",function(_,s)
  if not s then return end
  local q=ns:OtherFarmSpot(ns:ReviewSnapshot(nil,s))
  if q then ns:ToggleFarmDashboard("Quick",q) else ns:ToggleFarmDashboard("Summary","report") end
 end,"Preview another source for your target. If none is available, open Report.")
 f.finish=button(254,67,77,"Finish",function(_,s)
  if not s or ns.lapClock or ns.routeEditing then return end
  if f.confirm==s and GetTime()<f.expires then
   f.confirm=nil;ns:FarmCommand("stop");ns:ToggleFarmDashboard("Summary","report")
  else
   f.confirm=s;f.expires=GetTime()+5;write(f.finish,"Confirm")
  end
 end,"Click twice within five seconds to end loot tracking and open Report. Directions stay active.")
 f:SetScript("OnHide",function()f.confirm=nil;f.session=nil;f.route=nil end)
 return f
end
function ns:MiniReadout(bar,enabled,m,goals,left)
 if not self.db.settings.miniTracker or not (self.route or enabled) then
  if mini then mini:Hide() end
  return false
 end
 mini=mini or build()
 local f,r,s=mini,self.route,self.farmSession
 if f.scope~=self.db.settings then position(f);f.confirm=nil end
 f.session=s;f.route=r
 local width,height=UIParent:GetWidth(),UIParent:GetHeight()
 local scale=math.min(self.db.settings.windowScale or 1,width/354,height/114)
 if scale>0 and f.scale~=scale then f:SetScale(scale);f.scale=scale end
 local active=enabled and s
 local goal=m and m.item and (m.quantity.."  "..m.item)
 write(f.title,goal or (m and #goals>0 and "Goals complete") or r and r.label or "Free farming")
 local progress=m and (m.time..(left and " left" or " elapsed").."  /  "..(m.etaText or m.units.." items")) or ""
 if not self.sightFollow then write(f.status,r and ((r.paused and "Paused" or r.idx.."/"..#r.stops).."  /  "..(bar.range:GetText() or "").."  "..progress) or progress) end
 if r and (f.lastMap~=r.mapID or GetTime()>=(f.zoneUntil or 0)) then
  f.lastMap=r.mapID;f.zoneUntil=GetTime()+5;f.zone=self.GetMapName(r.mapID)
 end
 local hint=r and (f.zone.."   "..(bar.pin:GetText() or "")) or "Open Farm to select a route"
 if self.sightFollow then
  local a=self.sightFollow.a
  write(f.status,"Detour   /   "..a.name)
  hint="Return to resume guidance   /   "..(self:WhereFromYou(a.mapID,a.x,a.y) or "Last known")
 end
 write(f.note,active and s.fieldUntil and s.fieldUntil>GetTime() and s.fieldNote or hint)
 local manual=r and not self.routeEditing and not self.lapClock
 enabledIf(f.pause,not not manual);write(f.pause,r and r.paused and "Resume" or "Pause")
 enabledIf(f.next,not not (manual and not r.paused and #r.stops>1))
 enabledIf(f.map,r~=nil and self.FrameFarmRoute~=nil)
 enabledIf(f.swap,not not (active and self.OtherFarmSpot and #goals==1))
 enabledIf(f.finish,not not (active and not self.lapClock and not self.routeEditing))
 if f.confirm~=s or not active or GetTime()>=(f.expires or 0) then f.confirm=nil;write(f.finish,"Finish") end
 if not f:IsShown() then f:Show() end
 return true
end
