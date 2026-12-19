-- Fantasy Glass Spotter: right-click menus
-- One glass menu for everything you can do with a mob (or a herb/ore type), the same wherever you
-- right-click it: list rows, map and minimap pins, the rare log, the timer panel, map search results.

local ADDON, ns = ...
local L = ns.L

local menu, catcher
local buttons = {}
local ROW_H = 22

local function close()
	if menu then menu:Hide() end
	if catcher then catcher:Hide() end
end
ns.CloseMenu = close

local function build()
	local T = ns.Theme
	-- a click anywhere outside the menu closes it
	catcher = CreateFrame("Button", nil, UIParent)
	catcher:SetAllPoints(UIParent)
	catcher:SetFrameStrata("FULLSCREEN_DIALOG")
	catcher:RegisterForClicks("AnyUp")
	catcher:SetScript("OnClick", close)
	catcher:Hide()

	menu = CreateFrame("Frame", "FantasyGlassSpotterMenu", UIParent, BackdropTemplateMixin and "BackdropTemplate" or nil)
	menu:SetFrameStrata("FULLSCREEN_DIALOG")
	menu:SetFrameLevel(catcher:GetFrameLevel() + 10)
	menu:SetClampedToScreen(true)
	menu:EnableMouse(true)
	if not (ns.FGUIStyle and ns.FGUIStyle(menu)) then T.Glass(menu, "window") end
	menu.title = T.Text(menu, 13, "title")
	menu.title:SetPoint("TOPLEFT", 10, -8)
	menu.title:SetPoint("RIGHT", -10, 0)
	menu.title:SetJustifyH("LEFT")
	menu.title:SetWordWrap(false)
	menu:Hide()
	-- Escape closes it
	if UISpecialFrames then table.insert(UISpecialFrames, "FantasyGlassSpotterMenu") end
	menu:SetScript("OnHide", function() if catcher then catcher:Hide() end end)
end

local function button(i)
	local T = ns.Theme
	local b = buttons[i]
	if b then return b end
	b = T.Button(menu, "", 180, ROW_H, "ghost")
	b.labelX = 28
	b.label:SetJustifyH("LEFT")
	b.icon = b:CreateTexture(nil, "ARTWORK")
	b.icon:SetSize(14, 14)
	b.icon:SetPoint("LEFT", 8, 0)
	b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
	b:SetScript("OnClick", function(self)
		close()
		if self.fn then
			local ok, err = pcall(self.fn)
			if not ok then ns:LogError("menu: " .. tostring(self:GetText()), err) end
		end
	end)
	buttons[i] = b
	return b
end

-- entries: list of { text, fn, icon, disabled }; anchor: a frame (the menu opens at the cursor)
function ns:OpenMenu(title, entries)
	if not menu then build() end
	close()
	menu.title:SetText(title or "")
	local width = math.max(150, (menu.title:GetStringWidth() or 0) + 24)
	local n = 0
	for _, e in ipairs(entries) do
		if not e.hidden then
			n = n + 1
			local b = button(n)
			b:SetText(e[1])
			b.fn = e[2]
			b.icon:SetTexture(e[3])
			b.icon:SetShown(e[3] ~= nil)
			b:SetEnabled(not e.disabled)
			b:ClearAllPoints()
			b:SetPoint("TOPLEFT", 4, -26 - (n - 1) * ROW_H)
			b:Show()
			width = math.max(width, (b.label:GetStringWidth() or 0) + 44)
		end
	end
	for i = n + 1, #buttons do buttons[i]:Hide() end
	for i = 1, n do buttons[i]:SetWidth(width - 8) end
	menu:SetSize(width, 32 + n * ROW_H)
	local scale = UIParent:GetEffectiveScale()
	local x, y = GetCursorPosition()
	menu:ClearAllPoints()
	menu:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", x / scale - 4, y / scale + 4)
	catcher:Show()
	menu:Show()
	return menu
end

local ICON = {
	track = ns.ICON_PATH .. 8,
	details = "Interface\\Icons\\INV_Misc_Spyglass_03",
	map = "Interface\\Icons\\INV_Misc_Map_01",
	way = "Interface\\Icons\\Ability_Tracking",
	route = "Interface\\Icons\\Ability_Rogue_Sprint",
	watch = "Interface\\Icons\\INV_Misc_Eye_01",
	forget = "Interface\\Icons\\Spell_Holy_DispelMagic",
}
ns.MENU_ICON = ICON

-- everything you can do with a mob; mapID (optional) is the zone it was clicked in
function ns:MobMenu(npcID, mapID, opts)
	opts = opts or {}
	local info = self:MobInfo(npcID)
	local name = (info and info.name) or (L["NPC "] .. npcID)
	local hasSpots = next(self:MapsFor(npcID)) ~= nil
	local tracked = self.db.tracked[npcID] ~= nil
	local watched = self.db.watchlist[npcID] ~= nil
	local rare = info and self:IsRareClass(info.class)
	return self:OpenMenu(name, {
		{ tracked and L["Stop tracking"] or L["Track"], function() self:ToggleTrack(npcID) end, tracked and (self.ICON_PATH .. self.db.tracked[npcID]) or ICON.track },
		{ L["Waypoint to where it was seen"], function()
			local at = opts.seenAt
			self:WaypointAt(at[1], at[2], at[3], name)
		end, ICON.way, hidden = opts.seenAt == nil },
		{ L["Show details"], function() self:ShowMob(npcID) end, ICON.details, hidden = opts.noDetails },
		{ L["Show on map"], function() self:Preview(npcID, mapID) end, ICON.map, disabled = not hasSpots },
		{ L["Waypoint to nearest spawn"], function() self:SetWaypoint(npcID) end, ICON.way, disabled = not hasSpots },
		{ L["Farm route"], function() self:RouteForMob(npcID, mapID) end, ICON.route, disabled = not hasSpots },
		{ watched and L["Unwatch"] or L["Watch rare"], function() self:ToggleWatch(npcID) end, ICON.watch, hidden = not (rare or watched) },
		{ self.IsCamping and self:IsCamping(npcID) and L["Stop camping"] or L["Camp it with my group"], function() self:ToggleCamp(npcID) end, "Interface\\Icons\\INV_Misc_PocketWatch_01", hidden = not rare or not self.ToggleCamp },
		{ L["Forget my data"], function()
			self.db.mobs[npcID] = nil
			self:Print(L["Forgot your recordings of "] .. name)
			self:Notify()
		end, ICON.forget, hidden = self.db.mobs[npcID] == nil },
	})
end

-- everything you can do with a herb, ore or chest type
function ns:NodeMenu(name, mapID)
	local shown = self:NodeShown(name)
	return self:OpenMenu(name, {
		{ shown and L["Hide from maps"] or L["Show on maps"], function() self:SetNodeShown(name, not shown) end, self:NodeIcon(name) },
		{ L["Waypoint to the nearest one"], function()
			local m, x, y = self:NearestNode(name)
			if m then self:WaypointAt(m, x, y, name) else self:Print(L["None in your zone."]) end
		end, ICON.way },
		{ L["Farm route"], function() self:RouteForNode(name, mapID) end, ICON.route },
	})
end
