-- Fantasy Glass Spotter: diagnostics (/fgs diag) - what this client supports, for bug reports

local ADDON, ns = ...

local function yes(v) return v and "|cff7dffa0yes|r" or "|cffff7a7ano|r" end

function ns:RunDiagnostics()
	local p = function(label, value) self:Print(label .. ": " .. tostring(value)) end
	local version, build, _, iface = GetBuildInfo and GetBuildInfo()
	self:Print("|cfff2c76b--- Fantasy Glass Spotter diagnostics ---|r")
	p("Client", tostring(version) .. " (" .. tostring(build) .. "), interface " .. tostring(iface))
	p("Locale", GetLocale and GetLocale() or "?")
	p("Spawn database loaded", yes(self:EnsureData()))
	if self.bundled then
		local n = 0
		for _ in pairs(self.bundled) do n = n + 1 end
		p("  mobs / routes / loot / translated names", n .. " / " .. (self.routes and "yes" or "no") .. " / "
			.. (self.items and "yes" or "no") .. " / " .. (self.npcNames and "yes" or "no (English client or none)"))
	end
	local mapID, x, y = self.PlayerMapPos()
	p("Your map position", mapID and string.format("%s %.1f, %.1f", self.GetMapName(mapID), x * 100, y * 100) or "|cffff7a7anot available|r")
	p("Map size in yards", yes(mapID and self.MapYards(mapID)))
	p("Zone map art (preview)", yes(mapID and pcall(C_Map.GetMapArtLayerTextures, mapID, 1)))
	p("Line drawing (routes)", yes(UIParent.CreateLine ~= nil))
	p("Secret-value checks", yes(_G.issecretvalue ~= nil))
	p("Rare markers (vignettes)", yes(C_VignetteInfo and C_VignetteInfo.GetVignettes))
	p("Combat log access", yes(CombatLogGetCurrentEventInfo ~= nil))
	p("Addon messages (sharing)", yes((C_ChatInfo and C_ChatInfo.SendAddonMessage) or _G.SendAddonMessage))
	p("Waypoints", (TomTom and "TomTom") or ((C_Map.SetUserWaypoint and "built-in") or "|cffff7a7anone|r"))
	local OM = _G.OpenMapAPI
	p("OpenMap", OM and ("version " .. tostring(OM.version) .. ", stitched map " .. (self.OpenMap.Stitched() and "on" or "off")) or "not loaded")
	local guid = self.clean(UnitGUID("target"))
	if self.NpcIDFromGUID(guid) then
		local _, age = self.SpawnTimeFromGUID(guid)
		p("Target spawn age (from GUID)", age and self.FormatDuration(age) or "|cffff7a7anot readable|r")
		p("Target dead check", tostring(self.clean(UnitIsDead("target"))))
	else
		p("Target", "target an NPC and run again to test spawn-age and death checks")
	end
	local mobs = 0
	for _ in pairs(self.db.mobs) do mobs = mobs + 1 end
	p("Your recorded mobs", mobs)
	self:Print("Copy these lines (or screenshot them) when reporting a problem.")
end
