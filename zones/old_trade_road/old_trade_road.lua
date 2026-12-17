-- The Old Trade Road (design/old_trade_road.md): a new map west of Silvermere.
--
--   * room 1/47, the intersection of Westwall St. and Crown St., becomes the Western Gate,
--     with a new exit west
--   * west of the gate the Old Trade Road starts, on a map of its own (18, the first map
--     the game doesn't use)
--
-- Only the gate and the road's first room so far. The rest of the road comes later.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

-- local M data table for this module, returned at the end
local M = {}

-- the new map: its number is given the first time and kept in ids.lock
M.MAP = sm.id.map('old_trade_road')
M.GATE = { map = 1, room = 47 }

-- the road's monsters, a file each under monsters/; each answers its monster's number
M.GOBLIN_TRIBESMAN = sm.require('packs.old_trade_road.monsters.goblin_tribesman')
M.ROYAL_ARMY_SOLDIER = sm.require('packs.old_trade_road.monsters.royal_army_soldier')
M.ROYAL_ARMY_WITCHUNTER = sm.require('packs.old_trade_road.monsters.royal_army_witchunter')
M.ROYAL_ARMY_ARCHER = sm.require('packs.old_trade_road.monsters.royal_army_archer')
M.ROYAL_ARMY_ENGINEER = sm.require('packs.old_trade_road.monsters.royal_army_engineer')
M.CARNIVEROUS_GIANT_CICADA = sm.require('packs.old_trade_road.monsters.carniverous_giant_cicada')

-- the road's rooms as a graph: the gate and the road are added to it, then defined
local road = rb.graph()

-- The gate is a stock room, so it joins the graph by its map and number, and define changes
-- it (its name, its description, its new exit west) rather than making it. Its stock exits
-- north, south and east stay.
--
-- A description is one paragraph, written as a long string ([[...]]): its line breaks
-- count as spaces, so the lines here needn't match the room's. The definition wraps it to
-- the room's lines, and the game indents it when it shows it.
rb.existing(road, 'gate', M.GATE, { name = 'Western Gate',
    desc = [[Before you stands the Western Gates of Silvermere. Smaller than the Main gates
        across the city, they stand over ten feet high, and are made of three foot thick,
        steel-banded hardwood. A guard tower stands north of the gate, manned by a lone
        sentry. Westwall St. continues to the north and south, while Crown street angles
        off to the east.]],
    spawn = rb.lair{
        type = 'arena-spawn',
        group = 'Wanderer',
        monsters = { M.ROYAL_ARMY_SOLDIER, M.ROYAL_ARMY_ARCHER, M.ROYAL_ARMY_ENGINEER,
                     M.ROYAL_ARMY_WITCHUNTER },
        min = 6, max = 6, per_round = 6,
        regendelay = 10 }
    })

local road_path = {
    rb.W, rb.W, rb.W, rb.W, rb.W,
    rb.NW, rb.N, rb.N, rb.NW, rb.NW, rb.W, rb.NW,
    rb.N, rb.N, rb.N, rb.N, rb.N, rb.N, rb.N, rb.N,
    rb.NW, rb.W, rb.W, rb.W, rb.NW,
    rb.N, rb.N, rb.N,
    rb.W, rb.W, rb.W,
    rb.NW, rb.NW
}

local addendum_text = {
    ['dogs'] = 'Flies swarm the rotting carcas of a farmer\'s cow that lies nearby; food for wild dogs.',
    ['goblin_bushes'] = 'Dead bushes are stacked conspicuously by the side of the road as though something were using them to hide.',
    ['cicada_singing'] = 'You can hear the soft sound of a low stringed instrument in the distance.'
}

local road_adendiums = {
    [2] = addendum_text['dogs'],
    [4] = addendum_text['goblin_bushes'],
    [7] = addendum_text['cicada_singing'],
    [9] = addendum_text['cicada_singing'],
    [19] = addendum_text['cicada_singing'],
    [21] = addendum_text['cicada_singing'],
    [23] = addendum_text['cicada_singing'],
}

local base_room_desc = 
    ([[The old trade road continues west, its paving stones worn smooth by generations
    of wagon wheels. To the east lies the road back to the city of Silvermere and
    open fields spread out around you.]]):gsub("%s+", " ")
local verb_list = { 'runs', 'spreads out'}
local base_room_exit_desc =
    (' The road %s into the distance to the %s.')
local base_room_exit_addt = ', the %s'
local base_room_exit_addt_final = ', and the %s'

-- JUMP EAST or JUMP WEST, from anywhere on the bridge: over the railing into the Silver
-- River, which carries the jumper to one of two stretches of it, by weight
local function jump_into_the_river()
    return {
        jump = {
            usage = 'Jump which way? East or west, over the railing into the river.',
            ways = {
                east = {
                    to = { { map = 1, room = 2377, weight = 40 },
                           { map = 1, room = 2378, weight = 60 } },
                    you = 'You climb the east railing and leap into the Silver River!',
                    room = '%s climbs the east railing and leaps into the river!',
                    arrive = '%s plunges into the river from the bridge above!',
                },
                west = {
                    to = { { map = 1, room = 2381, weight = 60 },
                           { map = 1, room = 2370, weight = 40 } },
                    you = 'You climb the west railing and leap into the Silver River!',
                    room = '%s climbs the west railing and leaps into the river!',
                    arrive = '%s plunges into the river from the bridge above!',
                },
            },
        },
    }
end

-- A room of the Western Bridge: its name, its own description, JUMP, and a spawn: the
-- road's wanderers unless it's given one
local function bridge_room(id, desc, spawn)
    return {
        id = id,
        name = 'The Western Bridge',
        desc = desc,
        spawn = spawn or rb.spawn_group{ group = 'Wanderer' },
        commands = jump_into_the_river(),
    }
end

-- the road leaves the gate westward, joined to it both ways
rb.path(road, {
    path = road_path,
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    path_addendum_list = road_adendiums,
    -- every room is a Wanderer room; two of them are lairs: the wild dogs by the dead cow,
    -- and the goblin in the bushes
    spawn = rb.spawn_group{ group = 'Wanderer' },
    -- rooms 12 to 14 are the Western Bridge, rooms of their own in the middle of the road:
    -- they take nothing of the road's (name, description, spawning), only what they give here
    path_room_list = {
        [14] = bridge_room('western_bridge_south',
            [[The old trade road gives way to a sturdy wooden bridge over the Silver River. Its
              planks have seen better days, and the railings sag in places. Further out on the
              bridge, royal army soldiers stand guard.]]),
        -- the middle of the bridge, where the squad keeps watch over the engineer
        [15] = bridge_room('western_bridge',
            [[This sturdy wooden bridge has seen better days, but a squad of royal army
              soldiers stand guard as a royal engineer studies the bridge, taking stock of what
              repairs are necessary.]],
            -- three while a player is here: always the engineer, and soldiers and archers
            -- guarding him; a kill holds the next spawn back 5 minutes, so a squad cut down
            -- stays down a while
            rb.lair{ type = 'arena-spawn', group = 'Wanderer',
                always = { M.ROYAL_ARMY_ENGINEER },
                monsters = { M.ROYAL_ARMY_SOLDIER, M.ROYAL_ARMY_WITCHUNTER, M.ROYAL_ARMY_ARCHER },
                min = 3, max = 3, per_round = 3, regendelay = 5 }),
        [16] = bridge_room('western_bridge_north',
            [[The sturdy wooden bridge ends here, its last planks resting on a stone footing
              set into the riverbank. Behind you, royal army soldiers stand guard over the
              bridge.]]),
    },
    path_spawn_list = {
        [2] = rb.lair{ group = 'Wanderer', genmonster = 50, maxmonsters = 2, regendelay = 3 },
        [4] = rb.lair{ group = 'Wanderer', genmonster = M.GOBLIN_TRIBESMAN, maxmonsters = 1, regendelay = 1 },
        [8] = rb.lair{ group = 'Wanderer', genmonster = M.CARNIVEROUS_GIANT_CICADA, maxmonsters = 1, regendelay = 1 },
        [10] = rb.lair{ group = 'Wanderer', genmonster = 50, maxmonsters = 1, regendelay = 2 },
        [20] = rb.lair{ group = 'Wanderer', genmonster = M.CARNIVEROUS_GIANT_CICADA, maxmonsters = 2, regendelay = 1 },
        [22] = rb.lair{ group = 'Wanderer', genmonster = M.CARNIVEROUS_GIANT_CICADA, maxmonsters = 2, regendelay = 1 }
    },
    room_blueprints = {
        room_desc = base_room_desc,
        verb_list = verb_list,
        room_exit_desc = base_room_exit_desc,
        room_exit_addt = base_room_exit_addt,
        room_exit_addt_final = base_room_exit_addt_final
    }
})

-- The orc hole: a sinkhole at the end of the road, northwest of trade_road_33, filled as an
-- arena is. Each combat round
-- while players are in it, it spawns up to 2 monsters from the list, until it holds one a
-- player (at least 2, at most 5).
M.ORC_HOLE_MONSTERS = { 50, 6, 48, 18, 479, M.GOBLIN_TRIBESMAN }  -- wild dog, orc rogue,
                       -- dark goblin archer, orc sentry, half-orc sentry, goblin tribesman
rb.side_room(road, 'trade_road_33', rb.NW, {
    id = 'orc_hole_1',
    name = 'The Old Trade Road',
    desc = [[A large sinkhole has opened up beside the road, and a small cave leads down. The
      sound of war chants echoes from within. The road returns to the southeast.]],
    spawn = rb.lair{ type = 'arena-spawn', group = 'Wanderer', monsters = M.ORC_HOLE_MONSTERS,
        min = 2, max = 5, per_round = 2 },
})

rb.define(road, { pack = 'old_trade_road', map = M.MAP })

return M