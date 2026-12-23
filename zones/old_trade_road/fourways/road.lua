-- The way to the trade post (design/trade_town.md, section 2): the merchants' new bridge over the gorge, where the
-- Broken Bridge was, and the 60 rooms of road from there to Fourways' south gate, north and then curving east.
--
--   * trade_road_46: the Broken Bridge, now the new one's south end (its number is the old one's)
--   * gorge_bridge_middle and gorge_bridge_north
--   * north_road_1 to _60. Harder the further you go: the tribes, then orcs with gnoll scouts, then gnolls,
--     hobgoblins and orcs
--
-- The rooms are of the type Lair, which nothing wanders into: what lives here is what the dens hold. The last four
-- rooms have none, and are kept for the war bands around the post.
--
-- Returns { SOUTH_END, NORTHERN, add(road) }: SOUTH_END is room 46, for road_north.lua's path. NORTHERN are the stock
-- gnolls and hobgoblin by name. add is called after everything else on the road, so that on a new server the rooms
-- made before keep their numbers.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local fighters = sm.require('packs.old_trade_road.monsters.tribe_fighters')
local MERCENARY = sm.require('packs.old_trade_road.monsters.half_orc_mercenary')
local GOBLIN, ORC, BERSERKER = fighters.GOBLIN_WARRIOR, fighters.ORC_WARRIOR, fighters.ORC_BERSERKER
local ORC_SENTRY = 18   -- the stock one

local M = {}

-- the stock ones, of the Dragon's Teeth Hills
M.NORTHERN = { GNOLL_SCOUT = 224, GNOLL_AXEMAN = 225, HOBGOBLIN = 294 }
local SCOUT, AXEMAN, HOBGOBLIN = M.NORTHERN.GNOLL_SCOUT, M.NORTHERN.GNOLL_AXEMAN, M.NORTHERN.HOBGOBLIN

local QUIET = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }
local DELAY = 5   -- minutes from the last one's death until a den may fill again
local NAME = 'The Old Trade Road'

local function den(monsters, count)
    return rb.lair{ type = 'den', group = 'Lair', monsters = monsters, count = count, delay = DELAY }
end

-- the first 20 rooms, the next 20, and the last
local function tribes()
    return den({ { GOBLIN, weight = 5 }, { ORC, weight = 3 }, { MERCENARY, weight = 3 },
        { ORC_SENTRY, weight = 2 }, { BERSERKER, weight = 1 } }, 1)
end
local function orcs()
    return den({ { ORC, weight = 4 }, { BERSERKER, weight = 2 }, { SCOUT, weight = 2 } }, { [1] = 2, [2] = 1 })
end
local function horde()
    return den({ { SCOUT, weight = 4 }, { AXEMAN, weight = 3 }, { HOBGOBLIN, weight = 1 }, { ORC, weight = 4 },
        { BERSERKER, weight = 2 } }, { [1] = 1, [2] = 2 })
end

M.SOUTH_END = {
    id = 'trade_road_46',
    name = 'The New Bridge, South End',
    desc = [[Two old stone piers stand in the gorge, one behind the other, and somebody has laid new timber over
      them. The planks are still yellow. A wagon wheel, the merchants' sign, is burned into the rail on either side.
      The old trade road goes out over the gorge to the north, and back southeast through the heather.]],
    spawn = rb.spawn_group{ group = 'Wanderer' },
}

local function bridge(road)
    rb.side_room(road, 'trade_road_46', rb.N, {
        id = 'gorge_bridge_middle', name = 'The New Bridge',
        desc = [[You're a long way up. The wind comes down the gorge and leans on you, and the whole bridge hums. The
          river is a white thread at the bottom, too far down to hear well. The planks run north and south.]],
        spawn = QUIET,
    })
    rb.side_room(road, 'gorge_bridge_middle', rb.N, {
        id = 'gorge_bridge_north', name = 'The New Bridge, North End',
        desc = [[The timber ends on a footing of old, dressed stone. Wheels have cut deep fresh ruts into the grass
          beyond it, all of them close together, as though nobody had cared to be last. The road goes on to the
          north, and the bridge is to the south.]],
        spawn = QUIET,
    })
end

-- Ten rooms of the road, from `first`. `last`: the room its final step leads into, when that isn't one of them
local function stretch(road, first, path, desc, addenda, lairs, last)
    rb.path(road, {
        path = path, origin = first == 1 and 'gorge_bridge_north' or 'north_road_' .. first - 1, to = last,
        path_id_base = 'north_road_%d', path_id_start = first,
        path_map_name = NAME,
        path_addendum_list = addenda, path_spawn_list = lairs, spawn = QUIET,
        room_blueprints = {
            room_desc = desc,
            verb_list = { 'runs', 'goes on' },
            room_exit_desc = ' The road %s to the %s.',
            room_exit_addt = ', the %s',
            room_exit_addt_final = ', and the %s',
        },
    })
end

function M.add(road)
    bridge(road)
    local N, NE, E, SE, NW = rb.N, rb.NE, rb.E, rb.SE, rb.NW
    stretch(road, 1, { N, NW, N, NW, N, N, N, NE, N, NE },
        [[On this side of the gorge the old trade road was never broken up, only forgotten. Moss has filled the
          joints between the paving stones, and wheels have lately worn it off again in two lines.]],
        { [1] = 'A black horse is daubed on the first milestone. It\'s still wet.',
          [4] = 'A cart lies in the ditch with its bottom out. It has been picked clean, down to the nails.',
          [7] = 'Someone has slept in the bracken here, a good many of them, and not long ago.',
          [9] = 'Away behind you, the wind hums in the bridge.' },
        { [2] = tribes(), [5] = tribes(), [8] = tribes() })
    stretch(road, 11, { N, NE, NE, E, NE, N, NE, E, NE, NE },
        [[The road climbs through birches, white and close together. It has been cut a little way into the slope,
          and whoever walks along the top of the bank would see you before you saw them.]],
        { [12] = 'Notches have been cut in a birch, one above the other. Somebody is counting wagons.',
          [15] = 'There\'s a boot in the road. It\'s a good boot. There\'s only the one.',
          [18] = 'Rooks go up out of the trees ahead, all at once.' },
        { [11] = tribes(), [14] = tribes(), [17] = tribes(), [20] = tribes() })
    stretch(road, 21, { E, E, SE, E, NE, E, NE, NE, E, NE },
        [[The trees have been cut down on both sides of the road, a long bowshot deep, and left lying. Fires have
          been lit among the stumps. The ground between them is trodden flat.]],
        { [21] = 'A drum is beating somewhere to the north, slowly, as if to keep itself awake.',
          [24] = 'A trade wagon stands across half the road, burned down to its axles.',
          [27] = 'Something has gnawed an ox\'s thigh bone here, and cracked it to get at the middle. An orc '
              .. 'couldn\'t.',
          [30] = 'The droppings by the road have fur in them.' },
        { [23] = orcs(), [26] = orcs(), [29] = orcs() })
    stretch(road, 31, { E, E, SE, E, NE, NE, E, NE, E, NE },
        [[The road crosses a wide, bare heath. There's nothing on it taller than your knee, and nowhere at all to
          get out of sight. The wind smells of smoke, and of dogs.]],
        { [31] = 'Far off to the northeast there\'s a smudge of smoke, with a line of wall under it.',
          [34] = 'A merchant\'s ledger lies open in the heather, its pages going over in the wind.',
          [36] = 'Paw prints cross the road. They\'re as long as your forearm, and they go on two feet.',
          [39] = 'A long, yelping laugh comes over the heath. Another one answers it.' },
        { [32] = orcs(), [35] = orcs(), [38] = orcs() })
    stretch(road, 41, { NE, E, NE, E, E, NE, N, NE, E, NE },
        [[Farms stood along the road here. What's left of them is chimneys. The hedges have been burned to give a
          clear view, and ditches dug across the fields, facing the wrong way for keeping anything out.]],
        { [42] = 'A pole stands in a field with a black horse on it, and a heap of helmets at its foot.',
          [45] = 'A scarecrow has been dressed in royal blue, and used for practice.',
          [48] = 'From here you can count the towers on the wall ahead. There are four.' },
        { [41] = horde(), [44] = horde(), [47] = horde(), [50] = horde() })
    stretch(road, 51, { NE, E, NE, NE, E, NE, E, E, NE, N, N },
        [[Broken arrows lie all over the road, like straw after a market. The wall of a small town stands ahead,
          patched with wagon beds and doors. Trenches run off on either side, right round it.]],
        { [52] = 'A ram lies on its side here, with its wheels in the air and its crew underneath it.',
          [55] = 'The nearest trench is deep, and neat, and somebody has been sweeping it.',
          [57] = 'A row of white stones has been set across the road. The grass past it is full of arrows, and '
              .. 'this side has none.',
          [60] = 'The gate is just ahead. Somebody on the wall has already seen you.' },
        { [53] = horde(), [56] = horde() }, 'fourways_south_gate')
end

return M
