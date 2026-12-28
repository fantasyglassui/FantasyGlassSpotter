-- Fantasy Glass Spotter: alerts
-- An alert is a small glass card you can act on: who, how far and which way (kept up to date), a
-- Waypoint button, and it clears itself when the rare's marker goes or the mob dies. Each kind has
-- its own sound (rare, your group's rare, tracked mob nearby, respawn due), the taskbar icon
-- flashes when the game is in the background, and alerts you can't use are skipped: rares another
-- player tagged, dead mobs, rares far below your level. In combat alerts wait until it ends; in
-- instances they only go to chat.
-- With Fantasy Glass UI and its notices switched on (/fgs toggle toasts), alerts are its notices.

local ADDON, ns = ...
local L = ns.L

local function clock() return GetTime and GetTime() or time() end

local MAX_CARDS = 3
local CARD_W, CARD_H = 320, 58
local LIFETIME = { rare = 90, group = 90, tracked = 60, soon = 40, bags = 20 }
local GREY_LEVELS = 10          -- rares this far below your level aren't worth an alert (unless watched)
local SOON_AHEAD = 60           -- "should be up soon": this many seconds before the respawn is due
local COMBAT_STALE = 60         -- an alert that waited out a fight longer than this is dropped

-- sounds you can pick for each kind (sound kit ids; names from the game when it has them)
ns.ALERT_SOUNDS = {
	{ key = "warning", label = L["Raid warning"], kit = function() return SOUNDKIT and SOUNDKIT.RAID_WARNING or 8959 end },
	{ key = "ready", label = L["Ready check"], kit = function() return SOUNDKIT and SOUNDKIT.READY_CHECK or 8960 end },
	{ key = "ping", label = L["Map ping"], kit = function() return SOUNDKIT and SOUNDKIT.MAP_PING or 3175 end },
	{ key = "bell", label = L["Bell"], kit = function() return SOUNDKIT and SOUNDKIT.ALARM_CLOCK_WARNING_3 or 12889 end },
	{ key = "none", label = L["Silent"] },
}
ns.ALERT_KIND_LABEL = { rare = L["Rare"], group = L["Group rare"], tracked = L["Tracked mob"], soon = L["Respawn due"], bags = L["Gold per hour"] }

local function soundFor(kind)
	local key = ns.db.settings.alertSounds and ns.db.settings.alertSounds[kind]
	for _, s in ipairs(ns.ALERT_SOUNDS) do if s.key == key then return s end end
	return ns.ALERT_SOUNDS[1]
end

function ns:PlayAlertSound(kind)
	if not self.db.settings.sound then return end
	local s = soundFor(kind)
	if not s.kit then return end
	local id = s.kit()
	local play = (C_Sound and C_Sound.PlaySound) or PlaySound
	if id and play then pcall(play, id, "Master") end
end

---------------------------------------------------------------------------
-- Where it is from you
---------------------------------------------------------------------------
local DIRS = { L["N"], L["NE"], L["E"], L["SE"], L["S"], L["SW"], L["W"], L["NW"] }
-- "140 yd NE", or the zone's name when it isn't yours
function ns:WhereFromYou(mapID, x, y)
	if not (mapID and x and y) then return nil end
	local pm, px, py = self.PlayerMapPos()
	if pm ~= mapID or not px then return self.GetMapName(mapID) end
	local w, h = self.MapYards(mapID)
	if not w then return nil end
	local east, north = (x - px) * w, -(y - py) * h
	local dist = math.sqrt(east * east + north * north)
	if dist < 15 then return L["right here"] end
	local atan2 = math.atan2 or math.atan
	local ang = math.deg(atan2(east, north)) % 360
	local dir = DIRS[math.floor((ang + 22.5) / 45) % 8 + 1]
	return string.format(L["%d yd %s"], math.floor(dist / 5 + 0.5) * 5, dir)
end

---------------------------------------------------------------------------
-- Is it worth an alert?
---------------------------------------------------------------------------
-- a unit showing this mob right now (nameplate or target), if any
local function unitFor(guid)
	if not guid or not UnitGUID then return nil end
	if ns.ReadUnitGUID("target") == guid then return "target" end
	for i = 1, 40 do
		local u = "nameplate" .. i
		if ns.ReadUnitGUID(u) == guid then return u end
	end
	return nil
end
ns.AlertUnitFor = unitFor

-- why an alert should be skipped (nil: show it)
function ns:AlertSkipReason(npcID, kind, guid)
	local unit = unitFor(guid)
	if unit then
		if UnitIsDead and UnitIsDead(unit) then return "dead" end
		if (kind == "rare" or kind == "group") and UnitIsTapDenied and UnitIsTapDenied(unit) then return "tagged" end
	end
	if kind == "rare" or kind == "group" then
		local info = self:MobInfo(npcID)
		local level = UnitLevel and UnitLevel("player") or 0
		if info and info.maxLevel and info.maxLevel > 0 and info.maxLevel < level - GREY_LEVELS
			and not self.db.watchlist[npcID] and not self.db.tracked[npcID] then
			return "low"
		end
	end
	return nil
end

---------------------------------------------------------------------------
-- The cards
---------------------------------------------------------------------------
local holder
local cards = {}          -- shown cards, newest first
local pool = {}

local function savePos()
	local point, _, relPoint, x, y = holder:GetPoint(1)
	ns.db.settings.alertPos = { point, relPoint, x, y }
end

local function buildHolder()
	holder = CreateFrame("Frame", "FantasyGlassSpotterAlerts", UIParent)
	holder:SetSize(CARD_W, CARD_H)
	local pos = ns.db.settings.alertPos
	if type(pos) == "table" and pos[1] then
		holder:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		holder:SetPoint("TOP", UIParent, "TOP", 0, -150)
	end
	holder:SetFrameStrata("HIGH")
	holder:SetMovable(true)
	holder:SetClampedToScreen(true)
end

local function layout()
	for i, c in ipairs(cards) do
		c:ClearAllPoints()
		c:SetPoint("TOP", holder, "TOP", 0, -(i - 1) * (CARD_H + 6))
	end
end

local function removeCard(c)
	for i, x in ipairs(cards) do
		if x == c then table.remove(cards, i); break end
	end
	c:Hide()
	c.alert = nil
	pool[#pool + 1] = c
	layout()
end

local function makeCard()
	local T = ns.Theme
	local c = CreateFrame("Button", nil, holder)
	c:SetSize(CARD_W, CARD_H)
	T.Glass(c, "window")
	c.icon = c:CreateTexture(nil, "ARTWORK")
	c.icon:SetSize(30, 30)
	c.icon:SetPoint("LEFT", 12, 0)
	c.kind = T.Text(c, 9, "label")
	c.kind:SetPoint("TOPLEFT", 52, -7)
	c.name = T.Text(c, 14, "strong")
	c.name:SetPoint("TOPLEFT", 52, -18)
	c.name:SetPoint("RIGHT", c, "RIGHT", -124, 0)
	c.name:SetJustifyH("LEFT")
	c.name:SetWordWrap(false)
	c.where = T.Text(c, 11, "num-money")
	c.where:SetPoint("TOPLEFT", c.name, "BOTTOMLEFT", 0, -2)
	c.where:SetPoint("RIGHT", c, "RIGHT", -124, 0)
	c.where:SetJustifyH("LEFT")
	c.where:SetWordWrap(false)
	c.way = T.Button(c, L["Waypoint"], 84, 26, "primary")
	c.way:SetPoint("RIGHT", -32, 0)
	c.way:SetScript("OnClick", function()
		local a = c.alert
		if a and a.mapID then ns:WaypointAt(a.mapID, a.x, a.y, a.name) end
	end)
	c.close = CreateFrame("Button", nil, c)
	c.close:SetSize(18, 18)
	c.close:SetPoint("TOPRIGHT", -6, -5)
	local cx = T.Icon(c.close, "x", 12, "faint")
	cx:SetPoint("CENTER")
	c.close:SetScript("OnClick", function() removeCard(c) end)
	c:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	c:RegisterForDrag("LeftButton")
	c:SetScript("OnDragStart", function() if not ns.db.settings.panelLocked then holder:StartMoving() end end)
	c:SetScript("OnDragStop", function() holder:StopMovingOrSizing(); savePos() end)
	c:SetScript("OnClick", function(_, button)
		local a = c.alert
		if not a or not a.npcID or a.npcID == 0 then return end
		if button == "RightButton" then ns:MobMenu(a.npcID, a.mapID, a.mapID and { seenAt = { a.mapID, a.x, a.y } } or nil)
		else ns:ShowMob(a.npcID) end
	end)
	c:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(self.alert and self.alert.text or "", 1, 1, 1, true)
		GameTooltip:AddLine(L["Click: details  -  Right-click: more  -  Drag: move"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	c:SetScript("OnLeave", function() GameTooltip:Hide() end)
	return c
end

-- the rare's marker, if it's still up (its position follows the rare)
local function liveFor(a)
	for _, e in pairs(ns.liveRares or {}) do
		if (a.guid and e.guid == a.guid) or (not a.guid and e.id == a.npcID) then return e end
	end
end

local function refreshCard(c)
	local a = c.alert
	local now = clock()
	local e = liveFor(a)
	if e then a.mapID, a.x, a.y, a.hadMarker = e.m, e.x, e.y, true end
	local unit = unitFor(a.guid)
	local gone = (a.hadMarker and not e) or (unit and UnitIsDead and UnitIsDead(unit))
	if gone and not a.goneAt then a.goneAt = now end
	if (a.goneAt and now - a.goneAt > 5) or now - a.t > (LIFETIME[a.kind] or 60) then
		removeCard(c)
		return
	end
	local where = ns:WhereFromYou(a.mapID, a.x, a.y)
	local state = a.goneAt and (ns.Hex("bad") .. L["gone"] .. "|r") or (e and (ns.Hex("good") .. L["up now"] .. "|r")) or nil
	c.where:SetText((where or "") .. (state and ("  " .. state) or ""))
	c.way:SetShown(a.mapID ~= nil and not a.goneAt)
end

local function showCard(a)
	if not holder then buildHolder() end
	-- the same mob again: refresh its card instead of stacking another
	for _, c in ipairs(cards) do
		if c.alert and c.alert.npcID == a.npcID then
			c.alert = a
			refreshCard(c)
			return c
		end
	end
	local c = table.remove(pool) or makeCard()
	c.alert = a
	local PA = ns.PinArt
	local mark = ns.db.tracked[a.npcID]
	c.icon:SetTexture(mark and (ns.ICON_PATH .. mark) or (a.kind == "soon" and "Interface\\Icons\\INV_Misc_PocketWatch_01")
		or (a.kind == "bags" and "Interface\\Icons\\INV_Misc_Bag_08")
		or (PA and "Interface\\AddOns\\FantasyGlassSpotter\\Media\\Pins\\gem") or (ns.ICON_PATH .. 8))
	c.kind:SetText(a.label or ns.ALERT_KIND_LABEL[a.kind] or "")
	c.name:SetText(a.name or "")
	table.insert(cards, 1, c)
	while #cards > MAX_CARDS do removeCard(cards[#cards]) end
	layout()
	c:Show()
	refreshCard(c)
	return c
end

-- keep distances and "up now" current; clear finished cards
local ticker = CreateFrame("Frame")
local acc = 0
ticker:SetScript("OnUpdate", function(_, elapsed)
	acc = acc + elapsed
	if acc < 0.5 or #cards == 0 then return end
	acc = 0
	local ok, err = pcall(function()
		for i = #cards, 1, -1 do if cards[i] then refreshCard(cards[i]) end end
	end)
	if not ok then ns:LogError("alert cards", err) end
end)

---------------------------------------------------------------------------
-- Alerting
---------------------------------------------------------------------------
local alerted = {}        -- keys already alerted
local canResume
local waiting = {}        -- alerts held back during a fight

local function inInstance()
	if not IsInInstance then return false end
	local inside, kind = IsInInstance()
	return inside and kind ~= "none" and kind ~= nil
end

local function present(a)
	local s = ns.db.settings
	local mark = ns.db.tracked[a.npcID]
	local line = string.format("|T%s%d:0|t %s", ns.ICON_PATH, mark or 8, a.text)
	ns:Print(line)
	if inInstance() then return end      -- in dungeons and battlegrounds: chat only
	if not (ns.FGUIToast and s.fguiToasts and ns.FGUIToast(L["Fantasy Glass Spotter"], line)) then
		showCard(a)
	end
	ns:PlayAlertSound(a.kind)
	if s.flashTaskbar ~= false and FlashClientIcon then pcall(FlashClientIcon) end
	if ns.FireAPI and a.npcID ~= 0 then ns:FireAPI("ALERT", a.npcID, a.kind, a.mapID, a.x, a.y) end
end

-- key: show once per key (e.g. the mob's GUID); opts: { kind, name, mapID, x, y, guid, label }
function ns:Alert(key, npcID, text, opts)
	opts = opts or {}
	if key then
		if alerted[key] then return end
		alerted[key] = true
	end
	local kind = opts.kind or "tracked"
	local s = self.db.settings
	if (kind == "tracked" or kind == "soon") and not s.alert then return end
	local reason = self:AlertSkipReason(npcID, kind, opts.guid)
	if reason then
		self.lastSkipped = { npcID = npcID, kind = kind, reason = reason }
		return
	end
	local info = self:MobInfo(npcID)
	local a = { npcID = npcID, kind = kind, text = text, guid = opts.guid, label = opts.label,
		name = opts.name or (info and info.name) or self:NpcName(npcID) or (L["NPC "] .. npcID),
		mapID = opts.mapID, x = opts.x, y = opts.y, t = clock() }
	if InCombatLockdown and InCombatLockdown() then
		if canResume then waiting[#waiting + 1] = a end
		return
	end
	present(a)
end

-- a sample alert, to see the card and hear the sound
function ns:TestAlert()
	local mapID, x, y = self.PlayerMapPos()
	local a = { npcID = 0, kind = "rare", name = L["Sample rare"], text = L["This is what an alert looks like."],
		mapID = mapID, x = x and math.min(1, x + 0.02), y = y and math.max(0, y - 0.02), t = clock() }
	present(a)
end

-- shown cards (for tests and other add-ons): { { npcID, kind, name }, ... }
function ns:AlertCards()
	local out = {}
	for _, c in ipairs(cards) do if c.alert then out[#out + 1] = c.alert end end
	return out
end

function ns:ClearAlerts()
	for i = #cards, 1, -1 do removeCard(cards[i]) end
	wipe(waiting)
end

local ev = CreateFrame("Frame")
canResume=ns.OptionalEvent(ev,"PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function()
	if #waiting == 0 then return end
	local list = waiting
	waiting = {}
	local now = clock()
	for _, a in ipairs(list) do
		-- still worth it after the fight?
		if now - a.t <= COMBAT_STALE and not ns:AlertSkipReason(a.npcID, a.kind, a.guid) then
			a.t = now
			present(a)
		end
	end
end)

---------------------------------------------------------------------------
-- "Should be up soon": tracked and watched mobs whose measured respawn is nearly due
---------------------------------------------------------------------------
local soonT = 0
local soon = CreateFrame("Frame")
soon:SetScript("OnUpdate", function(_, elapsed)
	soonT = soonT + elapsed
	if soonT < 5 then return end
	soonT = 0
	if not ns.db or not ns.db.settings.alert or not ns.RespawnEstimate or not ns.LastKill then return end
	local ok, err = pcall(function()
		local now = ns.Now()
		local ids = {}
		for id in pairs(ns.db.tracked) do ids[id] = true end
		for id in pairs(ns.db.watchlist) do ids[id] = true end
		for id in pairs(ids) do
			local k = ns:LastKill(id)
			local est = k and ns:RespawnEstimate(id)
			if est then
				local left = est - (now - k.t)
				if left > 0 and left <= SOON_AHEAD then
					local name = ns:NpcName(id) or (L["NPC "] .. id)
					ns:Alert("soon:" .. id .. ":" .. k.t, id, string.format(L["%s should be up in ~%s"], name, ns.FormatDuration(left)),
						{ kind = "soon", mapID = k.m, x = k.x, y = k.y })
				end
			end
		end
	end)
	if not ok then ns:LogError("respawn due", err) end
end)
