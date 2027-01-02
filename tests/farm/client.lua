-- Load both TOCs in order and use the real Theme and FGUI bridge with mock client widgets.
-- DEV47_PATH and DEV47_BASE optionally point to separate addon roots with trailing slashes.
local clock=100
local function boot(root,mode)
for k in pairs(_G) do
 if k:match("^FantasyGlassSpotter") and k~="FantasyGlassSpotterDB" and k~="FantasyGlassSpotterFarmDB" then _G[k]=nil end
end
local ns={}
local frames,log={},{}
ns.testRestrictedAttempts=0
local function noop()end
local widget={}
widget.__index=widget
for method in ([[
 SetPoint ClearAllPoints SetAllPoints SetVertexColor SetShadowOffset SetShadowColor SetJustifyH
 SetFrameStrata SetMovable EnableMouse EnableMouseWheel SetClampedToScreen RegisterForDrag
 SetAlpha SetTexture SetColorTexture SetTexCoord SetDesaturated SetMaxLetters SetAutoFocus
 SetTextInsets SetWordWrap SetClipsChildren SetGradient SetScale SetFrameLevel StartMoving
 StopMovingOrSizing RegisterForClicks SetHighlightTexture SetBackdrop
]]):gmatch("%S+") do widget[method]=noop end
function CreateFrame(kind,name,parent)
 local f=setmetatable({kind=kind,parent=parent,events={},scripts={},shown=true,enabled=true},widget)
 if name then _G[name]=f end
 frames[#frames+1]=f
 return f
end
function widget:CreateTexture() return CreateFrame("Texture",nil,self) end
function widget:CreateFontString()return CreateFrame("FontString",nil,self) end
function widget:SetSize(w,h)self.w=w;self.h=h end
function widget:GetWidth()return self.w or 0 end
function widget:GetHeight()return self.h or 0 end
function widget:SetWidth(w)self.w=w end
function widget:SetHeight(h)self.h=h end
function widget:SetFontString(fs)self.fs=fs end
function widget:SetText(t,...)assert(select("#",...)==0);self.text=t;if self.fs then self.fs.text=t end end
function widget:GetText()return self.text or "" end
function widget:SetTextColor(r,g,b)assert(type(r)=="number" and type(g)=="number" and type(b)=="number") end
function widget:SetFont(path,size)assert(type(path)=="string" and #path>0);self.size=size;return true end
function widget:GetStringWidth()return #self:GetText()*(self.size or 12)*.48 end
function widget:IsEnabled()return self.enabled end
function widget:SetEnabled(on)self.enabled=on end
function widget:IsShown()return self.shown end
function widget:SetShown(v)
 if self.shown==v then return end
 self.shown=v
 local fn=self.scripts[v and "OnShow" or "OnHide"]
 if fn then fn(self) end
end
function widget:Show()self:SetShown(true)end
function widget:Hide()self:SetShown(false)end
function widget:ClearFocus()end
function widget:HasFocus()return false end
function widget:RegisterEvent(e)
 if e=="COMBAT_LOG_EVENT_UNFILTERED" or e=="COMBAT_LOG_EVENT" or e=="COMBAT_LOG_APPLY_FILTER_SETTINGS" or e=="COMBAT_LOG_REFILTER_ENTRIES" or e=="UNIT_PING_PIN_ADDED" or e=="UNIT_PING_PIN_REMOVED" then
  ns.testRestrictedAttempts=ns.testRestrictedAttempts+1
  error("Restricted Forever registration "..e)
 end
 if mode=="no-direct-kills" and e=="PARTY_KILL" then return false end
 if mode=="rc2-limited" and e=="PLAYER_REGEN_ENABLED" then error("Unsupported event "..e) end
 if mode=="rc-limited" then
  if e=="PLAYER_TARGET_CHANGED" or e=="LOOT_CLOSED" or e=="UI_SCALE_CHANGED" or e=="DISPLAY_SIZE_CHANGED" then
   error("Event unavailable "..e)
  end
 end
 if mode=="limited" then
  if e=="GROUP_JOINED" or e=="REPLICATE_ITEM_LIST_UPDATE" or e=="NAME_PLATE_UNIT_ADDED" then error("Unsupported event "..e) end
  if e=="BAG_UPDATE_DELAYED" or e=="LOOT_READY" then return false end
 end
 self.events[e]=true
end
function widget:UnregisterEvent(e)self.events[e]=nil end
function widget:SetScript(k,f)self.scripts[k]=f end
function widget:HookScript(k,f)
 local previous=self.scripts[k]
 self.scripts[k]=function(w,...)if previous then previous(w,...)end; f(w,...)end
end
UIParent=CreateFrame("Frame");UIParent:SetSize(1280,720)
StaticPopupDialogs={};SlashCmdList={};UISpecialFrames={};tinsert=table.insert;strtrim=function(s)return s:match("^%s*(.-)%s*$")end
DEFAULT_CHAT_FRAME={AddMessage=function(_,s)log[#log+1]=s end}
GetBuildInfo=function()return "1.60.1","71542","test",16001 end
GetLocale=function()return mode=="frFR" and "frFR" or mode=="enGB" and "enGB" or "enUS" end
C_Map={GetBestMapForUnit=function()return 1429 end,
 GetPlayerMapPosition=function()return {GetXY=function()return .4,.5 end}end,
 GetMapWorldSize=function()return 4000,3000 end,
 GetMapInfo=function()return {name="Test area"}end}
FantasyGlassUI_API={version="1",GetColor=function()return .8,nil,"invalid" end,GetFonts=function()return "",false end}
local function loadTOC(dir,name,args)
 for line in io.lines(dir..name..".toc") do
  local path=line:match("^([^#].*%.lua)%s*$")
  if path then assert(loadfile(dir..path:gsub("\\","/")))(name,args) end
 end
end
wipe=function(t)for k in pairs(t) do t[k]=nil end;return t end
local pending={}
local function emit(event,...)
 for i=1,#frames do
  local f=frames[i]
  if f.events[event] and f.scripts.OnEvent then f.scripts.OnEvent(f,event,...) end
 end
end
local function advance(sec)
 clock=clock+sec
 for i=#pending,1,-1 do
  if pending[i].at<=clock then table.remove(pending,i).fn() end
 end
end
local function visible(f)
 while f do if not f:IsShown() then return false end;f=f.parent end
 return true
end
local function click(text)
 for _,f in ipairs(frames) do
  if f.kind=="Button" and f:GetText()==text and visible(f) and f:IsEnabled() and f.scripts.OnClick then
   f.scripts.OnClick(f);return
  end
 end
 error("Missing "..text)
end
C_Timer={After=function(sec,fn)pending[#pending+1]={at=clock+sec,fn=fn}end}
InCombatLockdown=function()return false end
GetTime=function()return clock end
time=function()return 1797900000+clock end
GetMoney=function()return 3000 end
UnitGUID=function(unit)if unit=="player" then return "Player-1-1" end end
LOOT_ITEM_SELF_MULTIPLE="You receive %sx%d."
Minimap=CreateFrame("Frame");Minimap:SetSize(160,160)
for method in ([[
 SetNormalTexture SetPushedTexture SetDisabledTexture SetMask SetDrawLayer SetBlendMode
 SetRotation SetHorizTile SetVertTile SetSnapToPixelGrid SetTexelSnappingBias AddMaskTexture
 SetGradientAlpha SetVertexOffset SetTextureSliceMargins SetTextureSliceMode SetColorRGB
 SetParent SetResizable SetResizeBounds SetHitRectInsets EnableKeyboard SetPropagateKeyboardInput
 SetUserPlaced SetFontObject SetIndentedWordWrap SetNonSpaceWrap SetSpacing SetMaxLines
 SetMouseClickEnabled SetMouseMotionEnabled SetShownDummy SetDisabledFontObject SetNormalFontObject
 SetHighlightFontObject SetScrollChild SetVerticalScroll SetMultiLine SetCursorPosition
 SetJustifyV SetNumeric SetAlphaGradient SetIgnoreParentScale SetFixedFrameStrata
]]):gmatch("%S+") do widget[method]=noop end
function widget:CreateMaskTexture()return CreateFrame("Texture",nil,self)end
function widget:GetParent()return self.parent end
function widget:GetFrameLevel()return 2 end
function widget:GetStringHeight()return self.size or 12 end
function widget:GetEffectiveScale()return 1 end
function widget:GetScale()return 1 end
function widget:GetCenter()return 500,400 end
function widget:GetPoint()return "CENTER",UIParent,"CENTER",0,0 end
function widget:IsMouseOver()return false end
function widget:SetFormattedText(s,...)self:SetText(string.format(s,...))end
function widget:GetFontString()return self.fs end
function strsplit(sep,s)
 local arr={}
 for v in (s..sep):gmatch("(.-)"..sep)do arr[#arr+1]=v end
 return (unpack or table.unpack)(arr)
end
strlower=string.lower;strupper=string.upper
date=os.date;GetServerTime=function()return time()end
UnitName=function()return "Tester" end
UnitFactionGroup=function()return "Alliance" end
UnitLevel=function()return 30 end
GetRealmName=function()return "Test" end
UnitExists=function()return false end
IsInGroup=function()return false end
IsInRaid=IsInGroup;IsInGuild=IsInGroup
C_Timer.NewTicker=function()return {Cancel=noop}end
C_Timer.NewTimer=function(_,fn) return {Cancel=noop}end
CreateColor=function(...)return {...}end
GetCVar=function()return "0"end
GetCVarBool=function()return false end
GetPhysicalScreenSize=function()return 1920,1080 end
GetScreenWidth=function()return 1280 end
GetScreenHeight=function()return 720 end
GetMoneyString=tostring

local function version(name,field)
 for line in io.lines(root..name.."/"..name..".toc") do
  local key,v=line:match("^## ([^:]+):%s*(.-)%s*$")
  if key==(field or "Version") then return v end
 end
 if not field then error("Missing version in "..name) end
end
assert(version("FantasyGlassSpotter")==version("FantasyGlassSpotter_Data"))
if version("FantasyGlassSpotter")=="2.3.2" then FantasyGlassUI_API=nil end
C_AddOns={GetAddOnMetadata=version,LoadAddOn=function(name)
 if mode=="disabled" then return nil,"DISABLED" end
 loadTOC(root..name.."/",name,{})
 -- the pack alone: players' records change with every nightly merge (mode "players" keeps them)
 if mode~="players" then ns.communityLoot,ns.communitySkins=nil,nil end
 if mode=="mixed" then ns.fieldIndex={version="33"} end
 return true
end}
if mode=="legacy" then
 GetAddOnMetadata,LoadAddOn=version,C_AddOns.LoadAddOn
 C_AddOns=nil
end
if mode=="rc2-limited" then
 C_Timer=nil
 InCombatLockdown=function()return true end
elseif mode=="timer-stub" then
 C_Timer.After=function()error("No timer service")end
end
loadTOC(root.."FantasyGlassSpotter/","FantasyGlassSpotter",ns)
emit("ADDON_LOADED","FantasyGlassSpotter")
emit("PLAYER_LOGIN")
advance(5);advance(20)
assert(ns.db and ns.db.settings and FantasyGlassSpotterMinimapButton)
return ns,assert(SlashCmdList.FANTASYGLASSSPOTTER),emit,advance,click,frames
end

local function clean(ns)
 if #ns.errorLog>0 then error(tostring(ns.errorLog[1].msg)) end
end
local function copy(t,seen)
 if type(t)~="table" then
  assert(type(t)=="string" or type(t)=="number" or type(t)=="boolean")
  return t
 end
 assert(not seen[t]);seen[t]=true
 local n={}
 for k,v in pairs(t) do n[copy(k,seen)]=copy(v,seen) end
 seen[t]=nil
 return n
end
local function logout(ns,emit)
 emit("PLAYER_LOGOUT");emit("PLAYER_LOGOUT")
 clean(ns)
 FantasyGlassSpotterDB=copy(FantasyGlassSpotterDB,{})
 if FantasyGlassSpotterFarmDB then FantasyGlassSpotterFarmDB=copy(FantasyGlassSpotterFarmDB,{}) end
end
if ...=="harness" then return boot,logout,clean end
local root=DEV47_PATH or "../"
local base=os.getenv("FGS_31_DEV22") or os.getenv("FGS_31_DEV21") or os.getenv("FGS_31_DEV20") or os.getenv("FGS_31_DEV19") or os.getenv("FGS_31_DEV18") or os.getenv("FGS_31_DEV17") or os.getenv("FGS_31_DEV16") or os.getenv("FGS_31_DEV15") or os.getenv("FGS_31_DEV14") or os.getenv("FGS_31_DEV13") or os.getenv("FGS_31_DEV12") or os.getenv("FGS_31_DEV11") or os.getenv("FGS_31_DEV10") or os.getenv("FGS_31_DEV09") or os.getenv("FGS_31_DEV08") or os.getenv("FGS_31_DEV07") or os.getenv("FGS_31_DEV06") or os.getenv("FGS_31_DEV05") or os.getenv("FGS_31_DEV04") or os.getenv("FGS_31_DEV03") or os.getenv("FGS_31_DEV02") or os.getenv("FGS_31_DEV01") or os.getenv("FGS_30") or os.getenv("FGS_232") or root
FantasyGlassSpotterDB=nil
FantasyGlassSpotterFarmDB=nil
base=os.getenv("FGS_40_RC3") or os.getenv("FGS_40_RC2") or os.getenv("FGS_40_RC1") or os.getenv("FGS_40_DEV14") or os.getenv("FGS_40_DEV13") or os.getenv("FGS_40_DEV12") or os.getenv("FGS_40_DEV11") or os.getenv("FGS_40_DEV10") or os.getenv("FGS_40_DEV09") or os.getenv("FGS_40_DEV08") or os.getenv("FGS_40_DEV07") or os.getenv("FGS_40_DEV06") or os.getenv("FGS_40_DEV05") or os.getenv("FGS_40_DEV04") or os.getenv("FGS_40_DEV03") or os.getenv("FGS_40_DEV02") or os.getenv("FGS_40_DEV01") or base
local n,cmd,emit,advance,click=boot(base)
if os.getenv("FGS_40_DEV01") then assert(n.version=="4.3.1" and n.FieldAdvice and not n.MakeFarmTools) end
if os.getenv("FGS_40_DEV02") then assert(n.version=="4.3.1" and n.MakeFarmTools and not n.FarmDestination) end
if os.getenv("FGS_40_DEV03") then assert(n.version=="4.3.1" and n.FarmDestination and not n.PlanBook) end
if os.getenv("FGS_40_DEV04") then assert(n.version=="4.3.1" and n.PlanBook and not n.LiveLedger) end
if os.getenv("FGS_40_DEV05") then assert(n.version=="4.3.1" and n.LiveLedger and not n.MakeLibrary) end
if os.getenv("FGS_40_DEV06") then assert(n.version=="4.3.1" and n.MakeLibrary and not n.MakeSpawnBook) end
if os.getenv("FGS_40_DEV07") then assert(n.version=="4.3.1" and n.MakeSpawnBook and not n.MakeGatherBook) end
if os.getenv("FGS_40_DEV08") then assert(n.version=="4.3.1" and n.MakeGatherBook and not n.MakeGroupView) end
if os.getenv("FGS_40_DEV09") then assert(n.version=="4.3.1" and n.MakeGroupView and not n.MakeSettingsView) end
if os.getenv("FGS_40_DEV10") then assert(n.version=="4.3.1" and n.MakeSettingsView and not n.PerformanceView) end
if os.getenv("FGS_40_DEV11") then assert(n.version=="4.3.1" and n.PerformanceView and not n.CheckInstallation) end
if os.getenv("FGS_40_DEV12") then assert(n.version=="4.3.1" and n.ReforgedBuild=="Reforged DEV12" and not n.ClientCompatibility) end
if os.getenv("FGS_40_RC3") then assert(n.version=="4.3.1" and n.ReforgedBuild=="Reforged RC3" and n.ReadUnitGUID) end
if os.getenv("FGS_40_RC2") then assert(n.ReforgedBuild=="Reforged RC2" and not n.ReadUnitGUID) end
if os.getenv("FGS_40_RC1") then assert(n.ReforgedBuild=="Reforged RC1" and not n.ValidateGoldData) end
if os.getenv("FGS_40_DEV14") then assert(n.version=="4.3.1" and n.ReforgedBuild=="Reforged DEV14" and not n.SetFarmLogoutHandler) end
if os.getenv("FGS_40_DEV13") then assert(n.version=="4.3.1" and n.ReforgedBuild=="Reforged DEV13" and not n.ReadWallet) end
local previous=n.version
if os.getenv("FGS_31_DEV22") then assert(previous=="3.1" and n.SampleAllowed and not n.FieldAdvice) elseif os.getenv("FGS_31_DEV21") then assert(previous=="3.1" and n.SwitchForecast and not n.SampleAllowed) elseif os.getenv("FGS_31_DEV20") then assert(previous=="3.1" and n.UpdateSwitchResult and not n.SwitchForecast) elseif os.getenv("FGS_31_DEV19") then assert(previous=="3.1" and n.YieldSwitchRows and not n.UpdateSwitchResult) elseif os.getenv("FGS_31_DEV18") then assert(previous=="3.1" and n.LapYieldRows and not n.YieldSwitchRows) elseif os.getenv("FGS_31_DEV17") then assert(previous=="3.1" and n.StartLapClock and not n.LapYieldRows) elseif os.getenv("FGS_31_DEV16") then assert(previous=="3.1" and n.PreviewFarmLap and not n.StartLapClock) elseif os.getenv("FGS_31_DEV15") then assert(previous=="3.1" and n.FarmTravelReport and not n.PreviewFarmLap) elseif os.getenv("FGS_31_DEV14") then assert(previous=="3.1" and n.CoachFallbacks and not n.FarmTravelReport) elseif os.getenv("FGS_31_DEV13") then assert(previous=="3.1" and n.PreviewCoachDetour and not n.CoachFallbacks) elseif os.getenv("FGS_31_DEV12") then assert(previous=="3.1" and n.CoachLiveStops and not n.PreviewCoachDetour) elseif os.getenv("FGS_31_DEV11") then assert(previous=="3.1" and n.CoachSweepSets and not n.CoachLiveStops) elseif os.getenv("FGS_31_DEV10") then assert(previous=="3.1" and n.CoachLoops and not n.CoachSweepSets) elseif os.getenv("FGS_31_DEV09") then assert(previous=="3.1" and n.CoachBackups and not n.CoachLoops) elseif os.getenv("FGS_31_DEV08") then assert(previous=="3.1" and n.PreviewCoachRevision and not n.CoachBackups) elseif os.getenv("FGS_31_DEV07") then assert(previous=="3.1" and n.TrackCoachRun and not n.PreviewCoachRevision) elseif os.getenv("FGS_31_DEV06") then assert(previous=="3.1" and n.CoachZones and not n.TrackCoachRun) elseif os.getenv("FGS_31_DEV05") then assert(previous=="3.1" and n.CoachSplits and not n.CoachZones) elseif os.getenv("FGS_31_DEV04") then assert(previous=="3.1" and n.CoachSplits) elseif os.getenv("FGS_31_DEV03") then assert(previous=="3.1" and n.CoachPace and not n.CoachSplits) elseif os.getenv("FGS_31_DEV02") then assert(previous=="3.1" and n.CoachBasket and not n.CoachPace) elseif os.getenv("FGS_31_DEV01") then assert(previous=="3.1" and not n.CoachBasket) elseif os.getenv("FGS_30") then assert(previous=="3.0") elseif os.getenv("FGS_232") then assert(previous=="2.3.2") end
assert(n:EnsureData() and n.foreverPack.version==((base==root or os.getenv("FGS_40_RC3") or os.getenv("FGS_40_RC2") or os.getenv("FGS_40_RC1") or os.getenv("FGS_40_DEV14") or os.getenv("FGS_40_DEV13") or os.getenv("FGS_40_DEV12") or os.getenv("FGS_40_DEV11") or os.getenv("FGS_40_DEV10")) and 44 or (os.getenv("FGS_40_DEV09") or os.getenv("FGS_40_DEV08") or os.getenv("FGS_40_DEV07") or os.getenv("FGS_40_DEV06") or os.getenv("FGS_40_DEV05") or os.getenv("FGS_40_DEV04") or os.getenv("FGS_40_DEV03") or os.getenv("FGS_40_DEV02") or os.getenv("FGS_40_DEV01") or os.getenv("FGS_31_DEV22") or os.getenv("FGS_31_DEV21") or os.getenv("FGS_31_DEV20") or os.getenv("FGS_31_DEV19") or os.getenv("FGS_31_DEV18") or os.getenv("FGS_31_DEV17") or os.getenv("FGS_31_DEV16") or os.getenv("FGS_31_DEV15") or os.getenv("FGS_31_DEV14") or os.getenv("FGS_31_DEV13") or os.getenv("FGS_31_DEV12") or os.getenv("FGS_31_DEV11") or os.getenv("FGS_31_DEV10") or os.getenv("FGS_31_DEV09") or os.getenv("FGS_31_DEV08") or os.getenv("FGS_31_DEV07") or os.getenv("FGS_31_DEV06") or os.getenv("FGS_31_DEV05")) and 36 or 33))
-- Seed the original 2.3.2 library, market, pin settings and personal data.
n.db.welcomed=true;n.db.seenVersion=previous
n.db.settings.nodes.Silverleaf=true
n.db.settings.network=false;n.db.settings.shareParty=false
n.db.settings.fguiTheme=true
n.db.market[n.MarketKey()]={prices={[2589]=445},t=time(),items=1,listings=1}
n.db.watchlist[6]=true
n:Track(6,"Kobold Vermin")
assert(n:AddSighting(6,1429,.47,.4,{name="Kobold Vermin",q=1}))
assert(n:LoadRoute({mapID=1429,kind="node",node="Silverleaf",label="Elwynn",stops={{x=.33,y=.44},{x=.45,y=.55}}}))
assert(n:SaveRoute("Elwynn"))
local code=n:RouteCode(n.route)
assert(n:ParseRouteCode(code))
logout(n,emit)
local function inherited(ns)
 assert(ns.db.settings.nodes.Silverleaf and ns.db.watchlist[6] and ns.db.tracked[6])
 assert(ns.db.settings.network==false and ns.db.settings.shareParty==false)
 assert(ns.db.mobs[6].maps[1429][1].mine and ns.db.mobs[6].maps[1429][1].q==1)
 assert(ns.db.savedRoutes.Elwynn.node=="Silverleaf")
 assert(ns:MarketPrice(2589)==445)
 assert(ns:ParseRouteCode(code) and ns:LoadSavedRoute("Elwynn"))
 assert(ns.route.node=="Silverleaf" and #ns.route.stops==2)
end
n,cmd,emit,advance,click=boot(root)
assert(n.version=="4.3.1" and n.CHANGES[1].version=="4.3.1")
if previous=="2.3.2" then assert(FantasyGlassSpotterWhatsNew:IsShown());FantasyGlassSpotterWhatsNew:Hide() end
inherited(n)
local quote,source=n:FarmUnitPrice(2589)
assert(quote==445 and source=="Spotter scan")
assert(n:LoadFarmRoute("Elwynn"))
n:RouteMoveStop(2,.51,.52)
assert(n.db.farmResume.stops[2].x==.51)
assert(n:SaveFarmRoute("Linen"))
assert(n:LoadSavedRoute("Linen") and n.route.stops[2].x==.51)
n:RouteStep(1)
n:PauseFarmRoute()
local index=n.route.idx
n:FarmSetGoal(2589,20)
n:SaveFarmFavorite({map=1429,node="Silverleaf"})
cmd("farmui")
assert(FantasyGlassSpotterFarmDashboard:IsShown())
for _,pair in ipairs({{"Find resources","Gather"},{"Routes and zones","Saved routes"},
 {"Loot and value","Session history"},{"Loot and value","Prices"},{"Loot and value","Run costs"},
 {"Find resources","Favorites"},{"Find resources","Drop planner"}}) do
 click("Tools");click(pair[1]);click(pair[2])
end
cmd("farm price 2589 10000")
cmd("farm start")
emit("PARTY_KILL","Player-1-1","Creature-0-1-2-3-6-00AF")
advance(10)
logout(n,emit)
n,cmd,emit,advance,click=boot(root)
local profile=n:FarmProfile()
assert(profile.goal==2589 and profile.count==20 and profile.presets[1].node=="Silverleaf")
assert(n.db.savedRoutes.Linen and n.db.farmPrices[2589]==10000)
assert(#n.db.farmHistory==1 and n.db.farmHistory[1].kills==1)
n:ResumeFarmRoute()
assert(n.route and n.route.idx==index and n.route.node=="Silverleaf" and n.route.stops[2].x==.51)
local a=n:FieldCheck()
assert(a.complete and a.flags==0 and a.duplicates==0 and a.mobs==9038 and a.nodes==1192)
assert(n:SelfTest()==127)
-- Exercise both APIs for the same route, including native route codes and user-owned pins.
cmd("farm unprice 2589")
assert(n:FarmUnitPrice(2589)==445)
cmd("route load Elwynn")
assert(n.route and n.route.node=="Silverleaf")
cmd("farm next")
assert(n.route.idx==2 and n.db.farmResume.idx==2)
cmd("farm stop")
assert(not n.route and not n.db.farmResume)
cmd("farm Kobold Vermin")
assert(n.route and n.route.npc==6)
cmd("route stop")
local manual=false
C_Map.HasUserWaypoint=function() return true end
local previousFn=n.WaypointAt
n.WaypointAt=function()manual=true end
n:FarmWaypoint(1429,.4,.5,"test",true)
assert(not manual)
n.WaypointAt=previousFn
C_Map.HasUserWaypoint=nil
local after={}
TomTom={AddWaypoint=function() return after end,RemoveWaypoint=function(_,uid) assert(uid==after);after.removed=true end}
n:FarmWaypoint(1429,.45,.55,"test",true)
n:ClearFarmWaypoint()
assert(after.removed)
TomTom=nil
n:RecordKill(6,1429,.45,.55,time(),nil,true)
local hint,down=n:PointStatus(6,1429,.45,.55)
assert(hint and not down and not n:LastKill(6))
local camp,net
n.CampMessage=function(_,who,id,on)camp=on and id end
n.Network.OnMessage=function(msg) net=msg end
emit("CHAT_MSG_ADDON","FGSpotter","C|6|0|0|0|1","PARTY","Friend")
assert(not camp)
n.db.settings.shareParty=true
emit("CHAT_MSG_ADDON","FGSpotter","C|6|0|0|0|1","PARTY","Friend")
assert(camp==6)
emit("CHAT_MSG_ADDON","FGSpotter","T|test","CHANNEL","Friend")
assert(net=="T|test")
n.db.settings.shareParty=false

logout(n,emit)
n,cmd,emit=boot(base)
inherited(n)
clean(n)
print(previous.." to 4.3 and back, route editor, shared library, profile, history and market passed")

-- A cold diagnostics request must report the data it just loaded.
FantasyGlassSpotterDB=nil;FantasyGlassSpotterFarmDB=nil
n,cmd,emit,advance,click=boot(root)
assert(FantasyGlassSpotterWelcome:IsShown())
assert(n.CHANGES[1].version==n.version)
local before=n:FarmProfile().lastPack
assert(n:ReportText():find("Field index: v44 / 89c53a863fd1",1,true))
local passed,total=n:SelfTest()
assert(passed==127 and total==127 and n:FarmProfile().lastPack==before)
-- A partial projection must fail even when every file loaded and the digest label matches.
local lost=n.foreverLoot[2589][6]
n.foreverLoot[2589][6]=nil
assert(n:SelfTest()==126 and n:FarmProfile().lastPack==before)
n.foreverLoot[2589][6]=lost
local flat=n.foreverSpawns[6][1429]
local old=flat[1]
flat[1]=0/0
assert(n:SelfTest()<127 and n:FieldCheck(true).flags>0)
flat[1]=old
assert(n:SelfTest()==127 and n:FarmProfile().lastPack==before)
click("Farm planner")
assert(not FantasyGlassSpotterWelcome:IsShown() and FantasyGlassSpotterFarmDashboard:IsShown())
click("Tools");click("Find resources");click("Community data")
assert(n:FarmProfile().lastPack==n.fieldIndex.digest)
assert(#n:FarmPlanPoints({map=1429,npcs={6,9999999}})==0)
local saved=C_Map
C_Map=nil;TomTom={};OpenMapAPI={major=1,IsStitched=function()error("offline")end}
assert(n:ReportText():find("Waypoints: NONE",1,true))
C_Map=saved;TomTom=nil;OpenMapAPI=nil
clean(n)
for _,mode in ipairs({"disabled","mixed"}) do
 FantasyGlassSpotterDB={welcomed=true,seenVersion="0.9.9"}
 FantasyGlassSpotterFarmDB=nil
 n,cmd,emit,advance,click=boot(root,mode)
 assert(FantasyGlassSpotterWhatsNew:IsShown())
 FantasyGlassSpotterWhatsNew:Hide()
 local text=n:ReportText()
 assert(text:find(mode=="disabled" and "Data load status: DISABLED" or "Field index: incomplete data folder",1,true))
 passed,total=n:SelfTest()
 assert(passed<total and not n:FieldCheck() and #n:FieldRows("Rares","")==0)
 cmd("farmui");click("Tools");click("Find resources");click("Community data")
 n:FarmCommand("start")
 emit("PARTY_KILL","Player-1-1","Creature-0-1-2-3-6-AB")
 advance(10)
 logout(n,emit)
 assert(n.db.farmHistory[1].kills==1)
end
print("DEV47 selftest, first run, missing map API, disabled Data and incomplete field index passed")
