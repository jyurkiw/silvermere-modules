-- The ruinied farmstead (design/ruined_farmstead.md): walk from room 19 of the road NE and follow the
-- lane to the yard and the farmhouse.
--
-- Here are the farmhouse and the path behind it. The bulls' pasture is bull_yard.lua, the barn farm/barn.lua
-- and the pond farm/pond.lua (design/farm.md).
--
-- Returns add(road): adds the farm to the road's graph. old_trade_road.lua calls it after the road, since
-- the lane starts from the road's fork.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local build_bull_yard = sm.require('packs.old_trade_road.bull_yard').build
local build_barn = sm.require('packs.old_trade_road.farm.barn')
local build_pond = sm.require('packs.old_trade_road.farm.pond').build
sm.require('packs.old_trade_road.farm.bloods')

local TRIBESMAN = sm.require('packs.old_trade_road.monsters.goblin_tribesman')
local HUNTSMAN = sm.require('packs.old_trade_road.monsters.goblin_huntsman')
local RUSTLER = sm.require('packs.old_trade_road.monsters.goblin_rustler')
local CICADA = sm.require('packs.old_trade_road.monsters.carniverous_giant_cicada')
local RAVENS = sm.require('packs.old_trade_road.monsters.murder_of_ravens')
local BLOOD = sm.require('packs.old_trade_road.monsters.animated_bloods').BLOOD
-- stock ones: the graveyard's two, and the wild dog
local SKELETON, ZOMBIE, DOG = 11, 12, 50

-- The goblins at the farmer's table and by his fire: there when a player walks in, and again 3 minutes after the
-- last was killed.
local function goblins()
    return rb.lair{ type = 'den', group = 'Wanderer', monsters = { { TRIBESMAN, weight = 4 },
        { HUNTSMAN, weight = 2 }, RUSTLER }, count = { [1] = 1, [2] = 1 }, delay = 3 }
end

-- Nothing lives here, but wanderers may come through.
local QUIET = rb.spawn_group{ group = 'Wanderer', minlevel = 0, maxlevel = 0 }

-- The attic's empty rooms: every third along each row, a step further on in the next, so no two are side by side
-- and one is where the trapdoor comes up.
local ATTIC_W, ATTIC_H = 6, 2
local function attic_gaps()
    local gaps = {}
    for x = 0, ATTIC_W - 1 do
        for y = 0, ATTIC_H - 1 do
            if (x + y) % 3 == 0 then gaps[('%d,%d'):format(x, y)] = QUIET end
        end
    end
    return gaps
end

-- One of the farm's dead in a grown-ups' bedroom, and what has come in to eat the rest.
local function bedroom()
    return rb.lair{ type = 'den', always = { ZOMBIE }, monsters = { DOG, CICADA }, count = 3, delay = 5 }
end

local function build_farm_house(road)
    -- Farmhouse Entrance
    rb.room(road, {
        id = 'olgam_farmstead_farmhouse_entrance',
        name = 'Ruined Farmhouse, Entrance',
        desc = [[A heavy door hangs askew, revealing a hearth with cold embers. The scent of old bread lingers in the air. East leads to a dim kitchen; west opens to a silent hallway.]],
        spawn = QUIET,
        commands = nil,
    })

    -- Farmhouse Kitchen
    rb.side_room(road, 'olgam_farmstead_farmhouse_entrance', rb.E, {
        id = 'olgam_farmstead_farmhouse_kitchen',
        name = 'Ruined Farmhouse, Kitchen',
        desc = [[A massive stew pot sits cold on the hearth, its interior crusted with dried blood.
            Rotten grain lies in a sack, and splatters of red stain the walls. The air reeks of decay and iron.
            The front door, once sturdy oak, lies in ruins; broken down from the inside.]],
        spawn = goblins(),
        commands = nil,
    })

    -- Farmhouse Larder
    rb.side_room(road, 'olgam_farmstead_farmhouse_kitchen', rb.N, {
        id = 'larder',
        name = 'Ruined Farmhouse, Larder',
        desc = [[Rusted canning jars line the walls, their contents spoiled or plundered. A meat hook dangles from the ceiling, the corpse of one of the farmers hangs there,
            half-consumed.]],
        spawn = rb.lair{ type = 'den', monsters = { { ZOMBIE, weight = 2 }, SKELETON },
            count = { [1] = 1, [2] = 2 }, delay = 5 },
    })

    -- Farmhouse Sitting Room
    rb.side_room(road, 'olgam_farmstead_farmhouse_entrance', rb.N, {
        id = 'sitting_room',
        name = 'Ruined Farmhouse, Sitting Room',
        desc = [[A shattered fireplace dominates the room. Broken furniture lies in splinters, and dried blood crusted on the walls. A pair of deer antlers hang
        askew above the fireplace while the remains of a herding dog remain on a spit inside, burned to a crisp and half consumed. A door leading
        behing the farmhouse is in splinters, broken in from the outside.]],
        spawn = goblins(),
    })

    -- Farmhouse Hallway
    rb.path(road, {
        path = { rb.W, rb.W, rb.W, rb.W},
        origin = 'olgam_farmstead_farmhouse_entrance',
        path_id_base = 'olgam_farmstead_farmhouse_hallway_%d',
        path_map_name = 'Ruined Farmhouse, Hallway',
        path_addendum_list = {
            [4] = [[A door leading into the ceiling lies open, and a cool draft flows into
            the hall.]]
        },
        spawn = QUIET,
        room_blueprints = {
            room_desc = [[The hallway lies in ruins: splintered floorboards, shattered lanterns, and dried blood crusted on the walls. Several doors lead to bedrooms.]],
            verb_list = { 'continues', 'continues' },
            room_exit_noun = 'hallway'
        },
    })

    -- Master Bedroom
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_1', rb.N, {
        id = 'olgam_farmstead_farmhouse_master_bedroom',
        name = 'Ruined Farmhouse, Master Bedroom',
        desc = [[A master bed frame lies overturned, its curtains torn. A child's toy horse rests under a broken window.]],
        spawn = bedroom(),
        commands = nil,
    })

    -- Older Boys' Room
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_2', rb.N, {
        id = 'olgam_farmstead_farmhouse_older_boys_room',
        name = 'Ruined Farmhouse, Older Boys\' Room',
        desc = [[Bunk beds creak in the dim light. A rusted sword leans against the wall, its hilt cracked.]],
        spawn = bedroom(),
        commands = nil,
    })

    -- Children's Room
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_3', rb.N, {
        id = 'olgam_farmstead_farmhouse_childrens_room',
        name = 'Ruined Farmhouse, Children\'s Room',
        desc = [[Three small beds sit in a row, their linens tattered. A chalk drawing of a horse adorns the wall.]],
        spawn = rb.lair{ type = 'den', monsters = { BLOOD },
            count = { [1] = 1, [2] = 2, [3] = 3, [4] = 3 }, delay = 10 },
        commands = nil,
    })

    -- Farmhouse Study
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_4', rb.N, {
        id = 'olgam_farmstead_farmhouse_study',
        name = 'Ruined Farmhouse, Study',
        desc = [[A single chair sits by a desk cluttered with ledgers and maps. A child's math tablet rests on the edge, half-erased.]],
        spawn = QUIET,
        commands = nil,
    })

    -- Farmhouse Attic
    rb.grid(road, {
        width = ATTIC_W, height = ATTIC_H,
        origin = 'olgam_farmstead_farmhouse_hallway_4', direction = rb.U,
        entry = { x = 0, y = 0 },
        grid_id_base = 'olgam_farmstead_farmhouse_attic_%d_%d',
        grid_map_name = 'Ruined Farmhouse, Attic',
        grid_addendum_list = {
            ['5,0'] = [[A cracked window frames the withered corn field, the stalks bending in the
            wind.]]
        },
        spawn = rb.lair{ type = 'den', group = 'Wanderer', monsters = { { TRIBESMAN, weight = 3 },
            { CICADA, weight = 3 }, { RAVENS, weight = 2 } }, count = { [1] = 2, [2] = 1 }, chance = 50, delay = 5 },
        grid_spawn_list = attic_gaps(),
        room_blueprints = {
            room_desc = [[A cramped crawlspace filled with dust and rot. Rusted tools hang 
                from the ceiling, and a broken ladder creaks underfoot. An od royal army
                banner hangs on the wall proclaiming a glorious youth as faded as the banner.]],
            verb_list = { 'continues', 'spreads out' },
            room_exit_noun = 'attic'
        }
    })
end

-- Whatever has got hold of the path behind the house.
local function pack_of()
    return rb.lair{ type = 'den', group = 'Wanderer', monsters = { TRIBESMAN, DOG, CICADA },
        count = { [2] = 2, [3] = 1 }, delay = 4 }
end

local function build_farm_yard(road)
    rb.room(road, {
        id = "olgam_farmstead_cornfield_entrance",
        name = "Cornfield Entrance",
        desc = [[Tall stalks of corn tower like green sentinels, their leaves whispering in the
            wind. Crows caw from unseen perches, their calls echoing unnaturally. Empty
            scarecrow posts stand bare and twisted, their arms reaching out in
            silent desperation.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 5, maxlevel = 8, maxmonsters = 2, regendelay = 3 },
    })

    rb.path(road, {
        path = { rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W }, -- 13 west steps
        origin = "olgam_farmstead_cornfield_entrance",
        to = "olgam_farmstead_barn_entrance",
        path_id_base = "olgam_farmstead_farm_path_%d",
        path_map_name = "Cornfield Path",
        path_addendum_list = {
            [4] = [[A gate stands closed in the fence. It is wedged shut with the brutalized corpse of a goblin.]],
            [7] = [[A broken sword lies in the dirt next to a severed human hand.]],
            [12] = [[The fence ends here. A muddy track follows its west side north, toward the croaking of toads.]]
        },
        path_room_list = {
            [6] = {
                id = 'olgam_farmstead_farm_path_junction_1',
                name = 'Olgam Farmstead Farm Path',
                desc = [[A dilapidated fence stretches east to west, running along the northern
                side of the path behind the farmhouse. A door to the south leads back into the
                farmhouse. A deep bellow echoes from the pasture to the north.]],
            }
        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 6, maxmonsters = 2, regendelay = 3 },
        path_spawn_list = { [2] = pack_of(), [7] = pack_of(), [10] = pack_of() },
        room_blueprints = {
            room_desc = [[A dilapidated fence stretches east to west, running along the northern side of the path behind the farmhouse.
                A deep bellow echoes from the pasture to the north.]],
            verb_list = { "continues", "continues" },
            room_exit_noun = 'path'
        },
    })
    rb.link(road, 'olgam_farmstead_farm_path_junction_1', rb.S, 'sitting_room')
end

return function(road)
    build_farm_house(road)
    build_farm_yard(road)
    build_bull_yard(road)  -- bull_yard.lua
    build_barn(road)       -- farm/barn.lua
    build_pond(road)       -- farm/pond.lua
    -- the corn maze is maze/maze.lua's, defined after the road
    rb.link(road, 'olgam_farmstead_cornfield_entrance', rb.E, 'olgam_cornfield_maze_0_0', { one_way = true })
end
