-- Fantasy Glass Spotter: welcome panel, shown once on a player's first login (/fgs welcome to see it again)

local ADDON, ns = ...
local L = ns.L
local win

local CARDS = {
	{
		icon = function() return ns.ICON_PATH .. 8 end,
		title = L["Track a mob"],
		text = L["Search any mob, then click the pin at the end of its row: pins on your maps, an alert when it's near, and an arrow on your minimap."],
		button = L["Search mobs"],
		action = function() ns:ToggleWindow("search") end,
	},
	{
		icon = function() return ns.ICON_PATH .. 1 end,
		title = L["Catch rares"],
		text = L["Rares are spotted from their minimap markers, with live pins, alerts and a log of every rare you've seen."],
		button = L["Rare log"],
		action = function() ns:ToggleRareLog() end,
	},
	{
		icon = function() return "Interface\\Icons\\INV_Misc_Flower_02" end,
		title = L["Herbs, ore and chests"],
		text = L["Show any herb, ore vein or treasure chest on your world map and minimap."],
		button = L["Gathering"],
		action = function() ns:ToggleWindow("gathering") end,
	},
	{
		icon = function() return ns.LOGO end,
		title = L["Farm a route"],
		text = L["Pick a mob or a herb and get a short loop through its spawns, with a waypoint that moves on as you go."],
		button = L["This zone"],
		action = function() ns:ToggleWindow("nearby") end,
	},
}

local function close()
	ns.db.welcomed = true
	win:Hide()
end

local function build()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterWelcome", 540, 524, L["Welcome to Fantasy Glass Spotter"])
	win:SetFrameStrata("DIALOG")

	local intro = T.Text(win, 12)
	intro:SetPoint("TOPLEFT", 16, -48)
	intro:SetPoint("RIGHT", -16, 0)
	intro:SetJustifyH("LEFT")
	intro:SetText(L["Mob spawns, rares, patrol routes, herbs and ore on your maps. Here are four things to try:"])

	local y = -76
	for _, card in ipairs(CARDS) do
		local c = CreateFrame("Frame", nil, win)
		c:SetPoint("TOPLEFT", 14, y)
		c:SetPoint("RIGHT", win, "RIGHT", -14, 0)
		c:SetHeight(72)
		T.Glass(c, "panel")
		local icon = c:CreateTexture(nil, "ARTWORK")
		icon:SetSize(36, 36)
		icon:SetPoint("LEFT", 12, 0)
		icon:SetTexture(card.icon())
		local title = T.Text(c, 15, "title")
		title:SetPoint("TOPLEFT", 60, -10)
		title:SetText(card.title)
		local text = T.Text(c, 11)
		text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
		text:SetPoint("RIGHT", c, "RIGHT", -130, 0)
		text:SetJustifyH("LEFT")
		text:SetText(card.text)
		local b = T.Button(c, card.button, 108, 26)
		b:SetPoint("RIGHT", -12, 0)
		b:SetScript("OnClick", function()
			close()
			card.action()
		end)
		y = y - 80
	end

	-- what you'll use it for: sets the options that matter (Settings has the same choice)
	local ask = T.Text(win, 13, "title")
	ask:SetPoint("TOPLEFT", 16, y - 4)
	ask:SetText(L["What will you use it for?"])
	local chips, prev = {}, nil
	for _, pr in ipairs(ns.PRESETS) do
		local b = T.Chip(win, pr.label, 100, 24)
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 6, 0) else b:SetPoint("TOPLEFT", 16, y - 26) end
		b:SetScript("OnClick", function()
			ns:ApplyPreset(pr.key)
			for _, c in ipairs(chips) do c:SetSelected(c == b) end
		end)
		b:HookScript("OnEnter", function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:AddLine(pr.tip, 1, 1, 1, true)
			GameTooltip:Show()
		end)
		b:HookScript("OnLeave", function() GameTooltip:Hide() end)
		chips[#chips + 1] = b
		prev = b
	end

	local hint = T.Text(win, 11, "muted")
	hint:SetPoint("BOTTOMLEFT", 16, 18)
	hint:SetPoint("RIGHT", -150, 0)
	hint:SetJustifyH("LEFT")
	hint:SetText(L["Open it any time with the minimap button or /fgs. /fgs help lists every command; /fgs welcome shows this again."])
	local go = T.Button(win, L["Get started"], 120, 28, "primary")
	go:SetPoint("BOTTOMRIGHT", -14, 12)
	go:SetScript("OnClick", close)
	-- closing with the x or Escape also counts as seen
	win:HookScript("OnHide", function() ns.db.welcomed = true end)
	win:Hide()
end

function ns:ShowWelcome()
	if not win then build() end
	win:Show()
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	if ns.db and not ns.db.welcomed then
		-- a few seconds after login, once the screen has settled
		C_Timer.After(4, function()
			if not ns.db.welcomed and not InCombatLockdown() then ns:ShowWelcome() end
		end)
	end
end)
