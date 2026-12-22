-- The ruinied farmstead (design/ruined_farmstead.md): walk from room 19 of the road NE and follow the
-- lane to the yard and the farmhouse.
--
-- Returns add(road): adds the camp and the trail to the road's graph. old_trade_road.lua calls
-- it after the road, since the trail starts from trade_road_6.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local BULLS = sm.require('packs.old_trade_road.monsters.olgam_bulls')

local function build_farm_house(road)
    -- Farmhouse Entrance
    rb.room(road, {
        id = 'olgam_farmstead_farmhouse_entrance',
        name = 'Ruined Farmhouse, Entrance',
        desc = [[A heavy door hangs askew, revealing a hearth with cold embers. The scent of old bread lingers in the air. East leads to a dim kitchen; west opens to a silent hallway.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        commands = nil,
    })

    -- Farmhouse Kitchen
    rb.side_room(road, 'olgam_farmstead_farmhouse_entrance', rb.E, {
        id = 'olgam_farmstead_farmhouse_kitchen',
        name = 'Ruined Farmhouse, Kitchen',
        desc = [[A massive stew pot sits cold on the hearth, its interior crusted with dried blood.
            Rotten grain lies in a sack, and splatters of red stain the walls. The air reeks of decay and iron.
            The front door, once sturdy oak, lies in ruins; broken down from the inside.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        commands = nil,
    })

    -- Farmhouse Larder
    rb.side_room(road, 'olgam_farmstead_farmhouse_kitchen', rb.N, {
        id = 'larder',
        name = 'Ruined Farmhouse, Larder',
        desc = [[Rusted canning jars line the walls, their contents spoiled or plundered. A meat hook dangles from the ceiling, the corpse of one of the farmers hangs there,
            half-consumed.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
    })

    -- Farmhouse Sitting Room
    rb.side_room(road, 'olgam_farmstead_farmhouse_entrance', rb.N, {
        id = 'sitting_room',
        name = 'Ruined Farmhouse, Sitting Room',
        desc = [[A shattered fireplace dominates the room. Broken furniture lies in splinters, and dried blood crusted on the walls. A pair of deer antlers hang
        askew above the fireplace while the remains of a herding dog remain on a spit inside, burned to a crisp and half consumed. A door leading
        behing the farmhouse is in splinters, broken in from the outside.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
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
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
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
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        commands = nil,
    })

    -- Older Boys' Room
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_2', rb.N, {
        id = 'olgam_farmstead_farmhouse_older_boys_room',
        name = 'Ruined Farmhouse, Older Boys\' Room',
        desc = [[Bunk beds creak in the dim light. A rusted sword leans against the wall, its hilt cracked.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        commands = nil,
    })

    -- Children's Room
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_3', rb.N, {
        id = 'olgam_farmstead_farmhouse_childrens_room',
        name = 'Ruined Farmhouse, Children\'s Room',
        desc = [[Three small beds sit in a row, their linens tattered. A chalk drawing of a horse adorns the wall.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        commands = nil,
    })

    -- Farmhouse Study
    rb.side_room(road, 'olgam_farmstead_farmhouse_hallway_4', rb.N, {
        id = 'olgam_farmstead_farmhouse_study',
        name = 'Ruined Farmhouse, Study',
        desc = [[A single chair sits by a desk cluttered with ledgers and maps. A child's math tablet rests on the edge, half-erased.]],
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        commands = nil,
    })

    -- Farmhouse Attic
    rb.grid(road, {
        width = 6, height = 2,
        origin = 'olgam_farmstead_farmhouse_hallway_4', direction = rb.U,
        entry = { x = 0, y = 0 },
        grid_id_base = 'olgam_farmstead_farmhouse_attic_%d_%d',
        grid_map_name = 'Ruined Farmhouse, Attic',
        grid_addendum_list = {
            ['5,0'] = [[A cracked window frames the withered corn field, the stalks bending in the
            wind.]]
        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        room_blueprints = {
            room_desc = [[A cramped crawlspace filled with dust and rot. Rusted tools hang 
                from the ceiling, and a broken ladder creaks underfoot. An od royal army
                banner hangs on the wall proclaiming a glorious youth as faded as the banner.]],
            verb_list = { 'continues', 'spreads out' },
            room_exit_noun = 'attic'
        }
    })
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
        path = { rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W, rb.W }, -- 12 west steps
        origin = "olgam_farmstead_cornfield_entrance",
        to = "olgam_farmstead_barn_entrance",
        path_id_base = "olgam_farmstead_farm_path_%d",
        path_map_name = "Cornfield Path",
        path_addendum_list = {
            [4] = [[A gate stands closed in the fence. It is wedged shut with the brutalized corpse of a goblin.]],
            [7] = [[A broken sword lies in the dirt next to a severed human hand.]]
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
        room_blueprints = {
            room_desc = [[A dilapidated fence stretches east to west, running along the northern side of the path behind the farmhouse.
                A deep bellow echoes from the pasture to the north.]],
            verb_list = { "continues" },
            room_exit_noun = 'path'
        },
    })
    rb.link(road, 'olgam_farmstead_farm_path_junction_1', rb.S, 'sitting_room')

    rb.grid(road, {
        width = 6, height = 3,
        origin = 'olgam_farmstead_farm_path_11', direction = rb.W,
        entry = { x = 5, y = 1 },
        grid_id_base = 'olgam_farmstead_barn_%d_%d',
        grid_map_name = 'Ruined Farmstead, Barn',
        grid_addendum_list = {
        },
        grid_room_list = {
            ['5,1'] = {
                id = 'olgam_farmstead_barn_entrance',
                name = 'The Ruined Barn Entrance',
                desc = [[The barn's interior is dark and smells of a mix of maneuer, horses, and blood. This barn once housed stalls for eight horses, and now houses nothing 
                    but rotting meat.]],
                spawn = nil,
            }
        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 6, maxmonsters = 2, regendelay = 3 },
        room_blueprints = {
            room_desc = [[A cramped crawlspace filled with dust and rot. Rusted tools hang 
                from the ceiling, and a broken ladder creaks underfoot. An od royal army
                banner hangs on the wall proclaiming a glorious youth as faded as the banner.]],
            verb_list = { 'continues', 'spreads out' },
            room_exit_noun = 'attic'
        }
    })
end

local function build_bull_yard(road)
    rb.grid(road, {
        width = 12, height = 8,
        origin = 'olgam_farmstead_farm_path_junction_1', direction = rb.N,
        entry = { x = 5, y = 0},
        grid_id_base = 'olgam_bull_yard_%d_%d',
        grid_map_name = 'Ruined Farmstead, Fenced Field',
        grid_addendum_list = {

        },
        grid_room_list = {

        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 8, maxmonsters = 2, regendelay = 3 },
        grid_spawn_list = {
            ['6,4'] = rb.lair{ group = 'Wanderer', genmonster = BULLS.bull, maxmonsters = 1, regendelay = 2 },
        },
        room_blueprints = {
            room_desc = [[A sturdy wooden fence of dark, weathered oak, its planks reinforced with iron, once a
                symbol of the farm's resilience. The air reeks of trampled grass and fresh blood, the latter
                pooling in earth tramled to bloody mud. Flies buzz around the remains of goblins.]],
            verb_list = { 'turns', 'spreads out' },
            room_exit_noun = 'yard'
        }
    })
end

local function build_cornfield_maze(road)
    rb.grid(road, {
        width = 20, height = 20,
        origin = 'olgam_farmstead_cornfield_entrance', direction = rb.E,
        entry = { x = 0, y = 0 },
        grid_id_base = 'olgam_cornfield_maze_%d_%d',
        grid_map_name = 'Ruined Farmstead, Corn Maze',
        grid_addendum_list = {

        },
        grid_room_list = {

        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 8, maxmonsters = 2, regendelay = 3 },
        grid_spawn_list = {
            ['10,10'] = rb.lair{ group = 'Wanderer', genmonster = BULLS.drunk_bull, maxmonsters = 1, regendelay = 2 },
        },
        room_blueprints = {
            room_desc = [[A cornfied spreads out in all directions. The tall stalks of corn blot out the sun and make it difficult to navigate, turning a field
                of grass into a veritable maze that closes in around you. The smell of fermenting and rotting corn fills your nostrils, and the steps of something
                heavy can be heard in the distance.]],
            verb_list = { 'turns', 'spreads out' },
            room_exit_noun = 'yard'
        }
    })
end

return function(road)
    build_farm_house(road)
    build_farm_yard(road)
    build_bull_yard(road)
    build_cornfield_maze(road)
end