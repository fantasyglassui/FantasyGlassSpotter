-- Fantasy Glass Spotter: farming routes
-- A short loop through the spawn points of a mob, of every mob that drops an item,
-- or of a herb / ore / chest type, on one zone. Drawn on the map, with a waypoint
-- that moves to the next stop when you reach one.

local ADDON, ns = ...
local L = ns.L

local RUN_SPEED = 7        -- yards per second on foot
local MOUNT_SPEED = 11.2   -- 60% mount
local CLUSTER_YARDS = 25   -- points closer than this become one stop
local MAX_STOPS = ns.RouteLimits.stops      -- a whole zone's veins or herbs fit; more is thinned evenly
local REACHED_YARDS = 35
local AREA_LOOP_YARDS = 2500 -- a mob or item loop longer than this is cut down to the best area
local AREA_YARDS = 300       -- the radius of that area
local NEIGHBOURS = 12        -- how many nearby stops the optimizer tries for each stop

---------------------------------------------------------------------------
-- Route building
---------------------------------------------------------------------------
local function yardsFn(mapID)
	local w, h = ns.MapYards(mapID)
	w, h = w or 1000, h or 667
	local sqrt = math.sqrt
	return function(a, b)
		local dx, dy = (a.x - b.x) * w, (a.y - b.y) * h
		return sqrt(dx * dx + dy * dy)
	end
end

-- merge points that are very close together into one stop (n = how many points it stands for).
-- Points are bucketed in a grid, so this stays fast with hundreds of points.
local function cluster(points, dist, w, h, members)
	local cw, ch = CLUSTER_YARDS / (w or 1000), CLUSTER_YARDS / (h or 667)
	local grid, out = {}, {}
	for pin, p in ipairs(points) do
		local gx, gy = math.floor(p.x / cw), math.floor(p.y / ch)
		local hit
		for dx = -1, 1 do
			for dy = -1, 1 do
				local cell = grid[(gx + dx) * 100000 + gy + dy]
				if cell then
					for _, q in ipairs(cell) do
						if not hit and dist(p, q) < CLUSTER_YARDS then hit = q end
					end
				end
			end
		end
		if hit then
			hit.x = (hit.x * hit.n + p.x) / (hit.n + 1)
			hit.y = (hit.y * hit.n + p.y) / (hit.n + 1)
			hit.n = hit.n + 1
			if members then table.insert(members[hit], pin) end
		else
			local q = { x = p.x, y = p.y, n = 1 }
			if members then members[q] = {pin} end
			out[#out + 1] = q
			local key = gx * 100000 + gy
			grid[key] = grid[key] or {}
			table.insert(grid[key], q)
		end
	end
	-- too many stops: keep every k-th, so the loop still covers the whole zone
	if #out > MAX_STOPS then
		local kept, step = {}, #out / MAX_STOPS
		for i = 1, MAX_STOPS do kept[i] = out[math.floor((i - 1) * step) + 1] end
		out = kept
	end
	return out
end

-- the closed loop through stops, as short as we can make it quickly:
-- nearest-neighbour from the start, then 2-opt and or-opt moves between nearby stops until nothing helps
local function solve(stops, dist, start, costs)
	local n = #stops
	if n <= 1 then return stops end
	-- distances, once (the map's scale comes from dist itself: one yard step along each axis)
	local sx = dist({ x = 0, y = 0 }, { x = 1, y = 0 })
	local sy = dist({ x = 0, y = 0 }, { x = 0, y = 1 })
	local X, Y = {}, {}
	for i = 1, n do X[i], Y[i] = stops[i].x * sx, stops[i].y * sy end
	local sqrt = math.sqrt
	local D = {}
	for i = 1, n do
		local row, xi, yi = {}, X[i], Y[i]
		for j = 1, i - 1 do row[j] = D[j][i] end
		row[i] = 0
		for j = i + 1, n do
			local dx, dy = xi - X[j], yi - Y[j]
			row[j] = costs and costs[i][j] or sqrt(dx * dx + dy * dy)
		end
		D[i] = row
	end
	-- each stop's nearest stops, nearest first (on small loops: all of them, so nothing is missed)
	local near = {}
	local K = math.min(n - 1, NEIGHBOURS)
	for i = 1, n do
		local row, t = D[i], {}
		if K == n - 1 then
			for j = 1, n do if j ~= i then t[#t + 1] = j end end
			table.sort(t, function(a, b) return row[a] < row[b] end)
		else
			-- keep the K nearest in order (cheaper than sorting all n)
			local td = {}
			for j = 1, n do
				local d = row[j]
				if j ~= i and (#t < K or d < td[#t]) then
					local at = #t < K and #t + 1 or K
					while at > 1 and td[at - 1] > d do t[at], td[at] = t[at - 1], td[at - 1]; at = at - 1 end
					t[at], td[at] = j, d
				end
			end
		end
		near[i] = t
	end
	-- nearest-neighbour tour (of indices)
	local first = 1
	if start then
		local bd
		for i, p in ipairs(stops) do
			local d = dist(p, start)
			if not bd or d < bd then first, bd = i, d end
		end
	end
	local used, tour = { [first] = true }, { first }
	for _ = 2, n do
		local last, bi, bd = tour[#tour], nil, nil
		for _, j in ipairs(near[last]) do
			if not used[j] then bi, bd = j, D[last][j]; break end
		end
		if not bi then
			for j = 1, n do
				if not used[j] and (not bd or D[last][j] < bd) then bi, bd = j, D[last][j] end
			end
		end
		used[bi] = true
		tour[#tour + 1] = bi
	end
	local pos = {}
	local function index() for i = 1, n do pos[tour[i]] = i end end
	index()
	local function nxt(i) return i == n and 1 or i + 1 end
	local function reverse(i, k) -- reverse tour[i..k], i < k
		while i < k do
			tour[i], tour[k] = tour[k], tour[i]
			pos[tour[i]], pos[tour[k]] = i, k
			i, k = i + 1, k - 1
		end
	end
	local budget = 400000 -- caps the work, so even a huge zone can't freeze the game
	local improved = true
	while improved and budget > 0 do
		improved = false
		-- 2-opt: replace edges (a,b) and (c,d) with (a,c) and (b,d) when c is one of a's neighbours
		for i = 1, n do
			local a, b = tour[i], tour[nxt(i)]
			local dab = D[a][b]
			for _, c in ipairs(near[a]) do
				budget = budget - 1
				local dac = D[a][c]
				if dac >= dab then break end
				local k = pos[c]
				local d = tour[nxt(k)]
				if c ~= b and d ~= a and dac + D[b][d] < dab + D[c][d] - 0.01 then
					local lo, hi = nxt(i), k
					if lo > hi then lo, hi = nxt(k), i end
					reverse(lo, hi)
					improved = true
					a, b = tour[i], tour[nxt(i)]
					dab = D[a][b]
				end
			end
		end
		-- or-opt: move a run of 1 to 3 stops between two stops nearer to it
		for len = 1, 3 do
			local i = 1
			while i <= n and n > len + 3 do
				budget = budget - 1
				local s1 = i
				local s2 = ((i + len - 2) % n) + 1
				local p, q = tour[((s1 - 2) % n) + 1], tour[nxt(s2)]
				local first2, last2 = tour[s1], tour[s2]
				local gain = D[p][first2] + D[last2][q] - D[p][q]
				local moved = false
				for _, c in ipairs(near[first2]) do
					local ci = pos[c]
					-- c must lie outside the run
					local inside = false
					for t = 0, len - 1 do if ((s1 - 1 + t) % n) + 1 == ci then inside = true end end
					if not inside and c ~= p then
						local e = tour[nxt(ci)]
						if e ~= first2 then
							-- insert between c and e, in either direction
							local fwd = D[c][first2] + D[last2][e] - D[c][e]
							local bwd = D[c][last2] + D[first2][e] - D[c][e]
							local cost = math.min(fwd, bwd)
							if cost < gain - 0.01 then
								local run = {}
								for t = 0, len - 1 do run[#run + 1] = tour[((s1 - 1 + t) % n) + 1] end
								if bwd < fwd then
									local r = {}
									for t = #run, 1, -1 do r[#r + 1] = run[t] end
									run = r
								end
								local inRun = {}
								for _, v in ipairs(run) do inRun[v] = true end
								local rest = {}
								for t = 1, n do
									local v = tour[t]
									if not inRun[v] then
										rest[#rest + 1] = v
										if v == c then for _, rv in ipairs(run) do rest[#rest + 1] = rv end end
									end
								end
								tour = rest
								index()
								improved, moved = true, true
								budget = budget - n
								break
							end
						end
					end
				end
				if not moved then i = i + 1 end
				if budget <= 0 then break end
			end
		end
	end
	-- start at the stop nearest you (else where the tour began), heading the shorter way round first
	local s = pos[first]
	local out = {}
	local fwdFirst = D[tour[s]][tour[nxt(s)]] <= D[tour[s]][tour[((s - 2) % n) + 1]]
	for t = 0, n - 1 do
		local idx = fwdFirst and (((s - 1 + t) % n) + 1) or (((s - 1 - t) % n) + 1)
		out[#out + 1] = stops[tour[idx]]
	end
	return out
end

local function loopLength(stops, dist)
	local n, total = #stops, 0
	if n < 2 then return 0 end
	for i = 1, n do total = total + dist(stops[i], stops[i % n + 1]) end
	return total
end

-- for a mob or item whose spots spread over a whole zone: the area (AREA_YARDS around a stop) with
-- the most spawns, preferring one near you when it's nearly as good
local function bestArea(stops, dist, start)
	local best, bestScore, nearBest, nearScore
	for _, c in ipairs(stops) do
		local score = 0
		for _, q in ipairs(stops) do
			if dist(c, q) <= AREA_YARDS then score = score + q.n end
		end
		if not bestScore or score > bestScore then best, bestScore = c, score end
		if start and dist(c, start) <= AREA_YARDS * 1.5 and (not nearScore or score > nearScore) then nearBest, nearScore = c, score end
	end
	local center = (nearScore and nearScore >= bestScore * 0.6) and nearBest or best
	local out = {}
	for _, q in ipairs(stops) do
		if dist(center, q) <= AREA_YARDS then out[#out + 1] = q end
	end
	return out
end

ns.RouteSolver = { cluster = cluster, solve = solve, loopLength = loopLength, bestArea = bestArea, yardsFn = yardsFn }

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
	local w, h = self.MapYards(mapID)
	local stops = cluster(points, dist, w, h)
	local pm, px, py = self.PlayerMapPos()
	local start = (pm == mapID) and { x = px, y = py } or nil
	stops = solve(stops, dist, start)
	local length = loopLength(stops, dist)
	-- farming a mob or an item: a loop across a whole zone is too long for respawns to matter, so take the best area
	local total = #stops
	if opts.kind ~= "node" and not opts.wholeZone and length > AREA_LOOP_YARDS then
		local area = bestArea(stops, dist, start)
		if #area >= 3 and #area < total then
			stops = solve(area, dist, start)
			length = loopLength(stops, dist)
		end
	end
 if self.lapClock then self:StopLapClock("New route. Start a new timer.") end
 self.routeEditing=nil
 self.farmLoop,self.farmLeg=nil,nil
	self.route = {
		mapID = mapID, stops = stops, idx = 1, label = label, length = length,
		respawn = opts.respawn, kind = opts.kind, npc = opts.npc, node=opts.node,
	}
	if self.AdaptFarmStop then self:AdaptFarmStop(self.route,"auto") end
	if self.CheckpointFarmRoute then self:CheckpointFarmRoute() end
	self:RouteWaypoint(true)
	if self.RequestFarmLoop then self:RequestFarmLoop() end
	if self.RequestFarmLeg then self.route.terrainPath=nil; self.route.terrainShown=nil; self:RequestFarmLeg() end
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.ShowRouteBar then self:ShowRouteBar() end
	self:Print(string.format(L["Farming route for %s in %s: %d stops, %s."], label, self.GetMapName(mapID), #stops, self:RouteTimeText()))
	if #stops < total and opts.kind == "mob" then
		self:Print(string.format(L["It covers the area with the most spawns (%d of %d spots). For the whole zone: /fgs route %s all"], #stops, total, label))
	elseif #stops < total then
		self:Print(string.format(L["It covers the area with the most spawns (%d of %d spots)."], #stops, total))
	end
	self:Notify()
end

function ns:StopRoute()
 if self.lapClock then self:StopLapClock("Route stopped. Only completed laps were kept.") end
	if self.db then self.db.farmResume=nil end
	if self.ClearFarmWaypoint then self:ClearFarmWaypoint() end
	if not self.route then return end
	self.route = nil; self.routeEditing=nil
	self.farmLeg = nil
	self.farmLoop = nil
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.HideRouteBar then self:HideRouteBar() end
	self:Notify()
end

function ns:RouteForMob(npcID, mapID, wholeZone)
	local byMap = {}
	for m in pairs(self:MapsFor(npcID)) do byMap[m] = self:PointsFor(npcID, m) end
	local info = self:MobInfo(npcID)
	local est = self.RespawnEstimate and self:RespawnEstimate(npcID)
	self:StartRoute(byMap, info and info.name or (L["NPC "] .. npcID), { mapID = mapID, respawn = est, kind = "mob", npc=npcID, wholeZone = wholeZone })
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
	self:StartRoute(byMap, name, { mapID = mapID, kind = "node", node = name })
	self:SetNodeShown(name, true)
end

-- one loop through several herbs or ores (e.g. everything you can pick in a zone)
function ns:RouteForNodes(names, mapID)
	if #names == 1 then return self:RouteForNode(names[1], mapID) end
	local byMap = {}
	for _, name in ipairs(names) do
		for m in pairs(self:NodeMaps(name)) do
			byMap[m] = byMap[m] or {}
			for _, p in ipairs(self:NodePoints(name, m)) do table.insert(byMap[m], p) end
		end
	end
	local label = #names <= 2 and table.concat(names, " + ") or string.format(L["%s + %d more"], names[1], #names - 1)
	self:StartRoute(byMap, label, { mapID = mapID, kind = "node", node = names })
	for _, name in ipairs(names) do self:SetNodeShown(name, true) end
end

---------------------------------------------------------------------------
-- Guidance
---------------------------------------------------------------------------
function ns:RouteTimeText()
	local R = self.route
	if not R then return "" end
	local text = string.format(L["loop %s yd, ~%s on foot, ~%s mounted"], math.floor(R.length + 0.5),
		self.FormatDuration(R.length / RUN_SPEED), self.FormatDuration(R.length / (self.FarmProfile and 7*(100+(self:FarmProfile().mountBonus or 60))/100 or MOUNT_SPEED)))
	return text
end

-- advice comparing the loop time with the mob's respawn time
function ns:RouteAdvice()
	local R = self.route
	if not R or not R.respawn then return nil end
	local lap = R.length / (self.FarmProfile and 7*(100+(self:FarmProfile().mountBonus or 60))/100 or MOUNT_SPEED)
	if lap >= R.respawn then
		return L["Respawn ~"] .. self.FormatDuration(R.respawn) .. L[": spawns should be back each lap."]
	end
	return L["Respawn ~"] .. self.FormatDuration(R.respawn) .. L[": a mounted lap is faster, so expect to wait or add another spot."]
end

function ns:RouteWaypoint(quiet)
	local R = self.route
	local stop = R and R.stops[R.idx]
	if not stop or R.paused then return end
	if self.ClearFarmWaypoint then self:ClearFarmWaypoint() end
	local map,x,y=self.PlayerMapPos()
	R.offMap=map~=R.mapID or not self.ValidCoordinate(x) or not self.ValidCoordinate(y)
	if R.offMap then return end
	(self.FarmWaypoint or self.WaypointAt)(self,R.mapID, stop.x, stop.y, string.format("%s %d/%d", R.label, R.idx, #R.stops), quiet, not R.pinClaimed)
	R.pinClaimed = true
end

function ns:RouteStep(delta,arrival)
	local R = self.route
	if not R then return end
	if self.farmLoop then self.farmLoop=nil; R.loopTerrainStatus="geometric (route advanced)" end
	for i=1,#R.stops do
 R.idx = ((R.idx - 1 + delta) % #R.stops) + 1
	if #R.stops>1 then
		if R.idx==1 and delta>0 then R.laps=(R.laps or 0)+1
		elseif R.idx==#R.stops and delta<0 then R.laps=math.max(0,(R.laps or 0)-1) end
	end
 if not (R.node and self.StopPicked and self:StopPicked(R.node,R.mapID,R.stops[R.idx])) then break end
 end
 R.lastRecovery=nil
 if delta==1 and self.AdaptFarmStop then self:AdaptFarmStop(R,"auto") end
 if self.RefreshFarmGuidance then return self:RefreshFarmGuidance(arrival) end
	self:RouteWaypoint(true)
	if self.RequestFarmLeg then self.route.terrainPath=nil; self.route.terrainShown=nil; self:RequestFarmLeg() end
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.UpdateRouteBar then self:UpdateRouteBar() end
end

-- the game drops your waypoint now and then (it switches its arrow to a quest when a kill counts
-- for one, or clears the waypoint as you near it): after a fight or loot, and whenever it's gone,
-- put the route's waypoint back
local function waypointLost()
	if TomTom and TomTom.AddWaypoint then return false end
	if not (C_Map and C_Map.HasUserWaypoint and C_SuperTrack and C_SuperTrack.IsSuperTrackingUserWaypoint) then return false end
	return not C_Map.HasUserWaypoint() or not C_SuperTrack.IsSuperTrackingUserWaypoint()
end

function ns:RestoreRouteWaypoint()
	if not self.route or self.route.paused or self.route.terrainShown or (InCombatLockdown and InCombatLockdown()) then return false end
	if waypointLost() then
		self:RouteWaypoint(true)
		return true
	end
	return false
end

local regain = CreateFrame("Frame")
regain:RegisterEvent("PLAYER_REGEN_ENABLED")
regain:RegisterEvent("LOOT_CLOSED")
regain:SetScript("OnEvent", function()
	if not ns.route then return end
	-- a moment later, once the game has finished switching its arrow
	C_Timer.After(0.5, function()
		local ok, err = pcall(ns.RestoreRouteWaypoint, ns)
		if not ok then ns:LogError("route waypoint", err) end
	end)
end)

-- move on when you reach the current stop
local watcher = CreateFrame("Frame")
if watcher.RegisterEvent then
 watcher:RegisterEvent("PLAYER_LOGOUT")
 watcher:SetScript("OnEvent",function()
  if ns.ClearFarmWaypoint then ns:ClearFarmWaypoint() end
 end)
end
ns.perfFrames=ns.perfFrames or {}
ns.perfFrames["farming route"]=watcher
local acc = 0
watcher:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.5 then return end
	acc = 0
	local R = ns.route
 if ns.farmSession and ns.CoachTick and GetTime()>=(ns.farmSession.nextCoach or 0) then
  local ok,err=ns:ProfileCall("coach",ns.CoachTick,ns,ns.farmSession)
  if not ok then ns:LogError("Coach",err) end
 end
 if ns.farmSession and ns.RefreshFarmTracker and ns.FarmProfile and ns:FarmProfile().compact then
  if ns.ProfileCall then
   local ok,err=ns:ProfileCall("farm tracker",ns.RefreshFarmTracker,ns)
   if not ok then ns:LogError("farm tracker",err) end
  else ns:RefreshFarmTracker() end
 end
 if ns.farmSession and ns.farmSession.comparison and ns.CheckFarmComparison then ns:CheckFarmComparison(ns.farmSession) end
	if not R or R.paused or ns.routeEditing or not ns.db then return end
 if not R.offMap and not R.terrainShown and C_Map and C_Map.HasUserWaypoint then
  local ok,exists=pcall(C_Map.HasUserWaypoint)
  if ok and not exists then pcall(ns.RestoreRouteWaypoint,ns) end
 end
	ns:CheckFarmArrival(ns.PlayerMapPos())
 if ns.lapClock and GetTime()>=(ns.lapClock.nextBar or 0) then
  ns.lapClock.nextBar=GetTime()+1
  ns:UpdateLapBar()
 end
	if R.npc and GetTime()>=(R.nextAdvice or 0) then
		R.nextAdvice=GetTime()+5
		ns:UpdateRouteBar()
	end
end)

---------------------------------------------------------------------------
-- Route bar: a small glass panel while a route is running
---------------------------------------------------------------------------
local bar
local function buildBar()
	local T = ns.Theme
	bar = CreateFrame("Frame", "FantasyGlassSpotterRouteBar", UIParent)
	bar:SetSize(430, 104)
	bar:SetPoint("TOP", UIParent, "TOP", 0, -120)
	bar:SetFrameStrata("MEDIUM")
	bar:SetMovable(true)
	bar:EnableMouse(true)
	bar:SetClampedToScreen(true)
	bar:RegisterForDrag("LeftButton")
	bar:SetScript("OnDragStart", bar.StartMoving)
	bar:SetScript("OnDragStop", bar.StopMovingOrSizing)
	T.Glass(bar, "window")
	local icon = T.Icon(bar, "route", 16, "text")
	icon:SetPoint("TOPLEFT", 14, -12)
	bar.title = T.Section(bar, 12)
	bar.title:SetPoint("LEFT", icon, "RIGHT", 8, 0)
	bar.title:SetWidth(300)
	bar.title:SetJustifyH("LEFT")
	bar.title:SetWordWrap(false)
	local stop = T.Button(bar, "x", 24, 24, "icon")
	stop:SetPoint("TOPRIGHT", -8, -8)
	stop:SetScript("OnClick", function() ns:StopRoute() end)
	stop:HookScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(L["Stop"], 1, 1, 1)
		GameTooltip:Show()
	end)
	stop:HookScript("OnLeave", function() GameTooltip:Hide() end)
	bar.info = T.Text(bar, 12, "dim")
	bar.info:SetPoint("TOPLEFT", 14, -36)
	bar.info:SetPoint("RIGHT", -14, 0)
	bar.info:SetJustifyH("LEFT")
	bar.info:SetWordWrap(false)
	bar.advice = T.Text(bar, 11, "faint")
	bar.advice:SetPoint("TOPLEFT", bar.info, "BOTTOMLEFT", 0, -3)
	bar.advice:SetPoint("RIGHT", -14, 0)
	bar.advice:SetJustifyH("LEFT")
	bar.advice:SetWordWrap(false)
	local nextB = T.Button(bar, L["Next >"]:gsub("%s*>%s*$", ""), 74, 26, "primary", "chev")
	nextB:SetPoint("BOTTOMRIGHT", -12, 10)
	nextB:SetScript("OnClick", function() ns:RouteStep(1) end)
	local prevB = T.Button(bar, L["< Prev"]:gsub("^%s*<%s*", ""), 74, 26, nil, "chevl")
	prevB:SetPoint("RIGHT", nextB, "LEFT", -6, 0)
	prevB:SetScript("OnClick", function() ns:RouteStep(-1) end)
	local more = T.Button(bar, L["Route..."], 82, 26, nil, "more")
	more:SetPoint("RIGHT", prevB, "LEFT", -6, 0)
	more:SetScript("OnClick", function() ns:RouteMenu() end)
	bar.stopText = T.Text(bar, 11, "num-money")
	bar.stopText:SetPoint("BOTTOMLEFT", 14, 16)
	bar.pause=T.Button(bar,L["Pause"],69,26)
 bar.pause:SetPoint("RIGHT",more,"LEFT",-6,0)
 bar.pause:SetScript("OnClick",function()
  if ns.route and ns.route.paused then ns:ResumeFarmRoute() else ns:PauseFarmRoute() end
 end)
 bar.run=T.Text(bar,11,"dim")
 bar.run:SetWidth(404);bar.run:SetJustifyH("LEFT");bar.run:SetWordWrap(false)
 bar.routeControls={icon,stop,bar.info,bar.advice,nextB,prevB,more,bar.stopText,bar.pause}
 if ns.FGUIRegisterPanel then ns.FGUIRegisterPanel(bar, "fgspotter:route", L["Spotter: farming route"]) end
	bar:Hide()
end

function ns:RefreshFarmTracker()
 if not self.FarmProfile or not self.Theme or not self.Theme.Glass then return end
 local s=self.farmSession
 local enabled=s and self:FarmProfile().compact
 if not enabled and not self.route then if bar then bar:Hide() end;return end
 if not bar then buildBar() end
 if not bar.run then return end
 local standalone=not self.route
 if bar.standalone~=standalone or bar.active~=enabled then
  bar.standalone=standalone;bar.active=enabled
  for _,b in ipairs(bar.routeControls) do b:SetShown(not standalone) end
  bar:SetSize(450,standalone and 52 or (enabled and 126 or 104))
  bar.run:SetShown(not not enabled)
  bar.run:ClearAllPoints();bar.run:SetPoint("TOPLEFT",10,standalone and -31 or -69)
 end
 if UIParent and UIParent.GetWidth and UIParent:GetWidth()>0 then
  bar:SetScale(math.min(self.db.settings.windowScale or 1,UIParent:GetWidth()/466))
 end
 if enabled then
  local q=self:FarmSummary(s,true)
  local p=self:FarmProfile()
  local stats=string.format(L["%.1f min   /   %d kills   /   %.2fg/h est.   /   %d unpriced"],q.elapsed/60,q.kills,q.auctionNetHourly/10000,q.unknown)
  if standalone then bar.title:SetWidth(394);bar.title:SetText(stats) else bar.title:SetWidth(300) end
  if p.coach and p.coach.key then
   local left=math.max(0,p.coach.minutes*60-self.CoachElapsed(s))
   local a=s.coach and s.coach.paces and self:CoachLive(p.coach,s)
   local done,worst,id,gap=0,0
   for _,target in ipairs(p.coach.items) do
    local need=target.qty-self.CoachHave(s,target.id)
    if need<=0 then done=done+1
    elseif a and left>0 then
     local missing=need-(a.paces[target.id] or 0)*left/3600
     if missing/need>worst then worst,id,gap=missing/need,target.id,missing end
    end
   end
   local hint=done==#p.coach.items and "Complete" or left==0 and "Time up"
    or s.coachTrip and "Traveling" or not self.db.settings.record and "Recording off"
    or not a and "Awaiting pace" or not id and "On pace"
    or string.format("%s  %s",self.CoachGapText(gap,0,left),self:ItemName(id) or id)
   if s.zoneRun and self.CoachRunHint and left>0 and self.db.settings.record then
    hint=self:CoachRunHint(p.coach,s)
   end
   bar.run:SetText(string.format("Coach   %d/%d   %s left   %.2fg/h   %s",done,#p.coach.items,ns.FormatDuration(left),q.auctionNetHourly/10000,hint))
  elseif p.goal then
   local progress=string.format("%s   %s",self:ItemName(p.goal) or (L["Item "]..p.goal),self:FarmGoalStatus())
   bar.run:SetText(standalone and progress or string.format(L["%d kills   %.2fg/h   /   %s"],q.kills,q.auctionNetHourly/10000,progress))
  else bar.run:SetText(standalone and L["Farming session   /   Set an item target in Review > Goals"] or stats) end
 end
 bar:Show()
end

function ns:UpdateLapBar()
 if bar and self.lapClock then bar.info:SetText((self:LapClockPace())) end
end
function ns:UpdateRouteBar()
	local R = self.route
	if not bar or not R then return end
	bar.title:SetText(L["Farming: "] .. R.label)
	bar.info:SetText(self.lapClock and self:LapClockPace() or string.format(L["%s  -  %d stops  -  %s"], self.GetMapName(R.mapID), #R.stops, self:RouteTimeText()))
	bar.pause:SetText(R.paused and L["Resume"] or L["Pause"])
	local hint=R.paused and L["Paused. Resume at this stop or rejoin at the nearest one."]
		or R.offMap and L["Guidance will resume when you return to this map."]
		or R.stalled and L["No recent progress. Rejoin the nearest stop or use Next."]
	if not hint then hint=R.recoveryMessage end
 if not hint and R.npc and self.PointStatus then
		local p=R.stops[R.idx]
		local text,down=self:PointStatus(R.npc,R.mapID,p.x,p.y)
		if down then hint=text..L["  /  Next to skip"] end
	end
	bar.advice:SetText(self.routeEditing and L["Editing: drag stops on the world map, shift-click removes, alt-click adds."] or hint or (#R.stops==1 and "Single location. The waypoint stays here.") or self:RouteAdvice() or (self.db.settings.routeAutoAdvance and L["The waypoint moves on when you reach each stop."] or L["Use Next to move the waypoint."]))
	bar.stopText:SetText(string.format(L["Stop %d / %d%s"], R.idx, #R.stops, R.laps and R.laps > 0 and (L["  (lap "] .. (R.laps + 1) .. ")") or ""))
end

function ns:ShowRouteBar()
	if not bar then buildBar() end
	self:UpdateRouteBar()
 if self.FarmProfile then self:RefreshFarmTracker() end
	bar:Show()
end

function ns:HideRouteBar()
 if self.farmSession and self.FarmProfile then return self:RefreshFarmTracker() end
 if bar then bar:Hide() end
end

-- Saved loops, route codes and the route editor
---------------------------------------------------------------------------
local function copyNodes(nodes)
 if type(nodes)~="table" then return nodes end
 local out={}
 for i,n in ipairs(nodes) do out[i]=n end
 return out
end

-- run a loop exactly as given (a saved or shared one, or one you edited): no clustering or reordering
function ns:LoadRoute(def, quiet)
	if type(def)~="table" or not self.ValidID(def.mapID) or not self.ValidRouteStops(def.stops) then return false end
	local stops = {}
	for _, s in ipairs(def.stops) do
		stops[#stops + 1] = { x = s.x, y = s.y, n = s.n or 1 }
	end
	local node = copyNodes(def.node)
	if type(node) == "table" and #node == 1 then node = node[1] end
	self.route = {
		mapID = def.mapID, npc=def.npc, stops = stops, idx = 1, label = def.label or L["Your route"], kind = def.kind,
		node = node, respawn = def.respawn, length = loopLength(stops, yardsFn(def.mapID)), saved = def.saved,
	}
 if self.CopyCoachTags then self.CopyCoachTags(def,self.route) end
 self.routeEditing=nil
 self:RefreshFarmGuidance()
 if self.ShowRouteBar then self:ShowRouteBar() end
 if not quiet then
		self:Print(string.format(L["Farming route for %s in %s: %d stops, %s."], self.route.label, self.GetMapName(def.mapID), #stops, self:RouteTimeText()))
	end
	self:Notify()
	return true
end

-- after the stops changed: new length, current stop kept in range
local function routeChanged(R)
	R.length = loopLength(R.stops, yardsFn(R.mapID))
	if R.idx > #R.stops then R.idx = math.max(1, #R.stops) end
	R.savedOrder=nil; R.edges=nil; R.edgeIndex=nil; R.loopTerrainStatus="edited"
 ns:RefreshFarmGuidance()
 if ns.MarkMapDirty then ns:MarkMapDirty() end
	if ns.UpdateRouteBar then ns:UpdateRouteBar() end
end

-- Return the stored spelling for updates and confirmations.
function ns:FindSavedRoute(value)
 local name=self.RouteName(value)
 if not name then return end
 local routes=self.db.savedRoutes
 if routes[name] then return name,routes[name] end
 local key=self.RouteNameKey(name)
 for n,d in pairs(routes) do if self.RouteNameKey(n)==key then return n,d end end
end

local function markSaved(self,name)
 self.route.saved=name
 if self.db.farmResume then self.db.farmResume.saved=name end
end

function ns:SaveFarmRoute(value)
 local r=self.route
 if not r then return false,L["No farming route is running."] end
 local name=self.RouteName(value)
 if not name then return false,L["Choose a plain route name up to 80 bytes long."] end
 if not self.ValidID(r.mapID) or not self.ValidRouteStops(r.stops) then
  return false,L["A route needs 1 to 400 valid stops."]
 end
 local existing=self:FindSavedRoute(name)
 if existing then name=existing
 else
  local count=0
  for _ in pairs(self.db.savedRoutes) do count=count+1 end
  if count>=self.RouteLimits.routes then
   return false,L["The library holds 50 routes. Update an existing route or delete one first."]
  end
 end
 local stops={}
 for i,s in ipairs(r.stops) do stops[i]={x=s.x,y=s.y,n=s.n} end
 self.db.savedRoutes[name]={mapID=r.mapID,npc=r.npc,label=r.label,kind=r.kind,node=copyNodes(r.node),
  respawn=r.respawn,stops=stops,saved=name,t=time()}
 if self.CopyCoachTags then self.CopyCoachTags(r,self.db.savedRoutes[name]) end
 markSaved(self,name)
 if self.UpdateRouteBar then self:UpdateRouteBar() end
 return true,name
end

function ns:SaveRoute(name)
 local r=self.route
 if r and (name==nil or (type(name)=="string" and name:match("^%s*$"))) then name=r.saved or r.label end
 local ok,result=self:SaveFarmRoute(name)
 if not ok then self:Print(result); return false end
 self:Print(string.format(L["Route saved as '%s'. Run it again with /fgs route load %s"],result,result))
 return true
end

function ns:SavedRouteNames()
	local list = {}
	for n, d in pairs(self.db.savedRoutes) do list[#list + 1] = { name = n, t = d.t or 0, def = d } end
	table.sort(list, function(a, b) return a.t > b.t end)
	return list
end

function ns:LoadSavedRoute(name)
 local _,d=self:FindSavedRoute(name)
 if not d then self:Print(string.format(L["No saved route called '%s'."],name or "")); return false end
 if not self:LoadRoute(d) then return false end
 d.t=time()
 return true
end

function ns:DeleteSavedRoute(name,quiet)
 local n=self:FindSavedRoute(name)
 if not n then
  if not quiet then self:Print(string.format(L["No saved route called '%s'."],name or "")) end
  return false
 end
 self.db.savedRoutes[n]=nil
 if self.route and self.route.saved==n then markSaved(self,nil) end
 if self.db.farmResume and self.db.farmResume.saved==n then self.db.farmResume.saved=nil end
 if not quiet then self:Print(string.format(L["Saved route '%s' deleted."],n)) end
 return true
end

function ns:SavedRoutesMenu()
	local entries = {}
	for _, e in ipairs(self:SavedRouteNames()) do
		entries[#entries + 1] = { e.name .. ns.Hex("faint") .. "  " .. self.GetMapName(e.def.mapID) .. "|r", function() ns:LoadSavedRoute(e.name) end, ns.MENU_ICON and ns.MENU_ICON.route }
	end
	if #entries == 0 then entries[1] = { L["No saved routes yet"], nil, nil, disabled = true } end
	entries[#entries + 1] = { L["Import a route code..."], function() ns:ImportRoutePrompt() end, "plus" }
	return self:OpenMenu(L["Saved routes"], entries)
end

-- route codes: FGSR1;map;kind;label;nodes;stops;check  (stops are 2 base-36 digits per coordinate, 0-1000)
local B36 = "0123456789abcdefghijklmnopqrstuvwxyz"
local function enc(v)
	v = math.max(0, math.min(1000, math.floor(v * 1000 + 0.5)))
	local hi, lo = math.floor(v / 36), v % 36
	return B36:sub(hi + 1, hi + 1) .. B36:sub(lo + 1, lo + 1)
end
local function dec(s)
	local hi, lo = B36:find(s:sub(1, 1), 1, true), B36:find(s:sub(2, 2), 1, true)
	if not hi or not lo then return nil end
	local v = (hi - 1) * 36 + (lo - 1)
	if v > 1000 then return nil end
	return v / 1000
end
local function checksum(s)
	local sum = 0
	for i = 1, #s do sum = (sum * 31 + s:byte(i)) % 1296 end
	local hi, lo = math.floor(sum / 36), sum % 36
	return B36:sub(hi + 1, hi + 1) .. B36:sub(lo + 1, lo + 1)
end
-- FGSR1 retains its original delimiters and checksum. Bound both sides
-- before splitting user input or loading the optional gathering database.
local MAX_CODE_BYTES = 44000 -- 256 node names, label, header and 400 points
local function validNode(n)
 return type(n)=="string" and #n>0 and #n<=160 and not n:find("[|;~%c]")
end

function ns:RouteCode(R)
 R=R or self.route
 if not R then return nil,L["No farming route is running."] end
 if type(R)~="table" or not self.ValidID(R.mapID) or not self.ValidRouteStops(R.stops) then
  return nil,L["A route needs 1 to 400 valid stops."]
 end
 local nodes=R.node or {}
 if type(nodes)=="string" then nodes={nodes} end
 if type(nodes)~="table" or #nodes>256 then return nil,L["Invalid gathering list."] end
 for i=1,#nodes do if not validNode(nodes[i]) then return nil,L["Invalid gathering name."] end end
 local st={}
 for i,s in ipairs(R.stops) do st[i]=enc(s.x)..enc(s.y) end
 local kind=({mob=true,item=true,node=true})[R.kind] and R.kind or ""
 local label=tostring(R.saved or R.label or ""):gsub("[|;%c]","")
 if #label>180 then return nil,L["Use a shorter route label before sharing."] end
 local body=table.concat({"FGSR1",string.format("%.0f",R.mapID),kind,label,table.concat(nodes,"~"),table.concat(st)},";")
 return body..";"..checksum(body)
end

-- Reads a route code without replacing the current route on failure.
function ns:ParseRouteCode(code)
 local invalid=L["That isn't a Spotter route code."]
 if type(code)~="string" or #code>MAX_CODE_BYTES then return nil,invalid end
 code=strtrim((code:gsub("[\r\n]","")))
 local body,check=code:match("^(FGSR1;.*);([0-9a-z][0-9a-z])$")
 if not body or checksum(body)~=check then return nil,L["The route code is incomplete or changed. Copy all of it."] end
 local map,kind,label,names,st=body:match("^FGSR1;([^;]+);([^;]*);([^;]*);([^;]*);([^;]+)$")
 local mapID=tonumber(map)
 if not self.ValidID(mapID) or #label>180 or label:find("[|%c]") then return nil,invalid end
 if kind~="mob" and kind~="node" and kind~="item" then kind=nil end
 if #st%4~=0 or #st/4>MAX_STOPS then return nil,invalid end
	local stops = {}
	for i = 1, #st, 4 do
		local x, y = dec(st:sub(i, i + 1)), dec(st:sub(i + 2, i + 3))
		if not x or not y then return nil, L["That isn't a Spotter route code."] end
		stops[#stops + 1] = { x = x, y = y, n = 1 }
	end
 local nodes={}
 if names~="" then
  for n in (names.."~"):gmatch("([^~]*)~") do
   if #nodes>=256 or not validNode(n) then return nil,invalid end
   nodes[#nodes+1]=n
  end
  if not self.nodes and not self:EnsureData() then
   return nil,L["Enable FantasyGlassSpotter_Data and reload before importing this gathering route."]
  end
  for _,n in ipairs(nodes) do
   if not (self.nodes and self.nodes[n]) then return nil,L["Unknown gathering resource: "]..n end
  end
 end
	return { mapID = mapID, kind = kind, label = label ~= "" and label or L["Shared route"], node = #nodes > 0 and nodes or nil, stops = stops }
end

function ns:ShareRoute()
	local code, why = self:RouteCode()
	if not code then self:Print(why); return end
	self:ShowCopyText(L["Share this route"], code, L["Press Ctrl+C (Cmd+C on a Mac) to copy. Friends import it with /fgs route import."])
end

function ns:ImportRoute(code)
	local def, why = self:ParseRouteCode(code)
	if not def then self:Print(why); return false end
	return self:LoadRoute(def)
end

function ns:ImportRoutePrompt()
	self:AskPaste(L["Import a route"], L["Paste a route code (Ctrl+V), then click Import."], function(text) return ns:ImportRoute(text) end)
end

-- the editor: on the world map, drag stops to move them, shift-click to remove, alt-click the map to add one
function ns:EditRoute(on)
	local R = self.route
	if on == nil then on = not self.routeEditing end
	if on and not R then self:Print(L["No farming route is running."]); return end
	self.routeEditing = on and true or nil
 if on and self.lapClock then self:StopLapClock("Editing route. Timing stopped.") end
 if on then self.farmLoop=nil end
	if on then
		self:Print(L["Editing the route on the world map: drag a stop to move it, shift-click to remove it, alt-click the map to add one after the current stop."])
		if WorldMapFrame and not WorldMapFrame:IsShown() and OpenWorldMap then OpenWorldMap(R.mapID)
		elseif WorldMapFrame and WorldMapFrame.SetMapID and WorldMapFrame:IsShown() then WorldMapFrame:SetMapID(R.mapID) end
	end
	if self.MarkMapDirty then self:MarkMapDirty() end
	if self.UpdateRouteBar then self:UpdateRouteBar() end
end

function ns:RouteMoveStop(i, x, y)
	local R = self.route
	if not (R and R.stops[i]) then return end
	R.stops[i].x, R.stops[i].y = math.max(0, math.min(1, x)), math.max(0, math.min(1, y))
	routeChanged(R)
end

function ns:RouteRemoveStop(i)
	local R = self.route
	if not (R and R.stops[i]) then return end
	if #R.stops <= 1 then self:Print(L["A route needs at least one stop. Use Stop to end it."]); return end
	table.remove(R.stops, i)
	if R.idx > i then R.idx = R.idx - 1 end
	routeChanged(R)
end

-- a new stop after the current one (nil x/y: where you stand)
function ns:RouteAddStop(x, y)
	local R = self.route
	if not R then return end
	if not x then
		local m, px, py = self.PlayerMapPos()
		if m ~= R.mapID then self:Print(L["You're not in the route's zone."]); return end
		x, y = px, py
	end
	if #R.stops >= MAX_STOPS then self:Print(L["This route already has 400 stops."]); return false end
 if not self.ValidCoordinate(x) or not self.ValidCoordinate(y) then return false end
	table.insert(R.stops, R.idx + 1, { x = x, y = y, n = 1 })
	R.idx = R.idx + 1
	routeChanged(R)
end

function ns:RouteSetCurrent(i)
	local R = self.route
	if not (R and R.stops[i]) then return end
	R.idx = i
	routeChanged(R)
end

function ns:RouteMenu()
	local R = self.route
	if not R then return end
	return self:OpenMenu(R.label, {
		{ self.routeEditing and L["Stop editing"] or L["Edit stops on the map"], function() ns:EditRoute() end, "map" },
		{ L["Add a stop where I stand"], function() ns:RouteAddStop() end, "plus" },
		{ R.saved and string.format(L["Save (as '%s')"], R.saved) or L["Save this route"], function() ns:SaveRoute() end, "scroll" },
		{ L["Share as a code"], function() ns:ShareRoute() end, "share" },
		{ L["Saved routes..."], function() ns:SavedRoutesMenu() end, ns.MENU_ICON and ns.MENU_ICON.route },
	})
end
