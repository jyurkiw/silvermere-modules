-- The hidden warmage camp (design/warmage_camp.md): GO TRAIL from room 6 of the road, down a
-- warded game trail, to a hidden camp of royal army mages: the camp, its medical tent (the
-- tired priest) and its command tent (Captain Janus, and the map to READ). Old Forde sits at
-- the camp's edge.
--
-- Returns add(road): adds the camp and the trail to the road's graph. old_trade_road.lua calls
-- it after the road, since the trail starts from trade_road_6.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local CAPTAIN_JANUS = sm.require('packs.old_trade_road.monsters.captain_janus')
local TIRED_PRIEST = sm.require('packs.old_trade_road.monsters.tired_priest')
local OLD_FORDE = sm.require('packs.old_trade_road.monsters.old_forde')

-- One friendly NPC in a tent: there while a player is, back 10 minutes after a kill. Nothing
-- else spawns in the camp.
local function camp_npc(npc)
    return rb.lair{ type = 'arena-spawn', group = 'NPC', always = { npc }, monsters = { npc },
        min = 1, max = 1, regendelay = 10 }
end

-- The camp and its tents. They come before the trail, so the trail can end in the camp.
local function add_camp(road)
    rb.room(road, {
        id = 'warmage_camp',
        name = 'Hidden Warmage Camp',
        desc = [[You stand at the edge of a hidden encampment, tucked into a hollow beneath the
          trees. A handful of patched canvas tents huddle around a smouldering cookfire, and robed
          figures move quietly between them. A large tent marked with a red cross stands to the
          south, while a smaller, ramshackle tent leans to the west.]],
        -- Old Forde, on his crate at the camp's edge (the test quest's giver for now)
        spawn = camp_npc(OLD_FORDE),
    })
    rb.side_room(road, 'warmage_camp', rb.S, {
        id = 'medical_tent',
        name = 'Medical Tent',
        desc = [[This large canvas tent reeks of blood, sweat and bitter herbs. Rows of cots line
          the walls, each holding an injured mage, warlock or war mage; some groan softly, while
          others lie terribly still. A handful of priests move between them, changing bandages and
          murmuring prayers, their faces grey with exhaustion.]],
        spawn = camp_npc(TIRED_PRIEST),
    })
    rb.side_room(road, 'warmage_camp', rb.W, {
        id = 'command_tent',
        name = 'Command Tent',
        desc = [[This cramped tent was obviously erected in haste: its canvas sags, and one of its
          poles leans at an alarming angle. A small, flat rock serves as a table in its center, and
          a map of the old road is spread out across it, weighed down at the corners with stones.]],
        spawn = camp_npc(CAPTAIN_JANUS),
        -- READ MAP: only told, nobody moves
        commands = {
            read = {
                usage = 'Read what? The map is spread out on the rock.',
                ways = {
                    map = {
                        you = {
                            'The map shows the Old Trade Road winding west from Silvermere. Neat',
                            'marks in the corner show a detachment of the royal army encamped to the',
                            'northwest, across the Silver River. Further down the road, a big red X',
                            'has been drawn over the old bridge.',
                        },
                        room = '%s studies the map spread out on the rock.',
                    },
                },
            },
        },
    })
end

-- GO TRAIL: a command exit in room 6's southwest slot, never listed (room 6's addendum hints
-- at it). The trail runs SW, W, then W into the camp; its way back to the road is plain.
local function add_trail(road)
    rb.path(road, {
        path = { rb.SW, rb.SW, rb.W, rb.W },
        origin = 'trade_road_6',
        to = 'warmage_camp',
        path_id_base = 'hidden_trail_%d',
        path_map_name = 'Hidden Game Trail',
        path_exit_list = {
            [1] = rb.command_exit{
                words = { 'go trail', 'enter trail', 'walk trail' },
                you = 'You slip off the road and onto a narrow game trail, pushing through the weeds.',
                leave = '%s slips off the road into the weeds, and is gone.',
                arrive = '%s pushes through the weeds onto the trail.',
            },
        },
        room_blueprints = {
            room_desc = ([[You are on a narrow game trail, so overgrown with weeds and brambles
              that you can barely make out the ground beneath your feet. The trees press in close
              on either side. You can feel the wards crackling in the air as you walk.]])
              :gsub('%s+', ' '),
            verb_list = { 'winds', 'pushes on' },
            room_exit_desc = ' The trail %s to the %s.',
            room_exit_addt = ', the %s',
            room_exit_addt_final = ', and the %s',
        },
    })
end

return function(road)
    add_camp(road)
    add_trail(road)
end
