-- Fantasy Glass Spotter: what Spotter knows, where you look anyway
-- Rare spawn windows (the hours a rare is usually up), camping a rare with your group,
-- tags on nameplates for tracked mobs and rares, and Spotter lines in unit and item tooltips.

local ADDON, ns = ...
local L = ns.L

---------------------------------------------------------------------------
-- Rare spawn windows: which hours of the day a rare has been seen
---------------------------------------------------------------------------
local WINDOW = 3          -- hours in a window
local MIN_SEEN = 3        -- sightings before a window is shown
local SHARE = 0.6         -- of them inside the window, or there's no pattern

function ns:CountRareHour(npcID, t)
	local h = self.db.rareHours[npcID]
	if not h then h = {}; self.db.rareHours[npcID] = h end
	local hour = tonumber(date("%H", t or time())) or 0
	h[hour + 1] = (h[hour + 1] or 0) + 1
end

-- start hour, end hour, sightings inside, all sightings (nil when there's no pattern yet)
function ns:RareSpawnWindow(npcID)
	local h = self.db.rareHours[npcID]
	if not h then return nil end
	local total = 0
	for i = 1, 24 do total = total + (h[i] or 0) end
	if total < MIN_SEEN then return nil, total end
	local best, bestStart = -1, 0
	for start = 0, 23 do
		local sum = 0
		for k = 0, WINDOW - 1 do sum = sum + (h[(start + k) % 24 + 1] or 0) end
		if sum > best then best, bestStart = sum, start end
	end
	if best / total < SHARE then return nil, total end
	return bestStart, (bestStart + WINDOW) % 24, best, total
end

function ns:RareWindowText(npcID)
	local from, to, inside, total = self:RareSpawnWindow(npcID)
	if not from then return nil end
	return string.format(L["Usually seen %02d:00-%02d:00 (%d of %d sightings)"], from, to, inside, total)
end

---------------------------------------------------------------------------
-- Camping a rare with your group: everyone sees who waits for what
---------------------------------------------------------------------------
local CAMP_TTL = 2 * 3600
ns.camping = {}     -- [npcID] = true: rares you camp (this session)
ns.campers = {}     -- [npcID] = { [name] = time }: group members camping it

local function sendGroup(on, npcID)
	if not (ns.Share and ns.Share.SendGroup) then return end
	return ns.Share.SendGroup(string.format("C|%d|0|0|0|%d", npcID, on and 1 or 0))
end

function ns:ToggleCamp(npcID)
	local on = not self.camping[npcID]
	self.camping[npcID] = on or nil
	local name = self:NpcName(npcID) or (L["NPC "] .. npcID)
	if on and not self.db.watchlist[npcID] and self.ToggleWatch then self:ToggleWatch(npcID) end
	local queued=sendGroup(on,npcID)
 if self.GroupChanged then self:GroupChanged() end
 self:Print(on and ("Camping "..name..(queued and ". Group update queued." or ". No group update sent.")) or string.format(L["Stopped camping %s."],name))
	self:Notify()
end

function ns:IsCamping(npcID) return self.camping[npcID] ~= nil end

-- from Share.lua: a group member started or stopped camping
function ns:CampMessage(who, npcID, on)
 if self.GroupChanged then self:GroupChanged() end
	local list = self.campers[npcID]
	if on then
		if not list then list = {}; self.campers[npcID] = list end
		local fresh = not list[who]
		list[who] = time()
		if fresh then
			self:Print(string.format(L["%s is camping %s."], who, self:NpcName(npcID) or (L["NPC "] .. npcID)))
		end
	elseif list then
		list[who] = nil
		if not next(list) then self.campers[npcID] = nil end
	end
	self:Notify()
end

-- names camping a rare (group members, then you), or nil
function ns:CampersOf(npcID)
	local out = {}
	local now = time()
	for who, t in pairs(self.campers[npcID] or {}) do
		if now - t < CAMP_TTL then out[#out + 1] = who end
	end
	table.sort(out)
	if self.camping[npcID] then out[#out + 1] = L["you"] end
	return #out > 0 and out or nil
end

-- joining a group: tell it what you camp
local roster = CreateFrame("Frame")
ns.OptionalEvent(roster,"GROUP_JOINED")
roster:SetScript("OnEvent", function()
	ns.After(3, function()
		for npcID in pairs(ns.camping) do sendGroup(true, npcID) end
	end)
end)

---------------------------------------------------------------------------
-- Nameplate tags: a tracked mob's mark, or a gold star for rares, over its nameplate
---------------------------------------------------------------------------
local function plateFor(unit)
	if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
	local ok, plate = pcall(C_NamePlate.GetNamePlateForUnit, unit)
	if ok and plate and not (plate.IsForbidden and plate:IsForbidden()) then return plate end
end

local function tagFor(plate)
	local tag = rawget(plate, "FGSTag")
	if tag then return tag end
	tag = CreateFrame("Frame", nil, plate)
	tag:SetSize(18, 18)
	tag:SetPoint("BOTTOM", plate, "TOP", 0, 2)
	tag.icon = tag:CreateTexture(nil, "OVERLAY")
	tag.icon:SetAllPoints()
	tag.text = tag:CreateFontString(nil, "OVERLAY")
	tag.text:SetFont(ns.Theme.FONT_BOLD or ns.Theme.FONT, 10, "OUTLINE")
	tag.text:SetPoint("LEFT", tag, "RIGHT", 2, 0)
	plate.FGSTag = tag
	return tag
end

-- what a unit gets: icon, colour, label (nil: no tag)
function ns:NameplateTag(unit)
	local ok, guid = pcall(UnitGUID, unit)
	if not ok or type(guid) ~= "string" then return nil end
	local npcID = self.NpcIDFromGUID(guid)
	if not npcID then return nil end
	local mark = self.db.tracked[npcID]
	if mark then return self.ICON_PATH .. mark, nil, nil end
	local ok2, cls = pcall(UnitClassification, unit)
	local info = self:MobInfo(npcID)
	local rare = (ok2 and (cls == "rare" or cls == "rareelite")) or (info and self:IsRareClass(info.class))
	if rare then
		local campers = self:CampersOf(npcID)
		return self.ICON_PATH .. 1, { 1, 0.82, 0.4 }, campers and string.format(L["camped: %s"], table.concat(campers, ", ")) or L["Rare"]
	end
end

local function updatePlate(unit)
	local plate = plateFor(unit)
	if not plate then return end
	local icon, color, label
	if ns.db.settings.nameplateTags then icon, color, label = ns:NameplateTag(unit) end
	local tag = rawget(plate, "FGSTag")
	if not icon then
		if tag then tag:Hide() end
		return
	end
	tag = tagFor(plate)
	tag.icon:SetTexture(icon)
	if color then tag.icon:SetVertexColor(color[1], color[2], color[3]) else tag.icon:SetVertexColor(1, 1, 1) end
	tag.text:SetText(label and (ns.Hex("money") .. label .. "|r") or "")
	tag:Show()
end
ns.UpdateNameplateTag = updatePlate

local plates = CreateFrame("Frame")
ns.OptionalEvent(plates,"NAME_PLATE_UNIT_ADDED")
ns.OptionalEvent(plates,"NAME_PLATE_UNIT_REMOVED")
plates:SetScript("OnEvent", function(_, event, unit)
	if not ns.db then return end
	if event == "NAME_PLATE_UNIT_REMOVED" then
		local plate = plateFor(unit)
		local tag = plate and rawget(plate, "FGSTag")
		if tag then tag:Hide() end
		return
	end
	local ok, err = pcall(updatePlate, unit)
	if not ok then ns:LogError("nameplate tag", err) end
end)

---------------------------------------------------------------------------
-- Tooltip lines
---------------------------------------------------------------------------
local function addUnitLines(tt, unit)
	if not (ns.db and ns.db.settings.tooltipLines and unit) then return end
	local ok, guid = pcall(UnitGUID, unit)
	if not ok or type(guid) ~= "string" then return end
	local npcID = ns.NpcIDFromGUID(guid)
	if not npcID then return end
	local lines = {}
	local est, n = ns:RespawnEstimate(npcID)
	if est then lines[#lines + 1] = L["Respawn ~"] .. ns.FormatDuration(est) .. " (" .. n .. L[" measured)"] end
	local win = ns:RareWindowText(npcID)
	if win then lines[#lines + 1] = win end
	local loot, skin = ns:MobWorth(npcID)
	if loot and (loot + skin) > 0 then
		lines[#lines + 1] = string.format(L["Worth ~%s a kill"], ns.MoneyText(loot + skin, true)) .. (skin > 0 and (" " .. L["(with skinning)"]) or "")
	end
	local campers = ns:CampersOf(npcID)
	if campers then lines[#lines + 1] = string.format(L["Camped by %s"], table.concat(campers, ", ")) end
	for i, text in ipairs(lines) do
		tt:AddLine((i == 1 and (ns.Hex("accent") .. "Spotter|r  ") or "") .. text, 0.8, 0.85, 0.95)
	end
	if #lines > 0 then tt:Show() end
end

local function itemIDFromLink(link)
	return link and tonumber(link:match("item:(%d+)"))
end

local function addItemLines(tt, itemID)
	if not (ns.db and ns.db.settings.tooltipLines and itemID) then return end
	local worth = ns:ItemWorthText(itemID)
	local price, src = ns:MarketPrice(itemID)
	local line
	if worth then line = worth
	elseif price and src == "ah" then
		local trend = ns:TrendText(itemID)
		line = string.format(L["Auction House: %s each"], ns.MoneyText(price, true)) .. (trend and ("  " .. trend) or "")
	end
	if not line then return end
	tt:AddLine(ns.Hex("accent") .. "Spotter|r  " .. line, 0.8, 0.85, 0.95, true)
	tt:Show()
end

ns.TooltipUnitLines, ns.TooltipItemLines = addUnitLines, addItemLines

local function safe(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then ns:LogError("tooltip", err) end
end

local hooked = false
local function hookTooltips()
	if hooked or not GameTooltip then return end
	hooked = true
	if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tt)
			if tt ~= GameTooltip then return end
			safe(function() local _, unit = tt:GetUnit(); addUnitLines(tt, unit) end)
		end)
		TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data)
			if tt ~= GameTooltip and tt ~= (rawget(_G, "ItemRefTooltip")) then return end
			safe(function()
				local id = data and data.id
				if not id then local _, link = tt:GetItem(); id = itemIDFromLink(link) end
				addItemLines(tt, id)
			end)
		end)
	elseif GameTooltip.HookScript then
		GameTooltip:HookScript("OnTooltipSetUnit", function(tt) safe(function() local _, unit = tt:GetUnit(); addUnitLines(tt, unit) end) end)
		GameTooltip:HookScript("OnTooltipSetItem", function(tt) safe(function() local _, link = tt:GetItem(); addItemLines(tt, itemIDFromLink(link)) end) end)
	end
end

local boot = CreateFrame("Frame")
boot:RegisterEvent("PLAYER_LOGIN")
boot:SetScript("OnEvent", hookTooltips)
