-- Fantasy Glass Spotter: farming routes
-- A short loop through the spawn points of a mob, of every mob that drops an item,
-- or of a herb / ore / chest type, on one zone. Drawn on the map, with a waypoint
-- that moves to the next stop when you reach one.

local ADDON, ns = ...
local L = ns.L

local RUN_SPEED = 7        -- yards per second on foot
local MOUNT_SPEED = 11.2   -- 60% mount
local CLUSTER_YARDS = 25   -- points closer than this become one stop
local MAX_STOPS = 150
local REACHED_YARDS = 35

---------------------------------------------------------------------------
-- Route building
---------------------------------------------------------------------------
local function yardsFn(mapID)
	local w, h = ns.MapYards(mapID)
	w, h = w or 1000, h or 667
	return function(a, b) return math.sqrt(((a.x - b.x) * w) ^ 2 + ((a.y - b.y) * h) ^ 2) end
end

-- merge points that are very close together
local function cluster(points, dist)
	local out = {}
	for _, p in ipairs(points) do
		local merged = false
		for _, q in ipairs(out) do
			if dist(p, q) < CLUSTER_YARDS then
				q.x = (q.x * q.n + p.x) / (q.n + 1)
				q.y = (q.y * q.n + p.y) / (q.n + 1)
				q.n = q.n + 1
				merged = true
				break
			end
		end
		if not merged then out[#out + 1] = { x = p.x, y = p.y, n = 1 } end
	end
	-- too many stops: keep the densest ones
	if #out > MAX_STOPS then
		table.sort(out, function(a, b) return a.n > b.n end)
		for i = #out, MAX_STOPS + 1, -1 do out[i] = nil end
	end
	return out
end

-- nearest-neighbour tour from the start point, then 2-opt to remove crossings
local function solve(stops, dist, start)
	local n = #stops
	if n <= 2 then return stops end
	local first, bestD = 1, nil
	if start then
		for i, p in ipairs(stops) do
			local d = dist(p, start)
			if not bestD or d < bestD then first, bestD = i, d end
		end
	end
	local used, tour = {}, { stops[first] }
	used[first] = true
	for _ = 2, n do
		local last = tour[#tour]
		local bi, bd
		for i, p in ipairs(stops) do
			if not used[i] then
				local d = dist(last, p)
				if not bd or d < bd then bi, bd = i, d end
			end
		end
		used[bi] = true
		tour[#tour + 1] = stops[bi]
	end
	-- 2-opt on the closed loop
	local improved, passes = true, 0
	while improved and passes < 30 do
		improved = false
		passes = passes + 1
		for i = 1, n - 2 do
			for k = i + 1, n - 1 do
				local a, b = tour[i], tour[i + 1]
				local c, d = tour[k], tour[k % n + 1]
				if dist(a, c) + dist(b, d) < dist(a, b) + dist(c, d) - 0.01 then
					local lo, hi = i + 1, k
					while lo < hi do
						tour[lo], tour[hi] = tour[hi], tour[lo]
						lo, hi = lo + 1, hi - 1
					end
					improved = true
				end
			end
		end
	end
	return tour
end

local function loopLength(stops, dist)
	local n, total = #stops, 0
	if n < 2 then return 0 end
	for i = 1, n do total = total + dist(stops[i], stops[i % n + 1]) end
	return total
end

-- pick the zone: the one with most points, unless yours is a reasonable choice too
-- (for a single mob, any spawns in your zone will do)
-- battlegrounds (Alterac Valley, Warsong Gulch, Arathi Basin) aren't farming spots
local NOT_FARMABLE = { [1459] = true, [1460] = true, [1461] = true }
local function farmable(mapID)
	if NOT_FARMABLE[mapID] then return false end
	local info = C_Map.GetMapInfo(mapID)
	-- only open-world zones (Enum.UIMapType.Zone = 3) when the client says what a map is
	if info and info.mapType and info.mapType ~= 3 then return false end
	return true
end

local function pickMap(pointsByMap, kind)
	local best, bestN
	for m, pts in pairs(pointsByMap) do
		if farmable(m) and (not bestN or #pts > bestN) then best, bestN = m, #pts end
	end
	local cur = ns.PlayerMapPos()
	local here = cur and pointsByMap[cur] and #pointsByMap[cur] or 0
	if here > 0 and (kind == "mob" or here >= math.max(5, (bestN or 0) * 0.25)) then return cur end
	return best
end

---------------------------------------------------------------------------
-- Starting and stopping
---------------------------------------------------------------------------
function ns:StartRoute(pointsByMap, label, opts)
	opts = opts or {}
	local mapID = opts.mapID or pickMap(pointsByMap, opts.kind)
	local points = mapID and pointsByMap[mapID]
	if not points or #points == 0 then
		self:Print(L["No spawn points to make a route from."])
		return
	end
	local dist = yardsFn(mapID)
	local stops = cluster(points, dist)
	local pm, px, py = self.PlayerMapPos()
	local start = (pm == mapID) and { x = px, y = py } or nil
	stops = solve(stops, dist, start)
	local length = loopLength(stops, dist)
	self.route = {
		mapID = mapID, stops = stops, idx = 1, label = label, length = length,
		respawn = opts.respawn, kind = opts.kind,
	}
	self:RouteWaypoint(true)
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.ShowRouteBar then self:ShowRouteBar() end
	self:Print(string.format(L["Farming route for %s in %s: %d stops, %s."], label, self.GetMapName(mapID), #stops, self:RouteTimeText()))
	self:Notify()
end

function ns:StopRoute()
	if not self.route then return end
	self.route = nil
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.HideRouteBar then self:HideRouteBar() end
	self:Notify()
end

function ns:RouteForMob(npcID, mapID)
	local byMap = {}
	for m in pairs(self:MapsFor(npcID)) do byMap[m] = self:PointsFor(npcID, m) end
	local info = self:MobInfo(npcID)
	local est = self.RespawnEstimate and self:RespawnEstimate(npcID)
	self:StartRoute(byMap, info and info.name or (L["NPC "] .. npcID), { mapID = mapID, respawn = est, kind = "mob" })
end

function ns:RouteForItem(itemID)
	local byMap = {}
	for _, id in ipairs(self:DroppersOf(itemID)) do
		for m in pairs(self:MapsFor(id)) do
			byMap[m] = byMap[m] or {}
			for _, p in ipairs(self:PointsFor(id, m)) do table.insert(byMap[m], p) end
		end
	end
	self:StartRoute(byMap, (self:ItemName(itemID) or "item") .. L[" droppers"], { kind = "item" })
end

function ns:RouteForNode(name, mapID)
	local byMap = {}
	for m in pairs(self:NodeMaps(name)) do byMap[m] = self:NodePoints(name, m) end
	self:StartRoute(byMap, name, { mapID = mapID, kind = "node" })
	self:SetNodeShown(name, true)
end

---------------------------------------------------------------------------
-- Guidance
---------------------------------------------------------------------------
function ns:RouteTimeText()
	local R = self.route
	if not R then return "" end
	local text = string.format(L["loop %s yd, ~%s on foot, ~%s mounted"], math.floor(R.length + 0.5),
		self.FormatDuration(R.length / RUN_SPEED), self.FormatDuration(R.length / MOUNT_SPEED))
	return text
end

-- advice comparing the loop time with the mob's respawn time
function ns:RouteAdvice()
	local R = self.route
	if not R or not R.respawn then return nil end
	local lap = R.length / MOUNT_SPEED
	if lap >= R.respawn then
		return L["Respawn ~"] .. self.FormatDuration(R.respawn) .. L[": spawns should be back each lap."]
	end
	return L["Respawn ~"] .. self.FormatDuration(R.respawn) .. L[": a mounted lap is faster, so expect to wait or add another spot."]
end

function ns:RouteWaypoint(quiet)
	local R = self.route
	local stop = R and R.stops[R.idx]
	if not stop then return end
	self:WaypointAt(R.mapID, stop.x, stop.y, string.format("%s %d/%d", R.label, R.idx, #R.stops), quiet)
end

function ns:RouteStep(delta)
	local R = self.route
	if not R then return end
	R.idx = ((R.idx - 1 + delta) % #R.stops) + 1
	if R.idx == 1 and delta > 0 then R.laps = (R.laps or 0) + 1 end
	self:RouteWaypoint(true)
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.UpdateRouteBar then self:UpdateRouteBar() end
end

-- move on when you reach the current stop
local watcher = CreateFrame("Frame")
local acc = 0
watcher:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.5 then return end
	acc = 0
	local R = ns.route
	if not R or not ns.db or not ns.db.settings.routeAutoAdvance then return end
	local mapID, px, py = ns.PlayerMapPos()
	if mapID ~= R.mapID then return end
	local stop = R.stops[R.idx]
	if stop and yardsFn(mapID)(stop, { x = px, y = py }) <= REACHED_YARDS then ns:RouteStep(1) end
end)

---------------------------------------------------------------------------
-- Route bar: a small glass panel while a route is running
---------------------------------------------------------------------------
local bar
local function buildBar()
	local T = ns.Theme
	bar = CreateFrame("Frame", "FantasyGlassSpotterRouteBar", UIParent)
	bar:SetSize(330, 78)
	bar:SetPoint("TOP", UIParent, "TOP", 0, -120)
	bar:SetFrameStrata("MEDIUM")
	bar:SetMovable(true)
	bar:EnableMouse(true)
	bar:SetClampedToScreen(true)
	bar:RegisterForDrag("LeftButton")
	bar:SetScript("OnDragStart", bar.StartMoving)
	bar:SetScript("OnDragStop", bar.StopMovingOrSizing)
	T.Glass(bar, "window")
	bar.title = T.Text(bar, 14, "title")
	bar.title:SetPoint("TOPLEFT", 10, -7)
	bar.title:SetPoint("RIGHT", -10, 0)
	bar.title:SetJustifyH("LEFT")
	bar.title:SetWordWrap(false)
	bar.info = T.Text(bar, 11)
	bar.info:SetPoint("TOPLEFT", bar.title, "BOTTOMLEFT", 0, -3)
	bar.info:SetPoint("RIGHT", -10, 0)
	bar.info:SetJustifyH("LEFT")
	bar.info:SetWordWrap(false)
	bar.advice = T.Text(bar, 10, "muted")
	bar.advice:SetPoint("TOPLEFT", bar.info, "BOTTOMLEFT", 0, -2)
	bar.advice:SetPoint("RIGHT", -10, 0)
	bar.advice:SetJustifyH("LEFT")
	bar.advice:SetWordWrap(false)
	local stop = T.Button(bar, L["Stop"], 50, 18, "ghost")
	stop:SetPoint("BOTTOMRIGHT", -8, 6)
	stop:SetScript("OnClick", function() ns:StopRoute() end)
	local nextB = T.Button(bar, L["Next >"], 56, 18, "primary")
	nextB:SetPoint("RIGHT", stop, "LEFT", -4, 0)
	nextB:SetScript("OnClick", function() ns:RouteStep(1) end)
	local prevB = T.Button(bar, L["< Prev"], 56, 18)
	prevB:SetPoint("RIGHT", nextB, "LEFT", -4, 0)
	prevB:SetScript("OnClick", function() ns:RouteStep(-1) end)
	bar.stopText = T.Text(bar, 11, "gold")
	bar.stopText:SetPoint("BOTTOMLEFT", 10, 9)
	if ns.FGUIRegisterPanel then ns.FGUIRegisterPanel(bar, "fgspotter:route", L["Spotter: farming route"]) end
	bar:Hide()
end

function ns:UpdateRouteBar()
	local R = self.route
	if not bar or not R then return end
	bar.title:SetText(L["Farming: "] .. R.label)
	bar.info:SetText(string.format(L["%s  -  %d stops  -  %s"], self.GetMapName(R.mapID), #R.stops, self:RouteTimeText()))
	bar.advice:SetText(self:RouteAdvice() or (self.db.settings.routeAutoAdvance and L["The waypoint moves on when you reach each stop."] or L["Use Next to move the waypoint."]))
	bar.stopText:SetText(string.format(L["Stop %d / %d%s"], R.idx, #R.stops, R.laps and R.laps > 0 and (L["  (lap "] .. (R.laps + 1) .. ")") or ""))
end

function ns:ShowRouteBar()
	if not bar then buildBar() end
	self:UpdateRouteBar()
	bar:Show()
end

function ns:HideRouteBar()
	if bar then bar:Hide() end
end
