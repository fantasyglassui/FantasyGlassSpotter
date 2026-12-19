-- Fantasy Glass Spotter: the public API other add-ons call, FantasyGlassSpotter_API
-- API.md describes it for their authors.
--   * Read-only data comes back as copies: changing what you get changes nothing in Spotter.
--   * Every function checks its arguments and returns nil (and a reason) instead of raising an error.
--   * Callbacks run inside pcall: a broken handler can't break Spotter (its errors go to /fgs report).
-- Spotter also registers itself with AetherGuide (when installed) as a source of NPC facts.

local ADDON, ns = ...
local L = ns.L

local API = {}
API.VERSION = 1
FantasyGlassSpotter_API = API

local function id(v)
	v = tonumber(v)
	if v and v > 0 and v == math.floor(v) then return v end
end
local function copy(v, depth)
	if type(v) ~= "table" then
		if type(v) == "function" or type(v) == "userdata" or type(v) == "thread" then return nil end
		return v
	end
	depth = depth or 5
	if depth <= 0 then return nil end
	local out = {}
	for k, val in pairs(v) do
		if type(k) == "string" or type(k) == "number" then out[k] = copy(val, depth - 1) end
	end
	return out
end
-- both API.Fn(...) and API:Fn(...) work
local function public(name, fn)
	API[name] = function(first, ...)
		if first == API then return fn(...) end
		return fn(first, ...)
	end
end

local function source(p)
	if p.from then return p.from end
	if p.db then return "database" end
	if p.others and not p.mine then return "shared" end
	return "mine"
end

-- About Spotter
public("GetVersion", function()
	return { api = API.VERSION, addon = ns.version, language = ns.language }
end)

-- One mob: { npcID, name, minLevel, maxLevel, rank, friendly, subName, tracked, watched, respawn, respawnSamples, maps }
-- maps = { [uiMapID] = number of spots }
public("GetMob", function(npcID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	local info = ns:MobInfo(npcID)
	if not info then return nil, "unknown mob" end
	local maps = {}
	for mapID in pairs(ns:MapsFor(npcID)) do maps[mapID] = #ns:PointsFor(npcID, mapID) end
	local secs, n = ns:RespawnEstimate(npcID)
	return {
		npcID = npcID, name = info.name, minLevel = info.minLevel, maxLevel = info.maxLevel,
		rank = info.class or "normal", friendly = info.friendly, subName = info.subName,
		tracked = ns.db.tracked[npcID] ~= nil, watched = ns.db.watchlist[npcID] ~= nil,
		respawn = secs, respawnSamples = n, maps = maps,
	}
end)

-- A mob's spots: list of { mapID, x, y (0-1), seen (times you saw it there, 0 for others), source }
-- source: "mine", "shared" (from friends or your group), "database", or another add-on's name
public("GetSpawns", function(npcID, mapID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	if mapID ~= nil and not id(mapID) then return nil, "mapID must be a whole number" end
	local out = {}
	local maps = mapID and { [id(mapID)] = true } or ns:MapsFor(npcID)
	for m in pairs(maps) do
		for _, p in ipairs(ns:PointsFor(npcID, m)) do
			out[#out + 1] = { mapID = m, x = p.x, y = p.y, seen = (not p.db and p.n) or 0, source = source(p) }
		end
	end
	return out
end)

-- The nearest spot (on your map), else the most-seen one: mapID, x, y, yards (yards only on your map)
public("GetNearestSpawn", function(npcID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	return ns:NearestSpawn(npcID)
end)

-- Mobs by name or NPC ID: list of { npcID, name }, best first
public("FindMobs", function(text, limit)
	if type(text) ~= "string" or text == "" then return nil, "text is needed" end
	limit = math.max(1, math.min(tonumber(limit) or 20, 100))
	local out = {}
	for _, npcID in ipairs(ns:FindMobs(text)) do
		local info = ns:MobInfo(npcID)
		out[#out + 1] = { npcID = npcID, name = info and info.name }
		if #out >= limit then break end
	end
	return out
end)

-- How often a mob drops an item (players' counts): chance 0-1, drops, kills; nil when not counted
public("GetDropRate", function(itemID, npcID)
	itemID, npcID = id(itemID), id(npcID)
	if not (itemID and npcID) then return nil, "itemID and npcID must be whole numbers" end
	return ns:DropRate(itemID, npcID)
end)

-- What skinning a mob gives, from what players skinned: list of { itemID, chance (0-1), skinned }
public("GetSkinning", function(npcID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	local out = {}
	for i, sk in ipairs(ns:SkinsOf(npcID)) do out[i] = { itemID = sk[1], chance = sk[2], skinned = sk[3] } end
	return out
end)

-- An item's market price: copper each, "ah" or "vendor", and the Auction House scan's age in seconds
public("GetMarketPrice", function(itemID)
	itemID = id(itemID)
	if not itemID then return nil, "itemID must be a whole number" end
	return ns:MarketPrice(itemID)
end)

-- The gold-per-hour session: copper an hour (nil in its first minute), copper so far, seconds
public("GetGoldPerHour", function()
	local g = ns:GoldSession()
	return g.rate, g.value, g.seconds
end)

-- Rares whose marker is up right now: list of { npcID, name, mapID, x, y }
public("GetLiveRares", function()
	local out = {}
	for _, e in pairs(ns.liveRares or {}) do
		out[#out + 1] = { npcID = e.id, name = e.name, mapID = e.mapID or e.m, x = e.x, y = e.y }
	end
	return out
end)

-- The rare log, newest first: list of { npcID, name, time, mapID, x, y, source }
public("GetRareLog", function(limit)
	limit = math.max(1, math.min(tonumber(limit) or 20, 200))
	local out = {}
	for i, e in ipairs(ns.db.rareLog) do
		if i > limit then break end
		out[#out + 1] = { npcID = e.id, name = e.name, time = e.t, mapID = e.m, x = e.x, y = e.y, source = e.src }
	end
	return out
end)

-- Gathering: node type names ("herb", "ore", "chest" or nil for all), and one type's positions
public("GetNodeTypes", function(kind) return copy(ns:NodeTypes(kind)) end)
public("GetNodes", function(name, mapID)
	if type(name) ~= "string" then return nil, "a node name is needed" end
	local out = {}
	local maps = mapID and { [id(mapID) or 0] = true } or ns:NodeMaps(name)
	for m in pairs(maps) do
		for _, p in ipairs(ns:NodePoints(name, m)) do out[#out + 1] = { mapID = m, x = p.x, y = p.y } end
	end
	return out
end)

-- Tracking (what the player asked to follow)
public("IsTracked", function(npcID) npcID = id(npcID); return npcID ~= nil and ns.db.tracked[npcID] ~= nil end)
public("Track", function(npcID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	ns:Track(npcID); return true
end)
public("Untrack", function(npcID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	ns:Untrack(npcID); return true
end)
-- Show a mob's spots on the world map without tracking it
public("ShowOnMap", function(npcID)
	npcID = id(npcID)
	if not npcID then return nil, "npcID must be a whole number" end
	ns:Preview(npcID); return true
end)

-- Events: SIGHTING (npcID, mapID, x, y, source), RARE_SPOTTED (npcID, name, mapID, x, y, source),
-- TRACKED_CHANGED (npcID, tracked). Returns a handle for UnregisterCallback.
API.EVENTS = { SIGHTING = true, RARE_SPOTTED = true, TRACKED_CHANGED = true, ALERT = true }
local handlers = {}
public("RegisterCallback", function(event, fn)
	if not API.EVENTS[event] then return nil, "unknown event" end
	if type(fn) ~= "function" then return nil, "fn must be a function" end
	handlers[event] = handlers[event] or {}
	local list = handlers[event]
	if #list >= 50 then return nil, "too many handlers" end
	local handle = { event = event, fn = fn }
	list[#list + 1] = handle
	return handle
end)
public("UnregisterCallback", function(handle)
	local list = type(handle) == "table" and handlers[handle.event]
	if not list then return false end
	for i, h in ipairs(list) do if h == handle then table.remove(list, i); return true end end
	return false
end)

function ns:FireAPI(event, ...)
	local list = handlers[event]
	if not list then return end
	for _, h in ipairs(list) do
		local ok, err = pcall(h.fn, event, ...)
		if not ok then self:LogError("another add-on's " .. event .. " handler", err) end
	end
end

---------------------------------------------------------------------------
-- AetherGuide: Spotter as a source of NPC facts (where a mob spawns, its levels, respawn time)
---------------------------------------------------------------------------
local function aetherGuideFacts(kind, npcID)
	if kind ~= "npc" or ns.askingOthers then return nil end
	npcID = id(npcID)
	if not npcID or not ns:MobInfo(npcID) then return nil end
	local info = ns:MobInfo(npcID)
	-- only Spotter's own spots (yours and the database's), never what it read from AetherGuide
	ns.askingOthers = true
	local ok, mapID, x, y = pcall(ns.NearestSpawn, ns, npcID)
	ns.askingOthers = false
	local facts = { name = info.name, npcId = npcID, minLevel = info.minLevel, maxLevel = info.maxLevel }
	if ok and mapID then facts.map, facts.x, facts.y = mapID, x * 100, y * 100 end
	local secs = ns:RespawnEstimate(npcID)
	if secs then facts.respawnSeconds = math.floor(secs + 0.5) end
	if info.class and info.class ~= "normal" then facts.rank = info.class end
	return facts
end

local function registerWithAetherGuide()
	local AG = type(AetherGuide) == "table" and AetherGuide.API
	if type(AG) ~= "table" or type(AG.RegisterExtension) ~= "function" then return false end
	if type(AG.Hello) == "function" then
		pcall(AG.Hello, { name = "FantasyGlassSpotter", title = "Fantasy Glass Spotter", version = ns.version, api = API.VERSION,
			capabilities = { "spawns", "rares", "nodes" } })
	end
	local ok, ext = pcall(AG.RegisterExtension, {
		name = "FantasyGlassSpotter", title = "Fantasy Glass Spotter", version = ns.version, author = "DustyMouse",
		description = L["Where mobs spawn, their levels and respawn times, from Fantasy Glass Spotter."],
		adds = { "data" }, recordsPlay = false,
	})
	if not ok or type(ext) ~= "table" then return false end
	local ok2 = pcall(AG.RegisterDataProvider, "FantasyGlassSpotter", "spawns",
		{ kinds = { "npc" }, trust = 0.5, get = aetherGuideFacts })
	ns.aetherGuideLinked = ok2 and true or false
	return ns.aetherGuideLinked
end
ns.AetherGuideFacts = aetherGuideFacts

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	local ok, err = pcall(registerWithAetherGuide)
	if not ok then ns:LogError("AetherGuide link", err) end
end)
