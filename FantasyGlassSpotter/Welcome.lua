-- Fantasy Glass Spotter: welcome panel, shown once on a player's first login (/fgs welcome to see it again)

local ADDON, ns = ...
local L = ns.L
local win
local chips={}
local sharing
function ns:SharingSummary()
 local s=self.db and self.db.settings or {}
 local function state(flag) return flag==true and "on" or "off" end
 return "Party "..state(s.shareParty).."   /   Guild "..state(s.shareGuild).."   /   Network "..state(s.network).."   /   Receive "..state(s.acceptShared)
end

-- three things to try: a marker, what it is, and where a click takes you
local ROWS = {
	{
		marker = function(f) ns.PinArt.Mob(f, 28, 1, "normal") end,
		title = L["Track a mob"],
		text = L["Search it, click the star: its spawns show on your maps with an alert when it's near."],
		action = function() ns.libraryReturn="Farm";ns:OpenSpotterLibrary() end,
	},
	{
		marker = function(f) ns.PinArt.Mob(f, 28, nil, "rare") end,
		title = L["Catch rares"],
		text = L["Spotted from their markers and your group, with timers for when they're back."],
		action = function() ns:OpenSpawnBook("rares") end,
	},
	{
		marker = function(f) ns.PinArt.Node(f, "Interface\\Icons\\INV_Misc_Flower_02", "herb") end,
		title = L["Gather and farm"],
		text = L["Pick herbs and ore to show, and see your gold per hour."],
		action = function() ns:OpenGatherBook() end,
	},
}

local function close()
	ns.db.welcomed = true
	win:Hide()
end

local function build()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterWelcome", 540, 560, L["Fantasy Glass Spotter"])
	win:SetFrameStrata("DIALOG")

	-- the emblem, the welcome and what Spotter is
	local emblem = win:CreateTexture(nil, "ARTWORK")
	emblem:SetSize(52, 52)
	emblem:SetPoint("TOP", 0, -72)
	emblem:SetTexture(T.UI .. "emblem")
	local title = T.Text(win, 22, "title")
	title:SetPoint("TOP", emblem, "BOTTOM", 0, -12)
	title:SetText(L["Welcome to Spotter"])
	local sub = T.Text(win, 12, "dim")
	sub:SetPoint("TOP", title, "BOTTOM", 0, -6)
	sub:SetText(L["Spawns, rares, herbs and gold per hour, for WoW: Forever"])
	local d1 = T.Divider(win, 508)
	d1:SetPoint("TOP", sub, "BOTTOM", 0, -14)

	local y = -222
	for _, r in ipairs(ROWS) do
		local row = CreateFrame("Button", nil, win)
		row:SetPoint("TOPLEFT", 16, y)
		row:SetPoint("RIGHT", win, "RIGHT", -16, 0)
		row:SetHeight(46)
		T.RowStyle(row)
		local mk = CreateFrame("Frame", nil, row)
		mk:SetSize(28, 28)
		mk:SetPoint("LEFT", 6, 0)
		r.marker(mk)
		local t = T.Text(row, 13, "strong")
		t:SetPoint("TOPLEFT", 46, -6)
		t:SetText(r.title)
		local x = T.Text(row, 11, "dim")
		x:SetPoint("TOPLEFT", t, "BOTTOMLEFT", 0, -3)
		x:SetPoint("RIGHT", row, "RIGHT", -8, 0)
		x:SetJustifyH("LEFT")
		x:SetWordWrap(true)
		x:SetText(r.text)
		-- a row grows with its text (two lines in French and German)
		x:SetWidth(508 - 46 - 8)
		local th = x:GetStringHeight()
		local h = math.max(46, 6 + 16 + 3 + (type(th) == "number" and th or 14) + 8)
		row:SetHeight(h)
		row:SetScript("OnClick", function()
			close()
			r.action()
		end)
		y = y - h - 4
	end
	local d2 = T.Divider(win, 508)
	d2:SetPoint("TOPLEFT", 16, y - 6)

	-- what you'll use it for: sets the options that matter (Settings has the same choice)
	local ask = T.Text(win, 13, "strong")
	ask:SetPoint("TOPLEFT", 16, y - 22)
	ask:SetText(L["What will you use it for?"])
	local prev
	local cw = math.floor((508 - 3 * 8) / 4)
	for _, pr in ipairs(ns.PRESETS) do
		local b = T.Chip(win, pr.label, cw, 28)
		if prev then b:SetPoint("LEFT", prev, "RIGHT", 8, 0) else b:SetPoint("TOPLEFT", 16, y - 46) end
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
		b.presetKey=pr.key
		chips[#chips + 1] = b
		prev = b
	end

	sharing=T.Text(win,11,"dim")
 sharing:SetPoint("TOPLEFT",16,y-97)
 sharing:SetWidth(358)
 sharing:SetJustifyH("LEFT")
 local permissions=T.Button(win,"Review sharing",140,29)
 permissions:SetPoint("TOPRIGHT",-16,y-89)
 permissions:SetScript("OnClick",function()close();ns:ToggleFarmDashboard("Group","Sharing")end)
 local hint = T.Text(win, 11, "faint")
	hint:SetPoint("BOTTOMLEFT", 16, 18)
	hint:SetPoint("RIGHT", -262, 0)
	hint:SetJustifyH("LEFT")
	hint:SetWordWrap(true)
	hint:SetText(L["Open it any time with the minimap button or /fgs. /fgs help lists every command; /fgs welcome shows this again."])
	local go = T.Button(win, L["Get started"], 120, 32, "primary")
	go:SetPoint("BOTTOMRIGHT", -16, 16)
	go:SetScript("OnClick", function() close(); ns:ToggleFarmDashboard(ns:FarmLanding()) end)
 local farm=T.Button(win,L["Farm planner"],103,32)
 farm:SetPoint("RIGHT",go,"LEFT",-8,0)
 farm:SetScript("OnClick",function()close();ns:ToggleFarmDashboard("PlanHome")end)
	-- closing with the x or Escape also counts as seen
	win:SetHeight(math.max(528,-y+194))
	win:Hide()
	T.FitDialog(win)
	win:HookScript("OnHide", function() ns.db.welcomed = true end)
end

function ns:ShowWelcome()
	if not win then build() end
	sharing:SetText(self:SharingSummary())
 for _,b in ipairs(chips) do b:SetSelected(b.presetKey==ns.db.settings.preset) end
	win:Show()
end

-- Defer once if login finishes during combat. Recheck the dismissal
-- flags when combat ends in case the player opened the page manually.
function ns:AfterLoginIntro(show)
 ns.After(4,function()
  if not InCombatLockdown or not InCombatLockdown() then return show() end
  local wait=CreateFrame("Frame")
  if not ns.OptionalEvent(wait,"PLAYER_REGEN_ENABLED") then
   local function retry()
    if InCombatLockdown and InCombatLockdown() then ns.After(2,retry)
    else show() end
   end
   ns.After(2,retry)
   return
  end
  wait:SetScript("OnEvent",function(f)
   f:UnregisterEvent("PLAYER_REGEN_ENABLED")
   f:SetScript("OnEvent",nil)
   show()
  end)
 end)
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	if ns.db and not ns.db.welcomed then
		-- a few seconds after login, once the screen has settled
		ns:AfterLoginIntro(function()
			if not ns.db.welcomed then ns:ShowWelcome() end
		end)
	end
end)
