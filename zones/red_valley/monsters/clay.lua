-- One clayman in four has something wet in him still, and when he's broken it gets out and goes for whoever did it. A dry one, fired, never has.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local pits = sm.require('packs.red_valley.monsters.pits')

local M = { PCT = 25 }

-- a lair pays for the one in four with it
sm.require('packs.commons.commons').lairs.worth(pits.CLAYMAN, { summons = { { pits.SLIP, M.PCT / 100 } } })

sm.on('monster_loot', function(m, killer)
    if m.number ~= pits.CLAYMAN or not killer or math.random(100) > M.PCT then return end
    if sm.room.spawn(m.map, m.room, { monster = pits.SLIP, no_delay = true, crowd = true }) then
        sm.room.tell(m.map, m.room, 'Something wet slides out of the broken clay, and stands up.', 'red')
    end
end)

return M
