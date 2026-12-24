-- The Red Valley (design/story.md): the southeast road's zone, levels 10 to 16. Every file of the pack that draws rooms
-- or needs their numbers gets the zone from here.
--
--   areas/     the rooms, a sub-zone to a file or two
--   monsters/  the kinds of each sub-zone, and the people
--   items/     gear, quest things and the shops
--   story/     the quests, and what's asked of whom
--   events/    the fall in the cutting, and the night of the supper
--
-- genindex 1000-1999 is the zone's, ten to a sub-zone's kinds: monsters/common.lua has the list.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
