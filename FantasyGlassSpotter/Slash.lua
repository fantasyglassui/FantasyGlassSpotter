-- Fantasy Glass Spotter: slash commands

local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
local HELP = {
	L["/fgs  - open the window (or click the minimap button)"],
	L["/fgs <mob name>  - open the window on that mob"],
	"/fgs settings | profiles  - customize your display or save a layout",
 "/fgs check  - verify the installation and farming data",
 "/fgs compat  - check client features and event support",
 "/fgs performance  - time farming tools and map redraws",
 "/fgs options  - advanced settings       /fgs zone  - nearby spawns",
	L["/fgs item <name>  - which mobs drop an item"],
	L["/fgs share  - export / import sightings with friends"],
	L["/fgs rares  - the rare log"],
	L["/fgs timers  - show / hide the rare timer panel"],
	L["/fgs coach [minutes IDxqty,IDxqty]  - compare routes and track materials"],
	L["/fgs coach zones  - zone coverage or your tracked checklist"],
	L["/fgs coach samples  - include or skip selected travel and farming times"],
	L["/fgs coach forecast  - check timing errors and route buffers"],
	L["/fgs coach buffer on|off  - allow or disable extra time for recurring delays"],
	L["/fgs coach results  - review route switches and finish times"],
	L["/fgs coach decide  - compare staying with switching saved circuits"],
	L["/fgs coach yield  - compare item yields on completed circuits"],
	L["/fgs coach laps [start | stop]  - live timing and splits"],
	L["/fgs coach lap  - preview stop timing and faster orders"],
	L["/fgs coach travel  - next stop, lap efficiency and projected net"],
	L["/fgs coach speed 60  - set a speed bonus from 0 to 200 percent"],
	L["/fgs coach bypass  - defer a blocked stop on this route"],
	L["/fgs coach return [zone number] | return off  - review a deferred zone or clear reminders"],
	L["/fgs coach detour  - preview a sweep avoiding recent empty stops"],
	L["/fgs coach live  - review tracked stops and trim completed sources"],
	L["/fgs coach sweep  - link scattered sources in the next tracked zone"],
	L["/fgs coach loops  - preview local farms in the next tracked zone"],
	L["/fgs coach backups  - see which zones you can skip and compare travel"],
	L["/fgs coach revise | undo  - preview a new zone order or restore the previous one"],
	L["/fgs coach track | next | untrack  - track a run and review your next farm"],
	L["/fgs coach pace  - current yield, needed rate and projected shortages"],
	L["/fgs coach split, remind, cancel  - compare two farms and manage a reminder"],
	"/fgs  - Spotter Reforged      /fgs plan | live | review  - open a farming page",
	"/fgs mapfilters [reset]  - world map layers and respawn estimates",
	"/fgs sightings  - recent targets and alert style. /fgs return  - end target guidance",
	"/fgs mini [on|off|reset]  - toggle mini tracker. /fgs reminders  - tracker and sighting preferences",
	"/fgs report  - target pace, personal bests and alternative spots",
	"/fgs review [overview|loot|profit|report]  - review sessions, item prices and net earnings",
	"/fgs browse [name or ID]  - farming library, maps, spawns and settings",
	"/fgs nearby | /fgs suggest | /fgs repeat  - local farms, personal picks or recent goals",
	"/fgs home  - browse farming goals. /fgs tutorial  - practice without starting a run",
	"/fgs simple | /fgs full  - switch farming views. /fgs basics  - common settings",
	"/fgs notifications  - time, pace, bag and goal notices",
	"/fgs favorites | /fgs presets  - saved farms or reusable goals",
	"/fgs quick [item, mob or zone]  - start one farm. /fgs plan advanced  - multiple targets and comparisons",
	"/fgs picks   - farming suggestions and results",
	"/fgs group [reports | routes | sharing]   /   /fgs community  - group farming and data",
	"/fgs gather | herbalism | mining | skinning [name or ID]  - profession farming",
	"/fgs spawns | tracked | hunt [mob name or ID]  - locations, timers and rare routes",
	"/fgs farmui  - farming dashboard      /fgs tools [search]  - find farming tools",
	L["/fgs farm start | stats | loot | history | stop  - personal farming sessions"],
	L["/fgs selftest  - check the farming modules and community data"],
 L["/fgs gold [start | pause | reset | history | routes | export]  - gold per hour from what you gather and skin"],
	L["/fgs best [item]  - the best places to farm at your level, or for an item"],
	L["/fgs scan  - scan the Auction House for market prices (with it open)"],
	L["/fgs price <item>  - an item's market price"],
	L["/fgs route <mob name> [all]  - farming route through its spawns (all = the whole zone; stop / next / prev)"],
	L["/fgs route save <name> | load <name> | saved | share | import | edit | add  - keep, share and change routes"],
	L["/fgs perf  - memory and what takes time, measured for 30 seconds"],
	L["/fgs health [all]  - zones where the spawn data is thin"],
	L["/fgs char  - settings for this character only (again: back to shared)"],
	L["/fgs gather herbs | ore | chests | none | <node name>  - show nodes on your maps"],
	L["/fgs watch <name>  - add / remove a rare on your watchlist"],
	L["/fgs rarealerts all | watchlist | off  - which rares alert you"],
	L["/fgs cooldown <minutes>  - wait before the same rare alerts again"],
	L["/fgs bug  - report a problem (copyable report and the bug form link)"],
	L["/fgs diag  - print diagnostics in chat"],
	L["/fgs welcome  - show the welcome panel again"],
	L["/fgs compact  - switch the window between compact and full"],
	L["/fgs news  - what's new in this version"],
	L["/fgs contribute  - help fill the database's gaps with your recordings"],
	L["/fgs track [name]  - track a mob (no name = your target)"],
	L["/fgs untrack <name>"],
	L["/fgs list  - list tracked mobs"],
	L["/fgs show <name>  - show a mob on the map WITHOUT tracking it"],
	L["/fgs clearpreview  - hide that preview"],
	L["/fgs where <name>  - print spawn locations"],
	L["/fgs way <name>  - waypoint to nearest spawn (TomTom if installed)"],
	L["/fgs record  - turn recording on/off (off = read-only viewer)"],
	L["/fgs database  - turn the bundled spawn database on/off"],
	L["/fgs showall | minimap | worldmap | mapsearch | alert | sound  - toggle options"],
	L["/fgs forget <name>  - delete YOUR recorded data for a mob"],
	L["/fgs reset confirm  - delete ALL your recorded data"],
}

local TOGGLES = {
	showall = "showAll", minimap = "minimap", worldmap = "worldmap", alert = "alert",
	sound = "sound", record = "record", database = "bundled", db = "bundled", mapsearch = "mapSearch",
	routes = "routes", arrow = "edgeArrow", livepins = "livePins", autonext = "routeAutoAdvance", toasts = "fguiToasts", vignettes = "vignettes", shareparty = "shareParty", shareguild = "shareGuild",
}

local function toggleSetting(key)
	ns.db.settings[key] = not ns.db.settings[key]
 if ns.lapClock and (key=="record" or key=="routeAutoAdvance") and not ns.db.settings[key] then
  ns:StopLapClock("Recording or automatic advancement disabled.")
 end
	local label = key == "bundled" and "database" or key
	ns:Print(label .. " " .. (ns.db.settings[key] and L["on"] or L["off"]))
	ns:Notify()
end

local farmCommands={}
for word in ("start stop stats items history fee unprice price loot skin"):gmatch("%S+") do farmCommands[word]=true end
local function handler(msg)
	msg = strtrim(msg or "")
	local cmd, rest = msg:match("^(%S*)%s*(.-)$")
	cmd = (cmd or ""):lower()

	if cmd=="coach" then
  local p=ns:FarmProfile()
  if rest=="samples" then return ns:ToggleFarmDashboard("Tool","Samples") end
  if rest=="forecast" then return ns:ToggleFarmDashboard("Tool","Forecast") end
  if rest=="buffer" or rest=="buffer on" or rest=="buffer off" then
   if rest~="buffer" then p.switchBuffer=rest=="buffer on" end
   return ns:Print("Switch forecast buffers "..(p.switchBuffer and "on." or "off."))
  end
  if rest=="results clear" then return ns:Print("Use /fgs coach results clear confirm to clear this character's switch history.") end
  if rest=="results clear confirm" then
   p.results={}
   return ns:Print("Switch history cleared. Any live comparison continues.")
  end
  if rest=="results" then return ns:ToggleFarmDashboard("Tool","Results") end
  if rest=="decide" then return ns:ToggleFarmDashboard("Tool","Switch") end
  if rest=="yield" then return ns:ToggleFarmDashboard("Tool","Yield") end
  if rest=="laps" then return ns:ToggleFarmDashboard("Tool","Splits") end
  if rest=="laps start" then local _,note=ns:StartLapClock();return ns:Print(note) end
  if rest=="laps stop" then local _,note=ns:StopLapClock();return ns:Print(note) end
  if rest=="lap" then return ns:ToggleFarmDashboard("Tool","Lap") end
  if rest=="travel" then return ns:ToggleFarmDashboard("Tool","Travel") end
  if rest=="bypass" then
   local _,msg=ns:DeferFarmStop(ns.route,true);return ns:Print(msg)
  end
  if rest=="speed" or rest:match("^speed%s") then
   local ok,msg=ns:SetTravelSpeed(tonumber(rest:match("^speed%s+(%d+)$")))
   if ok and ns.RefreshCoachView then ns:RefreshCoachView() end
   return ns:Print(msg)
  end
  if rest=="zones" then return ns:PrintCoachZones() end
  if rest=="track" or rest=="untrack" then
   local ok,msg
   if rest=="track" then ok,msg=ns:TrackCoachRun() else ok,msg=ns:UntrackCoachRun() end
   ns:Print(msg)
   if ok and ns.RefreshCoachView then ns:RefreshCoachView() end
   return
  end
  if rest=="undo" then
   local ok,msg=ns:UndoCoachRevision()
   if ok and ns.RefreshCoachView then ns:RefreshCoachView() end
   return ns:Print(msg)
  end
  if rest=="return off" then
   if ns.farmSession then ns.farmSession.coachReturns=nil end
   if ns.RefreshCoachView then ns:RefreshCoachView() end
   return ns:Print("Return reminders cleared.")
  end
  if rest=="return" or rest:match("^return %d+$") then
   local index,msg=ns:CoachReturnIndex(tonumber(rest:match("(%d+)$")))
   if not index then return ns:Print(msg) end
   ns:ToggleFarmDashboard("Coach")
   ns:ShowCoachLoops(index,true)
   return
  end
  if rest=="revise" or rest=="backups" or rest=="loops" or rest=="sweep" or rest=="live" or rest=="detour" then
   if not ns.farmSession or not ns.farmSession.zoneRun then return ns:Print("Track a run in Coach > Zones first.") end
   ns:ToggleFarmDashboard("Coach")
   if rest=="live" or rest=="detour" then ns:ShowLiveStops(rest=="detour")
   elseif rest=="loops" or rest=="sweep" then ns:ShowCoachLoops(nil,rest=="sweep")
   elseif rest=="backups" then ns:ShowCoachBackups()
   elseif ns.ShowCoachRevision then ns:ShowCoachRevision() end
   return
  end
  if rest=="next" then
   if not ns.farmSession or not ns.farmSession.zoneRun then return ns:Print("Track a run in Coach > Zones first.") end
   ns:ToggleFarmDashboard("Coach")
   if ns.SelectCoachFarm then ns:SelectCoachFarm() end
   return
  end
  if rest=="split" then return ns:PrintCoachSplit() end
  if rest=="remind" then
   local _,msg=ns:CoachRemind()
   return ns:Print(msg)
  end
  if rest=="cancel" then return ns:Print(ns:CancelCoachSplit()) end
  if rest=="pace" then return ns:PrintCoachPace() end
  if rest=="resume" then
   local ok,msg=ns:CoachResume()
   ns:Print(msg)
   if ok and ns.RefreshCoachView then ns:RefreshCoachView() end
   return
  end
  if rest:match("^trip%s") then
   local map,m,cost=rest:match("^trip%s+(%d+)%s+([%d%.]+)%s*(%d*)$")
   if not map then return ns:Print(L["Use /fgs coach trip MAP_ID MINUTES [COPPER]"]) end
   local ok,msg=ns:SetCoachTrip(map,m,cost~="" and cost or 0)
   ns:Print(msg)
   if ok and ns.RefreshCoachView then ns:RefreshCoachView() end
   return
  end
  if rest=="stay" then return ns:Print(ns:CoachStay()) end
  if rest=="empty" then return ns:Print(ns:CoachEmpty()) end
  if rest=="off" then
   p.coach.items={};p.coach.key=nil;p.coach.checkpoint=nil
   ns:UpdateSwitchResult(ns.farmSession)
   if ns.farmSession then ns.farmSession.coach=nil;ns.farmSession.coachTrip=nil;ns.farmSession.zoneRun=nil;ns.farmSession.zoneStep=nil;ns.farmSession.zoneUndo=nil end
   if ns.SyncCoach then ns:SyncCoach() end
   if ns.RefreshCoachView then ns:RefreshCoachView() end
   return ns:Print(L["Coach plan cleared. Personal records retained."])
  end
  if rest~="" then
   local m,spec=rest:match("^(%d+)%s+(.+)$")
   if not m then return ns:Print(L["Try /fgs coach 30 2589x40 or /fgs coach 30 gather 765x10"]) end
   local mode,items=spec:match("^(%a+)%s+(.+)$")
   if mode then mode=mode:sub(1,1):upper()..mode:sub(2):lower() end
   local ok,msg=ns:CoachPlan(items or spec,m,mode or "Loot")
   if not ok then return ns:Print(msg) end
  end
  return ns:ToggleFarmDashboard("Coach")
 end
 if cmd=="group" or cmd=="community" then
  local section=({routes="Routes",sharing="Sharing",data="Community",community="Community"})[rest:lower()]
  return ns:ToggleFarmDashboard("Group",cmd=="community" and "Community" or section or "Reports")
 end
 if cmd=="farmui" then return ns:ToggleFarmDashboard() end
 if cmd=="picks" then return ns:ToggleFarmDashboard("Picks",rest:lower()) end
 if cmd=="simple" or cmd=="full" then
  ns:SetSimpleView(cmd=="simple")
  return ns:ToggleFarmDashboard("Farm")
 end
 if cmd=="basics" then return ns:ToggleFarmDashboard("Settings","Basics") end
 if cmd=="nearby" or cmd=="suggest" or cmd=="repeat" then
  return ns:ToggleFarmDashboard("Home",cmd=="nearby" and 6 or cmd=="suggest" and 7 or 8)
 end
 if cmd=="home" or cmd=="tutorial" then return ns:ToggleFarmDashboard("Home",cmd=="tutorial" and "tour" or nil) end
 if cmd=="notifications" then return ns:ToggleFarmDashboard("Settings","Notices") end
 if cmd=="favorites" then return ns:ToggleFarmDashboard("Home",5) end
 if cmd=="presets" then return ns:ToggleFarmDashboard("Quick",{presets=true}) end
 if cmd=="quick" then return ns:ToggleFarmDashboard("Quick",rest) end
 if cmd=="plan" then return ns:ToggleFarmDashboard(rest:lower()=="advanced" and "Plan" or "PlanHome") end
 if cmd=="live" then return ns:ToggleFarmDashboard("Farm") end
 if cmd=="mapfilters" and ns.FarmMapFilters then return ns:FarmMapFilters(rest:lower()) end
 if cmd=="sightings" then return ns:ToggleFarmDashboard("Settings","Sight") end
 if cmd=="return" and ns.EndSight then return ns:EndSight("Detour ended") end
 if cmd=="reminders" then return ns:ToggleFarmDashboard("Settings","Field") end
 if cmd=="mini" then
  local s=ns.db.settings
  local mode=rest:lower()
  if mode=="reset" and ns.ResetMiniPosition then return ns:ResetMiniPosition() end
  if mode~="" and mode~="on" and mode~="off" then return ns:Print("Use /fgs mini on, off or reset.") end
  s.miniTracker=mode=="on" or mode=="" and not s.miniTracker
  ns:RefreshFarmTracker()
  return ns:Print(s.miniTracker and "Mini tracker on. Start a route or enable Session details while farming." or "Standard tracker restored.")
 end
 if cmd=="report" then return ns:ToggleFarmDashboard("Summary","report") end
 if cmd=="review" then
  local sub=rest:lower()
  return ns:ToggleFarmDashboard("Summary",(sub=="loot" or sub=="profit" or sub=="overview" or sub=="report") and sub or nil)
 end
 if cmd=="tools" then return ns:ToggleFarmDashboard("Tools",rest) end
 if cmd=="browse" then return ns:OpenSpotterLibrary(nil,rest~="" and rest or nil) end
 if cmd=="herbalism" or cmd=="mining" or cmd=="skinning" then
  return ns:OpenGatherBook(nil,nil,rest,({herbalism="herb",mining="ore",skinning="skin"})[cmd])
 end
 if cmd=="hunt" or cmd=="spawns" or cmd=="tracked" then
  return ns:OpenSpawnBook(cmd=="hunt" and "rares" or cmd=="tracked" and "tracked" or "nearby",nil,nil,rest)
 end
 if cmd=="selftest" then return ns:SelfTest() end
 if cmd=="check" or cmd=="compat" then
  if not ns.InstallView or not ns.MakeSettingsView or not ns.ToggleFarmDashboard then
   return ns:Print("Installation check missing. Reinstall both 4.3 folders in Interface/AddOns and restart WoW.")
  end
  return ns:ToggleFarmDashboard("Settings",cmd=="compat" and "Compatibility" or "Install")
 end
 if cmd=="performance" then return ns:ToggleFarmDashboard("Settings","Performance") end
 if cmd=="farmperf" or (cmd=="perf" and (rest=="start" or rest=="stop")) then return ns:PerformanceCommand(rest) end
 if cmd=="farm" and (rest~="stop" or ns.farmSession) and farmCommands[rest:match("^%S+")] then return ns:FarmCommand(rest) end
 if cmd=="farmroute" then return ns:FarmCommand(rest) end
 if cmd == "" then
		ns:ToggleFarmDashboard()
	elseif cmd == "track" then
		if rest == "" then return ns:TrackTarget() end
		local id = ns:ResolveMob(rest)
		if id then ns:Track(id) else ns:Print(L["No mob matches '"] .. rest .. "'.") end
	elseif cmd == "untrack" then
		local id = rest == "" and ns.NpcIDFromGUID(ns.ReadUnitGUID("target")) or ns:ResolveMob(rest)
		if id then ns:Untrack(id) else ns:Print(L["Not found."]) end
	elseif cmd == "list" then
		local any = false
		for npcID, icon in pairs(ns.db.tracked) do
			any = true
			local info = ns:MobInfo(npcID)
			local points, _, _, mine, fromDB = ns:MobStats(npcID)
			ns:Print(string.format(L["|T%s%d:0|t %s - %d spawn points (%d yours, %d database)"],
				ns.ICON_PATH, icon, info and info.name or npcID, points, mine, fromDB))
		end
		if not any then ns:Print(L["Not tracking anything. Use /fgs track <name>."]) end
	elseif cmd == "show" or cmd == "preview" then
		local id = rest == "" and ns.NpcIDFromGUID(ns.ReadUnitGUID("target")) or ns:ResolveMob(rest)
		ns:Preview(id)
	elseif cmd == "clearpreview" or cmd == "hide" then
		ns:ClearPreview()
		ns:Print(L["Preview cleared."])
	elseif cmd == "where" then
		local id = ns:ResolveMob(rest)
		local info = id and ns:MobInfo(id)
		if not info then return ns:Print(L["Not found."]) end
		ns:Print(info.name .. ns.LevelText(info) .. ":")
		local any = false
		for mapID in pairs(ns:MapsFor(id)) do
			any = true
			local pts = ns:PointsFor(id, mapID)
			table.sort(pts, function(a, b) return (a.n or 0) > (b.n or 0) end)
			local parts = {}
			for i = 1, math.min(6, #pts) do
				local p = pts[i]
				parts[#parts + 1] = string.format("%.1f,%.1f%s", p.x * 100, p.y * 100, p.n and ("(x" .. p.n .. ")") or "")
			end
			ns:Print(string.format("  %s: %s%s", ns.GetMapName(mapID), table.concat(parts, "  "),
				#pts > 6 and ("  +" .. (#pts - 6) .. L[" more"]) or ""))
		end
		if not any then ns:Print(L["  no spawn points known"]) end
	elseif cmd == "way" then
		local id = ns:ResolveMob(rest)
		if id then ns:SetWaypoint(id) else ns:Print(L["Not found."]) end
	elseif cmd == "forget" then
		local id = ns:ResolveMob(rest)
		if not id or not ns.db.mobs[id] then return ns:Print(L["You have no recorded data for that mob."]) end
		local name = ns.db.mobs[id].name or id
		ns.db.mobs[id] = nil
		ns:Print(L["Forgot your recordings of "] .. name)
		ns:Notify()
	elseif cmd == "reset" then
		if rest == "confirm" then
			wipe(ns.db.mobs); wipe(ns.db.tracked); wipe(ns.db.kills); wipe(ns.db.respawn)
			ns:Print(L["All recorded data deleted. (The bundled database is unaffected.)"])
			ns:Notify()
		else
			ns:Print(L["Type /fgs reset confirm to delete ALL your recorded spawn data."])
		end
	elseif TOGGLES[cmd] then
		toggleSetting(TOGGLES[cmd])
	elseif cmd == "item" or cmd == "loot" or cmd == "drops" then
		local ids = ns:FindItems(rest, 1)
		if ids[1] then ns:ShowItem(ids[1]) else ns:Print(L["No item with known droppers matches '"] .. rest .. "'.") end
	elseif cmd == "timers" or cmd == "timer" then
		ns.db.settings.timerPanel = not ns.db.settings.timerPanel
		ns:Print(L["Rare timer panel "] .. (ns.db.settings.timerPanel and L["on (it shows when you track or watch something)"] or L["off"]))
		ns:UpdateTimerPanel()
	elseif cmd == "gold" or cmd == "gph" or cmd == "goldrate" then
		local r = rest:lower()
		if r == "start" or r == "resume" then ns.db.settings.goldPanel = true; ns:GoldStart(); ns:Print(L["Gold per hour: counting."])
		elseif r == "pause" or r == "stop" then ns:GoldPause(); ns:Print(L["Gold per hour: paused."])
		elseif r == "reset" then ns:GoldReset(); ns:Print(L["Gold per hour: reset."])
		elseif r == "history" then ns:GoldPrintHistory()
		elseif r == "routes" then ns:GoldPrintRoutes()
		elseif r == "export" or r == "csv" then ns:GoldExport()
		else ns:ToggleGoldPanel() end
	elseif cmd == "best" or cmd == "where" then
		local item
		if rest ~= "" then
			item = tonumber(rest) or ns:FindItems(rest, 1)[1]
			if not item then ns:Print(string.format(L["No item matching \"%s\"."], rest)); return end
		end
		ns:ShowFarm(item)
	elseif cmd == "scan" then
		ns:ScanAuctionHouse()
	elseif cmd == "price" or cmd == "value" then
		local id = tonumber(rest) or (rest ~= "" and ns:FindItems(rest, 1)[1])
		if not id then ns:Print(L["Which item? /fgs price <item name>"]); return end
		local p, src, age = ns:MarketPrice(id)
		local name = ns:ItemName(id) or (L["Item "] .. id)
		if not p then ns:Print(string.format(L["%s: no price yet. Scan the Auction House with /fgs scan."], name))
		elseif src == "ah" then
			local trend = ns:TrendText(id)
			ns:Print(string.format(L["%s: %s each (Auction House, scanned %s ago)"], name, ns.MoneyText(p), ns.FormatDuration(age or 0)) .. (trend and ("  " .. trend) or ""))
		else ns:Print(string.format(L["%s: %s each (what a vendor pays)"], name, ns.MoneyText(p))) end
	elseif cmd == "perf" then ns:StartPerf(tonumber(rest))
	elseif cmd == "health" then ns:PrintDataHealth(rest:lower() == "all")
	elseif cmd == "char" or cmd == "character" then
		ns:UseCharacterSettings(not ns:UsesCharacterSettings())
		ns:Print(ns:UsesCharacterSettings() and L["This character now has its own settings."] or L["This character uses the shared settings again."])
	elseif cmd == "route" or cmd == "farm" then
		-- "... all": the whole zone, not just the area with the most spawns
		local whole = false
		local verb = rest:lower():match("^%S+")
  if verb ~= "save" and verb ~= "load" and verb ~= "delete" and rest:lower():match("%s+all$") then whole = true; rest = rest:gsub("%s+[aA][lL][lL]$", "") end
		local r = rest:lower()
		if r == "stop" or r == "off" or r == "clear" then ns:StopRoute()
		elseif r == "next" then ns:RouteStep(1)
		elseif r == "prev" or r == "back" then ns:RouteStep(-1)
		elseif r == "share" or r == "code" then ns:ShareRoute()
		elseif r == "import" then ns:ImportRoutePrompt()
		elseif r:match("^import%s+") then ns:ImportRoute(rest:match("^%S+%s+(.+)$"))
		elseif r == "edit" then ns:EditRoute()
		elseif r == "add" or r == "here" then ns:RouteAddStop()
		elseif r == "saved" or r == "list" or r == "load" then ns:SavedRoutesMenu()
		elseif r == "save" or r:match("^save%s+") then ns:SaveRoute(rest:match("^%S+%s+(.+)$"))
		elseif r:match("^load%s+") then ns:LoadSavedRoute(rest:match("^%S+%s+(.+)$"))
		elseif r:match("^delete%s+") then ns:DeleteSavedRoute(rest:match("^%S+%s+(.+)$"))
		elseif rest == "" then
			local id = ns.NpcIDFromGUID(ns.ReadUnitGUID("target"))
			if id then ns:RouteForMob(id, nil, whole) else ns:Print(L["Use /fgs route <mob name>, or target a mob."]) end
		else
			local node = ns.nodes and ns:NodeData(rest) and rest
			if not node and ns.nodes then
				for name in pairs(ns.nodes) do if name:lower() == r then node = name end end
			end
			if node then ns:RouteForNode(node)
			else
				local id = ns:ResolveMob(rest)
				if id then ns:RouteForMob(id, nil, whole) else ns:Print(L["No mob or node matches '"] .. rest .. "'.") end
			end
		end
	elseif cmd == "gather" or cmd == "nodes" then
		if rest=="" then return ns:OpenGatherBook() end
		local r = rest:lower()
		local kinds = { herbs = "herb", herb = "herb", ore = "ore", mining = "ore", chests = "chest", chest = "chest", none = "none", off = "none" }
		if kinds[r] then
			ns:ShowNodeKind(kinds[r])
			ns:Print(r == "none" and L["Gathering nodes hidden."] or (L["Showing "] .. r .. L[" on your maps."]))
		else
			local found
			for _, name in ipairs(ns:NodeTypes()) do
    local label=name:lower()
    if label==r then found=name; break end
    if label:find(r,1,true)==1 and (not found or found:lower():find(r,1,true)~=1) then found=name
    elseif not found and label:find(r,1,true) then found=name end
   end
			if found then
				ns:SetNodeShown(found, not ns:NodeShown(found))
				ns:Print(found .. (ns:NodeShown(found) and L[" shown"] or L[" hidden"]) .. L[" on your maps."])
			else
				ns:ToggleWindow("gathering")
			end
		end
	elseif cmd == "rares" or cmd == "log" or cmd == "rarelog" then
		ns:ToggleRareLog()
	elseif cmd == "watch" then
		local id = rest == "" and ns.NpcIDFromGUID(ns.ReadUnitGUID("target")) or ns:ResolveMob(rest)
		if id then ns:ToggleWatch(id) else ns:Print(L["Not found."]) end
	elseif cmd == "rarealerts" or cmd == "raremode" then
		local m = rest:lower()
		if m == "all" or m == "watchlist" or m == "off" then
			ns.db.settings.rareAlerts = m
			ns:Print(L["Rare alerts: "] .. m)
			ns:Notify()
		else
			ns:Print(L["Rare alerts are '"] .. (ns.db.settings.rareAlerts or "all") .. L["'. Use: /fgs rarealerts all | watchlist | off"])
		end
	elseif cmd == "cooldown" then
		local n = tonumber(rest)
		if n and n >= 0 and n <= 240 then
			ns.db.settings.rareCooldown = math.floor(n)
			ns:Print(L["The same rare won't alert again for "] .. math.floor(n) .. L[" minutes."])
		else
			ns:Print(L["Use: /fgs cooldown <minutes>, e.g. /fgs cooldown 15"])
		end
	elseif cmd == "share" or cmd == "export" or cmd == "import" then
		ns:ToggleShare()
	elseif cmd == "bug" then
		ns:ToggleReport()
	elseif cmd == "welcome" or cmd == "tour" then
		ns:ShowWelcome()
	elseif cmd == "compact" or cmd == "mini" then
		ns:SetCompact(not ns.db.settings.compact)
		if not (FantasyGlassSpotterFrame and FantasyGlassSpotterFrame:IsShown()) then ns:ToggleWindow() end
	elseif cmd == "news" or cmd == "whatsnew" or cmd == "changes" then
		ns:ShowWhatsNew()
	elseif cmd == "contribute" or cmd == "contrib" then
		ns:ToggleContribute()
	elseif cmd == "diag" or cmd == "diagnostics" then
		ns:RunDiagnostics()
	elseif cmd == "settings" or cmd == "profiles" or cmd == "appearance" then
  ns:ToggleFarmDashboard("Settings",cmd=="profiles" and "Profiles" or cmd=="settings" and ns:SimpleView() and "Basics" or "Interface")
 elseif cmd == "options" or cmd == "config" then
  ns:OpenSpotterLibrary("settings")
	elseif cmd == "zone" or cmd == "nearby" then
		ns:ToggleWindow("nearby")
	elseif cmd == "debug" then
		ns.debug = not ns.debug
		ns:Print(L["debug "] .. (ns.debug and L["on"] or L["off"]))
	elseif cmd == "help" or cmd == "?" then
		for _, line in ipairs(HELP) do ns:Print(line) end
	else
		local id = ns:ResolveMob(msg)
		if id then ns:ShowMob(id) else for _, line in ipairs(HELP) do ns:Print(line) end end
	end
end

SLASH_FANTASYGLASSSPOTTER1 = "/fgs"
SLASH_FANTASYGLASSSPOTTER2 = "/spotter"
SlashCmdList.FANTASYGLASSSPOTTER = handler

-- Addon compartment (minimap addon menu), if the client has it
function FantasyGlassSpotter_OnAddonCompartmentClick()
	ns:ToggleFarmDashboard()
end

-- Key bindings (Options > Keybindings > AddOns > Fantasy Glass Spotter)
BINDING_HEADER_FANTASYGLASSSPOTTER = L["Fantasy Glass Spotter"]
BINDING_NAME_FANTASYGLASSSPOTTER_TOGGLE = L["Open / close Fantasy Glass Spotter"]
BINDING_NAME_FANTASYGLASSSPOTTER_TRACKTARGET = L["Track my target"]
BINDING_NAME_FANTASYGLASSSPOTTER_WATCHTARGET = L["Watch my target (rares)"]
BINDING_NAME_FANTASYGLASSSPOTTER_WAYPOINT = L["Waypoint to the nearest tracked spawn"]
BINDING_NAME_FANTASYGLASSSPOTTER_MAPSEARCH = L["Search mobs on the world map"]
BINDING_NAME_FANTASYGLASSSPOTTER_RARELOG = L["Open / close the rare log"]
BINDING_NAME_FANTASYGLASSSPOTTER_TIMERS = L["Show / hide the rare timer panel"]
BINDING_NAME_FANTASYGLASSSPOTTER_GOLD = L["Show / hide the gold per hour panel"]
BINDING_NAME_FANTASYGLASSSPOTTER_ROUTENEXT = L["Farming route: next stop"]
BINDING_NAME_FANTASYGLASSSPOTTER_ROUTEPREV = L["Farming route: previous stop"]
BINDING_NAME_FANTASYGLASSSPOTTER_ROUTESTOP = L["Farming route: stop"]
BINDING_NAME_FANTASYGLASSSPOTTER_RECORD = L["Turn recording on / off"]

function FantasyGlassSpotter_Toggle() ns:ToggleFarmDashboard() end
function FantasyGlassSpotter_TrackTarget() ns:TrackTarget() end
function FantasyGlassSpotter_WatchTarget()
	local id = ns.NpcIDFromGUID(ns.ReadUnitGUID("target"))
	if id then ns:ToggleWatch(id) else ns:Print(L["Target an NPC first."]) end
end
function FantasyGlassSpotter_Waypoint() ns:WaypointNearestTracked() end
function FantasyGlassSpotter_MapSearch() if ns.FocusMapSearch then ns:FocusMapSearch() end end
function FantasyGlassSpotter_RareLog() ns:ToggleRareLog() end
function FantasyGlassSpotter_Timers() handler("timers") end
function FantasyGlassSpotter_Gold() handler("gold") end
function FantasyGlassSpotter_RouteNext() if ns.route then ns:RouteStep(1) else ns:Print(L["No farming route is running."]) end end
function FantasyGlassSpotter_RoutePrev() if ns.route then ns:RouteStep(-1) else ns:Print(L["No farming route is running."]) end end
function FantasyGlassSpotter_RouteStop() if ns.route then ns:StopRoute() end end
function FantasyGlassSpotter_Record() toggleSetting("record") end
