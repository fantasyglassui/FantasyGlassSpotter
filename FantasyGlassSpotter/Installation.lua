-- Check both installed folders on demand. Optional client capabilities
-- are reported separately so they do not mask mismatched files.
local addon,ns=...
ns.ReforgedBuild="Reforged"
ns.ReforgedVersion="4.3.0"

local fmt=string.format
local modules={
 "MakeReforged","ToggleFarmDashboard","MakeFarmTools","RunTargets","FieldAdvice","RunMap",
 "FarmDestination","LiveRun","PlanBook","MakeRunReview","BuildReviewLedger","LiveLedger",
 "LibrarySearch","MakeLibrary","MakeSpawnBook","SpawnClock","MakeGatherBook","GatherRoutePreview",
 "MakeGroupView","GroupRows","CommunitySummary","MakeSettingsView","InterfaceProfiles",
 "PreviewInterface","CommitInterface","PerformanceView","ProfileCall","NearbyFarmMobs",
 "AddonMetadata","NormalizeSettings","CurrentMap","MapInfo","PositionXY","WaypointProvider","HasMarkerAPI","GatherSkill",
 "ReadWallet","VendorQuote","CanReadListings","OptionalEvent",
 "ReadUnitGUID","RetryDataLoad","After","SetFarmLogoutHandler","ValidateGoldData",
 "SharingSummary","FarmPicks","MakeFarmInsights","ReadyFarmStop","FarmHeatCells","FarmTrends","FarmEvidenceRows",
 "QuickMaterials","QuickLocations","MakeQuickPlan","SimpleView","SetSimpleView",
 "FarmHelp","FarmLanding","MakeFarmHome","PracticeFarm","FarmAdvice","RepeatDraft","GoalPace","SessionReport","OtherFarmSpot","MakeSessionReport","MiniReadout","FieldReminders","SightView","SightHistory","TickSight","EndSight","FarmMapFilters","FavoriteIndex","ChangeFavorite","SmartMaterials","ResetMiniPosition","EditFavorite"
}
local function metadata(folder,field)
 if ns.AddonMetadata then return ns.AddonMetadata(folder,field) end
end
local function build(folder)
 local version=metadata(folder,"Version")
 local tag=metadata(folder,"X-Build")
 if (version and version~=ns.ReforgedVersion) or (tag and tag~=ns.ReforgedBuild) then
  return "Mismatch","Expected "..ns.ReforgedVersion.."  /  "..ns.ReforgedBuild

 end
 if not version or not tag then return "Unknown","Build information unavailable" end
 return "Match",version.."  /  "..tag
end
function ns:CheckInstallation()
 local report={rows={},issues=0,skipped=0}
 local function add(label,status,detail,action)
  local row={label=label,status=status,detail=detail}
  report.rows[#report.rows+1]=row
  if status=="Skipped" then report.skipped=report.skipped+1
  elseif action then
   report.issues=report.issues+1
   report.action=report.action or action
  else row.good=true end
 end
 local repair="Close WoW. Reinstall both 4.3 folders directly in Interface/AddOns and restart."
 local function folder(name,id)
  local state,line=build(id)
  local fix
  if state=="Mismatch" then fix=repair
  elseif state=="Unknown" then fix="This client could not confirm both build tags. Check both TOC files for version 4.3 and the Reforged RC3 build tag." end
  add(name,state,line,fix)
 end
 folder("Spotter",addon)
 folder("Spotter Data",addon.."_Data")
 local missing={}
 for _,key in ipairs(modules) do if type(self[key])~="function" then missing[#missing+1]=key end end
 add("Reforged tools",#missing==0 and "Ready" or "Missing",
  #missing==0 and fmt("%d functions found",#modules) or ("Missing "..missing[1]),
  #missing>0 and repair or nil)
 -- Run the deep check exactly once. Inspect-only mode never acknowledges a
 -- new pack for the character, changes settings or creates a farming session.
 local enabled=self.db and self.db.settings and self.db.settings.bundled
 if enabled and self.dataRetry and self.RetryDataLoad then self:RetryDataLoad() end
 local ok,passed,total,audit=pcall(self.SelfTest,self,true)
 local valid=ok and type(passed)=="number" and type(total)=="number" and total>0
 if not enabled then
  add("Community v41","Skipped","Bundled data is off")
 elseif self.dataRetry then
  local busy=self.dataRetry=="combat"
  add("Community v41","Unavailable",busy and "Waiting for combat to end" or "Data load interrupted",
   busy and "Use Run again after combat. Local records are still available." or "Use Run again to retry. If this persists, check both installed folders.")
 elseif self.dataFailure then
  add("Community v41","Unavailable","Data addon did not load","Enable FantasyGlassSpotter_Data on the character screen and restart WoW. Local farming is still available.")
 elseif type(audit)~="table" or type(audit.nodes)~="number" or type(audit.mapped)~="number" or not audit.complete or audit.flags~=0 or audit.duplicates~=0 then
  add("Community v41","Check files","Incomplete or unexpected records",repair)
 else
  add("Community v41","Verified",fmt("%d mobs  /  %d node positions",audit.mapped,audit.nodes))
 end
 local complete=valid and passed==total and total==(enabled and 127 or 120)
 add("Core tests",complete and "Passed" or "Review",valid and fmt("%d of %d checks passed",passed,total) or "Could not finish checks",
  not complete and "Run /fgs selftest for details. Check the report before reinstalling." or nil)
 local errors=#(self.errorLog or {})
 add("This login",errors==0 and "Clear" or "Review",errors==0 and "No caught errors" or fmt("%d distinct errors",errors),
  errors>0 and "Open the local report and review the caught errors. Copy it only if you choose to share it." or nil)
 if report.issues>0 then report.title="Review needed"
 elseif report.skipped>0 then
  report.title="Local mode"
  report.action="Bundled data is off. Enable it under Advanced to check community records, or continue using your local records."
 else
  report.title="Checks passed"
  report.action="Both builds match. The farming tools and community records passed their checks."
 end
 return report
end

-- Snapshot only. Never set a pin, load Data, register events, send a
-- message, or start a session just to test an optional capability.
function ns:ClientCompatibility()
 local r={rows={},issues=0,limited=0}
 local function add(label,status,detail,action)
  local good=status=="Ready" or status=="Match" or status=="Registered"
  r.rows[#r.rows+1]={label=label,status=status,detail=detail,good=good}
  if action then
   r.issues=r.issues+1
   r.action=r.action or action
  elseif not good then r.limited=r.limited+1 end
 end
 local ok,_,_,_,iface=pcall(GetBuildInfo)
 local id=ok and tonumber(iface)
 local match=id==16001
 add("Client interface",match and "Match" or id and "Different" or "Unknown",
  match and "WoW: Forever  /  16001" or id and ("Client "..id.."  /  Target 16001") or "Target 16001",
  not match and "Spotter 4.3 targets interface 16001. Check your WoW: Forever build, then test the dashboard and map." or nil)
 local m,x,y
 if type(self.PlayerMapPos)=="function" then m,x,y=self.PlayerMapPos() end
 local position=C_Map and type(C_Map.GetBestMapForUnit)=="function" and type(C_Map.GetPlayerMapPosition)=="function"
 if m then
  add("Position","Ready",fmt("Map %d  /  %.1f, %.1f",m,x*100,y*100))
 elseif position then add("Position","Waiting","Retry outdoors after loading")
 else add("Position","Unavailable","Route planning still works","Position data is unavailable. Check the client map API. Planning and saved records are still available.") end
 local provider=self.WaypointProvider and self.WaypointProvider(true)
 local manual=self.WaypointProvider and self.WaypointProvider(false)
 add("Route pins",provider and "Ready" or manual and "Manual" or "Optional",
  provider and (provider.."  /  API available") or manual and "Manual waypoints only" or "Use tracker coordinates")
 add("Loot chat",self.farmLootEventAvailable and "Registered" or "Unavailable",
  self.farmLootEventAvailable and "Check a personal drop in Farm" or "Loot totals may be incomplete",
  not self.farmLootEventAvailable and "The loot chat event is unavailable. Test a known personal drop before relying on the session value." or nil)
 -- kills come from the direct kill event only; add-ons can't use the combat log here
 local direct=self.farmPartyKillAvailable and self.ReadUnitGUID and self.ReadUnitGUID("player")

 add("Kill events",direct and "Registered" or "Unavailable",
  direct and "Direct kills" or "No usable event source",
  not direct and "Kill counters may be incomplete. Test a personal kill in Farm before using kill rates." or nil)
 local markers=self.HasMarkerAPI and self.HasMarkerAPI()
 local off=not self.db.settings.vignettes
 add("Rare markers",off and "Off" or markers and "Ready" or "Optional",
  off and "Disabled in settings" or markers and "Marker API available" or "Use saved sightings")
 local wallet=self.ReadWallet and self.ReadWallet()~=nil
 local scan=self.CanReadListings and self.CanReadListings()
 r.footer=(wallet and "Wallet available" or "Wallet unavailable").."    /    "..(scan and "Auction scan supported" or "Auction scan unavailable")
 if not wallet then
  r.limited=r.limited+1
  r.action=r.action or "Cash change needs a wallet reading at both ends of a session. Confirmed loot and estimated proceeds are tracked separately."
 end
 r.title=r.issues>0 and "Review needed" or r.limited>0 and "Some limits" or "APIs available"
 r.action=r.action or (r.limited>0 and "Check the affected rows. Some features depend on the zone, settings or optional addons. Run again outdoors." or
  "Test a kill, a loot pickup and a waypoint in game. Registration alone cannot confirm event delivery.")
 return r
end

function ns:InstallView(f,ui,w,back)
 local text,btn,txt=w.text,w.btn,w.txt
 local list=w.box(f,22,123,508,357,"panel")
 local pane=w.box(f,542,123,276,357,"inset")
 local run,client
 local install=btn(list,12,8,158,33,"Installation check",function()client=false;run()end,"ghost")
 local compat=btn(list,175,8,145,33,"Client checks",function()client=true;run()end,"ghost")
 text(list,334,19,156,11,"accent",self.ReforgedBuild,"RIGHT")
 local rows={}
 for i=1,6 do
  local row=w.box(list,12,49+(i-1)*44,484,40,i%2==1 and "inset" or nil)
  local ok=w.stripe(row,0,9,3,22,"good",1)
  local warning=w.stripe(row,0,9,3,22,"warn",1)
  rows[i]={ok=ok,warning=warning,name=text(row,12,12,117,12,"strong"),
   detail=ns.Theme.FitLine(row,text(row,133,13,245,11,"dim"),10),status=text(row,382,12,92,12,"text","","RIGHT")}
 end
 local footer=text(list,16,324,478,11,"dim")
 local heading=text(pane,17,19,240,11,"label")
 local title=text(pane,16,44,244,21,"strong")
 local note=w.block(pane,17,84,241,121,13,"dim")
 run=function()
  install:SetSelected(not client);compat:SetSelected(client)
  txt(heading,client and "Client compatibility" or "Installation status")
  local r=client and ns:ClientCompatibility() or ns:CheckInstallation()
  txt(title,r.title);txt(note,r.action)
  txt(footer,r.footer or "Snapshot from the last check. Run again after changing settings.")
  for i,value in ipairs(r.rows) do
   local row=rows[i]
   row.ok:SetShown(value.good==true);row.warning:SetShown(not value.good and value.status~="Skipped")
   txt(row.name,value.label);txt(row.detail,value.detail);txt(row.status,value.status)
  end
 end
 btn(pane,16,218,244,34,"Run again",run,"primary")
 btn(pane,16,260,244,33,"Open report",function()
  if ns.ToggleReport then ns:ToggleReport(true) end
 end)
 btn(pane,16,301,244,33,"Back to settings",back,"ghost")
 return {open=function(key)client=key=="Compatibility";run()end}
end
