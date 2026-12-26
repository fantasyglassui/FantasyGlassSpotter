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
function ns:ResolveFarmItem(query,skin)
 if type(query)~="string" then return end
 query=query:match("^%s*(.-)%s*$")
 if query=="" then return end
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
function ns:ToggleFarmDashboard(target)
 if not self.MakeFarmViews or not self.FarmPreview then
  return self:Print(L["FarmViews.lua is missing. Check the addon TOC and restart the client."])
 end
 if panel then
  if target=="Coach" and self.SyncCoach then
   self:SyncCoach()
   if panel:IsShown() then dashboard:open(target)
   else dashboard.active=dashboard.coach;panel:Show() end
  else panel:SetShown(not panel:IsShown()) end
  return
 end
 local T=self.Theme
 local f=T.Window("FantasyGlassSpotterFarmDashboard",840,562,L["Farming"])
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
 plate(534,94,290,450,.55)
 local top=text(f,180,13,458,12,"dim","RIGHT")
 local session
 local indicator=text(f,self.MakeCoachView and 604 or 535,59,self.MakeCoachView and 216 or 285,11,"dim","RIGHT")
 local function header()
  local s=self.farmSession
  if s then
   local q=self:FarmSummary(s,true)
   top:SetText(string.format(L["%.1f min    /    %d kills    /    %.2fg cash    /    %.2fg/h priced loot"],q.elapsed/60,q.kills,q.net/10000,q.auctionNetHourly/10000))
  else
   local last=(self.db.farmHistory or {})[1]
   top:SetText(last and string.format(L["Last session    %.1f min    /    %d kills    /    %.2fg after fees"],last.elapsed/60,last.kills,last.estimate/10000) or L["No active session"])
  end
  local r=self.route or self.db.farmResume
  local routeLabel=r and string.format("%s   /   %s   /   %d of %d",
   self.route and (r.paused and L["Paused"] or L["Route"]) or L["Resume"],self.GetMapName(r.mapID),r.idx,#r.stops)
  indicator:SetText(routeLabel or (self.farmPartyKillAvailable and L["Kill events"] or L["No combat events"])
   .."   /   "..(self.farmLootEventAvailable and L["Loot"] or L["No loot events"]).."   /   "..string.format(L["%.1f%% fee"],self:FarmAuctionFee()))
  local caption=s and L["Stop session"] or L["Start session"]
  if session:GetText()~=caption then session:SetText(caption) end
 end
 ui.updateHeader=header
 session=button(f,L["Start session"],650,7,138,27,function()
  self:FarmCommand(self.farmSession and "stop" or "start")
  header()
  if ui.active.title=="Sessions" or ui.active.title=="Review" or ui.active.title=="Coach" then ui.active:refresh() end
 end,"primary")
 local title=text(f,548,106,258,15,"title")
 local subtitle=text(f,548,130,258,12,"accent")
 local preview=self:FarmPreview(f)
 local info={}
 for i=1,8 do info[i]=text(f,548,342+(i-1)*20,258,12,i==1 and "accent" or "text") end
 function ui:detail(label,sub,details,map,points)
  title:SetText(tr(label)); subtitle:SetText(tr(sub))
  local art=preview(map,points)
  if map and not art then subtitle:SetText(sub..L["  /  Pins only"]) end
  for i,t in ipairs(info) do
   t:ClearAllPoints(); t:SetPoint("TOPLEFT",548,-(map and 342 or 177)-(i-1)*(map and 20 or 22))
   t:SetText(tr(details[i]) or "")
  end
 end
 local note=text(f,16,136,510,11,"dim")
 local counter=text(f,234,526,134,11,"dim","RIGHT")
 local prev,nextPage
 local function release()
  if GameTooltip and GameTooltip.IsOwned and GameTooltip.Hide then
   for _,row in ipairs(ui.entries) do
    if GameTooltip:IsOwned(row.go) or GameTooltip:IsOwned(row.hit) then GameTooltip:Hide(); break end
   end
  end
 end
 function ui:message(msg) note:SetText(tr(msg) or "") end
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
    row.metric:SetText(record.metric); row.go:SetText(tr(record.rowAction or ui.action))
   end
  end
  prev:SetEnabled(ui.page>1); nextPage:SetEnabled(ui.page<pages)
  counter:SetText((ui.active.title=="Review" or ui.active.title=="Coach") and (ui.page.." / "..pages) or string.format(L["%d results   /   %d of %d"],count,ui.page,pages))
  if count==0 then
   ui:detail(L["No selection"],"",{L["Choose a result to see details."]})
  else
   if ui.selected<=offset or ui.selected>offset+9 or not ui.rows[ui.selected] then ui.selected=offset+1 end
   pick(ui.selected)
  end
 end
 function ui:list(rows,msg,action,execute,describe,hover,click,keep)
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
  row.go=button(f,L["Route"],449,y+4,77,28,function()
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
 prev=button(f,L["Prev"],380,518,70,26,function() turn(-1) end)
 nextPage=button(f,L["Next"],456,518,70,26,function() turn(1) end)
 f:EnableMouseWheel(true)
 f:SetScript("OnMouseWheel",function(_,d)
  if (d>0 and ui.page>1) or (d<0 and ui.page*9<#ui.rows) then turn(d>0 and -1 or 1) end
 end)
 function ui:view(name)
  local page=CreateFrame("Frame",nil,f)
  page:SetPoint("TOPLEFT",16,-96); page:SetSize(510,28); page:Hide()
  local v={title=name,fields={},frame=page}
  local width=self.maxTabs==8 and 73 or self.maxTabs==7 and 73 or self.maxTabs==6 and 86 or 103
  local x=16+#self.views*width
  v.tab=button(f,name,x,51,width-6,29,function() self:open(name) end)
  self.views[#self.views+1]=v
  function v:button(label,left,width,action,bottom)
   return button(page,label,left,bottom and 422 or 0,width,27,action)
  end
  function v:box(hint,left,width,max,bottom)
   local field=T.SearchBox(page,width,27,tr(hint))
   field:SetPoint("TOPLEFT",left,bottom and -422 or 0); field:SetMaxLetters(max)
   self.fields[#self.fields+1]=field
   return field
  end
  return v
 end
 function ui:open(name,arg)
  for _,v in ipairs(self.views) do
   local on=v.title==name
   if on then self.active=v end
   for _,field in ipairs(v.fields) do field:ClearFocus() end
   v.tab:SetSelected(on); v.frame:SetShown(on)
  end
  local compact=name=="Review" or name=="Coach"
  counter:ClearAllPoints()
  counter:SetPoint("TOPLEFT",name=="Coach" and 331 or compact and 293 or 234,-526)
  counter:SetWidth(name=="Coach" and 46 or compact and 75 or 134)
  if ns.ProfileCall then
   local ok,err=ns:ProfileCall("dashboard",self.active.refresh,self.active,arg)
   if not ok then ns:LogError("farm view",err);self:empty(L["View unavailable. Check /fgs diag."]) end
  else self.active:refresh(arg) end
  header()
 end
 ui.maxTabs=self.MakeCoachView and 8 or self.MakeFieldView and 7 or self.MakeFarmReview and 6 or 5
 self:MakeFarmViews(ui)
 if self.MakeFarmReview then self:MakeFarmReview(ui) end
 if self.MakeFieldView then
  self:MakeFieldView(ui)
  local function current()return ui.rows and ui.rows[ui.selected]end
  local star=button(f,L["Favorite"],548,509,83,25,function()ui:message(self:SaveFarmFavorite(current()))end)
  local heat=button(f,L["Density"],637,509,77,25,function(b)
   local p=self:FarmProfile()
   p.heat=not p.heat; b:SetSelected(p.heat)
   if current() then ui.describe(current()) end
   ui:message(p.heat and L["Warmer cells contain more recorded positions."] or L["Individual pin view."])
  end)
  local mark=button(f,L["Mark here"],720,509,86,25,function()
   local r=current()
   if not r or r.map~=self.PlayerMapPos() then return ui:message(L["Choose a resource in your current zone."]) end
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
  if target=="Coach" then ui.active=ui.coach end
 end
 local function fit()
  local target=(self.db.settings and self.db.settings.windowScale) or 1
  if UIParent and UIParent.GetWidth and UIParent.GetHeight then
   local w,h=UIParent:GetWidth(),UIParent:GetHeight()
   if w>0 and h>0 then target=math.min(target,w/864,h/586) end
  end
  f:SetScale(target)
 end
 local function show()
  fit(); ui:open(ui.active and ui.active.title or "Planner")
 end
 f:SetScript("OnShow",show)
 f:SetScript("OnHide",function()
  release()
  for _,field in ipairs(ui.active.fields) do field:ClearFocus() end
 end)
 f:RegisterEvent("DISPLAY_SIZE_CHANGED"); f:RegisterEvent("UI_SCALE_CHANGED")
 f:SetScript("OnEvent",fit)
 local elapsed=0
 f:SetScript("OnUpdate",function(_,dt)
  if ui.active.update then ui.active:update(dt) end
  elapsed=elapsed+dt
  if elapsed<1 then return end
  elapsed=0; header()
  if ui.active.tick then ui.active:tick() end
 end)
 show()
 panel=f
end
