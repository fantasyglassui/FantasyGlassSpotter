-- Fantasy Glass Spotter: the best places to farm
-- For each mob at your level whose drops players counted: the area with the most spawns (the same
-- area a farming route takes), how many kills an hour it allows (by spawns and respawn time, and
-- how fast one mob can be fought and looted), and what that's worth at market prices, skinning
-- included if you can skin. Or, for one item: where you'd get the most of it an hour.
-- These are estimates for comparing places, not promises.

local ADDON, ns = ...
local L = ns.L

local KILL_TIME = 22          -- seconds to fight and loot one ordinary mob, travel between included
local DEFAULT_RESPAWN = 300   -- an ordinary mob's respawn when it hasn't been measured
local LEVELS_BELOW, LEVELS_ABOVE = 6, 2
local CACHE_FOR = 60
local SKINNING = 393

local cache

-- can you skin? (then skinning counts towards a mob's worth)
function ns:CanSkin()
	if GetProfessions and GetProfessionInfo then
		local ok, a, b = pcall(GetProfessions)
		if ok then
			for _, i in ipairs({ a, b }) do
				local r = { pcall(GetProfessionInfo, i) }
				if r[1] and r[8] == SKINNING then return true end
			end
		end
	end
	local known = (C_SpellBook and C_SpellBook.IsSpellKnown) or IsPlayerSpell
	if known then
		for _, id in ipairs({ 8613, 8617, 8618, 10768 }) do
			local ok, yes = pcall(known, id)
			if ok and yes then return true end
		end
	end
	return false
end

local function farmable(mapID)
	local info = C_Map.GetMapInfo(mapID)
	return not (info and info.mapType and info.mapType ~= 3)
end

-- the best area for one mob on one map: spawns in it, kills an hour, respawn used
function ns:FarmEstimate(npcID, mapID)
	local S = ns.RouteSolver
	local pts = self:PointsFor(npcID, mapID)
	if not S or #pts == 0 then return nil end
	local dist = S.yardsFn(mapID)
	local w, h = self.MapYards(mapID)
	local stops = S.cluster(pts, dist, w, h)
	local area = S.bestArea(stops, dist)
	local spawns = 0
	for _, q in ipairs(area) do spawns = spawns + q.n end
	local measured = self.RespawnEstimate and self:RespawnEstimate(npcID)
	local respawn = measured or DEFAULT_RESPAWN
	local kills = math.min(3600 / KILL_TIME, spawns * 3600 / respawn)
	return { spawns = spawns, kills = kills, respawn = respawn, measured = measured and true or false }
end

-- mobs whose drops or skinning players counted
local function candidates()
	local set = {}
	for _, list in pairs(ns.dropRates or {}) do
		for i = 1, #list, 3 do set[list[i]] = true end
	end
	for _, list in pairs(ns.skinRates or {}) do
		for i = 1, #list, 3 do set[list[i]] = true end
	end
	return set
end

-- { { npcID, mapID, value (copper an hour, or items an hour for an item), gold (copper an hour),
--     spawns, kills, respawn, measured, worth }, ... } best first
function ns:BestFarmSpots(itemID, limit)
	limit = limit or 25
	if not self:EnsureData() then return {} end
	local level = UnitLevel and UnitLevel("player") or 1
	local skin = self:CanSkin()
	local key = table.concat({ level, itemID or 0, skin and 1 or 0, self.db.settings.priceSource or "" }, ":")
	if cache and cache.key == key and time() - cache.t < CACHE_FOR then return cache.list end

	local ids = {}
	if itemID then
		for _, id in ipairs(self:DroppersOf(itemID)) do ids[id] = true end
	else
		ids = candidates()
	end
	local out = {}
	for npcID in pairs(ids) do
		local info = self:MobInfo(npcID)
		local ok = info and (info.class == nil or info.class == "normal")
		if ok and not itemID then
			ok = (info.maxLevel or 0) >= level - LEVELS_BELOW and (info.minLevel or 99) <= level + LEVELS_ABOVE
		elseif ok then
			ok = (info.minLevel or 0) <= level + LEVELS_ABOVE + 1
		end
		local chance = ok and itemID and self:DropRate(itemID, npcID)
		if itemID and not chance then ok = false end
		local worth = 0
		if ok then
			local loot, skinWorth = self:MobWorth(npcID)
			worth = (loot or 0) + (skin and skinWorth or 0)
			if not itemID and worth <= 0 then ok = false end
		end
		if ok then
			local best
			for mapID in pairs(self:MapsFor(npcID)) do
				if farmable(mapID) then
					local est = self:FarmEstimate(npcID, mapID)
					if est and est.spawns >= 2 then
						local value = itemID and est.kills * chance or est.kills * worth
						if not best or value > best.value then
							best = { npcID = npcID, mapID = mapID, value = value, gold = est.kills * worth, spawns = est.spawns,
								kills = est.kills, respawn = est.respawn, measured = est.measured, worth = worth }
						end
					end
				end
			end
			if best and best.value > 0 then out[#out + 1] = best end
		end
	end
	table.sort(out, function(a, b)
		if a.value ~= b.value then return a.value > b.value end
		return a.npcID < b.npcID
	end)
	while #out > limit do table.remove(out) end
	cache = { key = key, t = time(), list = out }
	return out
end

function ns:ForgetFarmSpots() cache = nil end

-- short money for narrow columns: 12.3g, 45s, 8c
function ns.MoneyShort(copper)
	copper = copper or 0
	if copper >= 10000 then
		local g = copper / 10000
		return (g >= 100 and string.format("%dg", math.floor(g + 0.5)) or string.format("%.1fg", g))
	elseif copper >= 100 then
		return string.format("%ds", math.floor(copper / 100 + 0.5))
	end
	return string.format("%dc", math.floor(copper + 0.5))
end
