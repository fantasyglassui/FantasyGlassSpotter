-- Only the following scalar display and alert settings may cross scopes.
-- No live tables, player data, group permissions or session choices are copied.
local _,ns=...
local fields,byKey={},{}
local function field(key,title,default,values)
 local f={key=key,title=title,default=default,values=values}
 fields[#fields+1]=f;byKey[key]=f
end
field("glassPalette","Palette","Mint",{"Mint","Tide","Ember","Contrast"})
field("fguiTheme","Fantasy Glass UI",false)
field("windowScale","Scale",1,{.5,2})
field("compact","Compact library",false)
field("trackerFolded","Fold tracker",false)
field("trackerLocked","Lock tracker",false)
field("timerPanel","Rare timers",true)
field("goldPanel","Gold per hour",true)
field("panelLocked","Lock panels",false)
field("minimapButton","Minimap button",true)
field("glassPins","Glass pins",true)
field("pinSize","Pin size",14,{8,32})
field("worldmap","World map mobs",true)
field("minimap","Minimap mobs",true)
field("nodeWorldmap","World map nodes",true)
field("nodeMinimap","Minimap nodes",true)
field("nodesMySkill","Skill filter",true)
field("routes","Patrol lines",true)
field("edgeArrow","Edge arrow",true)
field("mapSearch","Map search",true)
field("livePins","Live rare pins",true)
field("rareAlerts","Rare alerts","all",{"all","watchlist","off"})
field("rareCooldown","Repeat delay",10,{0,240})
field("alert","Tracked alerts",true)
field("sound","Alert sounds",true)
field("flashTaskbar","Taskbar flash",true)
field("groupRareAlerts","Group rares",true)
field("nameplateTags","Nameplate tags",true)
field("tooltipLines","Tooltip details",true)
field("fguiToasts","Glass notices",false)

local function valid(f,v)
 if type(v)~=type(f.default) then return false end
 if type(v)=="number" then
  return v>=f.values[1] and v<=f.values[2] and (f.key=="windowScale" or v%1==0)
 elseif type(v)=="string" then
  for _,value in ipairs(f.values) do if value==v then return true end end
  return false
 end
 return true
end
local function snapshot(s)
 local t={}
 for _,f in ipairs(fields) do
  local v=s[f.key]
  if not valid(f,v) then v=f.default end
  t[f.key]=v
 end
 return t
end
local function equal(a,b)
 if not a or not b then return a==b end
 for _,f in ipairs(fields) do if a[f.key]~=b[f.key] then return false end end
 return true
end
local function display(k,v)
 if type(v)=="boolean" then return v and "On" or "Off" end
 if k=="windowScale" then return math.floor(v*100+.5).."%" end
 if k=="pinSize" then return v.." px" end
 if k=="rareCooldown" then return v.." min" end
 if k=="rareAlerts" then return ({all="All",off="Off",watchlist="Watchlist"})[v] end
 return v
end
function ns:InterfaceOptions()return snapshot(self.db.settings)end
function ns:InterfaceMatches(previous)
 local s=self.db.settings
 for _,f in ipairs(fields) do
  local v=s[f.key]
  if not valid(f,v) then v=f.default end
  if v~=previous[f.key] then return false end
 end
 return true
end
function ns:InterfaceLabel(k,v)return display(k,v)end

local undo
local function repaint()
 ns.Theme.Refresh();ns.Theme.Repaint()
end
local function refresh(a,b)
 local scope=not a
 if scope or a.glassPalette~=b.glassPalette or a.fguiTheme~=b.fguiTheme then repaint() end
 if scope or a.timerPanel~=b.timerPanel or a.panelLocked~=b.panelLocked then ns:UpdateTimerPanel() end
 if scope or a.goldPanel~=b.goldPanel or a.panelLocked~=b.panelLocked then ns:UpdateGoldPanel() end
 if scope or a.trackerFolded~=b.trackerFolded or a.windowScale~=b.windowScale then
  ns:RefreshFarmTracker();ns:FitFarmTracker()
 end
 if not scope then ns:Notify() end -- scope switching already sends a single notification
end
function ns:InterfaceScopeChanged()
 undo=nil
 refresh()
end
local startup=CreateFrame("Frame")
startup:RegisterEvent("PLAYER_LOGIN")
startup:SetScript("OnEvent",function(f)
 if ns.db and not ns:UsesCharacterSettings() then
  if ns.db.settings.glassPalette~="Mint" then repaint() end
  -- Character settings refresh the panel when their scope is applied.
  -- Account settings need the same restore after a reload.
  local s=ns.db.goldSession
  if ns.db.settings.goldPanel and s and (s.running or (s.items and next(s.items)) or (s.money or 0)>0) then
   ns:UpdateGoldPanel()
  end
 end
 f:UnregisterEvent("PLAYER_LOGIN")
end)

local function write(before,after,remember)
 local live=ns.db.settings
 for _,f in ipairs(fields) do
  local k=f.key
  if before[k]~=after[k] then live[k]=after[k] end
 end
 undo=remember and {scope=live,before=before,after=after} or nil
 refresh(before,after)
end
function ns:SetInterfaceOption(key,value)
 local f=byKey[key]
 if not f or not valid(f,value) then return false end
 local before,after=snapshot(self.db.settings),snapshot(self.db.settings)
 after[key]=value
 if key=="glassPalette" then after.fguiTheme=false end
 if not equal(before,after) then write(before,after,false) end
 return true
end
function ns:CanUndoInterface()
 return undo~=nil and undo.scope==self.db.settings and self:InterfaceMatches(undo.after)
end
function ns:UndoInterface()
 if not self:CanUndoInterface() then return false end
 write(undo.after,undo.before,false)
 return true
end

-- Templates are display-only. They deliberately leave AH scans, prices,
-- route advancement, tracked resources and permission switches alone.
local templates={
 {name="Gathering",patch={nodeWorldmap=true,nodeMinimap=true,nodesMySkill=true,
  goldPanel=true,timerPanel=false,rareAlerts="watchlist",glassPins=true,trackerFolded=false}},
 {name="Rare watch",patch={livePins=true,worldmap=true,minimap=true,timerPanel=true,
  rareAlerts="all",alert=true,goldPanel=false,nameplateTags=true,edgeArrow=true}},
 {name="Quiet farm",patch={alert=false,sound=false,flashTaskbar=false,rareAlerts="off",
  groupRareAlerts=false,timerPanel=false,trackerFolded=true,goldPanel=true}},
 {name="Defaults",reset=true}
}
local limit=12
local function nameOf(v)
 if type(v)~="string" or #v>128 or v:find("[%c|]") then return end
 v=v:gsub("^%s+",""):gsub("%s+$",""):gsub("%s+"," ")
 if #v>0 and #v<=32 then return v end
end
local function validProfile(p)
 if type(p)~="table" or p.version~=1 or not nameOf(p.name) or type(p.values)~="table" then return false end
 for _,f in ipairs(fields) do if not valid(f,p.values[f.key]) then return false end end
 return true
end
function ns:InterfaceProfiles()
 local rows={}
 for i,t in ipairs(templates) do rows[#rows+1]={name=t.name,id=-i,template=true} end
 local saved=self.db.interfaceProfiles
 if type(saved)=="table" then
  for i=1,limit do
   local p=saved[i]
   if validProfile(p) then rows[#rows+1]={id=i,name=nameOf(p.name)} end
  end
 end
 return rows
end
function ns:SaveInterfaceProfile(raw)
 local name=nameOf(raw)
 if not name then return nil,"Use 1 to 32 bytes without control characters or bars." end
 for _,p in ipairs(self:InterfaceProfiles()) do
  if p.name:lower()==name:lower() then return nil,"Name in use. Select that profile to update it." end
 end
 local saved=self.db.interfaceProfiles
 if saved==nil then saved={};self.db.interfaceProfiles=saved end
 if type(saved)~="table" then return nil,"Profile storage is unreadable." end
 for i=1,limit do
  if saved[i]==nil then
   saved[i]={name=name,version=1,values=snapshot(self.db.settings)}
   return i,"Saved "..name.."."
  end
 end
 return nil,"All 12 slots are in use. Update or delete a profile."
end
local function changes(before,after)
 local list={}
 for _,f in ipairs(fields) do
  local k=f.key
  if before[k]~=after[k] then
   list[#list+1]={title=f.title,from=display(k,before[k]),to=display(k,after[k])}
  end
 end
 return list
end
function ns:PreviewInterface(id,op)
 if type(id)~="number" or id%1~=0 or id==0 or id>limit then return end
 op=op or "Apply"
 if op~="Apply" and op~="Update" and op~="Delete" then return end
 local scope=self.db.settings
 local before=snapshot(scope)
 local values,name,record
 if id<0 then
  local t=templates[-id]
  if not t or op~="Apply" then return end
  values=snapshot(t.reset and {} or scope)
  for k,v in pairs(t.patch or {}) do values[k]=v end
  name=t.name
 else
  local saved=self.db.interfaceProfiles
  record=type(saved)=="table" and saved[id]
  if not validProfile(record) then return end
  name=nameOf(record.name);values=snapshot(record.values)
 end
 local list=op=="Update" and changes(values,before) or changes(before,values)
 return {id=id,op=op,name=name,scope=scope,record=record,current=before,values=values,
  changes=list,expires=GetTime()+20}
end
function ns:CommitInterface(p)
 if type(p)~="table" then return false,"Select a profile." end
 local q=self:PreviewInterface(p.id,p.op)
 if not q or type(p.expires)~="number" or not (GetTime()<=p.expires) or q.record~=p.record or
    q.scope~=p.scope or q.name~=p.name or not equal(q.current,p.current) or not equal(q.values,p.values) then
  return false,"Preview changed or expired. Review the profile again."
 end
 if q.op=="Delete" then
  self.db.interfaceProfiles[q.id]=nil
  return true,"Deleted "..q.name..". Current settings were kept."
 end
 if #q.changes==0 then return false,"Already matches your settings." end
 if q.op=="Update" then
  q.record.values=q.current
  return true,"Updated "..q.name.."."
 end
 write(q.current,q.values,true)
 return true,"Applied "..q.name..". Undo is available until your next edit."
end
