-- Fantasy Glass Spotter: "What's new" after an update

local ADDON, ns = ...
local L = ns.L

-- newest first; each version lists { title, text, icon }
ns.CHANGES = {
 {
  version = "4.3.1",
  { L["Community data v44"], L["The WoW Forever Community Data Pack v44 adds 120 creatures, hundreds of drop and skinning rates, more herb and ore spots, and Devilsaur Leather from Ironhide Devilsaurs."], "Interface\\Icons\\INV_Misc_Herb_09" },
 },
 {
  version = "4.3.0",
  { "Organize favorites", "Rename and reorder farms with /fgs favorites. Open /fgs notifications to choose reminders and review missed notices.", "Interface\\Icons\\INV_Misc_Spyglass_03" },
  { "Practice a run", "Try /fgs tutorial to set a goal, see a real route and learn how to finish a session. Hover over controls for help.", "Interface\\Icons\\INV_Misc_Bag_10" },
  { "Review your farm", "Stop the session to review loot. In Picks, compare Trends for your account and character or check Evidence for a material.", "Interface\\Icons\\INV_Misc_Note_01" },
  { L["Skinning is recorded"], L["Spotter now counts what you skin, and your website code shares it. Skinning players send fills gaps in the community data, such as Devilsaur Leather, and drops players send count again."], "Interface\\Icons\\INV_Misc_LeatherScrap_02" },
 },
 {
  version = "4.2",
  { "Ready stops", "Use the Route tab in Picks to find an available gathering stop. Recently picked nodes are skipped while cooling.", "Interface\\Icons\\INV_Misc_Spyglass_03" },
  { "Map density", "Show a density overlay for your active gathering route. Brighter areas contain more stops.", "Interface\\Icons\\INV_Misc_Bag_10" },
  { "OpenMap", "Frame the route on the map. Return to the Route tab to turn off the overlay.", "Interface\\Icons\\INV_Misc_Note_01" },
 },
 {
  version = "4.1",
  { "Find a farm", "Open Picks from Plan to find local gathering opportunities and compare them with your own recorded farms.", "Interface\\Icons\\INV_Misc_Spyglass_03" },
  { "Compare returns", "Rank comparable runs by estimated net value per hour. Check sample time and missing prices before deciding.", "Interface\\Icons\\INV_Misc_Bag_10" },
  { "Plan a run", "Select a material to prepare a draft. Review the source before starting a session.", "Interface\\Icons\\INV_Misc_Note_01" },
  { "English creature names", "89 community creature names now use the English Forever labels on enUS and enGB clients.", "Interface\\Icons\\INV_Misc_Spyglass_03" },
  { "Sharing at a glance", "Open /fgs welcome to review your party, guild and network settings. You can edit each choice in Group.", "Interface\\Icons\\INV_Misc_Bag_10" },
  { "Check your build", "Compare both folders with /fgs check. The farming item resolver now accepts a pasted item link.", "Interface\\Icons\\INV_Misc_Note_01" },
 },
 {
  version = "4.0.2",
  { L["Community data v41"], L["Fresher drop rates and spawn points from the WoW Forever Community Data Pack v41, with Arthas' Tears and Gromsblood spots added."], "Interface\\Icons\\INV_Misc_Herb_09" },
 },
 {
  version = "4.0.1",
  { L["Quieter catch-up"], L["If a player logs off while you answer their catch-up, Spotter stops at once. No more \"No player named\" lines in chat."], "Interface\\Icons\\INV_Letter_15" },
 },
 {
  version = "4.0.0",
  { "Plan a farm", "Choose targets in Plan, compare sources and build a route. Browse opens the farming library, rare spawns and gathering nodes.", "Interface\\Icons\\INV_Misc_Spyglass_03" },
  { "Follow a run", "Use Farm for directions and live loot. Open Review to see what dropped, what it earned and which prices are missing.", "Interface\\Icons\\INV_Misc_Bag_10" },
  { "Make it yours", "Set up profiles and check performance in Settings. Open Group to review sharing permissions before you farm together.", "Interface\\Icons\\INV_Misc_Note_01" },
 },
 {
  version = "3.2.0",
  { L["Farming coach"], L["Plan up to five materials with /fgs coach. Check live rates with /fgs coach pace."], "Interface\\Icons\\INV_Misc_Bag_10" },
  { L["Compare farms"], L["Choose Split in Compare to see when two farms beat one. Remind sets a one-time alert."], "Interface\\Icons\\INV_Misc_Spyglass_03" },
  { L["Stay or switch"], L["Compare routes with /fgs coach decide. AFK and death flags filter timing samples. Review or change them in /fgs coach samples."], "Interface\\Icons\\INV_Misc_Note_01" },
 },
	{
		version = "3.0.0",
		{ L["Farming"], L["Open /fgs farmui to compare drops, plan a route and track loot."], "Interface\\Icons\\INV_Misc_Bag_10" },
		{ L["Field favorites"], L["Save a source per character. Use Field to revisit it or check the installed observations."], "Interface\\Icons\\INV_Misc_Spyglass_03" },
		{ L["Progress"], L["Set an item goal and resume a saved route after a reload."], "Interface\\Icons\\INV_Misc_Note_01" },
	},
	{
		version = "2.3.0",
		{ L["Catch up when you log in"], L["One Spotter player who is online sends you what the network has learned: spots, respawn times, drops and more."], "Interface\\Icons\\INV_Misc_Note_01" },
		{ L["Herbs and ore you find are kept"], L["Gather where the database has nothing and the spot goes on your maps, and other players' too."], "Interface\\Icons\\INV_Misc_Flower_02" },
		{ L["Send your data on the website"], L["Contribute data now opens spotter.fantasyglassui.com/#send: paste your code, no GitHub account needed."], "Interface\\Icons\\INV_Letter_15" },
	},
	{
		version = "2.2.1",
		{ L["Fixes and polish"], L["Worth per kill counts skinning again, Is it up? stops guessing Dead, and long German and French text fits everywhere."], "Interface\\Icons\\Ability_Repair" },
		{ L["The world map on the website"], L["Spawns, herbs, ore and rares are drawn on the real world map at spotter.fantasyglassui.com, with a page for the whole world."], "Interface\\Icons\\INV_Misc_Map_01" },
	},
	{
		version = "2.2.0",
		{ L["The Frosted HUD layout"], L["A new main window: line-icon sidebar, rounded buttons and filters, rows with markers and a second line, and details with a map, respawn tiles and drops."], "Interface\\Icons\\INV_Misc_Gem_Pearl_04" },
		{ L["A Rares page"], L["Live and timed rares with their status, the rare that's up now on top with a Waypoint button, the rare log and your watchlist."], "Interface\\Icons\\INV_Misc_PocketWatch_01" },
		{ L["Your own look, or your theme"], L["With Fantasy Glass UI installed Spotter keeps its Frosted HUD look; Settings > Advanced takes your theme's colours and fonts instead."], "Interface\\Icons\\INV_Misc_Gear_01" },
	},
	{
		version = "2.1.0",
		{ L["A frosted look"], L["Navy glass, Cinzel titles and every number in a monospaced font, so columns line up."], "Interface\\Icons\\INV_Misc_Gem_Pearl_04" },
		{ L["Smarter gathering"], L["Nodes learn how long they take to come back, picks are shared, herbs, ore and chests have their own shapes, and My skill hides what you can't gather yet."], "Interface\\Icons\\INV_Misc_Flower_02" },
		{ L["Routes you can keep"], L["Edit stops on the world map, save loops by name and share them as a code. Click any map marker for a waypoint. /fgs route"], "Interface\\Icons\\INV_Misc_Map_01" },
		{ L["More from gold per hour"], L["Price trends, the best dropper for an item, vendor trash, a pause when bags are full, a summary when you stop and CSV export."], "Interface\\Icons\\INV_Misc_Coin_02" },
		{ L["Rares, nameplates and tooltips"], L["When a rare is usually up, camping it with your group, marks over nameplates, and Spotter lines in mob and item tooltips."], "Interface\\Icons\\INV_Misc_PocketWatch_01" },
		{ L["Lighter, and per character"], L["No scanning in dungeons, battlegrounds and cities. /fgs perf, /fgs health, and settings for one character (/fgs char)."], "Interface\\Icons\\Ability_Repair" },
		{ L["French interface"], L["Fantasy Glass Spotter now speaks French on French clients. Every mob, drop and herb is also on the Spotter website."], "Interface\\Icons\\INV_Misc_Book_09" },
	},
	{
		version = "2.0.0",
		{ L["Glass map markers"], L["Every pin redrawn in the Fantasy Glass style: crowns on elites, sparkles on rares, herbs and ore in their colours."], "Interface\\Icons\\INV_Misc_Gem_Pearl_04" },
		{ L["Picked nodes disappear"], L["Herbs, veins and chests you gather vanish from your maps until they're likely back, and routes skip them."], "Interface\\Icons\\INV_Misc_Flower_02" },
		{ L["Better alerts"], L["Alerts are cards with how far and which way, a Waypoint button and their own sound for each kind. No alerts for tagged, dead or grey rares, none mid-fight, and a heads-up before a respawn is due."], "Interface\\Icons\\INV_Misc_PocketWatch_01" },
		{ L["Best places to farm"], L["The new Farm tab ranks mobs at your level by gold per hour, or shows where to farm an item. /fgs best"], "Interface\\Icons\\INV_Misc_Coin_02" },
		{ L["Gold per hour by route"], L["Sessions remember the farming route you ran, so you can compare routes. /fgs gold routes"], "Interface\\Icons\\INV_Misc_Map_01" },
		{ L["One panel, fewer settings"], L["Rare timers and gold per hour share one panel. Pick what you use Spotter for and the rest is set for you; everything else is under Advanced."], "Interface\\Icons\\INV_Misc_Gear_01" },
		{ L["Lighter"], L["The minimap redraws only when something changes, and old saved data is tidied away after each login."], "Interface\\Icons\\Ability_Repair" },
	},
	{
		version = "1.2.0",
		{ L["Gold per hour"], L["Scan the Auction House once and Spotter values what you gather and skin at market prices: gold per hour in a small panel, which items earn most, and past sessions. /fgs gold"], "Interface\\Icons\\INV_Misc_Coin_01" },
		{ L["Market prices"], L["Prices show next to every drop, with what one kill of a mob is worth on average. /fgs price <item>"], "Interface\\Icons\\INV_Misc_Bag_10" },
		{ L["Skinning chances"], L["What skinning a mob gives and how often, from what players skinned."], "Interface\\Icons\\INV_Misc_LeatherScrap_02" },
	},
	{
		version = "1.1.0",
		{ L["A new look"], L["Glass panels in the style of Fantasy Glass UI. With Fantasy Glass UI installed, Spotter follows your theme and fonts and joins its Tools tab, info bar and notices."], "Interface\\Icons\\INV_Misc_Gem_Pearl_04" },
		{ L["Key bindings"], L["Open the window, track or watch your target, set a waypoint, step through a farming route and more. Options > Key Bindings > AddOns."], "Interface\\Icons\\INV_Misc_Key_03" },
		{ L["Map search, out of the way"], L["The world map's search is a small button now. Click it to search, drag it anywhere on the map."], "Interface\\Icons\\INV_Misc_Spyglass_03" },
		{ L["Data from WoW: Forever"], L["840 more creatures, thousands more spots and drop chances from what players looted on Forever (WoW Forever Community Data Pack by WowAddons)."], "Interface\\Icons\\INV_Misc_Bag_10" },
		{ L["Learns from play"], L["Spots sharpen as you get closer, patrols you walk beside are recorded, and database spots that are always empty fade. All of it is shared and can go into the next release."], "Interface\\Icons\\INV_Misc_Book_11" },
		{ L["The Spotter network"], L["Rares and new spawn spots are shared with everyone running Fantasy Glass Spotter, so everyone's maps keep improving. Turn it off in Settings > Sharing."], "Interface\\Icons\\Spell_Holy_PrayerOfSpirit" },
		{ L["Easier to use"], L["A track pin on every row, right-click menus everywhere, one search for mobs, items, herbs and zones, clearer details and a compact window."], "Interface\\Icons\\INV_Misc_Spyglass_03" },
		{ L["Works with other add-ons"], L["Spots from Questie and AetherGuide fill gaps on your maps, and other add-ons can read Spotter's spots."], "Interface\\Icons\\INV_Misc_Gear_08" },
		{ L["German interface"], L["Fantasy Glass Spotter now speaks German on German clients. More languages can follow."], "Interface\\Icons\\INV_Misc_Book_09" },
		{ L["Contribute data"], L["Your recordings can fill the database's gaps for everyone: Settings > Contribute data. Nothing is sent unless you paste the code yourself."], "Interface\\Icons\\INV_Misc_Note_01" },
		{ L["Report a problem"], L["A copyable report and a link to the bug form, in Settings or with /fgs bug."], "Interface\\Icons\\INV_Misc_QuestionMark" },
		{ L["Fixed"], L["The \"blocked from an action\" popup some players saw is gone."], "Interface\\Icons\\Ability_Repair" },
	},
}

local win

local function seen()
	ns.db.seenVersion = ns.version
end

local function build(entry)
	local T = ns.Theme
	local h = 132 + #entry * 64
	win = T.Window("FantasyGlassSpotterWhatsNew", 520, h, L["What's new"])
	win:SetFrameStrata("DIALOG")

	local intro = T.Text(win, 12, "dim")
	intro:SetPoint("TOPLEFT", 16, -60)
	intro:SetText(string.format(L["Fantasy Glass Spotter %s"], entry.version))

	local y = -84
	for _, item in ipairs(entry) do
		local c = CreateFrame("Frame", nil, win)
		c:SetPoint("TOPLEFT", 14, y)
		c:SetPoint("RIGHT", win, "RIGHT", -14, 0)
		c:SetHeight(58)
		T.Glass(c, "panel")
		local icon = c:CreateTexture(nil, "ARTWORK")
		icon:SetSize(30, 30)
		icon:SetPoint("LEFT", 12, 0)
		icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		icon:SetTexture(item[3])
		local title = T.Text(c, 14, "strong")
		title:SetPoint("TOPLEFT", 54, -8)
		title:SetText(item[1])
		local text = T.Text(c, 11)
		text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
		text:SetPoint("RIGHT", c, "RIGHT", -12, 0)
		text:SetJustifyH("LEFT")
		text:SetWordWrap(true)
		text:SetText(item[2])
		-- each card fits its text (three lines in French and German)
		text:SetWidth(520 - 28 - 54 - 12)
		local th = text:GetStringHeight()
		local ch = math.max(58, 8 + 17 + 3 + (type(th) == "number" and th or 14) + 10)
		c:SetHeight(ch)
		y = y - ch - 6
	end
	win:SetHeight(-y + 56)

	local hint = T.Text(win, 11, "muted")
	hint:SetPoint("BOTTOMLEFT", 16, 20)
	hint:SetWidth(240);hint:SetJustifyH("LEFT");hint:SetWordWrap(true)
	hint:SetText(L["/fgs news shows this again."])
	local verify=T.Button(win,"Verify build",125,26)
	verify:SetPoint("BOTTOMRIGHT",-122,12)
	verify:SetScript("OnClick",function()win:Hide();ns:ToggleFarmDashboard("Settings","Install")end)
	local ok = T.Button(win, L["Got it"], 100, 26, "primary")
	ok:SetPoint("BOTTOMRIGHT", -14, 12)
	ok:SetScript("OnClick", function() win:Hide() end)
	win:Hide()
	T.FitDialog(win)
	win:HookScript("OnHide", seen)
end

function ns:ShowWhatsNew()
	local entry = ns.CHANGES[1]
	if not entry then return end
	if not win then build(entry) end
	win:Show()
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function()
	local db = ns.db
	if not db then return end
	local current = ns.CHANGES[1] and ns.CHANGES[1].version
	-- someone who used an earlier version (they have data) gets "What's new" instead of the welcome
	local upgrader = not db.welcomed and not ns.justMigrated and (next(db.mobs) ~= nil or next(db.tracked) ~= nil)
	if upgrader then db.welcomed = true end
	if not db.welcomed then
		db.seenVersion = ns.version -- a new player sees the welcome, not a list of changes
		return
	end
	if current and db.seenVersion ~= ns.version and ns.version == current then
		ns:AfterLoginIntro(function()
			if ns.db.seenVersion~=ns.version then ns:ShowWhatsNew() end
		end)
	elseif db.seenVersion ~= ns.version then
		seen() -- no notes for this version: nothing to show
	end
end)
