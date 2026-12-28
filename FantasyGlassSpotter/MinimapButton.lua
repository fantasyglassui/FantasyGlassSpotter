-- Fantasy Glass Spotter: minimap button (drag to move around the minimap)

local ADDON, ns = ...
local L = ns.L
local btn

local function position()
	local angle = math.rad(ns.db.settings.buttonAngle or 200)
	local r = (Minimap:GetWidth() / 2) + 10
	btn:ClearAllPoints()
	btn:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * r, math.sin(angle) * r)
end

local function onDragUpdate()
	local mx, my = Minimap:GetCenter()
	local scale = Minimap:GetEffectiveScale()
	local cx, cy = GetCursorPosition()
	cx, cy = cx / scale, cy / scale
	ns.db.settings.buttonAngle = math.deg(math.atan2(cy - my, cx - mx))
	position()
end

local function create()
	btn = CreateFrame("Button", "FantasyGlassSpotterMinimapButton", Minimap)
	btn:SetSize(31, 31)
	btn:SetFrameStrata("MEDIUM")
	btn:SetFrameLevel(8)
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	btn:RegisterForDrag("LeftButton")
	btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	bg:SetSize(20, 20)
	bg:SetPoint("TOPLEFT", 7, -5)
	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetTexture(ns.MINIMAP_ICON)
	icon:SetSize(20, 20)
	icon:SetPoint("TOPLEFT", 7, -6)
	btn.icon = icon
	local border = btn:CreateTexture(nil, "OVERLAY")
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT")

	btn:SetScript("OnClick", function(_, button)
		if button == "RightButton" then
			ns.db.settings.record = not ns.db.settings.record
			ns:Print(L["Recording "] .. (ns.db.settings.record and L["on"] or L["off"]))
			ns:Notify()
		else
			ns:ToggleFarmDashboard()
		end
	end)
	btn:SetScript("OnDragStart", function(self) self:SetScript("OnUpdate", onDragUpdate) end)
	btn:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
	btn:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT")
		GameTooltip:AddLine(L["Fantasy Glass Spotter"])
		local tracked = 0
		for _ in pairs(ns.db.tracked) do tracked = tracked + 1 end
		GameTooltip:AddLine(tracked .. L[" tracked mob"] .. (tracked == 1 and "" or "s"), 1, 1, 1)
		GameTooltip:AddLine(ns.db.settings.record and ns.Hex("good") .. L["Recording|r"] or ns.Hex("bad") .. L["Not recording|r"])
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["Left-click: open window"], 0.4, 0.8, 1)
		GameTooltip:AddLine(L["Right-click: turn recording on/off"], 0.4, 0.8, 1)
		GameTooltip:AddLine(L["Drag: move button"], 0.4, 0.8, 1)
		GameTooltip:Show()
	end)
	btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
	position()
end

function ns:UpdateMinimapButton()
	if not self.db then return end
	if self.db.settings.minimapButton then
		if not btn then create() end
		btn:Show()
		btn.icon:SetDesaturated(not self.db.settings.record)
	elseif btn then
		btn:Hide()
	end
end

ns:OnChange(function() ns:UpdateMinimapButton() end)

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function() ns:UpdateMinimapButton() end)
