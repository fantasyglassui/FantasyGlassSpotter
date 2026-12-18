-- Fantasy Glass Spotter: translations
-- Every text the add-on shows goes through L["English text"]. The files in Locales\ translate them for
-- the game's language; anything a file doesn't translate stays in English.

local ADDON, ns = ...

ns.L = setmetatable({}, { __index = function(_, key) return key end })
ns.language = GetLocale and GetLocale() or "enUS"
