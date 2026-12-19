-- Fantasy Glass Spotter: "What do you use Spotter for?"
-- One choice sets the options that matter for it, so most players never need the Advanced settings.
-- Asked once in the welcome panel; changeable any time at the top of Settings.

local ADDON, ns = ...
local L = ns.L

-- Presets never switch herbs or ore on: drawing every node type at once is heavy, so you pick the
-- ones you want in the Gathering tab.
local function showGathering(st)
	st.nodeWorldmap, st.nodeMinimap = true, true
end

ns.PRESETS = {
	{ key = "rares", label = L["Rares"], tip = L["Rare alerts for every rare, live pins, the rare timers on screen. Gathering and gold per hour off."],
		apply = function(st)
			st.vignettes, st.livePins, st.timerPanel, st.groupRareAlerts, st.alert = true, true, true, true, true
			st.rareAlerts = "all"
			st.goldPanel, st.autoScan = false, false
		end },
	{ key = "gathering", label = L["Gathering"], tip = L["Herbs and ore you pick in the Gathering tab on both maps, picked nodes hidden, gold per hour on screen. Rare alerts only for your watchlist."],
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
	{ key = "all", label = L["Everything"], tip = L["Rares, gathering, gold per hour and farming routes, all on. Herbs and ore show once you pick them in the Gathering tab."],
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
