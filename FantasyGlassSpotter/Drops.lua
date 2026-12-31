-- Fantasy Glass Spotter: what mobs drop, counted as you loot them
-- One count per corpse: the first time you open a mob's loot, every item on it is counted, and the mob's
-- "looted" count goes up by one. Skinning is counted the same way, on its own: loot opened just after a
-- Skinning cast. Herbs, ore, fishing, chests and containers aren't counted.
-- The counts go into your "Contribute data" code and the Spotter network's catch-up, so drop chances
-- can come from players' own kills as well as the community data pack.

local ADDON, ns = ...

local MAX_MOBS = 3000      -- mobs whose drops are kept
local MAX_ITEMS = 40       -- items kept per mob
local CAST_WINDOW = 3      -- seconds after a skinning or gathering cast in which loot is theirs
local SEEN_KEPT = 200      -- corpses remembered, so reopening one doesn't count twice

-- in a contribution code, skinning goes in the drops block with the mob's ID moved up by this much
ns.SKIN_CODE_OFFSET = 90000000

local lastGather, lastSkin = 0, 0
local seenOrder, seen = {}, {}
local skinOrder, skinSeen = {}, {}

local function npcOf(guid)
	if type(guid) ~= "string" then return nil end
	local kind, _, _, _, _, id = strsplit("-", guid)
	if kind ~= "Creature" then return nil end
	return tonumber(id)
end

local function store()
	ns.db.drops = ns.db.drops or {}
	return ns.db.drops
end

-- counts one corpse's items (itemID -> quantity is not needed: a drop is a drop)
function ns:CountDrops(npcID, items)
	if not npcID or type(items) ~= "table" then return end
	local d = store()
	local e = d[npcID]
	if not e then
		local n = 0
		for _ in pairs(d) do n = n + 1 end
		if n >= MAX_MOBS then return end
		e = { k = 0, i = {} }
		d[npcID] = e
	end
	e.k = e.k + 1
	local kept = 0
	for _ in pairs(e.i) do kept = kept + 1 end
	for itemID in pairs(items) do
		if e.i[itemID] then e.i[itemID] = e.i[itemID] + 1
		elseif kept < MAX_ITEMS then e.i[itemID] = 1; kept = kept + 1 end
	end
	e.t = time()
end

-- skinning: counts one skinned corpse's items, kept like drops in ns.db.skins
function ns:CountSkins(npcID, items)
	if not npcID or type(items) ~= "table" then return end
	ns.db.skins = ns.db.skins or {}
	local d = ns.db.skins
	local e = d[npcID]
	if not e then
		local n = 0
		for _ in pairs(d) do n = n + 1 end
		if n >= MAX_MOBS then return end
		e = { k = 0, i = {} }
		d[npcID] = e
	end
	e.k = e.k + 1
	for itemID in pairs(items) do e.i[itemID] = (e.i[itemID] or 0) + 1 end
	e.t = time()
	if ns.playerLayer then ns:AddPlayerSkins(npcID, items, 1) end
end

-- { skinned, { [itemID] = times } } for a mob you've skinned
function ns:OwnSkins(npcID)
	local e = ns.db.skins and ns.db.skins[npcID]
	if not e or (e.k or 0) == 0 then return nil end
	return e.k, e.i
end

-- Players' records (the Community.lua codes, plus your own skinning) fill gaps in the community pack's
-- tables, so the planner, the library and the spawn book can use them. Where the pack already has a
-- row for an item on a mob, the pack's numbers stay. Every row and spawn added here is listed in
-- ns.playerLayer, so the pack check (FieldCheck) still counts the pack alone.
-- the planner needs spawn points: borrow the database's spots for a mob the pack hasn't mapped
local function mapped(npc)
	if ns.foreverSpawns[npc] then return true end
	local b = ns.bundled and ns.bundled[npc]
	local maps = {}
	for mapID, pts in pairs(b and b[7] or {}) do
		if ns.ValidID(mapID) and #pts >= 2 then
			local copy = {}
			for i = 1, #pts - (#pts % 2) do copy[i] = pts[i] end
			maps[mapID] = copy
		end
	end
	if not next(maps) then return false end
	ns.foreverSpawns[npc] = maps
	ns.playerLayer.spawns[npc] = true
	return true
end
local function addRow(field, source, item, npc, got, total)
	if not (source and ns.ValidID(item) and ns.ValidID(npc)) or total <= 0 or got < 0 or got > total then return end
	if not mapped(npc) then return end -- no spots to plan around: leave it out, as the pack does
	local rows = source[item]
	if rows and rows[npc] and not (ns.playerLayer[field][item] and ns.playerLayer[field][item][npc]) then return end
	if not rows then rows = {}; source[item] = rows end
	local r = rows[npc]
	if r then r[1], r[2], r[3] = r[1] + got, r[2] + total, r[3] + got
	else
		rows[npc] = { got, total, got }
		ns.playerLayer[field][item] = ns.playerLayer[field][item] or {}
		ns.playerLayer[field][item][npc] = true
		ns.libraryIndex = nil -- a new source: the library lists it on its next search
	end
	if field == "skins" then ns.skinIndex = nil else ns.dropIndex = nil end
end
function ns:AddPlayerSkins(npcID, items, skinned)
	if not self.playerLayer or not self.foreverSkinning then return end
	for itemID, n in pairs(items) do addRow("skins", self.foreverSkinning, itemID, npcID, n == true and 1 or n, skinned) end
end
-- community rows: [npcID] = { count, itemID, times, itemID, times, ... }
local function addCommunity(field, source, list)
	for npc, d in pairs(list or {}) do
		local total = tonumber(d[1]) or 0
		for i = 2, #d - 1, 2 do addRow(field, source, d[i], npc, tonumber(d[i + 1]) or 0, total) end
	end
end
function ns:MergePlayerRecords()
	if self.playerLayer or not (self.foreverLoot and self.foreverSkinning and self.foreverSpawns) then return end
	self.playerLayer = { loot = {}, skins = {}, spawns = {} }
	addCommunity("loot", self.foreverLoot, self.communityLoot)
	addCommunity("skins", self.foreverSkinning, self.communitySkins)
	for npc, e in pairs(self.db and self.db.skins or {}) do
		if (e.k or 0) > 0 then self:AddPlayerSkins(npc, e.i or {}, e.k) end
	end
end
function ns:IsPlayerRow(field, item, npc)
	local l = self.playerLayer and self.playerLayer[field]
	return l and l[item] and l[item][npc] or false
end

-- { looted, { [itemID] = drops } } for a mob you've looted
function ns:OwnDrops(npcID)
	local e = ns.db.drops and ns.db.drops[npcID]
	if not e or (e.k or 0) == 0 then return nil end
	return e.k, e.i
end

local function lootReady()
	if IsFishingLoot and IsFishingLoot() then return end
	local skinning = GetTime() - lastSkin <= CAST_WINDOW
	if not skinning and GetTime() - lastGather <= CAST_WINDOW then return end
	local n = GetNumLootItems and GetNumLootItems() or 0
	local byCorpse = {}
	for slot = 1, n do
		local link = GetLootSlotLink and GetLootSlotLink(slot)
		local itemID = link and tonumber(link:match("item:(%d+)"))
		local guid = GetLootSourceInfo and GetLootSourceInfo(slot)
		local npcID = npcOf(guid)
		if itemID and npcID and not (skinning and skinSeen or seen)[guid] then
			local c = byCorpse[guid]
			if not c then c = { npc = npcID, items = {} }; byCorpse[guid] = c end
			c.items[itemID] = true
		end
	end
	for guid, c in pairs(byCorpse) do
		if skinning then
			skinSeen[guid] = true
			skinOrder[#skinOrder + 1] = guid
			if #skinOrder > SEEN_KEPT then skinSeen[table.remove(skinOrder, 1)] = nil end
			-- a skinned corpse has no ordinary loot left: reopening what you left on it isn't a drop
			if not seen[guid] then
				seen[guid] = true
				seenOrder[#seenOrder + 1] = guid
				if #seenOrder > SEEN_KEPT then seen[table.remove(seenOrder, 1)] = nil end
			end
			ns:CountSkins(c.npc, c.items)
		else
			seen[guid] = true
			seenOrder[#seenOrder + 1] = guid
			if #seenOrder > SEEN_KEPT then seen[table.remove(seenOrder, 1)] = nil end
			ns:CountDrops(c.npc, c.items)
		end
	end
	if skinning and next(byCorpse) then lastSkin = 0 end
end

local ev = CreateFrame("Frame")
ns.OptionalEvent(ev,"LOOT_READY")
ns.OptionalEvent(ev,"UNIT_SPELLCAST_SUCCEEDED")
ev:SetScript("OnEvent", function(_, event, a1, _, a3)
	if not ns.db then return end
	if event == "UNIT_SPELLCAST_SUCCEEDED" then
		local kind = a1 == "player" and ns.GatherCastKind and ns.GatherCastKind(a3)
		if kind == "skin" then lastSkin = GetTime() elseif kind then lastGather = GetTime() end
		return
	end
	if event ~= "LOOT_READY" then return end
	local ok, err = pcall(lootReady)
	if not ok then ns:LogError("drops", err) end
end)
