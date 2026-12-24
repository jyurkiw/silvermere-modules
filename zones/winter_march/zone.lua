-- The Winter March (design/story.md): the pass north of Fourways, and what's on the far side of it.
--
-- Returns the zone every other file of the pack draws on.

local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'winter_march', name = 'The Winter March', road = 'pass_road' }
