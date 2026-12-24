-- The High Fells (design/story.md): the northwest road's zone, levels 33 to 42, on the far side of a gorge. Every file of the pack that
-- draws rooms or needs their numbers gets the zone from here.
--
--   fells.lua  what the areas are drawn with, and the ways from each to the next
--   areas/     the rooms, a sub-zone to a file or two
--   monsters/  the kinds of each sub-zone, and the people
--   items/     gear, the story's things, the shops
--   story/     the quests, the crossing, the bosses' tricks
--   events/    the lifting, the storm and the flight

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'high_fells', name = 'The High Fells', road = 'northwest_road' }
