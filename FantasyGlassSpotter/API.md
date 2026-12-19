# Fantasy Glass Spotter API

For authors of other add-ons. Fantasy Glass Spotter knows where about 6,500 mobs spawn (its bundled
database, the player's own sightings, friends' and group sightings, and spots from other add-ons),
rares and their respawn times, and where herbs, ore and chests are. `FantasyGlassSpotter_API` lets
your add-on read all of it and hear about sightings as they happen.

```
## OptionalDeps: FantasyGlassSpotter
```

```lua
local FGS = FantasyGlassSpotter_API
if not (FGS and FGS.VERSION >= 1) then return end

for _, s in ipairs(FGS.GetSpawns(6500) or {}) do
    print(s.mapID, s.x, s.y, s.source) -- 1449 0.512 0.334 database
end
FGS.RegisterCallback("RARE_SPOTTED", function(event, npcID, name, mapID, x, y, source)
    print(name .. " is up!")
end)
```

## The rules

- Functions take their arguments with a dot or a colon alike (`FGS.GetMob(id)` or `FGS:GetMob(id)`).
- Wrong arguments return `nil` and a short reason; nothing raises an error.
- Tables you get are copies: changing them changes nothing in Spotter.
- Coordinates are 0 to 1, on `uiMapID` maps (`C_Map`).
- Your callbacks run inside `pcall`. Their errors show in Spotter's `/fgs report`.
- `VERSION` only goes up when something is added; nothing here changes meaning within a version.

## Functions

| Function | Returns |
|---|---|
| `GetVersion()` | `{ api, addon, language }` |
| `GetMob(npcID)` | `{ npcID, name, minLevel, maxLevel, rank, friendly, subName, tracked, watched, respawn, respawnSamples, maps }`, where `maps = { [mapID] = spots }` and `respawn` is the median respawn time in seconds (or `nil`) |
| `GetSpawns(npcID [, mapID])` | list of `{ mapID, x, y, seen, source }`; `source` is `"mine"`, `"shared"`, `"database"` or another add-on's name; `seen` is how often the player saw it there |
| `GetNearestSpawn(npcID)` | `mapID, x, y, yards` (the nearest spot on the player's map, else the most seen; `yards` only on the player's map) |
| `FindMobs(text [, limit])` | list of `{ npcID, name }`, best first (names in the player's language and in English, or an NPC ID) |
| `GetDropRate(itemID, npcID)` | `chance` (0-1), `drops`, `kills` from what players looted (the WoW Forever data pack), or `nil` |
| `GetSkinning(npcID)` | list of `{ itemID, chance, skinned }`, most likely first, from what players skinned (the WoW Forever data pack) |
| `GetMarketPrice(itemID)` | copper each, `"ah"` (Auction House scan) or `"vendor"`, and the scan's age in seconds; `nil` when unknown |
| `GetGoldPerHour()` | the gold-per-hour session: copper an hour (`nil` in its first minute), copper so far, seconds counted |
| `GetLiveRares()` | rares whose minimap marker is up now: list of `{ npcID, name, mapID, x, y }` |
| `GetRareLog([limit])` | rares seen, newest first: list of `{ npcID, name, time, mapID, x, y, source }` |
| `GetNodeTypes([kind])` | herb, ore and chest names (`kind` = `"herb"`, `"ore"` or `"chest"`) |
| `GetNodes(name [, mapID])` | list of `{ mapID, x, y }` |
| `IsTracked(npcID)` | `true` or `false` |
| `Track(npcID)`, `Untrack(npcID)` | `true` (the player sees it in chat, as if they'd done it) |
| `ShowOnMap(npcID)` | `true`: shows the mob's spots on the world map without tracking it |
| `RegisterCallback(event, fn)` | a handle; `fn(event, ...)` |
| `UnregisterCallback(handle)` | `true` or `false` |

## Events

| Event | Arguments after the event name |
|---|---|
| `SIGHTING` | `npcID, mapID, x, y, source` (`"mine"` or `"shared"`) |
| `RARE_SPOTTED` | `npcID, name, mapID, x, y, source` (`"marker"`, `"nameplate"`, `"target"` or the group member's name) |
| `ALERT` | `npcID, kind, mapID, x, y`: Spotter just alerted the player (`kind`: `"rare"`, `"group"`, `"tracked"` or `"soon"`) |
| `TRACKED_CHANGED` | `npcID, tracked` |

## Spots from other add-ons

Spotter also reads spawn spots from these add-ons when they're installed, and shows them where the
player and the database have none (Settings > Spots from other add-ons):

- **Questie**: its NPC spawns.
- **AetherGuide**: where its guide places an NPC.

Spotter registers with **AetherGuide** too, as an extension named `FantasyGlassSpotter` that gives
NPC facts: `map`, `x`, `y`, `minLevel`, `maxLevel`, `respawnSeconds` and `rank`.
