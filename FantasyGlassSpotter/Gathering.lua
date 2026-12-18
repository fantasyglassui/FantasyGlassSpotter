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
