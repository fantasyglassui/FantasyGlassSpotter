-- Fantasy Glass Spotter: herbs, ore and treasure chests (from the bundled database)

local ADDON, ns = ...
local L = ns.L

local KIND_LABEL = { herb = L["Herbs"], ore = L["Ore"], chest = L["Treasure chests"] }
local KIND_SKILL = { herb = L["Herbalism"], ore = L["Mining"] }
local KIND_ICON = {
	herb = "Interface\\Icons\\INV_Misc_Flower_02",
	ore = "Interface\\Icons\\INV_Ore_Copper_01",
	chest = "Interface\\Icons\\INV_Box_01",
}
ns.NODE_KIND_LABEL = KIND_LABEL

function ns:NodeData(name)
	if not self:EnsureData() or not self.nodes then return nil end
	return self.nodes[name]
end

-- node types sorted: herbs, then ore, then chests; each by required skill
function ns:NodeTypes(kind)
	if not self:EnsureData() or not self.nodes then return {} end
	local order = { herb = 1, ore = 2, chest = 3 }
	local out = {}
	for name, d in pairs(self.nodes) do
		if not kind or d[1] == kind then out[#out + 1] = name end
	end
	table.sort(out, function(a, b)
		local da, db = self.nodes[a], self.nodes[b]
		if da[1] ~= db[1] then return order[da[1]] < order[db[1]] end
		if da[2] ~= db[2] then return da[2] < db[2] end
		return a < b
	end)
	return out
end

function ns:NodeIcon(name)
	local d = self.nodes and self.nodes[name]
	if not d then return KIND_ICON.herb end
	if d[3] and d[3] > 0 and self.ItemIcon then
		local icon = self.ItemIcon(d[3])
		if icon and icon ~= "Interface\\Icons\\INV_Misc_QuestionMark" then return icon end
	end
	return KIND_ICON[d[1]] or KIND_ICON.herb
end

function ns:NodeSkillText(name)
	local d = self.nodes and self.nodes[name]
	if not d then return "" end
	if d[1] == "chest" then return L["Treasure chest (may need a key or lockpicking)"] end
	return KIND_SKILL[d[1]] .. " " .. d[2]
end

local cache = {}
-- { {x=,y=}, ... } on one map (0..1)
function ns:NodePoints(name, mapID)
	local d = self:NodeData(name)
	if not d or not d[4][mapID] then return {} end
	local key = name .. "@" .. mapID
	local list = cache[key]
	if not list then
		list = {}
		local flat = d[4][mapID]
		for i = 1, #flat - 1, 2 do list[#list + 1] = { x = flat[i] / 100, y = flat[i + 1] / 100, node = name } end
		cache[key] = list
	end
	return list
end

-- every node spot on a map in 100-yard cells, so "what's near me" doesn't scan the whole zone
local CELL = 100
local grids = {}
function ns:NodesNear(mapID, px, py, radius)
	local w, h = self.MapYards(mapID)
	if not w or not self.nodes then return {} end
	local g = grids[mapID]
	if not g then
		g = {}
		for name, d in pairs(self.nodes) do
			if d[4][mapID] then
				for _, p in ipairs(self:NodePoints(name, mapID)) do
					local key = math.floor(p.x * w / CELL) * 4096 + math.floor(p.y * h / CELL)
					local cell = g[key]
					if not cell then cell = {}; g[key] = cell end
					cell[#cell + 1] = p
				end
			end
		end
		grids[mapID] = g
	end
	local out = {}
	local cx0, cx1 = math.floor((px * w - radius) / CELL), math.floor((px * w + radius) / CELL)
	local cy0, cy1 = math.floor((py * h - radius) / CELL), math.floor((py * h + radius) / CELL)
	for cx = cx0, cx1 do
		for cy = cy0, cy1 do
			local cell = g[cx * 4096 + cy]
			if cell then for _, p in ipairs(cell) do out[#out + 1] = p end end
		end
	end
	return out
end

function ns:NodeMaps(name)
	local d = self:NodeData(name)
	return d and d[4] or {}
end

function ns:NodeCount(name, mapID)
	local d = self:NodeData(name)
	if not d then return 0 end
	if mapID then return d[4][mapID] and math.floor(#d[4][mapID] / 2) or 0 end
	local n = 0
	for _, flat in pairs(d[4]) do n = n + #flat / 2 end
	return math.floor(n)
end

function ns:NodeShown(name) return self.db.settings.nodes[name] and true or false end

function ns:SetNodeShown(name, on)
	self.db.settings.nodes[name] = on and true or nil
	self:Notify()
end

-- kind: "herb", "ore", "chest", or "none"
function ns:ShowNodeKind(kind)
	if kind == "none" then
		wipe(self.db.settings.nodes)
	else
		for _, name in ipairs(self:NodeTypes(kind)) do self.db.settings.nodes[name] = true end
	end
	self:Notify()
end

function ns:AnyNodesShown() return next(self.db.settings.nodes) ~= nil end

-- nearest node of a type to the player (on the current map)
function ns:NearestNode(name)
	local mapID, px, py = self.PlayerMapPos()
	if not mapID then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1, h or 1
	local best, bestD
	for _, p in ipairs(self:NodePoints(name, mapID)) do
		local d = ((p.x - px) * w) ^ 2 + ((p.y - py) * h) ^ 2
		if not bestD or d < bestD then best, bestD = p, d end
	end
	if best then return mapID, best.x, best.y, math.sqrt(bestD) end
end

---------------------------------------------------------------------------
-- Picked nodes: a herb, vein or chest you just gathered disappears from your maps until it's
-- likely back, and farming routes skip it
---------------------------------------------------------------------------
local PICK_YARDS = 30            -- you stand this close to a node to gather it
local PICK_BACK = 15 * 60        -- herbs and veins take about this long to come back, until learned
local LEARN_MIN, LEARN_MAX = 5 * 60, 45 * 60   -- learned times are kept within these
local REMEMBER = 2 * 3600        -- a spot's last pick is remembered this long, to time the next one
local SAMPLES = 20

-- how long a node type takes to come back: learned from the shortest gaps between picks of the
-- same spot (yours and other Spotter players'), else 15 minutes
function ns:NodeRespawn(name)
	local list = self.db.nodeRespawn[name]
	if not list or #list < 3 then return PICK_BACK, false end
	local s = {}
	for i, v in ipairs(list) do s[i] = v end
	table.sort(s)
	local v = s[math.max(1, math.floor(#s * 0.25 + 0.5))]
	return math.max(LEARN_MIN, math.min(LEARN_MAX, v)), true
end

local function learn(name, key)
	local db = ns.db
	local last = db.pickedLast[key]
	local now = time()
	if last and now - last >= 3 * 60 and now - last <= REMEMBER then
		local list = db.nodeRespawn[name] or {}
		db.nodeRespawn[name] = list
		list[#list + 1] = now - last
		while #list > SAMPLES do table.remove(list, 1) end
	end
	db.pickedLast[key] = now
end

-- gathering casts: spell -> kind (other ranks and Forever's own spells match by name)
local CAST_KIND = {
	[2366] = "herb", [2368] = "herb", [3570] = "herb", [11993] = "herb", [1235236] = "herb",
	[2575] = "ore", [2576] = "ore", [3564] = "ore", [10248] = "ore", [1235230] = "ore",
	[8613] = "skin", [8617] = "skin", [8618] = "skin", [10768] = "skin",
}
local castNames
function ns.GatherCastKind(spellID)
	local k = CAST_KIND[spellID]
	if k then return k end
	if not (C_Spell and C_Spell.GetSpellName) then return nil end
	if not castNames then
		castNames = {}
		for id, kind in pairs(CAST_KIND) do
			local ok, n = pcall(C_Spell.GetSpellName, id)
			if ok and type(n) == "string" and n ~= "" then castNames[n] = kind end
		end
	end
	local ok, n = pcall(C_Spell.GetSpellName, spellID)
	return ok and n and castNames[n] or nil
end

local function pickKey(name, mapID, x, y)
	return name .. "|" .. mapID .. "|" .. math.floor(x * 10000 + 0.5) .. ":" .. math.floor(y * 10000 + 0.5)
end

function ns:IsPicked(name, mapID, x, y)
	local t = self.db.picked[pickKey(name, mapID, x, y)]
	return t and time() - t < (self:NodeRespawn(name)) or false
end

-- mark one node spot picked (yours, or one another Spotter player gathered)
function ns:PickSpot(name, mapID, p, fromOthers)
	local key = pickKey(name, mapID, p.x, p.y)
	if not fromOthers then learn(name, key) end
	self.db.picked[key] = time()
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.MarkMinimapDirty then self:MarkMinimapDirty() end
	local back = self:NodeRespawn(name)
	C_Timer.After(back + 1, function()
		if ns.MarkMapDirty then ns:MarkMapDirty() end
		if ns.MarkMinimapDirty then ns:MarkMinimapDirty() end
	end)
end

-- the node of this name nearest a point on a map, within yards
function ns:NodeNear(name, mapID, x, y, yards)
	if not (self.nodes and self.nodes[name]) then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	local best, bestD
	for _, p in ipairs(self:NodePoints(name, mapID)) do
		local dx, dy = (p.x - x) * w, (p.y - y) * h
		local d = dx * dx + dy * dy
		if d <= yards * yards and (not bestD or d < bestD) then best, bestD = p, d end
	end
	return best
end

-- is any node of this route stop picked? (stops stand for nodes within 25 yards)
function ns:StopPicked(names, mapID, stop)
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	if type(names) == "string" then names = { names } end
	local any = false
	for _, name in ipairs(names) do
		for _, p in ipairs(self:NodePoints(name, mapID)) do
			local dx, dy = (p.x - stop.x) * w, (p.y - stop.y) * h
			if dx * dx + dy * dy <= 30 * 30 then
				any = true
				if not self:IsPicked(name, mapID, p.x, p.y) then return false end
			end
		end
	end
	return any
end

-- the node of this kind you're standing at: hide it for a while
function ns:MarkPicked(kind)
	local mapID, px, py = self.PlayerMapPos()
	if not mapID or not self:EnsureData() then return nil end
	local w, h = self.MapYards(mapID)
	w, h = w or 1000, h or 667
	local best, bestD
	for _, name in ipairs(self:NodeTypes(kind)) do
		for _, p in ipairs(self:NodePoints(name, mapID)) do
			local dx, dy = (p.x - px) * w, (p.y - py) * h
			local d = dx * dx + dy * dy
			if d <= PICK_YARDS * PICK_YARDS and (not bestD or d < bestD) then best, bestD = p, d end
		end
	end
	if not best then return nil end
	self:PickSpot(best.node, mapID, best)
	if self.Network and self.Network.SharePick then self.Network.SharePick(best.node, mapID, best.x, best.y) end
	return best.node, best
end

-- forget picks once their nodes are back
function ns:PrunePicked()
	local now = time()
	for k, t in pairs(self.db.picked) do
		if now - t >= LEARN_MAX then self.db.picked[k] = nil end
	end
	for k, t in pairs(self.db.pickedLast) do
		if now - t >= REMEMBER then self.db.pickedLast[k] = nil end
	end
end

---------------------------------------------------------------------------
-- Your gathering skill: herbs and ore above it can be left off the maps
---------------------------------------------------------------------------
local SKILL_LINE = { herb = 182, ore = 186 }
-- your Herbalism or Mining skill (nil: you don't have it, or the game won't say)
function ns:GatherSkill(kind)
	local line = SKILL_LINE[kind]
	if not line or not (GetProfessions and GetProfessionInfo) then return nil end
	local ok, a, b = pcall(GetProfessions)
	if not ok then return nil end
	for _, i in ipairs({ a, b }) do
		local r = { pcall(GetProfessionInfo, i) }
		if r[1] and r[8] == line then return r[4] end
	end
	return nil
end

-- can you gather this node type? (true when the game doesn't say)
function ns:CanGather(name)
	local d = self.nodes and self.nodes[name]
	if not d then return false end
	local skill = self:GatherSkill(d[1])
	return not skill or (d[2] or 0) <= skill
end

-- the node types to draw right now
function ns:NodesShownNow()
	local out = {}
	for name in pairs(self.db.settings.nodes) do
		if self:NodeShownNow(name) then out[#out + 1] = name end
	end
	return out
end

-- is this node type shown on the maps right now? (picked by you, and within your skill)
function ns:NodeShownNow(name)
	if not self.db.settings.nodes[name] then return false end
	if self.db.settings.nodesMySkill and not self:CanGather(name) then return false end
	return true
end

local pickEv = CreateFrame("Frame")
pickEv:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
pickEv:RegisterEvent("LOOT_READY")
local lastGatherCast = 0
pickEv:SetScript("OnEvent", function(_, event, unit, _, spellID)
	if not ns.db then return end
	local ok, err = pcall(function()
		if event == "UNIT_SPELLCAST_SUCCEEDED" then
			if unit ~= "player" then return end
			local kind = ns.GatherCastKind(spellID)
			if kind == "herb" or kind == "ore" then
				lastGatherCast = GetTime()
				ns:MarkPicked(kind)
			end
		elseif event == "LOOT_READY" and GetTime() - lastGatherCast > 5 then
			-- opening a chest: loot from an object with no gathering cast before it
			local guid = GetLootSourceInfo and GetNumLootItems and GetNumLootItems() > 0 and GetLootSourceInfo(1)
			if type(guid) == "string" and guid:match("^GameObject") then ns:MarkPicked("chest") end
		end
	end)
	if not ok then ns:LogError("picked " .. event, err) end
end)
