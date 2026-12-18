-- Fantasy Glass Spotter: spots from other add-ons
-- When an add-on that knows where mobs spawn is installed, its spots join yours and the database's on
-- your maps (drawn like database spots, and their tooltip says where they came from). They're read
-- when needed, never saved, and never contributed as yours. Turn them off in Settings.
--   * Questie: its NPC spawns (often newer than the data bundled with Spotter)
--   * AetherGuide: where its guide places an NPC
-- Each source is asked inside pcall: an add-on that changes or breaks can't break Spotter.

local ADDON, ns = ...
local L = ns.L

local sources = {}
ns.externalSources = sources

local function inRange(v) return type(v) == "number" and v >= 0 and v <= 100 end

-- Questie: QuestieDB:GetNPC(id).spawns = { [areaId] = { {x, y}, ... } }, x/y 0-100
sources[#sources + 1] = {
	id = "Questie",
	label = "Questie",
	available = function() return type(QuestieLoader) == "table" and type(QuestieLoader.ImportModule) == "function" end,
	get = function(npcID)
		local DB = QuestieLoader:ImportModule("QuestieDB")
		local Z = QuestieLoader:ImportModule("ZoneDB")
		if not (DB and DB.GetNPC and Z and Z.GetUiMapIdByAreaId) then return nil end
		local npc = DB:GetNPC(npcID)
		local spawns = npc and npc.spawns
		if type(spawns) ~= "table" then return nil end
		local out
		for areaID, list in pairs(spawns) do
			local mapID = type(areaID) == "number" and Z:GetUiMapIdByAreaId(areaID)
			if type(mapID) == "number" and type(list) == "table" then
				for _, c in ipairs(list) do
					if type(c) == "table" and inRange(c[1]) and inRange(c[2]) then
						out = out or {}
						out[mapID] = out[mapID] or {}
						local t = out[mapID]
						if #t < 150 then t[#t + 1] = { x = c[1] / 100, y = c[2] / 100 } end
					end
				end
			end
		end
		return out
	end,
}

-- AetherGuide: GetEntity("npc", id) gives one position (map, x, y 0-100), merged from its sources.
-- Spotter is one of those sources (API.lua), so it isn't asked while Spotter asks.
sources[#sources + 1] = {
	id = "AetherGuide",
	label = "AetherGuide",
	available = function() return type(AetherGuide) == "table" and type(AetherGuide.API) == "table" and type(AetherGuide.API.GetEntity) == "function" end,
	get = function(npcID)
		ns.askingOthers = true
		local ok, rec = pcall(AetherGuide.API.GetEntity, "npc", npcID)
		ns.askingOthers = false
		if not ok or type(rec) ~= "table" then return nil end
		local mapID, x, y = rec.map, rec.x, rec.y
		if type(mapID) ~= "number" or not inRange(x) or not inRange(y) then return nil end
		-- if the position only came from Spotter itself, it's nothing new
		local from = type(rec.sources) == "table" and rec.sources.x
		if type(from) == "table" and #from > 0 then
			local other = false
			for _, src in ipairs(from) do
				if type(src) == "table" and not tostring(src.source or ""):find("FantasyGlassSpotter", 1, true) then other = true end
			end
			if not other then return nil end
		end
		return { [mapID] = { { x = x / 100, y = y / 100 } } }
	end,
}

-- which sources are installed now (for Settings and the diagnostics)
function ns:ExternalSourceNames()
	local out = {}
	for _, src in ipairs(sources) do
		local ok, yes = pcall(src.available)
		if ok and yes then out[#out + 1] = src.label end
	end
	return out
end

-- { [mapID] = { {x, y, db = true, from = label}, ... } } or nil; cached for the session
local cache = {}
function ns:ExternalSpawns(npcID)
	if not (self.db and self.db.settings.otherAddons) or self.askingOthers or type(npcID) ~= "number" then return nil end
	local hit = cache[npcID]
	if hit ~= nil then return hit or nil end
	local merged
	for _, src in ipairs(sources) do
		local ok, yes = pcall(src.available)
		if ok and yes then
			local ok2, maps = pcall(src.get, npcID)
			if not ok2 then
				self:LogError("spots from " .. src.label, maps)
			elseif type(maps) == "table" then
				for mapID, list in pairs(maps) do
					merged = merged or {}
					merged[mapID] = merged[mapID] or {}
					for _, p in ipairs(list) do
						local t = merged[mapID]
						t[#t + 1] = { x = p.x, y = p.y, db = true, from = src.label }
					end
				end
			end
		end
	end
	cache[npcID] = merged or false
	return merged
end

function ns:ClearExternalSpawns() wipe(cache) end

-- other add-ons may finish loading their data after login: forget early misses once they have
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	C_Timer.After(20, function() wipe(cache); ns:Notify() end)
end)
