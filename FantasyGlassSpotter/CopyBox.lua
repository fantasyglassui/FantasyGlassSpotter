-- Fantasy Glass Spotter: a window that shows text to copy (an export, a share code)
-- The text is selected when the window opens; press Ctrl+C (Cmd+C on a Mac). Edits don't stick.
-- With an onPaste function it takes text instead (an import): paste, then click the button.

local ADDON, ns = ...
local L = ns.L

local win, box, hint, action
local current, onPaste

local function selectAll()
	box:SetFocus()
	box:HighlightText()
end

local function build()
	local T = ns.Theme
	win = T.Window("FantasyGlassSpotterCopyFrame", 520, 372, "")
	win:SetFrameStrata("DIALOG")
	hint = T.Text(win, 12)
	hint:SetPoint("TOPLEFT", 16, -58)
	hint:SetPoint("RIGHT", -16, 0)
	hint:SetJustifyH("LEFT")
	local frame = CreateFrame("Frame", nil, win)
	frame:SetPoint("TOPLEFT", 14, -96)
	frame:SetPoint("BOTTOMRIGHT", -14, 48)
	T.Glass(frame, "inset")
	local sf = CreateFrame("ScrollFrame", nil, frame)
	sf:SetPoint("TOPLEFT", 8, -8)
	sf:SetPoint("BOTTOMRIGHT", -8, 8)
	box = CreateFrame("EditBox", nil, sf)
	box:SetMultiLine(true)
	box:SetAutoFocus(false)
	box:SetFont(T.FONT_NUM or T.FONT, 11, "")
	box:SetTextColor(T.TEXT[1], T.TEXT[2], T.TEXT[3])
	box:SetWidth(520 - 28 - 16)
	box:SetHeight(200)
	sf:SetScrollChild(box)
	sf:EnableMouseWheel(true)
	sf:SetScript("OnMouseWheel", function(self, d)
		local range = self.GetVerticalScrollRange and self:GetVerticalScrollRange() or 0
		self:SetVerticalScroll(math.max(0, math.min(range, self:GetVerticalScroll() - d * 40)))
	end)
	sf:SetScript("OnMouseDown", selectAll)
	box:SetScript("OnTextChanged", function(self, user)
		if user and not onPaste then self:SetText(current or ""); selectAll() end
	end)
	box:SetScript("OnEscapePressed", function() win:Hide() end)
	action = T.Button(win, L["Select all"], 140, 24, "primary")
	action:SetPoint("BOTTOMLEFT", 14, 12)
	action:SetScript("OnClick", function()
		if onPaste then
			local ok = onPaste(box:GetText() or "")
			if ok then win:Hide() end
		else
			selectAll()
		end
	end)
end

-- show text to copy
function ns:ShowCopyText(title, text, hintText)
	if not win then build() end
	current, onPaste = text, nil
	win.title:SetText(title)
	hint:SetText(hintText or L["Press Ctrl+C (Cmd+C on a Mac) to copy it."])
	action:SetText(L["Select all"])
	box:SetText(text)
	win:Show()
	selectAll()
end

-- ask for text to paste; fn(text) returns true when it was taken
function ns:AskPaste(title, hintText, fn, caption)
	if not win then build() end
	current, onPaste = "", fn
	win.title:SetText(title)
	hint:SetText(hintText)
	action:SetText(caption or L["Import"])
	box:SetText("")
	win:Show()
	box:SetFocus()
end
