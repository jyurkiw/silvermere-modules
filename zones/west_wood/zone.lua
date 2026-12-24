-- The Shut Wood (design/story.md): every file of the zone's requires this one for the zone.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'west_wood', name = 'The Shut Wood', road = 'west_road' }
