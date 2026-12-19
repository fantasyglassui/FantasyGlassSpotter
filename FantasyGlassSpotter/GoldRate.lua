-- Fantasy Glass Spotter: gold per hour
-- Counts what you loot while farming, by where it came from (herbs, ore, skinning, fishing,
-- chests, mob drops, coin), values it at market prices (Market.lua) and shows gold per hour in
-- a small glass panel. Which kinds count is up to you; by default gathering and skinning.
-- A session starts by itself with your first counted loot and pauses after 10 minutes without
-- any (that time doesn't count), so time in town doesn't drag the rate down.

local ADDON, ns = ...
local L = ns.L

local KINDS = { "herb", "ore", "skin", "fish", "chest", "mob", "money" }
local KIND_LABEL = {
	herb = L["Herbs"], ore = L["Ore"], skin = L["Skinning"], fish = L["Fishing"],
	chest = L["Chests"], mob = L["Mob drops"], money = L["Coin looted"],
}
ns.GOLD_KINDS, ns.GOLD_KIND_LABEL = KINDS, KIND_LABEL

local CAST_WINDOW = 10        -- seconds a gathering cast is remembered for the loot that follows
local MIN_RATE_TIME = 60      -- no rate until a session has run this long
local HISTORY = 20

local castKind = function(spellID) return ns.GatherCastKind(spellID) end

local function itemClass(itemID)
	if not (C_Item and C_Item.GetItemInfoInstant) then return nil end
	local r = { pcall(C_Item.GetItemInfoInstant, itemID) }
	return r[7], r[8]   -- classID, subClassID
end

-- herb (Trade Goods > Herb), ore (> Metal & Stone), leather (> Leather)
local SUB_KIND = { [9] = "herb", [7] = "ore" }

local lastCast            -- { kind, t }
local function classify(guid, itemID, fishing)
	if fishing then return "fish" end
	local cast = lastCast and GetTime() - lastCast.t <= CAST_WINDOW and lastCast.kind
	local gtype = type(guid) == "string" and guid:match("^(%a+)") or nil
	if gtype == "GameObject" then
		if cast == "herb" or cast == "ore" then return cast end
		local classID, sub = itemClass(itemID)
		if classID == 7 and SUB_KIND[sub] then return SUB_KIND[sub] end
		return "chest"
	elseif gtype == "Item" then
		return "chest"            -- clams, lockboxes and other containers
	end
	if cast then return cast end  -- skinning (or gathering) a creature
	return "mob"
end

---------------------------------------------------------------------------
-- The session
---------------------------------------------------------------------------
local function session()
	local s = ns.db.goldSession
	s.items = s.items or {}       -- ["kind:itemID"] = quantity
	s.money = s.money or 0
	s.elapsed = s.elapsed or 0
	return s
end

local function counts(kind)
	local c = ns.db.settings.goldCount
	return c and c[kind] and true or false
end

local function seconds(s)
	return s.elapsed + ((s.running and s.started) and (ns.Now() - s.started) or 0)
end

local function start(s)
	if s.running then return end
	s.running, s.started, s.manual = true, ns.Now(), nil
	s.zone = s.zone or (ns.PlayerMapPos and select(1, ns.PlayerMapPos())) or (C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player"))
end

local function pause(s, at)
	if not s.running then return end
	s.elapsed = s.elapsed + math.max(0, (at or ns.Now()) - s.started)
	s.running, s.started = false, nil
end

local function counted(kind)
	local s = session()
	s.lastLoot = ns.Now()
	if not s.running and not s.manual and ns.db.settings.goldAutoStart then start(s) end
end

-- the part of the session spent on the farming route you're running
local function routePart(s)
	local R = ns.route
	if not R or not R.label then return nil end
	s.byRoute = s.byRoute or {}
	local r = s.byRoute[R.label]
	if not r then r = { items = {}, money = 0, s = 0 }; s.byRoute[R.label] = r end
	return r
end

local function valueOf(items, money)
	local v = 0
	for k, q in pairs(items) do
		local kind, id = k:match("^(%a+):(%d+)$")
		if id and counts(kind) then v = v + (ns:MarketPrice(tonumber(id)) or 0) * q end
	end
	if counts("money") then v = v + (money or 0) end
	return v
end

function ns:GoldAddItem(itemID, qty, kind)
	if not (itemID and qty and qty > 0) then return end
	local s = session()
	local k = kind .. ":" .. itemID
	s.items[k] = (s.items[k] or 0) + qty
	local r = routePart(s)
	if r then r.items[k] = (r.items[k] or 0) + qty end
	if counts(kind) then counted(kind) end
	self:UpdateGoldPanel()
end

function ns:GoldAddMoney(copper)
	if not (copper and copper > 0) then return end
	local s = session()
	s.money = s.money + copper
	local r = routePart(s)
	if r then r.money = r.money + copper end
	if counts("money") then counted("money") end
	self:UpdateGoldPanel()
end

-- the session's value, time and rate, and its items worth the most first
function ns:GoldSession()
	local s = session()
	local list, value, unpriced = {}, 0, 0
	for k, q in pairs(s.items) do
		local kind, id = k:match("^(%a+):(%d+)$")
		id = tonumber(id)
		if id and counts(kind) then
			local each, src = self:MarketPrice(id)
			local total = (each or 0) * q
			value = value + total
			if not each then unpriced = unpriced + 1 end
			list[#list + 1] = { id = id, kind = kind, q = q, each = each, src = src, total = total }
		end
	end
	if counts("money") then value = value + s.money end
	table.sort(list, function(a, b)
		if a.total ~= b.total then return a.total > b.total end
		if a.q ~= b.q then return a.q > b.q end
		return a.id < b.id
	end)
	local secs = seconds(s)
	local rate = secs >= MIN_RATE_TIME and value * 3600 / secs or nil
	return { value = value, seconds = secs, rate = rate, items = list, money = counts("money") and s.money or 0,
		running = s.running, unpriced = unpriced, zone = s.zone }
end

function ns:GoldStart()
	local s = session()
	start(s)
	self:UpdateGoldPanel()
end

function ns:GoldPause()
	local s = session()
	pause(s)
	s.manual = true            -- stays paused until you start it again
	self:UpdateGoldPanel()
end

function ns:GoldToggle()
	if session().running then self:GoldPause() else self:GoldStart() end
end

-- a route's gold per hour over all your runs, this session included: copper an hour, runs, seconds
function ns:RouteGoldRate(label)
	local st = self.db.routeStats[label]
	local v, secs, runs = st and st.v or 0, st and st.s or 0, st and st.runs or 0
	local r = self.db.goldSession.byRoute and self.db.goldSession.byRoute[label]
	if r and r.s >= MIN_RATE_TIME then
		v, secs, runs = v + valueOf(r.items, r.money), secs + r.s, runs + 1
	end
	if secs < MIN_RATE_TIME then return nil end
	return v * 3600 / secs, runs, secs
end

-- every route you've farmed, best first: { label, rate, runs, seconds }
function ns:RouteGoldRates()
	local labels, out = {}, {}
	for label in pairs(self.db.routeStats) do labels[label] = true end
	for label in pairs(self.db.goldSession.byRoute or {}) do labels[label] = true end
	for label in pairs(labels) do
		local rate, runs, secs = self:RouteGoldRate(label)
		if rate then out[#out + 1] = { label = label, rate = rate, runs = runs, seconds = secs } end
	end
	table.sort(out, function(a, b) return a.rate > b.rate end)
	return out
end

function ns:GoldPrintRoutes()
	local list = self:RouteGoldRates()
	if #list == 0 then self:Print(L["No farming routes timed yet: start a route, then farm with gold per hour counting."]) return end
	self:Print(L["Your farming routes, best first:"])
	for i = 1, math.min(#list, 10) do
		local e = list[i]
		self:Print(string.format(L["%s: %s an hour (%d runs, %s)"], e.label, ns.MoneyText(e.rate), e.runs, ns.FormatDuration(e.seconds)))
	end
end

-- ends the session; one worth keeping goes into the history, and its routes into their records
function ns:GoldReset()
	local g = self:GoldSession()
	if g.value > 0 and g.seconds >= MIN_RATE_TIME then
		local routes = {}
		for label, r in pairs(self.db.goldSession.byRoute or {}) do
			if r.s >= MIN_RATE_TIME then
				local st = self.db.routeStats[label] or { runs = 0, v = 0, s = 0 }
				st.runs, st.v, st.s, st.t = st.runs + 1, st.v + math.floor(valueOf(r.items, r.money)), st.s + math.floor(r.s), time()
				self.db.routeStats[label] = st
				routes[#routes + 1] = label
			end
		end
		table.insert(self.db.goldHistory, 1, { t = time(), s = math.floor(g.seconds), v = math.floor(g.value), z = g.zone,
			r = #routes > 0 and table.concat(routes, ", ") or nil })
		while #self.db.goldHistory > HISTORY do table.remove(self.db.goldHistory) end
	end
	wipe(self.db.goldSession)
	self:UpdateGoldPanel()
end

function ns:GoldPrintHistory()
	local h = self.db.goldHistory
	if #h == 0 then self:Print(L["No finished gold-per-hour sessions yet (Reset ends one)."]) return end
	self:Print(L["Your last farming sessions:"])
	for i = 1, math.min(#h, 10) do
		local e = h[i]
		self:Print(string.format("%s  %s: %s / %s, %s %s", date("%m-%d %H:%M", e.t), e.r or (e.z and ns.GetMapName(e.z)) or "?",
			ns.MoneyText(e.v), ns.FormatDuration(e.s), ns.MoneyText(e.v * 3600 / math.max(e.s, 1)), L["an hour"]))
	end
end

-- pause after a while without counted loot; that idle time doesn't count
local function checkIdle()
	local s = ns.db.goldSession
	local idle = (ns.db.settings.goldIdle or 10) * 60
	if s.running and idle > 0 and s.lastLoot and ns.Now() - s.lastLoot > idle then
		pause(s, math.max(s.started, s.lastLoot))
	end
end

---------------------------------------------------------------------------
-- Loot
---------------------------------------------------------------------------
local pending = {}           -- slot -> { id, q, kind }
local moneyBase, moneyKind, moneyUntil = nil, nil, 0

local function lootReady()
	wipe(pending)
	moneyBase, moneyKind, moneyUntil = GetMoney and GetMoney() or nil, nil, math.huge
	local fishing = IsFishingLoot and IsFishingLoot() or false
	local n = GetNumLootItems and GetNumLootItems() or 0
	for slot = 1, n do
		local slotType = GetLootSlotType and GetLootSlotType(slot)
		local guid = GetLootSourceInfo and GetLootSourceInfo(slot)
		if slotType == 2 then
			moneyKind = classify(guid, nil, fishing)
		else
			local link = GetLootSlotLink and GetLootSlotLink(slot)
			local id = link and tonumber(link:match("item:(%d+)"))
			if id then
				local _, _, qty = GetLootSlotInfo(slot)
				pending[slot] = { id = id, q = tonumber(qty) or 1, kind = classify(guid, id, fishing) }
			end
		end
	end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("LOOT_READY")
ev:RegisterEvent("LOOT_SLOT_CLEARED")
ev:RegisterEvent("LOOT_CLOSED")
ev:RegisterEvent("PLAYER_MONEY")
ev:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
ev:SetScript("OnEvent", function(_, event, a1, _, a3)
	if not ns.db then return end
	local ok, err = pcall(function()
		if event == "UNIT_SPELLCAST_SUCCEEDED" then
			if a1 == "player" then
				local k = castKind(a3)
				if k then lastCast = { kind = k, t = GetTime() } end
			end
		elseif event == "LOOT_READY" then
			lootReady()
		elseif event == "LOOT_SLOT_CLEARED" then
			local p = pending[a1]
			if p then
				pending[a1] = nil
				ns:GoldAddItem(p.id, p.q, p.kind)
			end
		elseif event == "LOOT_CLOSED" then
			wipe(pending)
			lastCast = nil
			moneyUntil = GetTime() + 1  -- a group's share of coin can arrive just after
		elseif event == "PLAYER_MONEY" then
			if moneyBase and GetTime() <= moneyUntil then
				local now = GetMoney()
				if now > moneyBase and moneyKind ~= "fish" then ns:GoldAddMoney(now - moneyBase) end
				moneyBase = now
			end
		end
	end)
	if not ok then ns:LogError("gold " .. event, err) end
end)

---------------------------------------------------------------------------
-- The panel
---------------------------------------------------------------------------
local panel
local rows = {}
local ROW_H = 18
local MAX_ROWS = 8
local TOP = 66

local function itemName(id)
	return ns.ItemColoredName and ns.ItemColoredName(id) or (ns:ItemName(id) or (L["Item "] .. id))
end

local function itemIcon(id)
	if C_Item and C_Item.GetItemIconByID then
		local ok, icon = pcall(C_Item.GetItemIconByID, id)
		if ok and icon then return icon end
	end
	return "Interface\\Icons\\INV_Misc_QuestionMark"
end

local function priceSourceText()
	if ns.db.settings.priceSource == "vendor" then return ns.Hex("faint") .. L["Prices: what a vendor pays"] .. "|r" end
	local t = ns:MarketScanInfo()
	if not t then return ns.Hex("warn") .. L["Prices: vendor until you scan the Auction House"] .. "|r" end
	local age = time() - t
	return (age > 24 * 3600 and ns.Hex("warn") or ns.Hex("faint")) .. string.format(L["Prices: Auction House, scanned %s ago"], ns.FormatDuration(age)) .. "|r"
end

local function openMenu()
	local st = ns.db.settings
	local entries = {}
	local s = session()
	entries[#entries + 1] = { s.running and L["Pause"] or L["Start"], function() ns:GoldToggle() end }
	entries[#entries + 1] = { L["Reset (keeps it in the history)"], function() ns:GoldReset() end }
	entries[#entries + 1] = { L["Past sessions in chat"], function() ns:GoldPrintHistory() end }
	entries[#entries + 1] = { L["Your farming routes in chat"], function() ns:GoldPrintRoutes() end }
	for _, kind in ipairs(KINDS) do
		local on = st.goldCount[kind]
		entries[#entries + 1] = { (on and "|cff7aff7a[x]|r " or "[ ] ") .. string.format(L["Count %s"], KIND_LABEL[kind]), function()
			st.goldCount[kind] = not st.goldCount[kind]
			ns:UpdateGoldPanel()
		end }
	end
	entries[#entries + 1] = { st.priceSource == "vendor" and L["Use Auction House prices"] or L["Use vendor prices"], function()
		st.priceSource = st.priceSource == "vendor" and "ah" or "vendor"
		ns:UpdateGoldPanel()
	end }
	entries[#entries + 1] = { L["Scan the Auction House"], function() ns:ScanAuctionHouse() end, nil, disabled = not ns:AuctionHouseOpen() }
	ns:OpenMenu(L["Gold per hour"], entries)
end

local function makeRow(i)
	local T = ns.Theme
	local row = CreateFrame("Button", nil, panel)
	row:SetHeight(ROW_H)
	row:SetPoint("TOPLEFT", 8, -TOP - (i - 1) * ROW_H)
	row:SetPoint("RIGHT", panel, "RIGHT", -8, 0)
	T.RowStyle(row)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(14, 14)
	row.icon:SetPoint("LEFT", 2, 0)
	row.value = T.Text(row, 11)
	row.value:SetPoint("RIGHT", -2, 0)
	row.value:SetJustifyH("RIGHT")
	row.name = T.Text(row, 11)
	row.name:SetPoint("LEFT", 20, 0)
	row.name:SetPoint("RIGHT", row.value, "LEFT", -6, 0)
	row.name:SetJustifyH("LEFT")
	row.name:SetWordWrap(false)
	row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	row:SetScript("OnClick", function(_, button)
		if button == "RightButton" then openMenu() elseif row.e and ns.ShowItem then ns:ShowItem(row.e.id) end
	end)
	row:SetScript("OnEnter", function(self)
		local e = self.e
		if not e then return end
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(itemName(e.id))
		GameTooltip:AddDoubleLine(KIND_LABEL[e.kind] or e.kind, "x" .. e.q, 0.8, 0.8, 0.8, 1, 1, 1)
		if e.each then
			GameTooltip:AddDoubleLine(e.src == "ah" and L["Auction House, each"] or L["Vendor, each"], ns.MoneyText(e.each), 0.8, 0.8, 0.8, 1, 1, 1)
		else
			GameTooltip:AddLine(L["No price yet: scan the Auction House"], 1, 0.6, 0.4)
		end
		GameTooltip:AddLine(L["Click: which mobs drop it  -  Right-click: options"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)
	rows[i] = row
	return row
end

local function savePos()
	local point, _, relPoint, x, y = panel:GetPoint(1)
	ns.db.settings.goldPos = { point, relPoint, x, y }
end

local function smallButton(parent, w, onClick)
	local T = ns.Theme
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(w, 16)
	b.text = T.Text(b, 10, "muted")
	b.text:SetPoint("CENTER")
	b:SetScript("OnClick", onClick)
	return b
end

local function build()
	local T = ns.Theme
	panel = CreateFrame("Frame", "FantasyGlassSpotterGold", UIParent)
	panel:SetSize(270, 80)
	local pos = ns.db.settings.goldPos
	if type(pos) == "table" and pos[1] then
		panel:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		panel:SetPoint("RIGHT", UIParent, "RIGHT", -60, -120)
	end
	panel:SetFrameStrata("MEDIUM")
	panel:SetMovable(true)
	panel:EnableMouse(true)
	panel:SetClampedToScreen(true)
	panel:RegisterForDrag("LeftButton")
	panel:SetScript("OnDragStart", function(self) if not ns.db.settings.goldLocked then self:StartMoving() end end)
	panel:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); savePos() end)
	panel:SetScript("OnMouseUp", function(_, button) if button == "RightButton" then openMenu() end end)
	T.Glass(panel, "window")
	local title = T.Text(panel, 14, "title")
	title:SetPoint("TOPLEFT", 10, -7)
	title:SetText(L["Gold per hour"])

	local close = smallButton(panel, 16, function()
		ns.db.settings.goldPanel = false
		ns:Print(L["Gold per hour panel hidden. Show it again with /fgs gold."])
		ns:UpdateGoldPanel()
	end)
	close:SetPoint("TOPRIGHT", -6, -5)
	close.text:SetText("x")
	local reset = smallButton(panel, 36, function() ns:GoldReset() end)
	reset:SetPoint("RIGHT", close, "LEFT", -2, 0)
	reset.text:SetText(L["reset"])
	local toggle = smallButton(panel, 40, function() ns:GoldToggle() end)
	toggle:SetPoint("RIGHT", reset, "LEFT", -2, 0)
	panel.toggle = toggle

	panel.rate = T.Text(panel, 16, "gold")
	panel.rate:SetPoint("TOPLEFT", 10, -26)
	panel.summary = T.Text(panel, 10, "muted")
	panel.summary:SetPoint("TOPLEFT", 10, -44)
	panel.summary:SetPoint("RIGHT", panel, "RIGHT", -10, 0)
	panel.summary:SetJustifyH("LEFT")
	panel.summary:SetWordWrap(false)
	panel.routeLine = T.Text(panel, 10)
	panel.routeLine:SetPoint("TOPLEFT", 10, -58)
	panel.routeLine:SetPoint("RIGHT", panel, "RIGHT", -10, 0)
	panel.routeLine:SetJustifyH("LEFT")
	panel.routeLine:SetWordWrap(false)
	panel.routeLine:Hide()
	panel.prices = T.Text(panel, 10)
	panel.prices:SetPoint("BOTTOMLEFT", 10, 6)
	panel.prices:SetPoint("RIGHT", panel, "RIGHT", -10, 0)
	panel.prices:SetJustifyH("LEFT")
	panel.prices:SetWordWrap(false)
	if ns.FGUIRegisterPanel then ns.FGUIRegisterPanel(panel, "fgspotter:gold", L["Spotter: gold per hour"]) end
	panel:Hide()
end

function ns:UpdateGoldPanel()
	if not self.db then return end
	local g = self:GoldSession()
	local show = self.db.settings.goldPanel and (g.running or g.value > 0 or #g.items > 0 or self.goldShowEmpty)
	if not show then
		if panel then panel:Hide() end
		return
	end
	if not panel then build() end
	panel.rate:SetText(g.rate and (ns.MoneyText(g.rate) .. ns.Hex("faint") .. " " .. L["an hour"] .. "|r")
		or (ns.Hex("faint") .. L["Gathering data..."] .. "|r"))
	local state = g.running and "" or (" " .. ns.Hex("warn") .. L["(paused)"] .. "|r")
	panel.summary:SetText(string.format(L["%s in %s"], ns.MoneyText(g.value), ns.FormatDuration(g.seconds)) .. state
		.. (g.unpriced > 0 and ("  " .. string.format(L["%d without a price"], g.unpriced)) or ""))
	local R = self.route
	local top = TOP
	if R and R.label then
		local rate, runs = self:RouteGoldRate(R.label)
		panel.routeLine:SetText(ns.Hex("accent") .. L["Route: "] .. R.label .. "|r" .. (rate and (ns.Hex("faint") .. "  "
			.. string.format(L["%s an hour over %d runs"], ns.MoneyText(rate, true), runs) .. "|r") or ""))
		panel.routeLine:Show()
		top = TOP + 14
	else
		panel.routeLine:Hide()
	end
	panel.toggle.text:SetText(g.running and L["pause"] or L["start"])
	local n = math.min(#g.items, MAX_ROWS)
	for i = 1, n do
		local e = g.items[i]
		local row = rows[i] or makeRow(i)
		row:ClearAllPoints()
		row:SetPoint("TOPLEFT", 8, -top - (i - 1) * ROW_H)
		row:SetPoint("RIGHT", panel, "RIGHT", -8, 0)
		row.e = e
		row.icon:SetTexture(itemIcon(e.id))
		row.name:SetText(itemName(e.id) .. ns.Hex("faint") .. " x" .. e.q .. "|r")
		row.value:SetText(e.each and ns.MoneyText(e.total) or (ns.Hex("faint") .. "?|r"))
		row:Show()
	end
	for i = n + 1, #rows do rows[i]:Hide() end
	local extra = #g.items > n and ("  " .. ns.Hex("faint") .. "+" .. (#g.items - n) .. L[" more"] .. "|r") or ""
	panel.prices:SetText(priceSourceText() .. extra)
	panel:SetHeight(top + n * ROW_H + 22)
	panel:Show()
end

function ns:ToggleGoldPanel()
	local st = self.db.settings
	local g = self:GoldSession()
	local visible = panel and panel:IsShown()
	if visible then
		st.goldPanel = false
		self.goldShowEmpty = nil
	else
		st.goldPanel = true
		self.goldShowEmpty = true
		if #g.items == 0 and g.value == 0 then
			self:Print(L["Gold per hour starts with the first herb, ore or skin you loot. Right-click the panel for what counts."])
		end
	end
	self:UpdateGoldPanel()
end

-- once a second: the clock, and pausing when you stop farming
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 1 then return end
	local step = acc
	acc = 0
	if ns.db then
		local ok, err = pcall(function()
			checkIdle()
			local s = ns.db.goldSession
			if s.running then
				local r = routePart(s)
				if r then r.s = r.s + step end
			end
			if panel and panel:IsShown() then ns:UpdateGoldPanel() end
		end)
		if not ok then ns:LogError("gold panel", err) end
	end
end)
