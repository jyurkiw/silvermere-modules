-- The realm past Fourways (README.md): what its zone packs have in common.
--
--   local realm = sm.require('packs.realm.realm')
--   local zone = realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
--   local story = realm.story('red_valley')
--
-- realm.zone (atlas.lua) knows a zone's rooms by name, tag and place, on one grid all the zones share, and refuses one that's
-- outside the zone's own wedge of it or on top of another. realm.story (story.lua) makes quests of kills, things to
-- bring and places to see, and remembers them for the other zones.
--
-- Installed alone it changes nothing.

local sm = sm or require('tools.mock_sm.mock_sm')

local atlas = sm.require('packs.realm.atlas')
local story = sm.require('packs.realm.story')

return {
    ROADS = atlas.ROADS,
    zone = atlas.zone,
    zones = atlas.zones,
    installed = atlas.installed,
    story = story.for_pack,
    has = story.has,
    mark = story.mark,
    answers = story.answers,
    unanswered = story.unanswered,
}
