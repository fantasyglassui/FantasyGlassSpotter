-- Fantasy Glass Spotter: diagnostics (/fgs diag) and the Report a problem window

local ADDON, ns = ...
local L = ns.L

local function yes(v) return v and "yes" or "NO" end

-- Plain lines describing this client and the add-on's state
function ns:DiagnosticLines()
	local lines = {}
	local function add(label, value) lines[#lines + 1] = label .. ": " .. tostring(value) end
	local ok,version,build,_,iface=pcall(GetBuildInfo)
	if not ok then version,build,iface="?","?","?" end
	add("Fantasy Glass Spotter", self.version)
	add("Client", tostring(version) .. " (" .. tostring(build) .. "), interface " .. tostring(iface))
	add("Spots from other add-ons", (function()
		local n = ns.ExternalSourceNames and ns:ExternalSourceNames() or {}
		return (#n > 0 and table.concat(n, ", ") or "none installed") .. (ns.db.settings.otherAddons and "" or " (off)")
	end)())
	add("Spotter network", (function()
		local N = ns.Network
		if not ns.db.settings.network then return "off" end
		if ns.db.net and ns.db.net.blocked then return "blocked by the game (" .. ns.db.net.blocked .. ")" end
		if not (N and N.Active()) then return "not joined" end
		return string.format("channel %d, sent %d, received %d, ignored %d, confirmed %d", N.channelID, N.stats.sent, N.stats.received, N.stats.ignored, N.stats.spotsConfirmed)
	end)())
	add("Auction House scan", (function()
		if not (self.CanReadListings and self.CanReadListings()) then return "NOT available" end
		local t, listings, items = ns:MarketScanInfo()
		return t and string.format("yes, last %s ago (%d listings, %d items)", ns.FormatDuration(time() - t), listings, items) or "yes, not scanned yet"
	end)())
	add("Gold per hour", (function()
		local g = ns:GoldSession()
		return string.format("%s, %d items, %ds%s", g.running and "running" or "paused", #g.items, math.floor(g.seconds), g.rate and (", " .. ns.MoneyText(g.rate, true) .. "/h") or "")
	end)())
	add("Saved data", ns.SavedSummary and ns:SavedSummary() or "?")
	add("Wallet readable",yes(self.ReadWallet and self.ReadWallet()~=nil))
	local missing={}
	for event in pairs(self.missingEvents or {}) do missing[#missing+1]=event end
	if #missing>0 then
		table.sort(missing)
		add("Unavailable optional events",table.concat(missing,", "))
	end
	add("AetherGuide link", ns.aetherGuideLinked and "yes" or "no")
	add("Farming modules", "4.0.2 Reforged")

 local enabled=self.db.settings.bundled
 local loaded=enabled and self:EnsureData()
 local ok,ready=pcall(self.FieldReady,self)
 local fieldOK=loaded and ok and ready
 add("Field index", fieldOK and ("v"..self.fieldIndex.version.." / "..self.fieldIndex.digest:sub(1,12)) or (loaded and "incomplete data folder" or "unavailable"))
 add("Field locations recorded this login", self.fieldRecorded or 0)
 add("Loot window event registered",yes(self.farmWindowAvailable))
 add("Matched / skipped loot windows",(self.farmMatched or 0).." / "..(self.farmSkipped or 0))
 add("Adaptive routes",yes(self.FarmProfile and self:FarmProfile().adaptive))
	add("Direct kill event registered",yes(self.farmPartyKillAvailable))
	add("Direct kill events received",self.farmPartyEventsSeen or 0)
	add("Active farming session",yes(self.farmSession))
	add("Session history",#(self.db.farmHistory or {}))
	local route=self.route
	add("Route state",route and (route.paused and "paused" or route.offMap and "off map" or route.stalled and "stalled" or "active") or (self.db.farmResume and "resume available" or "idle"))
	if route then
		add("Guidance",route.terrainStatus or "direct")
		add("Loop",route.loopTerrainStatus or "geometric")
	end
	add("Farm loot event registered", yes(self.farmLootEventAvailable))
 add("Farm loot events received", self.farmLootEventsSeen or 0)
 if self.PerformanceLines then for _,line in ipairs(self:PerformanceLines()) do lines[#lines+1]=line end end
	add("Locale", GetLocale and GetLocale() or "?")
	add("Spawn database loaded", yes(loaded))
 if not enabled then add("Data load status","off in settings")
 elseif not loaded and self.dataFailure then add("Data load status", self.dataFailure) end
	if loaded and self.bundled then
		local ok,a=pcall(self.FieldCheck,self,true)
		if ok and a then
			add("Forever mobs / positions / loot and skinning links / node positions",string.format("%d / %d / %d / %d",a.mapped,a.mobs,a.loot+a.skins,a.nodes))
			add("Field record counts",a.complete and "OK" or "unexpected")
			add("Field flags / duplicates",a.flags.." / "..a.duplicates)
		else
			add("Field scan","unavailable")
		end
		local n = 0
		for _ in pairs(self.bundled) do n = n + 1 end
		add("  mobs / routes / loot / nodes / translated names", n .. " / " .. yes(self.routes) .. " / "
			.. yes(self.items) .. " / " .. yes(self.nodes) .. " / " .. (self.npcNames and "yes" or "no (English client or none)"))
	end
	local mapID, x, y = self.PlayerMapPos()
	add("Your map position", mapID and string.format("%s (%d) %.1f, %.1f", self.GetMapName(mapID), mapID, x * 100, y * 100) or "NOT available")
	add("Map size in yards", yes(mapID and self.MapYards(mapID)))
	local artOK,art=pcall(C_Map and C_Map.GetMapArtLayerTextures,mapID,1)
	add("Zone map art (preview)",yes(mapID and artOK and type(art)=="table" and #art>0))
	add("Line drawing (routes)", yes(UIParent.CreateLine ~= nil))
	add("Secret-value checks", yes(_G.issecretvalue ~= nil))
	add("Rare markers (vignettes)", yes(self.HasMarkerAPI and self.HasMarkerAPI()))
	add("Addon messages (sharing)", yes((C_ChatInfo and C_ChatInfo.SendAddonMessage) or _G.SendAddonMessage))
	add("Waypoints", (self.WaypointProvider and self.WaypointProvider(false)) or "NONE")
	add("Route pin management", (self.WaypointProvider and self.WaypointProvider(true)) or "tracker only")
	add("Profession ranks",yes(type(GetProfessions)=="function" and type(GetProfessionInfo)=="function"))
	add("Settings scope", self.UsesCharacterSettings and self:UsesCharacterSettings() and "character" or "account")
	if self.AddonMetadata then
		add("Main build",self.AddonMetadata("FantasyGlassSpotter","X-Build") or "unknown")
		add("Data build",self.AddonMetadata("FantasyGlassSpotter_Data","X-Build") or "unknown")
	end
	local OM = _G.OpenMapAPI
	add("OpenMap", type(OM)=="table" and ("version " .. tostring(OM.version) .. ", stitched map " .. (self.OpenMap.Stitched() and "on" or "off")) or "not loaded")
	local guid = self.ReadUnitGUID("target")
	if self.NpcIDFromGUID(guid) then
		local _, age = self.SpawnTimeFromGUID(guid)
		add("Target spawn age (from GUID)", age and self.FormatDuration(age) or "NOT readable")
		add("Target dead check", tostring(UnitIsDead and self.clean(UnitIsDead("target"))))
	end
	local mobs, tracked, nodes = 0, 0, 0
	for _ in pairs(self.db.mobs) do mobs = mobs + 1 end
	for _ in pairs(self.db.tracked) do tracked = tracked + 1 end
	for _ in pairs(self.db.settings.nodes) do nodes = nodes + 1 end
	add("Recorded mobs / tracked / node types shown", mobs .. " / " .. tracked .. " / " .. nodes)
	local s = self.db.settings
	add("Settings", string.format("record=%s database=%s worldmap=%s minimap=%s routes=%s rareAlerts=%s",
		tostring(s.record), tostring(s.bundled), tostring(s.worldmap), tostring(s.minimap), tostring(s.routes), tostring(s.rareAlerts)))
	return lines
end

-- Keep the report accessible when an optional module cannot be queried.
local function safeLines(self)
 local ok,lines=pcall(self.DiagnosticLines,self)
 if ok and type(lines)=="table" then return lines end
 return {"Fantasy Glass Spotter "..tostring(self.version).."  /  "..tostring(self.ReforgedBuild),
  "Diagnostic section unavailable. Run /fgs check.",tostring(lines)}
end
function ns:RunDiagnostics()
	self:Print(ns.Hex("accent") .. L["--- Fantasy Glass Spotter diagnostics ---|r"])
	for _, line in ipairs(safeLines(self)) do
		self:Print((line:gsub(": NO$", ": " .. ns.Hex("bad") .. "NO|r"):gsub(": NOT ", ": " .. ns.Hex("bad") .. "NOT|r ")))
	end
	if #self.errorLog > 0 then
		self:Print(ns.Hex("bad") .. #self.errorLog .. L[" error(s) caught.|r Use Report a problem (Settings, or /fgs report) to copy them."])
	end
	self:Print(L["To report a problem: /fgs report"])
end

-- The full text for a bug report
function ns:ReportText()
	local out = { "Fantasy Glass Spotter problem report", "" }
	for _, line in ipairs(safeLines(self)) do out[#out + 1] = line end
	out[#out + 1] = ""
	if #self.errorLog == 0 then
		out[#out + 1] = "Errors caught by the add-on: none"
	else
		out[#out + 1] = "Errors caught by the add-on (newest first):"
		for _, e in ipairs(self.errorLog) do
			out[#out + 1] = string.format("- [%s] %s%s", date("%H:%M:%S", e.t), e.msg, e.count > 1 and (" (x" .. e.count .. ")") or "")
		end
	end
	return table.concat(out, "\n")
end

---------------------------------------------------------------------------
-- Report a problem window
---------------------------------------------------------------------------
local win, box, link, status

local function selectAll(eb)
	eb:SetFocus()
	eb:HighlightText()
end

local function refresh()
	box:SetText(ns:ReportText())
	box:SetCursorPosition(0)
	link:SetText(ns.ISSUES_URL)
	local n = #ns.errorLog
	status:SetText(n == 0 and L["No errors caught this session."] or (ns.Hex("bad") .. n .. L[" error(s) caught this session|r, included in the report."]))
end

local function build()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterReportFrame", 560, 482, L["Report a problem"])
	win:SetFrameStrata("DIALOG")

	local steps = T.Text(win, 12)
	steps:SetPoint("TOPLEFT", 16, -64)
	steps:SetPoint("RIGHT", -16, 0)
	steps:SetJustifyH("LEFT")
	steps:SetText(L["1. Click "] .. ns.Hex("accent") .. L["Copy report|r, then press Ctrl+C (Cmd+C on a Mac).\n"]
		.. L["2. Click "] .. ns.Hex("accent") .. L["Copy link|r and open the address in your web browser (or find the add-on on GitHub).\n"]
		.. L["3. Describe what went wrong and paste the report into the form."])
	steps:SetJustifyV("TOP")

	-- the report, in a scrolling read-only box
	local frame = CreateFrame("Frame", nil, win)
	frame:SetPoint("TOPLEFT", steps, "BOTTOMLEFT", -2, -10) -- below the steps, however many lines they take
	frame:SetPoint("BOTTOMRIGHT", -14, 108)
	T.Glass(frame, "inset")
	local sf = CreateFrame("ScrollFrame", nil, frame)
	sf:SetPoint("TOPLEFT", 8, -8)
	sf:SetPoint("BOTTOMRIGHT", -8, 8)
	box = CreateFrame("EditBox", nil, sf)
	box:SetMultiLine(true)
	box:SetAutoFocus(false)
	box:SetFont(T.FONT, 11, "")
	box:SetTextColor(T.TEXT[1], T.TEXT[2], T.TEXT[3])
	box:SetWidth(560 - 28 - 16)
	box:SetHeight(200)
	sf:SetScrollChild(box)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, d)
		local range = self.GetVerticalScrollRange and self:GetVerticalScrollRange() or 0
		self:SetVerticalScroll(math.max(0, math.min(range, self:GetVerticalScroll() - d * 40)))
	end)
	sf:SetScript("OnMouseDown", function() selectAll(box) end)
	-- keep it read-only: any edit puts the report back
	box:SetScript("OnTextChanged", function(self, user) if user then refresh(); selectAll(self) end end)
	box:SetScript("OnEscapePressed", box.ClearFocus)

	-- the bug form address
	local linkLabel = T.Text(win, 11, "muted")
	linkLabel:SetPoint("BOTTOMLEFT", 16, 86)
	linkLabel:SetText(L["Bug report form:"])
	link = T.Field(win, 560 - 32 - 100, 22)
	link:SetPoint("BOTTOMLEFT", 14, 58)
	link:SetScript("OnTextChanged", function(self, user) if user then self:SetText(ns.ISSUES_URL); selectAll(self) end end)
	link:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)

	status = T.Text(win, 11)
	status:SetPoint("BOTTOMLEFT", 16, 40)
	status:SetPoint("RIGHT", -16, 0)
	status:SetJustifyH("LEFT")

	local copy = T.Button(win, L["Copy report"], 120, 24, "primary")
	copy:SetPoint("BOTTOMLEFT", 14, 10)
	copy:SetScript("OnClick", function() refresh(); selectAll(box); status:SetText(L["Report selected: press Ctrl+C (Cmd+C on a Mac) to copy it."]) end)
	local copyLink = T.Button(win, L["Copy link"], 100, 24)
	copyLink:SetPoint("LEFT", link, "RIGHT", 6, 0)
	copyLink:SetScript("OnClick", function() selectAll(link); status:SetText(L["Link selected: press Ctrl+C (Cmd+C on a Mac) to copy it."]) end)
	local again = T.Button(win, L["Refresh"], 90, 24)
	again:SetPoint("LEFT", copy, "RIGHT", 8, 0)
	again:SetScript("OnClick", refresh)
	local clear = T.Button(win, L["Clear errors"], 110, 24, "ghost")
	clear:SetPoint("BOTTOMRIGHT", -14, 10)
	clear:SetScript("OnClick", function() wipe(ns.errorLog); refresh() end)

	win:SetScript("OnShow", refresh)
	win:Hide()
 T.FitDialog(win)
end

function ns:ToggleReport(open)
	if not win then build() end
	win:SetShown(open==true or not win:IsShown())
end
