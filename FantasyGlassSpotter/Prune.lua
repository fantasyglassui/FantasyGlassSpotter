-- Fantasy Glass Spotter: keeping saved data from growing forever
-- Shortly after each login, what no longer helps is dropped: old kills and alert cooldowns,
-- spots you passed without learning anything, spots only someone else reported long ago, other
-- realms' old price scans, the oldest route records. What you've learned yourself is kept.

local ADDON, ns = ...

local DAY = 24 * 3600
local KILLS_FOR = 7 * DAY          -- respawn timers only need recent kills
local ALERTS_FOR = DAY             -- a rare alert's cooldown is hours, not days
local ABSENT_FOR = 90 * DAY        -- an empty-spot count you haven't added to in this long starts over
local OTHERS_FOR = 90 * DAY        -- a spot only others reported, never confirmed
local MINE_FOR = 365 * DAY         -- a spot you saw once, a year ago
local PRICES_FOR = 30 * DAY        -- another realm's or faction's price scan
local ROUTES_KEPT = 50

local function count(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end

-- returns how many entries of each kind went
function ns:PruneSaved()
	local db, now = self.db, time()
	local gone = { kills = 0, alerts = 0, absent = 0, spots = 0, mobs = 0, prices = 0, routes = 0 }

	for id, list in pairs(db.kills) do
		for i = #list, 1, -1 do
			if not list[i].t or now - list[i].t > KILLS_FOR then table.remove(list, i); gone.kills = gone.kills + 1 end
		end
		if #list == 0 then db.kills[id] = nil end
	end

	for id, t in pairs(db.rareAlerted) do
		if type(t) ~= "number" or now - t > ALERTS_FOR then db.rareAlerted[id] = nil; gone.alerts = gone.alerts + 1 end
	end

	-- spots passed without counting anything, confirmed ones (seeing the mob resets them anyway),
	-- and counts gone stale
	for key, e in pairs(db.absent) do
		if type(e) ~= "table" or e.ok or type(e.v)~="number" or e.v==0 or type(e.t)~="number" or now-e.t>ABSENT_FOR then
			if not (type(e) == "table" and e.pending) then db.absent[key] = nil; gone.absent = gone.absent + 1 end
		end
	end

	for id, mob in pairs(db.mobs) do
		for mapID, pts in pairs(mob.maps or {}) do
			for i = #pts, 1, -1 do
				local p = pts[i]
				local age = now - (p.t or 0)
				local single = (p.n or 0) <= 1
				if (p.others and not p.mine and single and age > OTHERS_FOR) or (single and age > MINE_FOR) then
					table.remove(pts, i); gone.spots = gone.spots + 1
				end
			end
			if #pts == 0 then mob.maps[mapID] = nil end
		end
		if not next(mob.maps or {}) and not db.tracked[id] and not db.watchlist[id] then
			db.mobs[id] = nil; gone.mobs = gone.mobs + 1
		end
	end

	local here = self.MarketKey and self.MarketKey()
	for key, s in pairs(db.market) do
		if key ~= here and (type(s) ~= "table" or type(s.t)~="number" or now-s.t>PRICES_FOR) then db.market[key] = nil; gone.prices = gone.prices + 1 end
	end

	if count(db.routeStats) > ROUTES_KEPT then
		local list = {}
		for label, st in pairs(db.routeStats) do list[#list + 1] = { label, st.t or 0 } end
		table.sort(list, function(a, b) return a[2] > b[2] end)
		for i = ROUTES_KEPT + 1, #list do db.routeStats[list[i][1]] = nil; gone.routes = gone.routes + 1 end
	end

	if self.PrunePicked then self:PrunePicked() end
	return gone
end

-- what's saved, for /fgs diag
function ns:SavedSummary()
	local db = self.db
	local spots = 0
	for _, mob in pairs(db.mobs) do for _, pts in pairs(mob.maps or {}) do spots = spots + #pts end end
	local prices = 0
	for _, s in pairs(db.market) do if type(s) == "table" and type(s.prices)=="table" then prices = prices + count(s.prices) end end
	return string.format("%d mobs, %d spots, %d kill lists, %d empty-spot counts, %d patrol mobs, %d prices, %d routes",
		count(db.mobs), spots, count(db.kills), count(db.absent), count(db.patrols), prices, count(db.routeStats))
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	-- a little after logging in, when nothing else is busy
	ns.After(20, function()
		if not ns.db then return end
		local ok, err = pcall(ns.PruneSaved, ns)
		if not ok then ns:LogError("tidying saved data", err) end
	end)
end)
