-- The Old Trade Road (design/old_trade_road.md): a new map west of Silvermere, and the pack's
-- main file. The road itself is here, with the Western Bridge and the orc hole, which are part
-- of it; places off it have files of their own, each adding its rooms to the road's graph:
--
--   * western_gate.lua: room 1/47 becomes the Western Gate, where the road starts
--   * warmage_camp.lua: GO TRAIL from room 6 to the hidden warmage camp
--   * road_north.lua: past the orc hole, rooms 34 to 46, to the gorge
--   * goatpath.lua: the old goatpath, from the road's crossing to the Western Bridge
--   * fourways/: over the gorge, the road to the trade post, and the post
--
-- The road is on a map of its own (18, the first map the game doesn't use).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

-- local M data table for this module, returned at the end
local M = {}

-- the new map: its number is given the first time and kept in ids.lock
M.MAP = sm.id.map('old_trade_road')
-- what tools that list maps call it (a server from before sm.define.map does without)
if sm.define.map then sm.define.map { map = M.MAP, name = 'The Old Trade Road' } end
M.GATE = { map = 1, room = 47 }

-- the road's monsters, a file each under monsters/; each answers its monster's number
M.GOBLIN_TRIBESMAN = sm.require('packs.old_trade_road.monsters.goblin_tribesman')
M.ROYAL_ARMY_SOLDIER = sm.require('packs.old_trade_road.monsters.royal_army_soldier')
M.ROYAL_ARMY_WITCHUNTER = sm.require('packs.old_trade_road.monsters.royal_army_witchunter')
M.ROYAL_ARMY_ARCHER = sm.require('packs.old_trade_road.monsters.royal_army_archer')
M.ROYAL_ARMY_ENGINEER = sm.require('packs.old_trade_road.monsters.royal_army_engineer')
M.CARNIVEROUS_GIANT_CICADA = sm.require('packs.old_trade_road.monsters.carniverous_giant_cicada')
M.GIANT_CANE_TOAD = sm.require('packs.old_trade_road.monsters.giant_cane_toad')
-- the room before the bridge: the road's first monsters with spells (the toad's venom is a
-- file of its own)
M.TOAD_VENOM = sm.require('packs.old_trade_road.toad_venom').VENOM
M.GIANT_POISON_TOAD = sm.require('packs.old_trade_road.monsters.giant_poison_toad')
M.GOBLIN_HEXER = sm.require('packs.old_trade_road.monsters.goblin_hexer')

-- the road's rooms as a graph: the gate, the road and the places off it are added to it, then
-- defined
local road = rb.graph()

-- the gate first: the road starts from it
sm.require('packs.old_trade_road.western_gate')(road)

local army_camp = sm.require('packs.old_trade_road.army_camp')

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
    ['cicada_singing'] = 'You can hear the soft sound of a low stringed instrument in the distance.',
    ['game_trail'] = 'You almost miss an old game trail heading to the southwest, as your eyes slide over the break in the foliage without really focusing.'
}

local road_adendiums = {
    [2] = addendum_text['dogs'],
    [4] = addendum_text['goblin_bushes'],
    [6] = addendum_text['game_trail'],
    [7] = addendum_text['cicada_singing'],
    [9] = addendum_text['cicada_singing'],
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

-- The forking path at the lane to the ruined farmstead
local function farmstead_room(id, desc, spawn)
    return {
        id = id,
        name = 'The Farmstead Fork',
        desc = desc or [[You stand on the Old Trade Road, where paving stones are worn smooth by
            wagon wheels. To the east lies the road back to Silvermere and open fields. A
            farmstead lane runs northeast, while smoke rises ominously in the distance. You can
            hear the soft sound of a low stringed instrument in the distance.]],
        spawn = spawn or rb.spawn_group{ group = 'Wanderer' },
        commands = {
            read = {
                usage = 'Read what? There is a sign here with directions on it.',
                ways = {
                    sign = {
                        you = [[The sign bears a message in broken common, "The Olgam Farm - Beef for sale!"]],
                        room = '%s reads the old signpost.'
                    }
                }
            }
        }
    }
end

-- the road leaves the gate westward, joined to it both ways
rb.path(road, {
    path = road_path,
    origin = 'gate',
    path_id_base = 'trade_road_%d',
    path_map_name = 'The Old Trade Road',
    path_addendum_list = road_adendiums,
    -- every room is a Wanderer room, and now and then spawns one of genindex 4 (the goblin
    -- tribesman or the giant cane toad); no stock room is a Wanderer room, so they spawn only
    -- here. The bridge's rooms and the lairs below give their own spawning.
    spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 4, maxmonsters = 1,
        regendelay = 10 },
    -- rooms 14 to 16 are the Western Bridge, rooms of their own in the middle of the road:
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
            -- three while a player is here, or two or four by the camp's supplies (supplies.lua): always the engineer, and soldiers and archers
            -- guarding him; a kill holds the next spawn back 5 minutes, so a squad cut down
            -- stays down a while
            rb.lair{ type = 'arena-spawn', group = 'Wanderer',
                always = { M.ROYAL_ARMY_ENGINEER },
                monsters = { M.ROYAL_ARMY_SOLDIER, M.ROYAL_ARMY_WITCHUNTER, M.ROYAL_ARMY_ARCHER },
                min = 4, max = 4, per_round = 4, regendelay = 5 }),
        [16] = bridge_room('western_bridge_north',
            [[The sturdy wooden bridge ends here, its last planks resting on a stone footing
              set into the riverbank. Behind you, royal army soldiers stand guard over the
              bridge.]]),
        [19] = farmstead_room('olgam_farmstead_fork'),
        [28] = army_camp.GATE,
    },
    path_spawn_list = {
        [2] = rb.lair{ group = 'Wanderer', genmonster = 50, maxmonsters = 2, regendelay = 3 },
        [4] = rb.lair{ group = 'Wanderer', genmonster = M.GOBLIN_TRIBESMAN, maxmonsters = 1, regendelay = 1 },
        [8] = rb.lair{ group = 'Wanderer', genmonster = M.CARNIVEROUS_GIANT_CICADA, maxmonsters = 1, regendelay = 1 },
        [10] = rb.lair{ group = 'Wanderer', genmonster = 50, maxmonsters = 1, regendelay = 2 },
        [12] = rb.lair{ group = 'Wanderer', genmonster = M.GIANT_CANE_TOAD, maxmonsters = 1,
            regendelay = 2 },
        -- the room before the bridge: a giant poison toad and a goblin hexer, one of each;
        -- one killed comes back 4 minutes later
        [13] = rb.lair{ type = 'arena-spawn', group = 'Wanderer',
            always = { M.GIANT_POISON_TOAD, M.GOBLIN_HEXER },
            monsters = { M.GIANT_POISON_TOAD, M.GOBLIN_HEXER },
            min = 2, max = 2, per_round = 2, regendelay = 4 },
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

-- The orc hole: a sinkhole beside the road, northwest of trade_road_33, filled as an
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

-- The Ogram Farmstead lane (farmstead defined in ruined_farmstead.lua)
rb.path(road, {
    path = {
        rb.NE, rb.NE, rb.N, rb.N, rb.N, rb.NE,
        rb.N, rb.N, rb.NE, rb.N, rb.NW, rb.N,
        rb.N, rb.N, rb.NE, rb.N, rb.NE, rb.NW, rb.N,
        rb.N, rb.NW, rb.N
    },
    origin = 'olgam_farmstead_fork',
    to = 'olgam_farmstead_farmhouse_entrance',
    path_id_base = 'olgam_farmstead_lane_%d',
    path_map_name = 'The Old Trade Road',
    path_addendum_list = {
        [4] = [[The body of a farmer lies here, picked half clean and now a meal for maggots.
            A broken pitchfork rests next to the corpse, for all the good it did.]],
        [6] = [[A cow carcas blocks the middle of the lane, forcing you briefly into the corn as you walk past.]],
        [8] = [[A shallow hole is dug behind a nearby boulder, obviously used by goblins to waylay anyone
            approaching from the road.]]
    },
    spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
    path_room_list = {},
    path_spawn_list = {
        [4] = rb.lair{ type = 'arena-spawn', group = 'Wanderer',
            monsters = {M.GIANT_CANE_TOAD, 50, M.CARNIVEROUS_GIANT_CICADA},
             min = 2, max = 2, per_round = 2, regendelay = 2 },
        [6] = rb.lair{ type = 'arena-spawn', group = 'Wanderer',
            monsters = {M.GIANT_CANE_TOAD, 50, M.CARNIVEROUS_GIANT_CICADA},
             min = 2, max = 2, per_round = 2, regendelay = 3},
        [8] = rb.lair{ type = 'arena-spawn', group = 'Wanderer',
            monsters = {M.GIANT_CANE_TOAD, M.GOBLIN_TRIBESMAN, M.GOBLIN_HEXER},
             min = 2, max = 2, per_round = 2, regendelay = 4
        }
    },
    room_blueprints = {
        room_desc = [[Crows screech from broken fences as you walk the lane approaching the farmstead. The air
        smells of decay and old corn. Once bustling, now silent except for wind through skeletal stalks.]],
        verb_list = verb_list,
        room_exit_desc = base_room_exit_desc,
        room_exit_addt = base_room_exit_addt,
        room_exit_addt_final = base_room_exit_addt_final
    }
})

-- places off the road, after it: they start from its rooms
sm.require('packs.old_trade_road.warmage_camp')(road)
sm.require('packs.old_trade_road.ruined_farmstead')(road)
sm.require('packs.old_trade_road.orc_shrine')(road)
sm.require('packs.old_trade_road.road_north')(road)
local goatpath = sm.require('packs.old_trade_road.goatpath')
goatpath.build(road)
army_camp.add(road)
-- last, so that on a new server the road's other rooms keep their numbers
sm.require('packs.old_trade_road.fourways.road').add(road)
local fourways = sm.require('packs.old_trade_road.fourways.town')
fourways.add(road)
sm.require('packs.old_trade_road.fourways.roads_out').add(road)
sm.require('packs.old_trade_road.fourways.tower').add(road)
sm.require('packs.old_trade_road.berserk')

rb.define(road, { pack = 'old_trade_road', map = M.MAP })

-- the corn maze, from its own tables
sm.require('packs.old_trade_road.maze.maze').define()

-- the rooms have their numbers now
sm.require('packs.old_trade_road.bull_yard').ready()
sm.require('packs.old_trade_road.farm.pond').ready()
sm.require('packs.old_trade_road.supplies').ready()
sm.require('packs.old_trade_road.stalkers').ready(goatpath.ROOMS)
goatpath.ready()
army_camp.ready()
fourways.ready()
sm.require('packs.old_trade_road.fourways.siege').ready()
sm.require('packs.old_trade_road.army_services').ready()
sm.require('packs.old_trade_road.forde_quest').ready()
sm.require('packs.old_trade_road.bridge_fight').ready()
sm.require('packs.old_trade_road.knightly_cloak')
sm.require('packs.old_trade_road.farm.girl')
sm.require('packs.old_trade_road.raid.raid')
sm.require('packs.old_trade_road.wagon.wagon')

return M