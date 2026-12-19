-- Fantasy Glass Spotter: market prices from the Auction House
-- With the Auction House open, a scan reads every listing at once (the game allows one every
-- 15 minutes) and keeps a market price per item: the price the cheapest 15% of units are
-- listed at, so one stack listed far too cheap doesn't set it. Prices are kept per realm and
-- faction. Items with no Auction House price use what a vendor pays.

local ADDON, ns = ...
local L = ns.L

local SHARE = 0.15            -- market price: where the cheapest 15% of listed units end
local SCAN_EVERY = 15 * 60    -- the game's limit on full scans
local CHUNK = 2000            -- listings read per frame, so the game doesn't stall
local QUIET = 1.5             -- seconds without new data before the listings are read
local TREND_GAP = 3 * 3600    -- a scan this much older is kept to compare prices with

local ahOpen = false
local scan                    -- the scan in progress: { asked, waiting }

local function key()
	local realm = GetRealmName and GetRealmName() or "?"
	local faction = UnitFactionGroup and UnitFactionGroup("player") or "?"
	return tostring(realm) .. "-" .. tostring(faction)
end
ns.MarketKey = key

local function store()
	local m = ns.db.market
	local k = key()
	if type(m[k]) ~= "table" then m[k] = { prices = {}, t = 0 } end
	return m[k]
end

-- what a vendor pays for one (copper), if the game knows the item yet
function ns:VendorPrice(itemID)
	if not (itemID and C_Item and C_Item.GetItemInfo) then return nil end
	local r = { pcall(C_Item.GetItemInfo, itemID) }
	local price = r[1] and r[12]
	if type(price) == "number" and price > 0 then return price end
	return nil
end

-- one item's price (copper each), where it came from ("ah" or "vendor"), and the scan's age in
-- seconds (Auction House prices only); nil when neither is known
function ns:MarketPrice(itemID)
	if not (itemID and self.db) then return nil end
	if self.db.settings.priceSource ~= "vendor" then
		local s = self.db.market[key()]
		local p = s and s.prices and s.prices[itemID]
		if p and p > 0 then return p, "ah", s.t > 0 and (time() - s.t) or nil end
	end
	local v = self:VendorPrice(itemID)
	if v then return v, "vendor" end
	return nil
end

-- how an item's price moved since the scan before: change (0.12 = up 12%), seconds between the scans
function ns:PriceTrend(itemID)
	local s = self.db and self.db.market[key()]
	local now, before = s and s.prices and s.prices[itemID], s and s.prev and s.prev[itemID]
	if not (now and before and before > 0) then return nil end
	return (now - before) / before, (s.t or 0) - (s.prevT or 0)
end

-- "up 12%" / "down 8%" / "steady", coloured
function ns:TrendText(itemID)
	local change, gap = self:PriceTrend(itemID)
	if not change then return nil end
	local pct = math.floor(math.abs(change) * 100 + 0.5)
	if pct < 3 then return ns.Hex("faint") .. L["steady"] .. "|r" end
	return (change > 0 and (ns.Hex("good") .. string.format(L["up %d%%"], pct)) or (ns.Hex("bad") .. string.format(L["down %d%%"], pct)))
		.. "|r" .. ns.Hex("faint") .. " " .. string.format(L["since %s ago"], ns.FormatDuration(gap)) .. "|r"
end

-- the last scan on this realm and faction: time, listings read, items priced (nil if none)
function ns:MarketScanInfo()
	local s = self.db and self.db.market[key()]
	if not (s and s.t and s.t > 0) then return nil end
	return s.t, s.listings or 0, s.items or 0
end

function ns:AuctionHouseOpen() return ahOpen end

-- is an item worth farming? "Best: Murloc Forager, 1 in 4 kills · 45s each" (nil when no chance counted)
function ns:ItemWorthText(itemID)
	local best, bestChance
	for _, id in ipairs(self:DroppersOf(itemID)) do
		local c = self:DropRate(itemID, id)
		if c and c > 0 and (not bestChance or c > bestChance) then best, bestChance = id, c end
	end
	if not best then return nil end
	local each = self:MarketPrice(itemID)
	local per = math.max(1, math.floor(1 / bestChance + 0.5))
	local name = self:NpcName(best) or (L["NPC "] .. best)
	local text = ns.Hex("faint") .. L["Best: "] .. "|r" .. name .. ns.Hex("faint") .. " · "
		.. (per == 1 and L["almost every kill"] or string.format(L["1 in %d kills"], per))
	if each then text = text .. " · " .. ns.Hex("money") .. string.format(L["%s each"], ns.MoneyText(each, true)) .. "|r" .. ns.Hex("faint")
		.. " · " .. string.format(L["~%s a kill"], ns.MoneyText(each * bestChance, true)) end
	return text .. "|r"
end

-- what one kill of a mob is worth on average: its drops (chance x price, for drops players
-- counted) and, separately, skinning it; nil when nothing it gives has a chance and a price
function ns:MobWorth(npcID)
	if not npcID then return nil end
	local loot, skin, any = 0, 0, false
	for _, itemID in ipairs(self:DropsOf(npcID)) do
		local chance = self:DropRate(itemID, npcID)
		local each = chance and self:MarketPrice(itemID)
		if each then loot = loot + chance * each; any = true end
	end
	for _, sk in ipairs(self.SkinsOf and self:SkinsOf(npcID) or {}) do
		local each = self:MarketPrice(sk[1])
		if each then skin = skin + sk[2] * each; any = true end
	end
	if not any then return nil end
	return loot, skin
end

---------------------------------------------------------------------------
-- Money as text: 12g 34s 56c (with the game's coin icons when it has them)
---------------------------------------------------------------------------
function ns.MoneyText(copper, plain)
	copper = math.floor((copper or 0) + 0.5)
	if not plain then
		local f = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
		if f then
			-- big amounts read better without the copper
			local shown = copper >= 10000 and copper - copper % 100 or copper
			local ok, txt = pcall(f, shown, 12)
			if ok and type(txt) == "string" and txt ~= "" then return txt end
		end
	end
	local g, s, c = math.floor(copper / 10000), math.floor(copper / 100) % 100, copper % 100
	if g > 0 then return string.format("%dg %ds", g, s) end
	if s > 0 then return string.format("%ds %dc", s, c) end
	return string.format("%dc", c)
end

---------------------------------------------------------------------------
-- Scanning
---------------------------------------------------------------------------
local function finish(units, listings)
	local s = store()
	local prices, items = {}, 0
	for itemID, list in pairs(units) do
		-- list: { price, count, price, count, ... } -> sorted by price
		local pairsList = {}
		local total = 0
		for i = 1, #list, 2 do
			pairsList[#pairsList + 1] = { list[i], list[i + 1] }
			total = total + list[i + 1]
		end
		table.sort(pairsList, function(a, b) return a[1] < b[1] end)
		local want, got, price = math.max(1, total * SHARE), 0, nil
		for _, p in ipairs(pairsList) do
			got = got + p[2]
			price = p[1]
			if got >= want then break end
		end
		if price then
			prices[itemID] = math.floor(price + 0.5)
			items = items + 1
		end
	end
	scan = nil
	if items == 0 then
		s.asked = nil
		ns:Print(L["The Auction House sent no listings. Try again in a few minutes."])
		return
	end
	-- the previous scan's prices stay for comparing (once a scan is at least 3 hours old), so prices
	-- show whether they've gone up or down
	if s.t and s.t > 0 and time() - s.t >= TREND_GAP and s.prices then
		local prev = {}
		for id, p in pairs(s.prices) do if prices[id] then prev[id] = p end end
		s.prev, s.prevT = prev, s.t
	end
	s.prices, s.t, s.listings, s.items = prices, time(), listings, items
	ns:Print(string.format(L["Auction House scanned: %d listings, prices for %d items."], listings, items))
	if ns.UpdateGoldPanel then ns:UpdateGoldPanel() end
	if ns.UpdateScanButton then ns.UpdateScanButton() end
end

local function readListings()
	if not scan then return end
	local n = C_AuctionHouse.GetNumReplicateItems() or 0
	local units, i = {}, 0      -- the game numbers these listings from 0
	local function step()
		local stop = math.min(n, i + CHUNK)
		while i < stop do
			local r = { C_AuctionHouse.GetReplicateItemInfo(i) }
			local count, buyout, itemID = r[3], r[10], r[17]
			if itemID and type(buyout) == "number" and buyout > 0 and type(count) == "number" and count > 0 then
				local list = units[itemID]
				if not list then list = {}; units[itemID] = list end
				list[#list + 1] = buyout / count
				list[#list + 1] = count
			end
			i = i + 1
		end
		if i < n then C_Timer.After(0, step) else finish(units, n) end
	end
	step()
end

function ns:ScanAuctionHouse()
	if not (C_AuctionHouse and C_AuctionHouse.ReplicateItems) then
		self:Print(L["This client doesn't let add-ons scan the Auction House."])
		return
	end
	if not ahOpen then
		self:Print(L["Open the Auction House first, then scan."])
		return
	end
	if scan then
		self:Print(L["Already scanning the Auction House..."])
		return
	end
	local s = store()
	local wait = s.asked and (s.asked + SCAN_EVERY - time()) or 0
	if wait > 0 then
		self:Print(string.format(L["The game allows one full Auction House scan every 15 minutes: try again in %s."], ns.FormatDuration(wait)))
		return
	end
	s.asked = time()
	scan = { asked = GetTime() }
	self:Print(L["Scanning the Auction House... (the game may pause for a moment)"])
	C_AuctionHouse.ReplicateItems()
	if ns.UpdateScanButton then ns.UpdateScanButton() end
end

-- a button on the Auction House window
local button
local function placeButton()
	local frame = AuctionHouseFrame or AuctionFrame
	if not frame or button then return end
	local T = ns.Theme
	button = T.Button(frame, L["Spotter: scan prices"], 150, 22, "primary")
	button:SetPoint("BOTTOMRIGHT", frame, "TOPRIGHT", -4, 2)
	button:SetScript("OnClick", function() ns:ScanAuctionHouse() end)
	button:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Market prices for Fantasy Glass Spotter"])
		GameTooltip:AddLine(L["Reads every listing at once, for gold per hour and item values. The game allows one full scan every 15 minutes."], 1, 1, 1, true)
		local t, listings, items = ns:MarketScanInfo()
		if t then
			GameTooltip:AddLine(string.format(L["Last scan: %s ago, %d items"], ns.FormatDuration(time() - t), items), 0.6, 0.8, 1)
		else
			GameTooltip:AddLine(L["Not scanned yet on this realm"], 0.6, 0.8, 1)
		end
		GameTooltip:Show()
	end)
	button:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

function ns.UpdateScanButton()
	if not button then return end
	button:SetEnabled(scan == nil)
	button:SetText(scan and L["Scanning..."] or L["Spotter: scan prices"])
end

local f = CreateFrame("Frame")
f:RegisterEvent("AUCTION_HOUSE_SHOW")
f:RegisterEvent("AUCTION_HOUSE_CLOSED")
f:RegisterEvent("REPLICATE_ITEM_LIST_UPDATE")
f:SetScript("OnEvent", function(_, event)
	if not ns.db then return end
	local ok, err = pcall(function()
		if event == "AUCTION_HOUSE_SHOW" then
			ahOpen = true
			placeButton()
			ns.UpdateScanButton()
			local s = store()
			if ns.db.settings.autoScan and (not s.t or time() - s.t > 3600) and not scan
				and (not s.asked or time() - s.asked >= SCAN_EVERY) then
				ns:ScanAuctionHouse()
			end
		elseif event == "AUCTION_HOUSE_CLOSED" then
			ahOpen = false
			if scan and not scan.reading then
				scan = nil
				ns.UpdateScanButton()
			end
		elseif event == "REPLICATE_ITEM_LIST_UPDATE" and scan and not scan.reading then
			-- the listings arrive in parts: read them once they stop coming
			scan.last = GetTime()
			if not scan.waiting then
				scan.waiting = true
				local function check()
					if not scan then return end
					if GetTime() - scan.last < QUIET then C_Timer.After(QUIET, check); return end
					scan.reading = true
					readListings()
				end
				C_Timer.After(QUIET, check)
			end
		end
	end)
	if not ok then ns:LogError("market " .. event, err) end
end)
