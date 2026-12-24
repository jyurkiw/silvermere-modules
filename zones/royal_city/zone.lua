-- Highcrown, the royal capital (design/story.md), past the gate at the end of the northeast road.
--
-- Returns the zone every other file of the pack draws on.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'royal_city', name = 'Highcrown', road = 'northeast_road' }
