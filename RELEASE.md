## 4.3.1

- **WoW Forever Community Data Pack v44** (2027-01-02): 120 more creatures with spawn points, about 640 more drop-rate and 40 more skinning records, more herb and ore spots, and two more rares.
- Devilsaur Leather now comes from the pack too: Ironhide Devilsaurs have recorded skins. Skinning players record still fills the gaps for the other Devilsaurs.
- Herbs and ore keep their English names, and the install check expects v44.

## 4.3.0 Reforged

- **Farming home** (/fgs home) suggests goals, and **Quick plan** (/fgs quick) starts one farm from an item, a mob or a zone. /fgs plan advanced keeps the full planner. /fgs tutorial lets you practise without starting a run.
- **Favorites and presets** (/fgs favorites, /fgs presets): save, rename and reorder farms, with three built-in goals and three character slots.
- **Picks** (/fgs picks, /fgs nearby, /fgs suggest, /fgs repeat): farms near you, suggestions for your character and your recent goals, with ready gathering stops and a map density overlay.
- **Session report** (/fgs report): target pace, personal bests and other spots to try. Problem reports moved to **/fgs bug**.
- **Mini tracker and reminders** (/fgs mini, /fgs reminders, /fgs notifications): a small movable tracker, plus time, pace, bag and goal notices.
- **Smart sightings** (/fgs sightings): recent rare alerts as cards with age, distance, Pin and Map. Pin guides you there, and /fgs return ends it.
- **World map filters** (/fgs mapfilters): layer filters, grouped sites and estimated returns. On the stitched OpenMap a picked herb or ore stays dimmed with its return time; on the standard map it still disappears. Both can be switched On, Off or Auto.
- **Skinning is recorded.** Loot you take right after a Skinning cast counts as skinning for that creature, once per corpse. It goes into your Contribute data code, so it reaches everyone with the nightly players' data.
- **Players' skinning and drops fill gaps in the community data.** Where the WoW Forever pack has no record of an item from a mob, players' records are used, with the mob's spawn points from the spawn database when the pack has none. That is how Devilsaur Leather can appear in the spawn book, the farming library and the planner. Where the pack has a record, its numbers stay. Drops players sent on the website count again; they had been going into a table Spotter no longer read.
- **Safer map opening.** The world map is never opened in combat, and a newer map action cancels an older one that is still waiting.
- **WoW Forever Community Data Pack v42** (2026-12-31): one more creature, two more drop-rate records and another Rich Thorium Vein spot. Herbs and ore keep their English names.
- Wilted Peacebloom now shows by name, and 89 community creatures use their English names on English clients.
- The new screens are in English for now.

## 4.0.2

- **WoW Forever Community Data Pack v41** (2026-12-30): 3 more creatures, 25 more drop-rate records and more herb spots, including Arthas' Tears in Western Plaguelands and Gromsblood in Desolace. Herbs and ore keep their English names, and creatures the pack leaves out keep their spawn points from earlier packs.
- The farming screens, /fgs check and the install check now expect v41.

## 4.0.1

- **No more "No player named ... is currently playing" spam.** If a player logged off while your add-on was answering their catch-up request, every remaining message printed that line in chat. Spotter now stops the answer at the first one and keeps those lines about its own whispers out of chat.

## 4.0.0 Reforged

- **A new farming dashboard.** Open it with /fgs farmui, the minimap button or the Spotter key binding.
  - **Plan**: choose targets, compare sources and build a route.
  - **Farm**: directions to the next stop and live loot. The after-fee auction estimate is labelled.
  - **Review**: what dropped, what it earned and which prices are missing. Compare vendor and auction values.
  - **Browse**: the farming library, a spawn book for mobs and rares, and a gathering book for herbs and ore.
  - **Group** shows sharing permissions before you farm together. **Settings** adds profiles and a performance view.
- **Checks you can run.** /fgs check confirms both folders are the same build and the community data is complete. /fgs compat shows what your client supports: position, route pins, loot chat, kill events and Auction House scans.
- **Sturdier gold tracking.**
  - A session can end even when your wallet can't be read, and Review says so instead of showing zero.
  - Loot counting understands stack sizes in every language.
  - A failed or interrupted Auction House scan keeps your previous prices, and the 15-minute scan limit is respected.
- **Shared codes show a preview** before you import them.
- **WoW Forever Community Data Pack v39.** Herbs and ore keep their English names. Creatures v39 leaves out keep their spawn points from earlier packs.
- Kills are counted from the game's kill event only. Add-ons can't read the combat log on WoW: Forever.
- The new screens are in English for now. German and French follow in a later update.

## 3.2.0

- **Smarter farming coach.** New /fgs coach tools:
  - **pace** shows your live yield, the rate you need, and projected shortages.
  - **decide** compares staying on your route with switching to another saved circuit. **results** shows how past switches turned out, and **forecast** shows how accurate the estimates were, with time buffers for delays that keep recurring.
  - **laps** and **lap** time your circuits with splits and suggest faster stop orders. **yield** compares items per circuit, and **travel** shows the next stop and your lap efficiency.
  - **zones**, **track**, **next**, **revise**, **backups**, **loops**, **sweep**, **live** and **detour** plan runs across several zones and skip empty stops.
  - **split** and **remind** compare two farms and set a one-time reminder. **speed** sets your mount speed bonus.
  - **samples** lets you review timing samples: AFK and death are left out automatically.
- **WoW Forever Community Data Pack v36.** Herbs and ore keep their English names. Creatures the new pack's farming tables leave out keep their spawn points from v33.
- A looted herb or ore counts toward the right node when a WoW: Forever-only node gives the same item.
- Item names come from the game, in your language, before the community pack's names.
- The new coach screens are in English for now. German and French follow in a later update.

## 3.1.0

- **Farming coach.** /fgs coach plans a run for up to five materials and a time budget, for example /fgs coach 30 2589x40.
  - **Compare** ranks farms by how much of your list they cover, using your own timed runs once you have 10 minutes of them.
  - **Items** shows a shopping list forecast.
  - **Trip** saves the travel time and fare to another zone.
  - **Heat** shows your yield or gold per hour by area.
  - **Records** keeps your best runs, and **Timers** shows respawn estimates for your current loop.
  - Switching farms takes two clicks and keeps your session running. Stay mutes advice for 10 minutes.
  - /fgs coach resume picks a run up again after a reload.
- **Saved route library.** Keeps up to 50 routes of 400 stops each. Names ignore upper and lower case, and saving an existing name updates it. A full library never deletes a route on its own.
- **Safer route codes.** Shared codes carry the route's saved name. Codes with colour codes in their name, or naming herbs or ore Spotter doesn't know, are refused.
- Coach texts are in German and French.

## 3.0.0

- **Farming window.** Open it with /fgs farmui. It has seven tabs:
  - **Planner** finds where an item drops and plans a route there. You can search for up to five items at once and sort sources by yield, value, nearby, your own spots or sale value.
  - **Gather** lists herb, ore, chest and fishing spots by zone.
  - **Routes** saves up to 50 named routes. You can resume, rejoin, replan, or mark a stop empty.
  - **Sessions** shows session history, live loot and bag gains.
  - **Prices** lets you set your own prices and the auction fee.
  - **Review** covers your own drop results, past runs, the best routes, price history, circuit estimates and item goals.
  - **Field** holds favourites per character, rare farming sources, your own finds and a check of the installed community data.
- **Routes keep going.** A route survives a reload, can be paused, and steers around slow stops if you turn adaptive routing on.
- **Item goals.** Set how many of an item you want. The route bar shows your progress and the time left.
- **Respawn countdowns use the spot's own timings** once you've timed it three times, and otherwise the mob's usual respawn time.
- **Sturdier sharing.** Imports run in the background and can be cancelled. Bad or oversized codes and floods of messages are ignored. Messages still waiting to be sent are kept when your group changes.
- **Saved data is checked at login** and trimmed to safe limits, so a damaged save can't break the add-on. /fgs selftest checks the farming parts.
- More WoW Forever Community Data Pack v33 data: gathering, container and field records.
- Everything new is in German and French.

## 2.3.2

- **Newer community data: the WoW Forever Community Data Pack v33** (December 22, 2026), up from v29: 858 creatures the database lacked (was 746), 3,796 new spawn spots (was 3,334), 300 herb, ore and chest spots (was 231), and drop chances for 2,131 items (was 2,014).

## 2.3.1

- **Catch-up is sturdier.** Spotter now checks the game's answer to each whisper. A player only claims a catch-up once a whisper actually got through, so if they can't reach you (another faction, or whispers not allowed), someone else can answer. If no whisper gets through, the answer goes on the Spotter channel instead, addressed to you and kept short.
- Throttled whispers are sent again later instead of being lost.
- If nobody answers your catch-up, Spotter asks again after 15 minutes (twice at most) instead of waiting 6 hours.

## 2.3.0

- **Catch-up when you log in.** Spotter asks the Spotter network once (at most every 6 hours) and one player who is online sends you what they've learned: new spawn spots, respawn times, confirmed spots, drop counts and levels. New players no longer start with an empty network.
- **Herbs and ore you find are kept.** Pick a herb or mine a vein where the database has none and the loot tells Spotter which node it was: it goes on your maps, and on other Spotter players'.
- **Confirmed spots.** Seeing a mob, or gathering, at a spot the database already has counts as a confirmation on WoW: Forever, shared with other players. It's the groundwork for showing how sure each spot is.
- **Drop counts from your own kills.** Spotter counts what mobs drop when you loot them (one count per corpse; skinning, gathering and fishing aren't counted), and drop chances now add your counts and other players' to the community data's.
- **Node respawn times are learned from everyone's picks**, and shared.
- **Send your data on the website.** Contribute data now points to spotter.fantasyglassui.com/#send: paste your code there, no GitHub account needed. Codes are merged into each update once enough players agree.
- Spots are no longer recorded on a continent map by mistake.

## 2.2.1

- **Worth per kill counts skinning again.** The details panel and its drops tooltip only added up the loot; skinning is back in.
- The Farm tooltip no longer errors when you have your own runs of a route recorded, and the problem report shows your client's build and interface number again.
- **Is it up?** only says Dead in the first few minutes after a kill; with no respawn time known after that, it shows ? instead of guessing.
- Long translations fit: the details tiles shrink their numbers to fit, the Settings cards have room for three lines, the Farm heading stops before its buttons, the search box hint is shorter in German and French, and the Welcome, What's new, Share, Report and Contribute windows make room for longer text instead of overlapping.
- Farm's comparison card says what will show there when nothing is ranked yet.
- Buttons re-fit their label when they change size.
- **Website:** spawns, herbs, ore and rares are drawn on the real world map (the Fantasy Glass UI map, from OpenMap's zone art), with a new World map page where you can click any zone. The site now uses the add-on's 2.2 colours.

## 2.2.0

- **The Frosted HUD layout, as in the mock-ups.** The main window is rebuilt: a header with what you're looking at under the title and the search beside it, a sidebar with line icons (Spawns, Tracked, Rares, Zones, Gathering, Farm, Settings), rounded buttons and pill-shaped filters, and list rows with a glass marker, the mob's level and zone, a second line (rank, respawn, tracked) and its spawn count.
- **Details beside the list:** the mob's marker and name, a map of its spawns, three tiles (respawn, last kill, is it up?), its drops with their chances, and Track, Waypoint and Route along the bottom.
- **New Rares page:** live and timed rares with their status (up now, back in ~3m, should be up), the rare that's up right now on top with a Waypoint button, the rare log and your watchlist.
- **Gathering** shows herbs on the left and ore and chests on the right, each with a box to show it on your maps, and a button for a route through what's shown in your zone.
- **Farm** ranks the best places with a bar chart beside them and a Start farm route button.
- **Settings** opens with four cards (Rares, Gathering, Farming, Everything), then the essentials in two columns; the rest is under Advanced settings.
- **Spotter keeps its own look with Fantasy Glass UI installed.** Its theme's colours and fonts are now a choice: Settings > Advanced > Use my Fantasy Glass UI theme. The Tools tab, info bar and notices work either way.
- New fonts: Inter for text and Space Grotesk for section labels (SIL Open Font License); Exo 2 is gone. The welcome panel, alert cards and other windows follow the new look.
- The website uses the same fonts.

## 2.1.0

- **New look: Frosted HUD.** Navy glass windows with Cinzel titles, small uppercase section labels, and every number (gold, timers, distances, counts) in a monospaced font so columns line up and read at a glance. Gold amounts are shown in gold. With Fantasy Glass UI installed, Spotter still follows your theme's colours and fonts. Russian keeps Exo 2 for titles; Chinese and Korean use the game's own font.
- Fonts included: Cinzel and JetBrains Mono, both under the SIL Open Font License (licences in Media/Fonts).

**Gathering**
- **Nodes learn when they're back.** Spotter times how long each herb, vein or chest type takes to come back from what you pick, and hides picked nodes for that long instead of a fixed 15 minutes.
- **Shared picks.** A node another Spotter player picks near you disappears from your maps too (over the Spotter network).
- **Shapes, not just colours:** herbs are round, ore diamond-shaped and chests square on the maps.
- **My skill** (Gathering tab, on by default): herbs and ore above your Herbalism or Mining stay off the maps; in the list they're dimmed.
- **Best places to gather:** the Farm tab's new **Herbs & ore** switch ranks zones for the herbs and ore you can gather, by estimated gold per hour; a click shows them and starts a route through them all.

**Gold per hour**
- **Price trends:** after a new Auction House scan, prices show whether they went up or down since the scan before (in `/fgs price` and the panel's tooltips).
- **Is it worth it?** An item's droppers list opens with its best dropper, how many kills it takes and what a kill is worth.
- **Vendor trash** (grey items from mobs) counts, at what a vendor pays.
- **Bags full:** a warning at 2 free slots; at none, gold per hour pauses.
- **A summary in chat** when a session pauses or ends: time, value, gold per hour and the best item.
- **Export:** `/fgs gold export` (or the panel's menu) gives your sessions and routes as CSV to paste into a spreadsheet.

**Routes and the map**
- **Click a map marker** (mob, rare, herb, ore or chest) for a waypoint with its name.
- **Edit routes:** the route bar's **Route...** menu (or `/fgs route edit`) lets you drag stops on the world map, shift-click to remove one and alt-click to add one; **Add a stop where I stand** works anywhere.
- **Save routes** by name and run them again (`/fgs route save <name>`, `/fgs route load <name>`, `/fgs route saved`); 30 are kept.
- **Share routes** as a code (`/fgs route share`); friends paste it with `/fgs route import`. Codes from others can't carry colour or link codes and only name herbs and ore Spotter knows.

**Rares and mobs**
- **When rares are up:** Spotter counts the hour of each rare sighting and, once there's a pattern, says when it's usually seen ("Usually seen 19:00-22:00").
- **Camp a rare with your group:** right-click a rare, **Camp it with my group**: your party or raid sees who's waiting for what.
- **Nameplate tags:** a tracked mob's mark, or a gold star for rares (with who's camping it), over its nameplate.
- **Tooltip lines:** mobs show respawn time, usual hours and what a kill is worth; items show their best dropper or Auction House price and trend.

**Lighter, and tools**
- **Pauses in dungeons, battlegrounds and cities**, where there's nothing to farm (Settings > Advanced).
- **`/fgs perf`** measures for 30 seconds and prints memory and what took time.
- **Settings for this character only** (Settings > Advanced, or `/fgs char`).
- **`/fgs health`** lists the zones where the spawn data is thinnest, where your recordings help most (`/fgs health all` for every zone).
- **French interface.** Fantasy Glass Spotter now speaks French on French clients.

**Website**
- The **Spotter website** shows every mob's spawns, drops and skinning, items' best droppers, herbs, ore and zones, built from the add-on's data: https://spotter.fantasyglassui.com/

## 2.0.1

- **Herbs and ore start switched off.** Picking Gathering or Everything no longer switches every herb and ore on, which slowed the game; you pick the ones you want in the Gathering tab. After updating, every herb and ore is switched off once.
- The world map draws at most 800 herb, ore and chest markers at a time.
- **Farming routes keep their waypoint.** When the game drops it (switching its arrow to a quest after a kill, or clearing it as you get close), Spotter puts it back after the fight or loot. The current stop also shows on the minimap when it's in range.
- The search box's hint text stays inside the box.

## 2.0.0

- **Glass map markers**: every pin is redrawn in the Fantasy Glass style: a glass disc with a tinted rim, your mark inside tracked mobs, a crown on elites, sparkles on rares, and herbs, ore and chests rounded inside green, copper and gold rims. Settings > Advanced brings back the plain icons.
- **Picked nodes disappear**: a herb, vein or chest you gather vanishes from the world map and minimap for 15 minutes, and herb and ore routes skip stops you've picked clean.
- **Best places to farm** (new Farm tab, `/fgs best`): mobs around your level ranked by estimated gold per hour, from their best spawn area, respawn time, drop chances, market prices and skinning if you skin. An item's **Best** button (or `/fgs best <item>`) shows where you'd get the most of it.
- **Better alerts**: an alert is now a glass card you can act on: who, how far and which way (kept up to date as you or the rare move), a **Waypoint** button, and it clears itself when the rare's marker goes or the mob dies. Each kind has its own sound: rare, your group's rare, tracked mob nearby, respawn due (Settings > Advanced; **Try an alert** to hear them). The taskbar icon flashes when the game is in the background. No alerts for rares another player has tagged, dead mobs, or rares far below your level (unless watched); in a fight alerts wait until it ends, and in instances they only go to chat. Tracked and watched mobs warn you a minute before their measured respawn is due. With Fantasy Glass UI, `/fgs toggle toasts` makes alerts its notices instead.
- **Gold per hour by route**: sessions remember the farming route you ran, the panel shows its rate over all your runs, and `/fgs gold routes` compares them.
- **One panel**: the rare timers and gold per hour now share one on-screen panel, with one position and one lock (right-click it).
- **Fewer settings**: "What will you use it for?" (Rares, Gathering, Farming, Everything) in the welcome and at the top of Settings sets everything that matters; Settings shows the essentials, the rest is under Advanced. Sharing with your group now also means keeping what they send; critters are never recorded.
- **Lighter**: the minimap only redraws when you move, turn or zoom (or every 2 seconds), and finds nearby herbs and ore from a grid instead of scanning the whole zone. Saved data is tidied after each login: old kills and alert cooldowns, empty-spot counts gone stale, spots only someone else reported long ago, other realms' old price scans and the oldest route records. `/fgs diag` shows what's saved.

## 1.2.0

- **Gold per hour** (`/fgs gold`, or a key binding): counts what you gather and skin, values it at market prices and shows gold per hour in a small glass panel, with the items that earned most. A session starts with your first herb, ore or skin and pauses after 10 minutes without loot (that time doesn't count). Right-click the panel to choose what counts (herbs, ore, skinning, fishing, chests, mob drops, coin), pause, reset or see past sessions.
- **Market prices**: with the Auction House open, the new **Spotter: scan prices** button (or `/fgs scan`) reads every listing at once. Each item's price is where its cheapest 15% of listed units end, so one stack listed far too cheap doesn't set it. Prices are kept per realm and faction; items without one use what a vendor pays. The game allows one full scan every 15 minutes. Optional: scan whenever the Auction House opens (Settings > Gold per hour).
- A mob's drops tooltip shows each item's price and what one kill is worth on average, skinning included. `/fgs price <item>` prints a price.
- Other add-ons can read prices and gold per hour (`GetMarketPrice`, `GetGoldPerHour`).

## 1.1.0

- **Key bindings** (Options > Key Bindings > AddOns > Fantasy Glass Spotter): open the window, track or watch your target, waypoint to the nearest tracked spawn, map search, rare log, timer panel, farming route next / previous / stop, and recording on/off.
- **German interface** on German clients. Every text can now be translated; more languages can follow.
- **Contribute data** (Settings, or `/fgs contribute`): makes a code with what your recordings add to the bundled database. Paste it into the Spawn data form on GitHub; spots several players report are added in later releases. Nothing is sent automatically.
- The world map's mob search is now a small button under the map's own buttons, so it no longer covers the map. Click it to search; drag it anywhere on the map (its place is saved), right-click to put it back.
- **Easier to use**:
  - A **track pin** at the end of every list row: one click tracks, another stops.
  - **Right-click menus** on list rows, map pins, the rare log, the timer panel and map search results: track, show on map, waypoint, farm route, watch, forget.
  - **One search** in the title bar for mobs, items, herbs and ore, and zones, with results grouped; before you type it shows your recent searches and the rares in your zone.
  - **Clearer details**: one big Track button and small icon buttons for the rest (only the ones that apply), and the map preview zooms in on the spawns.
  - The list explains itself: a column header (hover it for what the icons and colors mean), rank icons, and the filters at the top with how many are on.
  - Switching tabs no longer leaves another list's mob in the details.
  - **Settings in sections**: Recording, Rares, Sharing, Map & minimap, Alerts, Farm routes, Window and Data.
  - **Compact window** (the button by the close button, or `/fgs compact`): an icon sidebar and just the list.
- **A new logo** in the Fantasy Glass family's style: a spyglass with a cut-gem lens over a spawn route. It's the add-on list icon, the window's, and (the spyglass alone) the minimap button's.
- **Data seen on WoW: Forever** (the WoW Forever Community Data Pack by WowAddons, CC BY 4.0, pack 29 of 2026-12-18):
  - 746 creatures the database didn't have (Riverglades included) and 3,334 more spots where players saw known ones. Vendors, trainers and flight masters are left out.
  - Forever's ranks and levels where they differ from Classic (e.g. Mother Fang is elite on Forever).
  - 231 more herb, ore and chest spots.
  - **Drop chances**: how often each mob drops an item, from what players looted. A mob's drops are listed most likely first with their chance, an item's droppers are sorted by chance, and droppers the database lacked were added. Quest items are left out.
  - **Skinning chances**: what skinning a mob gives and how often, in its details and the drops tooltip.
  - The pack's full license is included (`FantasyGlassSpotter_Data/ForeverPackLicense.txt`). Only item names players observed are bundled from it; the game names every other item.
- Fixed: patrols from players' contributions were overwritten by the database's when the data loaded.
- Uses Forever's own chat filter function (the older name is deprecated in Forever).
- **Better spawns and patrols, learned from play**:
  - Spots are more accurate: Spotter estimates how close a mob is (within 10 yards, 28, or only on its nameplate), and close looks and exact rare markers pull a spot's centre hardest. Seeing the same mob again from closer sharpens its spot without counting it twice.
  - Patrols: a mob you walk beside out of combat that covers 60+ yards becomes a patrol line, drawn with the database's, shared with the Spotter network and sent in Contribute data.
  - Spots that look wrong: a database spot you've stood at 4 times (10+ minutes apart, nameplates on) without its mob ever being there fades on your maps as "probably moved" and goes into Contribute data. Rares, bosses and friendly NPCs are left out, since they're often away.
  - For the author: `tools/review_contributions.js` draws players' contributions on each zone before merging, the merge tool adds patrols and removes spots several players found empty, and a monthly GitHub job rebuilds the data from the newest QuestieDB.
- **The Spotter network** (on by default; Settings > Sharing): everyone running Fantasy Glass Spotter shares over a hidden add-on channel (nothing shows in chat).
  - Rare sightings and kills: timers and the rare log fill in, and you're alerted to rares in your zone.
  - New spawn spots: where a player sees a mob the database has no spot for, the spot appears on everyone's maps and in their Contribute data codes, so it can go into the next release.
  - Respawn times players measured, for mobs you haven't timed yourself.
  - Each player's messages are rate-limited and checked; if the game doesn't allow the channel, the network turns itself off.
- **Better farming routes**:
  - Loops are about 8% shorter for herbs, ore and chests and 6% shorter for mobs (measured over every zone in the database), and start at the stop nearest you.
  - Herb and ore routes keep every spot in the zone (up to 400 stops; before, anything past 150 was dropped).
  - A mob or item spread over a whole zone gets a loop through the area with the most spawns, preferring one near you (typically a third of the length). `/fgs route <mob> all` still loops the whole zone.
  - Building a route stays quick even in the busiest zones.
- **Cleaner locations**: about 1,500 repeated spawn points and 600 repeated herb and ore points (the same spot listed twice) are merged, and patrol paths lose points that added nothing.
- **Works with other add-ons**: spawn spots from **Questie** and **AetherGuide**, when installed, show where you and the database have none (Settings > Spots from other add-ons; their tooltip says where they came from). Spotter also gives **AetherGuide** its spawn spots, levels and respawn times, and other add-ons can read everything through `FantasyGlassSpotter_API` (see `API.md`).
- **What's new**: after an update, a short list of the changes (`/fgs news`).
- Toggle switches and filled buttons stay readable with pale or white theme accents, long words shrink to fit their buttons, and the settings steppers no longer cover their labels.
- Mob names with spaces now survive sharing codes.
- New look, in the style of Fantasy Glass UI's Glass themes: translucent panels with a fine rim, a light top edge and a soft shadow, an icon sidebar, toggle switches, filter chips and the Exo 2 lettering.
- With **Fantasy Glass UI** installed, Fantasy Glass Spotter takes your theme's colors and lettering (and follows every change), is dressed by Fantasy Glass UI itself (Starcut included), shows its alerts as Fantasy Glass UI notices, has a button on the Tools tab and a piece for the info bar, and its timer panel and route bar move with `/fgui move`.
- New: **Report a problem** (Settings, or `/fgs report`). It builds a report with your client, the add-on's state and any errors the add-on caught, ready to copy, plus a link to the bug form.
- New: a **welcome panel** on your first login with four things to try. `/fgs welcome` shows it again.
- `/fgs diag` now also says how many errors were caught this session.
- Fixed: WoW's "blocked from an action only available to the Blizzard UI" warning at login. The add-on no longer listens to the combat log, which WoW Forever doesn't allow add-ons to use; kills are still noticed from your target and nameplates.

## 1.0.0

First release.

- Spawn locations for about 6,500 mobs and NPCs on the world map and minimap, plus your own sightings as you play.
- Track mobs: map pins, nearby alerts, and a minimap edge arrow to the nearest spawn.
- Rares: spotted from rare markers, nameplates and your group; live pins, alert modes (all, watchlist, off) with a cooldown, and a rare log.
- Rare timer panel: up now, back in ~Xm, should be up.
- Respawn timers measured from your kills, and spawn age.
- Patrol routes for 579 mobs.
- Herbs, ore and treasure chests: 51 node types on your maps.
- Farming routes through a mob's spawns, an item's droppers, or a herb or ore, with a waypoint that moves on as you go.
- "What drops this?" item search, world map search, list filters.
- Sharing by code, and live with your party, raid or guild.
- OpenMap support.
- Mob and item names in 10 languages.
