-- The orc shrine (design/orc_shrine.md): GO HOLE from the orc hole leads down to the dark
-- entrance, and north of it is the shadowy shrine, where the orc war-shaman waits.
--
-- Returns add(road): adds the two rooms to the road's graph. old_trade_road.lua calls it after
-- the road, since the way in starts from orc_hole_1.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local WAR_SHAMAN = sm.require('packs.old_trade_road.monsters.orc_war_shaman')
sm.require('packs.old_trade_road.war_shaman_fight')

-- Pitch black: below -200 it reads so, and below -150 nothing can be seen. A torch adds 100
-- for everyone in the room, which is just enough.
local DARK = -225

local HOLE_WORDS = { 'go hole', 'enter hole', 'climb hole' }

return function(road)
    rb.side_room(road, 'orc_hole_1', rb.D, {
        id = 'dark_entrance',
        name = 'Dark Entrance',
        desc = [[The cave closes in a few steps below the sinkhole, and the last of the daylight
          dies on walls slick with damp. Gnawed bones are heaped to either side of a path worn
          smooth by many feet. War chants roll out of the passage to the north. The hole back up
          to the road is a ragged patch overhead.]],
        light = DARK,
        via = rb.command_exit{
            words = HOLE_WORDS,
            you = 'You climb down into the hole, and the dark closes over you.',
            leave = '%s climbs down into the hole.',
            arrive = '%s climbs down out of the light.',
            back = rb.command_exit{
                words = HOLE_WORDS,
                you = 'You haul yourself up through the hole, into the daylight.',
                leave = '%s climbs up through the hole.',
                arrive = '%s climbs up out of the hole.',
            },
        },
    })
    rb.side_room(road, 'dark_entrance', rb.N, {
        id = 'shadowy_shrine',
        name = 'Shadowy Shrine',
        desc = [[Runes cover every wall of this chamber, orc and goblin both, daubed in blood
          still wet enough to glisten. A flat stone, black with old offerings, stands in the
          middle. To the northwest a tunnel once led in here, but its roof has come down and
          choked it with rubble. The only way out is to the south.]],
        light = DARK,
        -- the war-shaman is the room's own monster; the rest of the space is his bodyguards'
        specmon = WAR_SHAMAN, maxmonsters = 6,
        on = {
            -- they come out of the dark, not from a direction
            before_spawn = function(ctx)
                if ctx.monster == WAR_SHAMAN then
                    ctx.arrive = 'The %s rises from behind the altar.'
                else
                    ctx.arrive = 'An %s shoulders out of the shadows!'
                end
            end,
        },
    })
end
