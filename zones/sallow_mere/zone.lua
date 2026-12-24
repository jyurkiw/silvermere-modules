-- The Sallow Mere (design/story.md), levels 20 to 28, on the east road out of Fourways. Every file of the zone's requires this one.
--
--   tide.lua   the one clock the water keeps, and the ways that hang on it
--   kit.lua    how rooms are filled, and what in them can be read
--   areas/     the rooms, a part to a file
--   monsters/  items/  story/  bosses/  events/

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local realm = sm.require('packs.realm.realm')

return realm.zone{ pack = 'sallow_mere', name = 'The Sallow Mere', road = 'east_road' }
