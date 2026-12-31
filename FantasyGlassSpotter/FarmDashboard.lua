local _, ns = ...
local L = ns.L
-- names kept in English in code and saved data, translated where they are drawn
local _ = { L["Planner"], L["Gather"], L["Routes"], L["Sessions"], L["Prices"], L["Review"], L["Field"], L["Route"], L["Use"] }
local function tr(s) if type(s) == "string" then return L[s] end return s end
-- Sample strength is descriptive, not a statistical confidence interval.
function ns:FarmSampleStrength(n)
 if type(n)~="number" or n~=n or n<1 then return L["Unknown"] end
 if n<20 then return L["Low"] elseif n<100 then return L["Medium"] else return L["High"] end
end
-- Rank only native observed sources; sample-adjusted yield is not an hourly estimate.
function ns:RankFarmSources(id, skin)
 if not self:EnsureData() then return {} end
 local data=skin and (self.foreverSkinning or {}) or self.foreverLoot
 local rows={}
 for npc,r in pairs((data or {})[id] or {}) do
  if r[2]>0 and r[1]>=0 and r[1]<=r[2] then
   for map,flat in pairs((self.foreverSpawns or {})[npc] or {}) do
    if #flat>=2 then rows[#rows+1]={npc=npc,map=map,rate=r[1]/r[2],samples=r[2],spots=#flat/2,score=(r[3] or r[1])/(r[2]+20)} end
   end
  end
 end
 table.sort(rows,function(a,b) if a.score~=b.score then return a.score>b.score end if a.samples~=b.samples then return a.samples>b.samples end if a.npc~=b.npc then return a.npc<b.npc end return a.map<b.map end)
 return rows
end
-- Read only a single complete item reference. Never trust link display text.
function ns.FarmLinkID(query)
 local bare=query:match("^%s*(.-)%s*$")
 bare=bare:match("^|c%x%x%x%x%x%x%x%x(.-)|r$") or bare
 local link=bare:match("^|Hitem:(%d+):[^|%c]*|h%[[^|%c]*%]|h$") or bare:match("^|Hitem:(%d+)|h%[[^|%c]*%]|h$") or bare:match("^item:(%d+)$")
 if link and ns.ValidID(tonumber(link)) then return tonumber(link) end
end
function ns:ResolveFarmItem(query,skin)
 if type(query)~="string" then return end
 query=query:match("^%s*(.-)%s*$")
 if query=="" then return end
 if query:find("|",1,true) or query:match("^item:") then return self.FarmLinkID(query) end
 local id=tonumber(query)
 if id then return self.ValidID(id) and id or nil end
 -- Skins can be absent from the normal mob drop index.
 if skin~=nil and self:EnsureData() then
  local source=skin and (self.foreverSkinning or {}) or self.foreverLoot
  local needle=query:lower()
  local exact,partial,nExact,nPartial=nil,nil,0,0
  for candidate in pairs(source or {}) do
   local name=(self:ItemName(candidate) or ""):lower()
   if name==needle then exact=candidate; nExact=nExact+1
   elseif name:find(needle,1,true) then partial=candidate; nPartial=nPartial+1 end
  end
  if nExact==1 then return exact end
  if nExact>1 then return end
  if nPartial==1 then return partial end
  if nPartial>1 then return end
 end
 local matches=self:FindItems(query,300)
 if #matches==1 then return matches[1] end
 for _,candidate in ipairs(matches) do if (self:ItemName(candidate) or ""):lower()==query:lower() then return candidate end end
end
-- Sightings are clusters of player positions, so distance is supporting evidence only.
function ns:FarmLocalComparison(npc,map)
 local mob=self.db and self.db.mobs and self.db.mobs[npc]
 local personal=mob and mob.maps and mob.maps[map]
 local flat=((self.foreverSpawns or {})[npc] or {})[map]
 if not personal or not flat or #flat<2 then return 0,0 end
 local w,h=self.MapYards(map)
 if not w or not h then return nil end
 local near,far=0,0
 for _,p in ipairs(personal) do
  if p.mine==true and not p.others and self.ValidCoordinate(p.x) and self.ValidCoordinate(p.y) then
   local match=false
   for i=1,#flat-1,2 do
    if ((p.x-flat[i]/100)*w)^2+((p.y-flat[i+1]/100)*h)^2<=60^2 then match=true; break end
   end
   if match then near=near+1 else far=far+1 end
  end
 end
 return near,far
end

function ns:RouteForFarmSource(npc,map)
 local flat=((self.foreverSpawns or {})[npc] or {})[map]
 if not flat or #flat<2 then return end
 local points={}
 for j=1,#flat-1,2 do
  points[#points+1]={x=flat[j]/100,y=flat[j+1]/100,db=true,nativeForever=true}
 end
 local est=self.RespawnEstimate and self:RespawnEstimate(npc)
 self:StartRoute({[map]=points},self:NpcName(npc) or tostring(npc),
  {mapID=map,npc=npc,respawn=est,kind="mob",wholeZone=true})
end

-- Shared list and details pane. Build once, then update only the active view.
local panel,dashboard
function ns:ToggleFarmDashboard(target,arg)
 if not self.MakeFarmViews or not self.FarmPreview then
  return self:Print(L["FarmViews.lua is missing. Check the addon TOC and restart the client."])
 end
 if FantasyGlassSpotterFrame and FantasyGlassSpotterFrame:IsShown() then FantasyGlassSpotterFrame:Hide() end
 if panel then
  if dashboard.home and target then
   if panel:IsShown() then dashboard:go(target,arg)
   else dashboard.requested,dashboard.argument=target,arg;panel:Show() end
  elseif target=="Coach" and self.SyncCoach then
   self:SyncCoach()
   if panel:IsShown() then dashboard:open(target)
   else dashboard.active=dashboard.coach;panel:Show() end
  else panel:SetShown(not panel:IsShown()) end
  return
 end
 local T=self.Theme
 local root=T.Window("FantasyGlassSpotterFarmDashboard",840,562,"Spotter","4.3  /  DEV04")
 local f=root
 if self.MakeReforged then
  f=CreateFrame("Frame",nil,root);f:SetAllPoints()
 end
 local ui={views={},entries={},page=1,selected=1}
 dashboard=ui
 local function text(parent,x,y,width,size,role,align)
  local t=T.Text(parent,size,role)
  t:SetPoint("TOPLEFT",x,-y); t:SetWidth(width)
  t:SetJustifyH(align or "LEFT"); t:SetWordWrap(false)
  return t
 end
 local function button(parent,title,x,y,w,h,action,style)
  local b=T.Button(parent,tr(title),w,h,style)
  b:SetPoint("TOPLEFT",x,-y); b:SetScript("OnClick",action)
  return b
 end
 local function plate(x,y,w,h,alpha)
  local t=f:CreateTexture(nil,"BACKGROUND",nil,2)
  t:SetPoint("TOPLEFT",x,-y); t:SetSize(w,h); T.Fill(t,"field",alpha)
 end

 local function release()
  if GameTooltip and GameTooltip.IsOwned and GameTooltip.Hide then
   for _,row in ipairs(ui.entries) do
    if GameTooltip:IsOwned(row.go) or GameTooltip:IsOwned(row.hit) then GameTooltip:Hide(); break end
   end
  end
 end
 root:EnableMouseWheel(true)
 root:SetScript("OnMouseWheel",function(_,d)
  if ui.home and ui.location then return ui.home:wheel(d) end
  if ui.rows and ((d>0 and ui.page>1) or (d<0 and ui.page*9<#ui.rows)) then ui.turn(d>0 and -1 or 1) end
 end)
 -- Directory, advanced controls and main pages are independent. Build each
 -- once on first use so cold opens do not allocate invisible map previews.
 function ui:directory()
  if not self.tools and ns.MakeFarmTools then
   self.tools=ns:MakeFarmTools(root,self,f,{text=text,button=button})
  end
  return self.tools
 end
 if self.MakeFarmTools then
  function ui:tool(id,focus)
   return self:directory():openTool(id,focus)
  end
 end
 local function buildAdvanced()
  if ui.updateHeader then return end
  ui:directory()
  plate(534,94,290,450,.55)
  local top=text(f,273,19,366,11,"dim","RIGHT")
  local session,visibleSession
  local indicator=text(f,self.MakeCoachView and 604 or 535,59,self.MakeCoachView and 216 or 285,11,"dim","RIGHT")
  if self.MakeFarmTools then top:Hide();indicator:Hide() end
  local function header(tooltip)
   local s=self.farmSession
   if ui.home then ui.home:status() end
   visibleSession=s
   local caption=s and "Stop session" or "Start session"
   if session:GetText()~=caption then session:SetText(caption) end
   if self.MakeFarmTools and not tooltip then return end
   if s then
    local q=self:FarmSummary(s,true)
    top:SetText(string.format("%.1f min    /    %d kills    /    %s    /    %.2fg/h priced loot",q.elapsed/60,q.kills,q.net and string.format("%.2fg cash",q.net/10000) or "Cash unavailable",q.auctionNetHourly/10000))
   else
    local last=(self.db.farmHistory or {})[1]
    top:SetText(last and string.format("Last session    %.1f min    /    %d kills    /    %.2fg after fees",last.elapsed/60,last.kills,last.estimate/10000) or "No active session")
   end
   local r=self.route or self.db.farmResume
   local routeLabel=r and string.format("%s   /   %s   /   %d of %d",
    self.route and (r.paused and "Paused" or "Route") or "Resume",self.GetMapName(r.mapID),r.idx,#r.stops)
   indicator:SetText(routeLabel or (self.farmPartyKillAvailable and "Kill events" or "No kill events")
    .."   /   "..(self.farmLootEventAvailable and "Loot" or "No loot events").."   /   "..string.format("%.1f%% fee",self:FarmAuctionFee()))
  end
  ui.updateHeader=header
  session=button(f,"Start session",self.MakeFarmTools and 657 or 650,self.MakeFarmTools and 59 or 12,self.MakeFarmTools and 161 or 138,27,function()
   if visibleSession~=self.farmSession then
    header();ui:message("Session changed. Review the updated controls.");return
   end
   self:FarmCommand(self.farmSession and "stop" or "start")
   header()
   if ui.active.title=="Sessions" or ui.active.title=="Review" or ui.active.title=="Coach" then ui.active:refresh() end
  end,"primary")
  if self.MakeFarmTools then
   session:HookScript("OnEnter",function(b)
    if not GameTooltip then return end
    header(true)
    GameTooltip:SetOwner(b,"ANCHOR_TOP")
    GameTooltip:SetText(top:GetText())
    GameTooltip:AddLine(indicator:GetText(),.66,.88,.82,true)
    GameTooltip:Show()
   end)
   session:HookScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
  end
  local title=text(f,548,106,258,15,"title")
  local subtitle=text(f,548,130,258,12,"accent")
  local preview=self:FarmPreview(f)
  local info={}
  for i=1,8 do info[i]=text(f,548,342+(i-1)*20,258,12,i==1 and "accent" or "text") end
  function ui:detail(label,sub,details,map,points)
   title:SetText(label); subtitle:SetText(sub)
   local art=preview(map,points)
   if map and not art then subtitle:SetText(sub.."  /  Pins only") end
   for i,t in ipairs(info) do
    t:ClearAllPoints(); t:SetPoint("TOPLEFT",548,-(map and 342 or 177)-(i-1)*(map and 20 or 22))
    t:SetText(details[i] or "")
   end
  end
  local note=text(f,16,136,510,11,"dim")
  local counter=text(f,234,526,134,11,"dim","RIGHT")
  ui.counter=counter
  local prev,nextPage
  function ui:message(msg) note:SetText(msg or "") end
  local function pick(index,clicked)
   local record=ui.rows[index]
   if not record then return end
   ui.selected=index
   for _,row in ipairs(ui.entries) do row.hit:SetSelected(row.index==index) end
   ui.describe(record)
   if clicked and ui.click then ui.click(record) end
  end
  local function render()
   release()
   local count=#ui.rows
   local pages=math.max(1,math.ceil(count/9))
   ui.page=math.min(pages,math.max(1,ui.page))
   local offset=(ui.page-1)*9
   for i,row in ipairs(ui.entries) do
    row.index=offset+i
    local record=ui.rows[row.index]
    row.hit:SetShown(record~=nil); row.go:SetShown(record~=nil)
    if record then
     row.label:SetText(record.label); row.sub:SetText(record.sub)
     row.metric:SetText(record.metric); row.go:SetText(record.rowAction or ui.action)
    end
   end
   prev:SetEnabled(ui.page>1); nextPage:SetEnabled(ui.page<pages)
   counter:SetText((ui.active.title=="Review" or ui.active.title=="Coach") and (ui.page.." / "..pages) or string.format("%d results   /   %d of %d",count,ui.page,pages))
   if count==0 then
    ui:detail("No selection","",{"Choose a result to see details."})
   else
    if ui.selected<=offset or ui.selected>offset+9 or not ui.rows[ui.selected] then ui.selected=offset+1 end
    pick(ui.selected)
   end
  end
  function ui:list(rows,msg,action,execute,describe,hover,click,keep)
   if self.present then self:present() end
   self.rows,self.action,self.execute,self.describe=rows,action,execute,describe
   self.hover,self.click=hover,click
   if not keep then self.page,self.selected=1,1 end
   self:message(msg); render()
  end
  function ui:empty(msg) self:list({},msg) end
  for i=1,9 do
   local y=160+(i-1)*38
   local row={}
   ui.entries[i]=row
   plate(16,y,510,36,i%2==0 and .32 or .14)
   row.hit=button(f,"",16,y,428,36,function() pick(row.index,true) end,"ghost")
   row.label=text(row.hit,9,3,301,13,"text")
   row.sub=text(row.hit,9,20,405,11,"dim")
   row.metric=text(row.hit,312,4,106,12,"accent","RIGHT")
   row.go=button(f,"Route",449,y+4,77,28,function()
    local r=ui.rows[row.index]
    if r then pick(row.index); ui.execute(r) end
   end)
   local function enter(b)
    local r=ui.rows[row.index]
    if not r or not GameTooltip then return end
    if ui.hover then ui.hover(b,r)
    elseif GameTooltip.SetOwner and GameTooltip.SetText and GameTooltip.AddLine and GameTooltip.Show then
     GameTooltip:SetOwner(b,"ANCHOR_RIGHT");GameTooltip:SetText(r.label)
     GameTooltip:AddLine(r.sub,.65,.85,1,true)
     GameTooltip:AddLine(r.metric,1,.88,.55,true)
     GameTooltip:Show()
    end
   end
   local function leave(b) if GameTooltip and GameTooltip.IsOwned and GameTooltip.Hide and GameTooltip:IsOwned(b) then GameTooltip:Hide() end end
   for _,b in ipairs({row.go,row.hit}) do b:HookScript("OnEnter",enter); b:HookScript("OnLeave",leave) end
  end
  function ui:selectFarm(index)
   if self.rows[index] then
    self.page=math.ceil(index/9); self.selected=index; render()
   end
  end
  local function turn(delta) ui.page=ui.page+delta; render() end
  ui.turn=turn
  prev=button(f,"Prev",380,518,70,26,function() turn(-1) end)
  nextPage=button(f,"Next",456,518,70,26,function() turn(1) end)
  function ui:view(name)
   local page=CreateFrame("Frame",nil,f)
   page:SetPoint("TOPLEFT",16,-96); page:SetSize(510,28); page:Hide()
   local v={title=name,fields={},frame=page}
   local width=self.maxTabs==8 and 73 or self.maxTabs==7 and 73 or self.maxTabs==6 and 86 or 103
   local x=16+#self.views*width
   if not ns.MakeFarmTools then v.tab=button(f,name,x,51,width-6,29,function() self:open(name) end) end
   self.views[#self.views+1]=v
   function v:button(label,left,width,action,bottom)
    return button(page,label,left,bottom and 422 or 0,width,27,action)
   end
   function v:box(hint,left,width,max,bottom)
    local field=T.SearchBox(page,width,27,hint)
    field:SetPoint("TOPLEFT",left,bottom and -422 or 0); field:SetMaxLetters(max)
    self.fields[#self.fields+1]=field
    return field
   end
   return v
  end
  ui.maxTabs=self.MakeCoachView and 8 or self.MakeFieldView and 7 or self.MakeFarmReview and 6 or 5
  self:MakeFarmViews(ui)
  if self.MakeFarmReview then self:MakeFarmReview(ui) end
  if self.MakeFieldView then
   self:MakeFieldView(ui)
   local function current()return ui.rows and ui.rows[ui.selected]end
   local star=button(f,"Favorite",548,509,83,25,function()ui:message(self:SaveFarmFavorite(current()))end)
   local heat=button(f,"Density",637,509,77,25,function(b)
    local p=self:FarmProfile()
    p.heat=not p.heat; b:SetSelected(p.heat)
    if current() then ui.describe(current()) end
    ui:message(p.heat and "Warmer cells contain more recorded positions." or "Individual pin view.")
   end)
   local mark=button(f,"Mark here",720,509,86,25,function()
    local r=current()
    if not r or r.map~=self.PlayerMapPos() then return ui:message("Choose a resource in your current zone.") end
    ui:message(self:FieldRemember(r.node,false))
   end)
   local detail=ui.detail
   function ui:detail(label,sub,details,map,points)
    detail(self,label,sub,details,map,points)
    local r=current()
    local tab=ui.active.title
    star:SetShown(map~=nil and (tab=="Planner" or tab=="Gather"))
    heat:SetShown(map~=nil and tab~="Coach")
    heat:SetSelected(ns:FarmProfile().heat)
    mark:SetShown(map~=nil and tab=="Gather" and r and r.node~=nil or false)
   end
  end
  if self.MakeCoachView then
   self:MakeCoachView(ui)
   ui.coach=ui.views[#ui.views]
  end
 end
 function ui:open(name,arg,section)
  buildAdvanced()
  local chosen
  for _,v in ipairs(self.views) do if v.title==name then chosen=v;break end end
  if not chosen then
   if not self.location and not self.active then self:go("Farm") end
   return
  end
  if self.home then
   self.location=nil;self.home:hide();f:Show()
  end
  for _,v in ipairs(self.views) do
   local on=v.title==name
   if on then self.active=v end
   for _,field in ipairs(v.fields) do field:ClearFocus() end
   if v.tab then v.tab:SetSelected(on) end
   v.frame:SetShown(on)
  end
  if section and self.active.enter then self.active:enter(section) end
  local compact=name=="Review" or name=="Coach"
  local counter=self.counter
  counter:ClearAllPoints()
  counter:SetPoint("TOPLEFT",name=="Coach" and 331 or compact and 293 or 234,-526)
  counter:SetWidth(name=="Coach" and 46 or compact and 75 or 134)
  if ns.ProfileCall then
   local ok,err=ns:ProfileCall("dashboard",self.active.refresh,self.active,arg)
   if not ok then ns:LogError("farm view",err);self:empty(L["View unavailable. Check /fgs diag."]) end
  else self.active:refresh(arg) end
  self.updateHeader()
 end
 if self.MakeReforged then
  function ui:go(name,arg)
   if name=="Home" and not ns.MakeFarmHome then name="Farm" end
   if name=="PlanHome" then
    local c=ns:FarmProfile().coach
    name=not ns:SimpleView() and (self.advancedPlan or c.key or c.checkpoint or ns.route or ns.db.farmResume or next(ns.db.savedRoutes or {})) and "Plan" or "Quick"
   end
   if name=="Quick" and not ns.MakeQuickPlan then
    ns:Print("Quick plan is missing. Open /fgs check to check both folders.")
    name="Plan"
   end
   if name=="Plan" then self.advancedPlan=true elseif name=="Quick" then self.advancedPlan=nil end
   if name=="Picks" and not ns.MakeFarmInsights then return ns:Print("Picks is missing. Run /fgs check and verify both folders.") end
   if name=="Tool" then return self:tool(arg) end
   if name=="Plan" or name=="Farm" or name=="Summary" or name=="Tools" or name=="Group" or name=="Settings" or name=="Picks" or name=="Quick" or name=="Home" then
    release()
    if self.active then
     for _,field in ipairs(self.active.fields) do field:ClearFocus() end
     self.active.frame:Hide()
    end
    self.active=nil;self.location=name;f:Hide()
    self.home:show(name,arg)
   else
    if name=="Coach" then buildAdvanced();ns:SyncCoach() end
    self:open(name,arg)
   end
  end
  ui.home=self:MakeReforged(root,ui)
  f:Hide()
 end
 local function fit()
  local target=(self.db.settings and self.db.settings.windowScale) or 1
  if UIParent and UIParent.GetWidth and UIParent.GetHeight then
   local w,h=UIParent:GetWidth(),UIParent:GetHeight()
   if w>0 and h>0 then target=math.min(target,w/864,h/586) end
  end
  root:SetScale(target)
 end
 ui.fit=fit
 local function show()
  fit()
  if ui.home then
   if not ui.requested and not ui.location and ui.active then
    return ui:open(ui.active.title)
   end
   local page=ui.requested or ui.location or (ns.FarmLanding and ns:FarmLanding()) or "Farm"
   if not ui.requested and page=="Home" and ns.FarmLanding then page=ns:FarmLanding() end
   local argument=ui.argument
   ui.requested,ui.argument=nil,nil
   ui:go(page,argument)
  else ui:open(ui.active and ui.active.title or "Planner") end
 end
 root:SetScript("OnShow",show)
 root:SetScript("OnHide",function()
  release()
  if ui.location then ui.home:hide();return end
  if ui.active then for _,field in ipairs(ui.active.fields) do field:ClearFocus() end end
 end)
 ns.OptionalEvent(root,"DISPLAY_SIZE_CHANGED"); ns.OptionalEvent(root,"UI_SCALE_CHANGED")
 root:SetScript("OnEvent",function()
  fit()
  if ui.location=="Settings" then ui.home:resize() end
 end)
 local elapsed=0
 root:SetScript("OnUpdate",function(_,dt)
  if ui.active and ui.active.update then ui.active:update(dt) end
  elapsed=elapsed+dt
  if elapsed<1 then return end
  elapsed=0
  if ui.location then
   local ok,err=ns:ProfileCall("dashboard",ui.home.tick,ui.home)
   if not ok then ns:LogError("dashboard",err);root:Hide() end
   return
  end
  if not ui.active then return end
  ui.updateHeader()
  if ui.active.tick then ui.active:tick() end
 end)
 ui.requested,ui.argument=target,arg
 show()
 panel=root
end
