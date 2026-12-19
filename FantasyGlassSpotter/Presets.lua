-- Fantasy Glass Spotter: "What do you use Spotter for?"
-- One choice sets the options that matter for it, so most players never need the Advanced settings.
-- Asked once in the welcome panel; changeable any time at the top of Settings.

local ADDON, ns = ...
local L = ns.L

local HERBALISM, MINING = 182, 186

-- which gathering professions you have (both when the game won't say)
local function gatherers()
	local herb, ore = false, false
	if GetProfessions and GetProfessionInfo then
		local ok, a, b = pcall(GetProfessions)
		if ok then
			for _, i in ipairs({ a, b }) do
				local r = { pcall(GetProfessionInfo, i) }
				if r[1] and r[8] == HERBALISM then herb = true end
				if r[1] and r[8] == MINING then ore = true end
			end
			if herb or ore then return herb, ore end
		end
	end
	return true, true
end

local function showGathering(st)
	local herb, ore = gatherers()
	wipe(st.nodes)
	if herb then ns:ShowNodeKind("herb") end
	if ore then ns:ShowNodeKind("ore") end
	st.nodeWorldmap, st.nodeMinimap = true, true
end

ns.PRESETS = {
	{ key = "rares", label = L["Rares"], tip = L["Rare alerts for every rare, live pins, the rare timers on screen. Gathering and gold per hour off."],
		apply = function(st)
			st.vignettes, st.livePins, st.timerPanel, st.groupRareAlerts, st.alert = true, true, true, true, true
			st.rareAlerts = "all"
			st.goldPanel, st.autoScan = false, false
			wipe(st.nodes)
		end },
	{ key = "gathering", label = L["Gathering"], tip = L["Your herbs and ore on both maps, picked nodes hidden, gold per hour on screen. Rare alerts only for your watchlist."],
		apply = function(st)
			showGathering(st)
			st.goldPanel, st.routeAutoAdvance = true, true
			st.timerPanel = false
			st.rareAlerts = "watchlist"
		end },
	{ key = "farming", label = L["Farming"], tip = L["Gold per hour with Auction House prices, farming routes that move on by themselves, the rare timers on screen."],
		apply = function(st)
			st.goldPanel, st.autoScan, st.routeAutoAdvance, st.timerPanel = true, true, true, true
			st.rareAlerts = "watchlist"
			st.showAll = false
		end },
	{ key = "all", label = L["Everything"], tip = L["Rares, your herbs and ore, gold per hour and farming routes, all on."],
		apply = function(st)
			st.vignettes, st.livePins, st.timerPanel, st.groupRareAlerts, st.alert = true, true, true, true, true
			st.rareAlerts = "all"
			showGathering(st)
			st.goldPanel, st.autoScan, st.routeAutoAdvance = true, true, true
		end },
}

function ns:ApplyPreset(key)
	for _, p in ipairs(self.PRESETS) do
		if p.key == key then
			p.apply(self.db.settings)
			self.db.settings.preset = key
			if self.UpdateTimerPanel then self:UpdateTimerPanel() end
			if self.UpdateGoldPanel then self:UpdateGoldPanel() end
			self:Notify()
			self:Print(string.format(L["Set up for %s. Fine-tune anything in Settings."], p.label))
			return true
		end
	end
	return false
end
