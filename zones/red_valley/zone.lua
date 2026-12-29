-- The Red Valley (design/story.md): the southeast road's zone, levels 10 to 16. Every file of the pack that needs its
-- rooms gets the zone from here.
--
--   areas/     the rooms, a sub-zone to a file or two
--   monsters/  the bosses, and the people
--   items/     gear, quest things and the shops
--   story/     the quests, and what's asked of whom
--   events/    the fall in the cutting, and the night of the supper
--
-- genindex 1000-1999 is the zone's, ten to a sub-zone's kinds: the Diggings' are 1000 on, Redford's 1010, the Orchards' 1020, the Pits' 1030, the
-- Gardens' 1040, the House's 1050 and the Barrows' 1060. The elites are the last of each, 8 and 9: a room that shouldn't have one stops at 7.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'red_valley', name = 'The Red Valley', road = 'southeast_road' }
