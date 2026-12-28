-- Fantasy Glass Spotter: what mobs drop, counted as you loot them
-- One count per corpse: the first time you open a mob's loot, every item on it is counted, and the mob's
-- "looted" count goes up by one. Skinning, gathering, fishing, chests and containers aren't counted.
-- The counts go into your "Contribute data" code and the Spotter network's catch-up, so drop chances
-- can come from players' own kills as well as the community data pack.

local ADDON, ns = ...

local MAX_MOBS = 3000      -- mobs whose drops are kept
local MAX_ITEMS = 40       -- items kept per mob
local CAST_WINDOW = 3      -- seconds after a skinning or gathering cast in which loot is theirs
local SEEN_KEPT = 200      -- corpses remembered, so reopening one doesn't count twice

local lastGather = 0
local seenOrder, seen = {}, {}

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

-- { looted, { [itemID] = drops } } for a mob you've looted
function ns:OwnDrops(npcID)
	local e = ns.db.drops and ns.db.drops[npcID]
	if not e or (e.k or 0) == 0 then return nil end
	return e.k, e.i
end

local function lootReady()
	if IsFishingLoot and IsFishingLoot() then return end
	if GetTime() - lastGather <= CAST_WINDOW then return end
	local n = GetNumLootItems and GetNumLootItems() or 0
	local byCorpse = {}
	for slot = 1, n do
		local link = GetLootSlotLink and GetLootSlotLink(slot)
		local itemID = link and tonumber(link:match("item:(%d+)"))
		local guid = GetLootSourceInfo and GetLootSourceInfo(slot)
		local npcID = npcOf(guid)
		if itemID and npcID and not seen[guid] then
			local c = byCorpse[guid]
			if not c then c = { npc = npcID, items = {} }; byCorpse[guid] = c end
			c.items[itemID] = true
		end
	end
	for guid, c in pairs(byCorpse) do
		seen[guid] = true
		seenOrder[#seenOrder + 1] = guid
		if #seenOrder > SEEN_KEPT then seen[table.remove(seenOrder, 1)] = nil end
		ns:CountDrops(c.npc, c.items)
	end
end

local ev = CreateFrame("Frame")
ns.OptionalEvent(ev,"LOOT_READY")
ns.OptionalEvent(ev,"UNIT_SPELLCAST_SUCCEEDED")
ev:SetScript("OnEvent", function(_, event, a1, _, a3)
	if not ns.db then return end
	if event == "UNIT_SPELLCAST_SUCCEEDED" then
		if a1 == "player" and ns.GatherCastKind and ns.GatherCastKind(a3) then lastGather = GetTime() end
		return
	end
	if event ~= "LOOT_READY" then return end
	local ok, err = pcall(lootReady)
	if not ok then ns:LogError("drops", err) end
end)
