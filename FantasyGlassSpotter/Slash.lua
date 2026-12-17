-- Fantasy Glass Spotter: slash commands

local ADDON, ns = ...

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
local HELP = {
	"/fgs  - open the window (or click the minimap button)",
	"/fgs <mob name>  - open the window on that mob",
	"/fgs settings | zone  - open a specific tab",
	"/fgs item <name>  - which mobs drop an item",
	"/fgs share  - export / import sightings with friends",
	"/fgs rares  - the rare log",
	"/fgs timers  - show / hide the rare timer panel",
	"/fgs route <mob name>  - farming route through its spawns (stop / next / prev)",
	"/fgs gather herbs | ore | chests | none | <node name>  - show nodes on your maps",
	"/fgs watch <name>  - add / remove a rare on your watchlist",
	"/fgs rarealerts all | watchlist | off  - which rares alert you",
	"/fgs cooldown <minutes>  - wait before the same rare alerts again",
	"/fgs report  - report a problem (copyable report and the bug form link)",
	"/fgs diag  - print diagnostics in chat",
	"/fgs welcome  - show the welcome panel again",
	"/fgs track [name]  - track a mob (no name = your target)",
	"/fgs untrack <name>",
	"/fgs list  - list tracked mobs",
	"/fgs show <name>  - show a mob on the map WITHOUT tracking it",
	"/fgs clearpreview  - hide that preview",
	"/fgs where <name>  - print spawn locations",
	"/fgs way <name>  - waypoint to nearest spawn (TomTom if installed)",
	"/fgs record  - turn recording on/off (off = read-only viewer)",
	"/fgs database  - turn the bundled spawn database on/off",
	"/fgs showall | minimap | worldmap | mapsearch | alert | sound  - toggle options",
	"/fgs forget <name>  - delete YOUR recorded data for a mob",
	"/fgs reset confirm  - delete ALL your recorded data",
}

local TOGGLES = {
	showall = "showAll", minimap = "minimap", worldmap = "worldmap", alert = "alert",
	sound = "sound", record = "record", database = "bundled", db = "bundled", mapsearch = "mapSearch",
	routes = "routes", arrow = "edgeArrow", livepins = "livePins", autonext = "routeAutoAdvance", toasts = "fguiToasts", vignettes = "vignettes", shareparty = "shareParty", shareguild = "shareGuild",
}

local function toggleSetting(key)
	ns.db.settings[key] = not ns.db.settings[key]
	local label = key == "bundled" and "database" or key
	ns:Print(label .. " " .. (ns.db.settings[key] and "on" or "off"))
	ns:Notify()
end

local function handler(msg)
	msg = strtrim(msg or "")
	local cmd, rest = msg:match("^(%S*)%s*(.-)$")
	cmd = (cmd or ""):lower()

	if cmd == "" then
		ns:ToggleWindow()
	elseif cmd == "track" then
		if rest == "" then return ns:TrackTarget() end
		local id = ns:ResolveMob(rest)
		if id then ns:Track(id) else ns:Print("No mob matches '" .. rest .. "'.") end
	elseif cmd == "untrack" then
		local id = rest == "" and ns.NpcIDFromGUID(UnitGUID("target")) or ns:ResolveMob(rest)
		if id then ns:Untrack(id) else ns:Print("Not found.") end
	elseif cmd == "list" then
		local any = false
		for npcID, icon in pairs(ns.db.tracked) do
			any = true
			local info = ns:MobInfo(npcID)
			local points, _, _, mine, fromDB = ns:MobStats(npcID)
			ns:Print(string.format("|T%s%d:0|t %s - %d spawn points (%d yours, %d database)",
				ns.ICON_PATH, icon, info and info.name or npcID, points, mine, fromDB))
		end
		if not any then ns:Print("Not tracking anything. Use /fgs track <name>.") end
	elseif cmd == "show" or cmd == "preview" then
		local id = rest == "" and ns.NpcIDFromGUID(UnitGUID("target")) or ns:ResolveMob(rest)
		ns:Preview(id)
	elseif cmd == "clearpreview" or cmd == "hide" then
		ns:ClearPreview()
		ns:Print("Preview cleared.")
	elseif cmd == "where" then
		local id = ns:ResolveMob(rest)
		local info = id and ns:MobInfo(id)
		if not info then return ns:Print("Not found.") end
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
				#pts > 6 and ("  +" .. (#pts - 6) .. " more") or ""))
		end
		if not any then ns:Print("  no spawn points known") end
	elseif cmd == "way" then
		local id = ns:ResolveMob(rest)
		if id then ns:SetWaypoint(id) else ns:Print("Not found.") end
	elseif cmd == "forget" then
		local id = ns:ResolveMob(rest)
		if not id or not ns.db.mobs[id] then return ns:Print("You have no recorded data for that mob.") end
		local name = ns.db.mobs[id].name or id
		ns.db.mobs[id] = nil
		ns:Print("Forgot your recordings of " .. name)
		ns:Notify()
	elseif cmd == "reset" then
		if rest == "confirm" then
			wipe(ns.db.mobs); wipe(ns.db.tracked); wipe(ns.db.kills); wipe(ns.db.respawn)
			ns:Print("All recorded data deleted. (The bundled database is unaffected.)")
			ns:Notify()
		else
			ns:Print("Type /fgs reset confirm to delete ALL your recorded spawn data.")
		end
	elseif TOGGLES[cmd] then
		toggleSetting(TOGGLES[cmd])
	elseif cmd == "item" or cmd == "loot" or cmd == "drops" then
		local ids = ns:FindItems(rest, 1)
		if ids[1] then ns:ShowItem(ids[1]) else ns:Print("No item with known droppers matches '" .. rest .. "'.") end
	elseif cmd == "timers" or cmd == "timer" then
		ns.db.settings.timerPanel = not ns.db.settings.timerPanel
		ns:Print("Rare timer panel " .. (ns.db.settings.timerPanel and "on (it shows when you track or watch something)" or "off"))
		ns:UpdateTimerPanel()
	elseif cmd == "route" or cmd == "farm" then
		local r = rest:lower()
		if r == "stop" or r == "off" or r == "clear" then ns:StopRoute()
		elseif r == "next" then ns:RouteStep(1)
		elseif r == "prev" or r == "back" then ns:RouteStep(-1)
		elseif rest == "" then
			local id = ns.NpcIDFromGUID(UnitGUID("target"))
			if id then ns:RouteForMob(id) else ns:Print("Use /fgs route <mob name>, or target a mob.") end
		else
			local node = ns.nodes and ns:NodeData(rest) and rest
			if not node and ns.nodes then
				for name in pairs(ns.nodes) do if name:lower() == r then node = name end end
			end
			if node then ns:RouteForNode(node)
			else
				local id = ns:ResolveMob(rest)
				if id then ns:RouteForMob(id) else ns:Print("No mob or node matches '" .. rest .. "'.") end
			end
		end
	elseif cmd == "gather" or cmd == "nodes" then
		local r = rest:lower()
		local kinds = { herbs = "herb", herb = "herb", ore = "ore", mining = "ore", chests = "chest", chest = "chest", none = "none", off = "none" }
		if kinds[r] then
			ns:ShowNodeKind(kinds[r])
			ns:Print(r == "none" and "Gathering nodes hidden." or ("Showing " .. r .. " on your maps."))
		else
			local found
			for _, name in ipairs(ns:NodeTypes()) do if name:lower():find(r, 1, true) then found = name; break end end
			if found then
				ns:SetNodeShown(found, not ns:NodeShown(found))
				ns:Print(found .. (ns:NodeShown(found) and " shown" or " hidden") .. " on your maps.")
			else
				ns:ToggleWindow("gathering")
			end
		end
	elseif cmd == "rares" or cmd == "log" or cmd == "rarelog" then
		ns:ToggleRareLog()
	elseif cmd == "watch" then
		local id = rest == "" and ns.NpcIDFromGUID(UnitGUID("target")) or ns:ResolveMob(rest)
		if id then ns:ToggleWatch(id) else ns:Print("Not found.") end
	elseif cmd == "rarealerts" or cmd == "raremode" then
		local m = rest:lower()
		if m == "all" or m == "watchlist" or m == "off" then
			ns.db.settings.rareAlerts = m
			ns:Print("Rare alerts: " .. m)
			ns:Notify()
		else
			ns:Print("Rare alerts are '" .. (ns.db.settings.rareAlerts or "all") .. "'. Use: /fgs rarealerts all | watchlist | off")
		end
	elseif cmd == "cooldown" then
		local n = tonumber(rest)
		if n and n >= 0 and n <= 240 then
			ns.db.settings.rareCooldown = math.floor(n)
			ns:Print("The same rare won't alert again for " .. math.floor(n) .. " minutes.")
		else
			ns:Print("Use: /fgs cooldown <minutes>, e.g. /fgs cooldown 15")
		end
	elseif cmd == "share" or cmd == "export" or cmd == "import" then
		ns:ToggleShare()
	elseif cmd == "report" or cmd == "bug" then
		ns:ToggleReport()
	elseif cmd == "welcome" or cmd == "tour" then
		ns:ShowWelcome()
	elseif cmd == "diag" or cmd == "diagnostics" then
		ns:RunDiagnostics()
	elseif cmd == "settings" or cmd == "options" or cmd == "config" then
		ns:ToggleWindow("settings")
	elseif cmd == "zone" or cmd == "nearby" then
		ns:ToggleWindow("nearby")
	elseif cmd == "debug" then
		ns.debug = not ns.debug
		ns:Print("debug " .. (ns.debug and "on" or "off"))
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
	ns:ToggleWindow()
end

-- Key bindings (Options > Keybindings > AddOns > Fantasy Glass Spotter)
BINDING_HEADER_FANTASYGLASSSPOTTER = "Fantasy Glass Spotter"
BINDING_NAME_FANTASYGLASSSPOTTER_TOGGLE = "Open / close Fantasy Glass Spotter"
BINDING_NAME_FANTASYGLASSSPOTTER_TRACKTARGET = "Track my target"
BINDING_NAME_FANTASYGLASSSPOTTER_MAPSEARCH = "Search mobs on the world map"
function FantasyGlassSpotter_Toggle() ns:ToggleWindow() end
function FantasyGlassSpotter_TrackTarget() ns:TrackTarget() end
function FantasyGlassSpotter_MapSearch() if ns.FocusMapSearch then ns:FocusMapSearch() end end
