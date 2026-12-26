Fantasy Glass Spotter 3.2
Open /fgs farmui for the farming window and /fgs coach for the farming coach.

Fantasy Glass Spotter - mob spawns, rares and patrols for WoW: Forever
======================================================================

INSTALL: copy BOTH folders, FantasyGlassSpotter and FantasyGlassSpotter_Data, into
  ...\_forever_\Interface\AddOns\
FantasyGlassSpotter_Data holds the database and loads by itself when it's first needed.

Open the window with the minimap button (skull), /fgs (or /spotter),
or a key you bind under Options > Keybindings > AddOns > Fantasy Glass Spotter.
Type /fgs help for all commands.

Window
------
- Tracked: mobs you're tracking.
- This Zone: every known mob in your current zone, by level.
- Zones: browse any zone, then its mobs.
- Search: Mobs mode finds any mob by name or NPC ID. Items mode finds an item
  and lists every mob that drops it ("Map all" puts them all on the world map).
- Settings: recording, database, sharing, pins, routes, alerts, scale and more.
Filter chips under the list: Rares, Elites, My level, No friendly.
Drag the bottom-right corner to resize the window.

Click a mob for details: spawn counts, respawn timer, what it drops, and a small
zone map with its spawn points (faded = killed recently, not back yet) and patrol
routes. Shift-click tracks it, right-click sets a waypoint.

World map
---------
Pins for tracked mobs, patrol routes as lines, and a search bar in the corner
(mobs and items). With OpenMap installed, all of this follows OpenMap's seamless
map, and OpenMap's menu gets Fantasy Glass Spotter switches.

Minimap
-------
Pins for nearby tracked spawns, and an arrow on the rim pointing to the nearest
one when none is in view.

Rares
-----
- Rares are spotted from the game's rare markers on your minimap (exact
  position), from nameplates, and from your group (if they run this addon too).
- Live pins: while a rare's marker is up, the world map shows where it is right
  now (pulsing ring, name label) and the minimap rings it.
- Rare alerts: All rares, Watchlist only, or Off (Settings, or
  /fgs rarealerts all|watchlist|off). Add rares to the watchlist with the
  "Watch rare" button or /fgs watch <name>. A cooldown (default 10 min,
  /fgs cooldown <min>) stops the same rare alerting over and over.
- Rare log (sidebar button or /fgs rares): every rare seen, where, when and how,
  filter by zone or watchlist; click to show on the map, right-click for a
  waypoint, shift-click to watch.

Rare timer panel
----------------
A small glass panel (drag to move, "lock" to pin it) lists your tracked and
watched mobs plus any rare whose marker is up: "Up now", "Back in ~3m",
"Should be up", "Seen 4m ago". Click a row for details, right-click for a
waypoint. Toggle in Settings or with /fgs timers.

Gathering (herbs, ore, treasure chests)
---------------------------------------
Gathering tab: 28 herbs, 21 ore veins and treasure chests (about 25,000 node
positions). Click a type to show it on the world map and minimap; the buttons
at the top show all herbs, all ore, all chests or none. Each type shows the
skill it needs and how many are in your zone. /fgs gather herbs|ore|chests|none.
Positions are Classic ones converted to Forever maps: new or moved nodes in
Forever won't be there.

Farming routes
--------------
"Farm route" (a mob's details), "Route" (an item's droppers in Search > Items),
shift-click (a node type in Gathering), or /fgs route <name>: plans a short loop
through the spawn points in one zone, draws it on the map in blue, and sets a
waypoint on the first stop. When you reach a stop the waypoint moves to the next
(turn off in Settings). A route bar shows the loop's length and time on foot and
mounted, and for mobs, how that compares with their respawn time.
/fgs route stop | next | prev.

Use /fgs route save <name> or the Routes tab in /fgs farmui to save
up to 50 loops of 400 stops each. Names ignore upper and lower case and may
be up to 80 bytes long. Saving an existing name updates that route. A full
library keeps every route until you choose one to delete.
Use /fgs route share to copy a code and /fgs route import to paste it.
For herb and ore imports, enable FantasyGlassSpotter_Data.

Farming coach
-------------
/fgs coach plans a run for up to five materials and a time budget, for example
/fgs coach 30 2589x40 (30 minutes, 40 Linen Cloth) or
/fgs coach 45 2589x40,2592x10. Add skin or gather to use skinning or gathering
spots: /fgs coach 30 gather 765x10.
Compare ranks farms by how much of your list they cover, using your own timed
runs once you have 10 minutes of them. Items shows a shopping list forecast;
Trip lets you enter the travel time and fare to another zone. Switching needs
two clicks within 8 seconds and keeps your session running.
/fgs coach stay mutes advice for 10 minutes, /fgs coach empty reports an empty
stop, /fgs coach resume picks a run up again within 24 hours of a reload, and
/fgs coach off clears the plan. Coach data stays on your character, and
suggestions never move you.
Type /fgs help for the other coach tools: pace, decide, results, forecast, laps,
yield, travel, zones, split, samples and more.

Timers
------
- Kills of mobs are noted. When the same spawn comes back, Fantasy Glass Spotter measures
  the respawn time (from the spawn time stored in the mob's ID) and shows
  "back in ~Xm" on pins.
- Alerts say how long ago a mob spawned.
- If the game shows rare markers on the minimap (vignettes), rares are spotted
  from those, with their exact position.

Sharing
-------
- Share... button or /fgs share: export a code with your sightings (tracked or
  everything) and send it to friends; import theirs to merge.
- Live: party/raid members running Fantasy Glass Spotter send each other sightings and
  kills of tracked mobs and rares, with alerts. Guild sharing is off by default.

Troubleshooting
---------------
Report a problem (Settings, or /fgs report) builds a report with what your client
supports and any errors the add-on caught: copy it into the bug form on GitHub.
/fgs diag prints the same checks in chat.
Some features depend on the game allowing them (rare markers, combat log,
addon messages, spawn time in mob IDs). Diagnostics shows which ones work.

Data
----
QuestieDB (https://github.com/Questie/QuestieDB): Classic Era spawns, patrol
routes, drop lists and translated names, converted to WoW: Forever map
coordinates by the QuestieDB team. Forever-only mobs and anything Blizzard
moved will be missing or off; your own sightings fill those gaps.

WoW Forever Community Data Pack by WowAddons (https://wowaddons.gg/data) and
its contributors, under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/):
creatures, spots, ranks and levels players saw on WoW: Forever, and drop and
skinning chances from what they looted. Full data: https://wowaddons.gg/data
The pack's full license: FantasyGlassSpotter_Data/ForeverPackLicense.txt

Gold per hour
-------------
Open the Auction House and click "Spotter: scan prices" (or /fgs scan) for market
prices. Then farm: /fgs gold shows gold per hour from what you gather and skin.
Right-click the panel to choose what counts (herbs, ore, skinning, fishing, chests,
mob drops, coin), pause, reset or see past sessions. /fgs price <item> prints a price.
The Farm tab (/fgs best [item]) ranks mobs at your level by gold per hour.

Key bindings
------------
Options > Key Bindings > AddOns > Fantasy Glass Spotter: open the window, track or watch
your target, waypoint to the nearest tracked spawn, rare log, timer panel, farming route
next / previous / stop, recording on/off.

Contribute data
---------------
Settings > Contribute data (or /fgs contribute) makes a code with what your recordings add
to the database. Paste it into the Spawn data form on GitHub. Nothing is sent automatically.

Fantasy Glass UI
----------------
With Fantasy Glass UI installed, Fantasy Glass Spotter uses your theme's colors and
lettering, is dressed in Fantasy Glass UI's own style (Starcut included), shows alerts
as its notices (/fgs toasts to switch back to the banner), adds a button to its Tools
tab and a piece to its info bar, and the timer panel and route bar move with /fgui move.

License
-------
The data is used under the GNU GPL v3, which QuestieDB's maintainers allow,
so Fantasy Glass Spotter is distributed under the GNU GPL v3 (LICENSE.txt).
The WoW Forever Community Data Pack's observations (FantasyGlassSpotter_Data/Forever*.lua
and FieldIndex.lua) are under CC BY 4.0, credited above and in ForeverCommunityNotice.txt.
The Inter, Space Grotesk, JetBrains Mono and Cinzel fonts in Media/Fonts are under
the SIL Open Font License (the matching *-OFL.txt files).
OpenMap support uses OpenMap's public API (OpenMap is MIT licensed); none of
its code is included.
