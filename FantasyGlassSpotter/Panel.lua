-- Fantasy Glass Spotter: the on-screen panel
-- One small glass panel holding the rare timers (TimerPanel.lua) and gold per hour (GoldRate.lua)
-- as sections, stacked, with one position and one lock. A section shows when it has something to
-- show; the panel hides when neither does.

local ADDON, ns = ...
local L = ns.L

local WIDTH = 280
local GAP = 6
local container
local sections = {}           -- { key, order, frame }

local function savePos()
	local point, _, relPoint, x, y = container:GetPoint(1)
	ns.db.settings.panelPos = { point, relPoint, x, y }
end

local function startMove()
	if container and not ns.db.settings.panelLocked then container:StartMoving() end
end

local function stopMove()
	if not container then return end
	container:StopMovingOrSizing()
	savePos()
end

local function build()
	local T = ns.Theme
	container = CreateFrame("Frame", "FantasyGlassSpotterPanel", UIParent)
	container:SetSize(WIDTH, 40)
	local st = ns.db.settings
	-- the two panels used to have their own places and locks: keep the rare timers' (older) one
	if not st.panelPos and (st.timerPos or st.goldPos) then st.panelPos = st.timerPos or st.goldPos end
	if st.timerLocked or st.goldLocked then st.panelLocked = true end
	st.timerPos, st.goldPos, st.timerLocked, st.goldLocked = nil, nil, nil, nil
	local pos = st.panelPos
	if type(pos) == "table" and pos[1] then
		container:SetPoint(pos[1], UIParent, pos[2], pos[3], pos[4])
	else
		container:SetPoint("RIGHT", UIParent, "RIGHT", -60, 60)
	end
	container:SetFrameStrata("MEDIUM")
	container:SetMovable(true)
	container:EnableMouse(true)
	container:SetClampedToScreen(true)
	container:RegisterForDrag("LeftButton")
	container:SetScript("OnDragStart", startMove)
	container:SetScript("OnDragStop", stopMove)
	T.Glass(container, "window")
	container.lines = {}
	if ns.FGUIRegisterPanel then ns.FGUIRegisterPanel(container, "fgspotter:panel", L["Spotter panel"]) end
	container:Hide()
end

-- a section of the panel: a plain frame the section fills in; drags move the panel
function ns:PanelSection(key, order, name)
	if not container then build() end
	local f = CreateFrame("Frame", name, container)
	f:SetWidth(WIDTH)
	f:SetHeight(20)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", startMove)
	f:SetScript("OnDragStop", stopMove)
	f:Hide()
	sections[#sections + 1] = { key = key, order = order, frame = f }
	table.sort(sections, function(a, b) return a.order < b.order end)
	return f
end

-- stack the shown sections, with a faint line between them
function ns:LayoutPanel()
	if not container then return end
	local T = ns.Theme
	local y, shown = 0, 0
	for _, s in ipairs(sections) do
		local f = s.frame
		if f:IsShown() then
			shown = shown + 1
			if shown > 1 then
				y = y + GAP
				local line = container.lines[shown - 1]
				if not line then
					line = container:CreateTexture(nil, "ARTWORK")
					line:SetHeight(1)
					T.Fill(line, "border", 0.5)
					container.lines[shown - 1] = line
				end
				line:ClearAllPoints()
				line:SetPoint("TOPLEFT", 10, -(y - GAP / 2))
				line:SetPoint("TOPRIGHT", -10, -(y - GAP / 2))
				line:Show()
			end
			f:ClearAllPoints()
			f:SetPoint("TOPLEFT", container, "TOPLEFT", 0, -y)
			f:SetPoint("TOPRIGHT", container, "TOPRIGHT", 0, -y)
			y = y + f:GetHeight()
		end
	end
	for i = math.max(shown, 1), #container.lines do container.lines[i]:Hide() end
	if shown == 0 then
		container:Hide()
		return
	end
	container:SetHeight(y)
	container:Show()
end

-- a small lock icon for a section's header: shows and toggles the panel's lock
function ns:PanelLockButton(parent)
	local T = ns.Theme
	local b = CreateFrame("Button", nil, parent)
	b:SetSize(16, 16)
	b.icon = T.Icon(b, "unlock", 12, "faint")
	b.icon:SetPoint("CENTER")
	function b:Update()
		self.icon:SetTexture(T.UI .. (ns.db.settings.panelLocked and "i_lock" or "i_unlock"))
	end
	b:SetScript("OnClick", function(self) ns:TogglePanelLock(); self:Update() end)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOP")
		GameTooltip:AddLine(ns.db.settings.panelLocked and L["Unlock the panel"] or L["Lock the panel"], 1, 1, 1)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", function() GameTooltip:Hide() end)
	b:Update()
	return b
end

function ns:TogglePanelLock()
	local st = self.db.settings
	st.panelLocked = not st.panelLocked
	self:Print(st.panelLocked and L["Panel locked in place."] or L["Panel unlocked: drag it to move it."])
end
