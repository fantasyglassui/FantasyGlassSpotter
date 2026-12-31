<p align="center"><img src="media/logo.png" width="160" alt="Fantasy Glass Spotter"></p>

# Fantasy Glass Spotter

[![Tests](https://github.com/fantasyglassui/FantasyGlassSpotter/actions/workflows/tests.yml/badge.svg)](https://github.com/fantasyglassui/FantasyGlassSpotter/actions/workflows/tests.yml)

Mob spawns, rares, patrol routes, herbs, ore and farming routes on your maps, for **WoW Forever**
(interface 16001), in a fantasy glass look.

**[Download on CurseForge](https://www.curseforge.com/wow/addons/fantasy-glass-spotter)** ·
**[Spotter website](https://spotter.fantasyglassui.com/)** ·
**[Report a bug or suggest an idea](../../issues/new/choose)** · **[What's changed](RELEASE.md)**

<p align="center">
  <img src="media/screenshots/spawns.png" width="49%" alt="Spawns: a mob's spawns, timers and drops">
  <img src="media/screenshots/rares.png" width="49%" alt="Rares: who's up now and who was killed">
</p>
<p align="center">
  <img src="media/screenshots/gathering.png" width="49%" alt="Gathering: herbs, ore and chests">
  <img src="media/screenshots/on-screen.png" width="49%" alt="On screen: the farming route, a rare alert, rare timers and gold per hour">
</p>

## Features

- **Farming home and Quick plan** (`/fgs home`, `/fgs quick`): pick a goal and start one farm from an item, mob or zone.
  Favorites, presets, a mini tracker and a session report (`/fgs report`) follow your runs.
- **Farming dashboard** (`/fgs farmui`): **Plan** picks targets, compares sources and builds a route;
  **Farm** gives directions and counts live loot; **Review** shows what dropped, what it earned and which
  prices are missing. **Browse** opens the farming library, spawn book and gathering book.
- **Spawn locations** for about 6,500 mobs and NPCs, on the world map and minimap. Your own
  sightings are recorded as you play and fill in what the database doesn't know.
- **Track mobs**: pins on your maps, an alert when one is near, and an arrow on the minimap's rim
  pointing to the nearest spawn.
- **Alerts you can act on**: a card with how far and which way, a Waypoint button and a sound per kind;
  the taskbar flashes when you're tabbed out; no alerts for tagged, dead or grey rares, none mid-fight,
  and a heads-up a minute before a tracked mob's respawn is due.
- **Rares**: spotted from the game's rare markers (with their exact position), nameplates and your
  group. Live pins while a rare's marker is up, alerts for all rares or a watchlist with a cooldown,
  and a rare log of everything seen.
- **One on-screen panel**: rare timers (*Up now*, *Back in ~3m*, *Should be up*) and gold per hour.
- **Set up in one click**: Rares, Gathering, Farming or Everything; the rest of Settings is under Advanced.
- **Respawn timers**, measured from your own kills, and how long ago a mob spawned.
- **Patrol routes** drawn on the maps for 579 patrolling mobs.
- **Herbs, ore and treasure chests**: 51 node types, about 25,000 positions, on your maps. What you
  gather disappears until it's likely back, and herb and ore routes skip it.
- **Glass map markers**: crowns on elites, sparkles on rares; herbs round, ore diamond-shaped and chests
  square, so they tell apart without colour. Click any marker for a waypoint with its name.
- **Gathering that learns**: how long nodes take to come back is learned from what you pick, picked nodes
  are shared with other Spotter players nearby, and **My skill** hides herbs and ore above your skill.
- **Best places to farm** (Farm tab, `/fgs best [item]`): mobs at your level ranked by estimated gold
  per hour, or where to farm one item.
- **Farming routes**: a short loop through a mob's spawns, every mob that drops an item, or a herb
  or ore, with a waypoint that moves to the next stop as you go. **Edit** a route on the world map
  (drag, add and remove stops), **save** loops by name and **share** them as a code (`/fgs route ...`).
- **Best places to gather**: the Farm tab ranks zones for the herbs and ore you can gather.
- **What drops this?**: search an item to see which mobs drop it, with drop chances players counted.
- **Gold per hour**: scan the Auction House once (the **Spotter: scan prices** button, or `/fgs scan`)
  and Spotter values what you gather and skin at market prices, in a small panel: gold per hour, the
  items earning most, and past sessions (`/fgs gold`). Right-click it to choose what counts. Drop
  tooltips show prices and what a kill is worth; `/fgs price <item>` prints one. Prices show whether
  they went up or down since the scan before, vendor trash counts too, full bags pause the count, a
  summary prints when you stop, and `/fgs gold export` gives your sessions as CSV.
- **Tooltips and nameplates**: respawn times, when a rare is usually up and what a kill is worth in unit
  tooltips; the best dropper and price in item tooltips; a mark over tracked mobs' and rares' nameplates.
- **Camp a rare with your group**: everyone sees who waits for what.
- **Search** on the world map, **filters** (rares, elites, your level), **sharing** with friends by
  code and live with your party, raid or guild.
- **[OpenMap](https://www.curseforge.com/wow/addons/openmap) support**: pins, routes and search follow its seamless map.
- **[Fantasy Glass UI](https://fantasyglassui.com) support**: Spotter adds itself to the Tools tab and
  info bar, and can take your theme's colors and lettering (Settings > Advanced) instead of its own
  Frosted HUD look.
- **Easy to use**: a track pin on every row, right-click menus everywhere, one search for mobs, items,
  herbs and zones, a map preview that zooms in on the spawns, and a compact window to keep open while you play.
- **Key bindings** for the window, tracking or watching your target, a waypoint to the nearest
  tracked spawn, the rare log, the timer panel and farming routes (Options > Key Bindings > AddOns).
- **The Spotter network**: rares, new spawn spots and respawn times are shared with everyone running the
  add-on (on by default, switch in Settings > Sharing), so every player's maps keep getting better.
- **Works with other add-ons**: spots from [Questie](https://www.curseforge.com/wow/addons/questie) and
  AetherGuide fill gaps on your maps; AetherGuide gets Spotter's spots in return; and any add-on can read
  Spotter's spawns, rares and nodes, and hear about sightings, through `FantasyGlassSpotter_API`
  ([API.md](FantasyGlassSpotter/API.md)).
- Interface in **English, German and French** (the farming screens added in 4.0 and 4.3 are in English for now); mob and item names in 10 languages.
- **Light**: scanning pauses in dungeons, battlegrounds and cities; `/fgs perf` shows memory and what
  takes time; `/fgs health` lists zones where the data is thin; settings can be kept per character.
- **Contribute data**: an opt-in code with what your recordings add to the database, for the
  [Spawn data form](../../issues/new?template=spawn_data.yml). Spots several players report go into the next release.

## Install

Use the CurseForge app, or download the zip and put its **two folders** (`FantasyGlassSpotter` and
`FantasyGlassSpotter_Data`) side by side in `World of Warcraft/_forever_/Interface/AddOns/`.
Open it with the minimap button or `/fgs`. `/fgs help` lists every command, and `/fgs check` confirms both folders are the same build.

## What's in this repository

| Folder | What it is |
|---|---|
| `FantasyGlassSpotter/` | The add-on |
| `FantasyGlassSpotter_Data/` | The spawn, route, loot, node and name data, loaded when first needed |
| `tests/` | The test suite: the add-on runs against a mock of the game's API (`npm install && npm test`) |
| `tools/` | Builds the data from QuestieDB, imports the WoW Forever data pack, merges players' contributions, draws the logo (`logo.py`), the map markers (`pins.py`) and the interface pieces (`ui_art.py`) |
| `contributions/` | Players' spawn data codes, merged into `FantasyGlassSpotter_Data/Community.lua` |
| `media/` | The logo and screenshots |
| `site/` | The [Spotter website](https://spotter.fantasyglassui.com/), built from the data by `tools/build_site.js` and published by the Website workflow. Its world map (`site/map/`) is the [Fantasy Glass UI map](https://fantasyglassui.com/map/); `tools/map_zones.py` places the zones on it |

## Releasing

Raise `## Version:` in both TOCs (for example `1.0.1`), add a section to `RELEASE.md`, then commit
to `main` with `[release]` in the message. The workflow runs the tests, tags the version and uploads
the zip to CurseForge and GitHub. A version like `1.1.0-beta.1` is filed as a Beta.

## Translating

Every text goes through `L["English text"]`. A language is one file in `FantasyGlassSpotter/Locales/`
(see `deDE.lua` or `frFR.lua`), added to the TOC after `Locale.lua`. Texts a file leaves out stay in English, and
`npm test` checks that each translation keeps its placeholders (`%d`, `%s`) and color codes.

## Adding contributed data

Players send their **Contribute data** codes on the website (https://spotter.fantasyglassui.com/#send). The
`worker/` folder is the small Cloudflare Worker that takes them (it checks each code, rate-limits by a hashed
address and keeps no personal data). Each night the **Players' data** job (`.github/workflows/contributions.yml`)
copies new codes into `contributions/` (`tools/fetch_contributions.js`), merges them into `Community.lua`, runs the
tests and opens a pull request: look it over with `node tools/review_contributions.js contributions review.html`
and merge it. Your own saved data counts too: `node tools/saved_code.js <WTF/.../SavedVariables/FantasyGlassSpotter.lua>
contributions/saved-<date>.txt` makes the same code the add-on would, then merge as usual.
The data from QuestieDB is rebuilt once a month by a GitHub job (Actions > Update data from QuestieDB),
which opens a pull request when anything changed. To take in a newer WoW Forever data pack (one comes out
each night at https://wowaddons.gg/petit-oeil), unzip it and run
`python3 tools/import_wowforever.py <pack>/wowforever.sqlite FantasyGlassSpotter_Data <QuestieDB checkout>`
(the QuestieDB checkout tells which object is which herb or vein; without it, nodes are skipped).
See `contributions/README.md`.

## Reporting problems

Open an issue with the **Bug report** form. In the game, **Report a problem** (Settings, or `/fgs bug`)
builds a report you can copy straight into it.

## Data and license

The spawn, route, loot, node and name data comes from
[QuestieDB](https://github.com/Questie/QuestieDB): Classic Era data converted to WoW Forever
coordinates by the QuestieDB team.

Creatures, spots, ranks, levels and drop chances seen on WoW: Forever come from the
**WoW Forever Community Data Pack by [WowAddons](https://wowaddons.gg/data) and its contributors**, under
[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) (`FantasyGlassSpotter_Data/Forever.lua`, made
by `tools/import_wowforever.py`). For the full data, go to https://wowaddons.gg/data. The pack's full license,
with its three parts, is in `FantasyGlassSpotter_Data/ForeverPackLicense.txt`:

- Players' observations (creatures, objects, positions, loot, and the names of items the game's files lack)
  are CC BY 4.0. These are all Spotter takes from the pack.
- The pack's Blizzard client data (zones, spells, client item names and so on) is not CC BY and grants no
  rights: Spotter doesn't bundle it. Items the game names are named in game (`C_Item.GetItemNameByID`).
- Its add-on templates (MIT) aren't used.

Updating from a new pack: `python3 -I tools/import_wowforever.py <pack .zip> FantasyGlassSpotter_Data <QuestieDB checkout>`.
It checks the zip (one LICENSE.txt, README.md and wowforever.sqlite, size limits), opens the database
read-only with `trusted_schema` off after an integrity check, refreshes `Forever.lua` and copies the pack's
license. Review the change with `git diff` before committing.

Your own sightings, the Spotter network and players' contributions fill the remaining gaps.

The data is used under the GNU GPL v3, as QuestieDB's maintainers allow, so Fantasy Glass Spotter is
licensed under the **GNU General Public License v3**: see [LICENSE](LICENSE).
Copyright (c) 2026 DustyMouse.

OpenMap and Fantasy Glass UI support use their public APIs; none of their code is included in the add-on.
The website's world map (`site/map/`, not part of the add-on) uses [OpenMap](https://openmap.world/)'s zone art
(MIT, `site/map/LICENSE-OpenMap.txt`; the painted pieces between zones are by Santiago Reyes, used by OpenMap with
his permission; map art © Blizzard Entertainment) and [Leaflet](https://leafletjs.com/) (BSD 2-clause,
`site/map/leaflet/LICENSE.txt`). Zone positions come from the game's UiMapAssignment table (`tools/mapdata`). The fonts in
`FantasyGlassSpotter/Media/Fonts` (Inter, Cinzel, Space Grotesk and JetBrains Mono) are under the SIL Open Font
License (see the `*-OFL.txt` files there).
