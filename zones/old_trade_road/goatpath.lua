-- The old goatpath (design/goatpath.md): the orcs' and goblins' way around the army's camp, from the
-- crossing on the road (trade_road_36) down to the river at the Western Bridge (trade_road_17). For
-- characters above level 10.
--
--   * goatpath_1 to _18: the main path, with one monster in every second or third room
--   * eight dead ends off it, each a den of 2 to 4
--   * the river end is hidden from the bridge, and found with SEARCH: always after a raid has been through, and
--     by whoever has done the captain's quest (goatpath_quest.lua). The way out is never hidden
--
-- The rooms are of the type Lair, which nothing wanders into, and spawn nothing by themselves: what lives
-- here is what the dens below hold.
--
-- build(road) adds the 36 rooms to the road's graph. old_trade_road.lua calls it last, so that on a new
-- server the rooms made before keep their numbers. ROOMS lists their names from then on. The goblin stalkers
-- that roam them are stalkers.lua's.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local events = sm.require('packs.events.events')
local quest = sm.require('packs.old_trade_road.goatpath_quest')
local MERCENARY = sm.require('packs.old_trade_road.monsters.half_orc_mercenary')
local fighters = sm.require('packs.old_trade_road.monsters.tribe_fighters')
local casters = sm.require('packs.old_trade_road.monsters.tribe_casters')
local GOBLIN, ORC, BERSERKER = fighters.GOBLIN_WARRIOR, fighters.ORC_WARRIOR, fighters.ORC_BERSERKER
local SHAMAN, MAGE, PRIEST = casters.GOBLIN_SHAMAN, casters.ORC_MAGE, casters.ORC_PRIEST
local ORC_SENTRY = 18   -- the stock one

local M = { ROOMS = {} }

local QUIET = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }
-- minutes from the last one's death until a den may fill again
local DELAY = 5

-- no raid is going on (raid/raid.lua)
local function calm() return events.running('raid') == nil end

-- one on the path itself. `when`: only while that's true
local function loner(when)
    return rb.lair{ type = 'den', group = 'Lair', count = 1, delay = DELAY, when = when, monsters = {
        { GOBLIN, weight = 5 }, { ORC, weight = 4 }, { MERCENARY, weight = 3 },
        { ORC_SENTRY, weight = 2 }, { BERSERKER, weight = 1 } } }
end

-- 2 to 4 in a dead end, 3 half the time. `few`: the kinds that are half of them at most
local function den(monsters, few, when)
    return rb.lair{ type = 'den', group = 'Lair', monsters = monsters, few = few, delay = DELAY, when = when,
        count = { [2] = 1, [3] = 2, [4] = 1 } }
end

-- the way from `origin` along `path`: `base` names the rooms, `first` numbers the first. `last` is the
-- room at its end, when that's a place of its own
local function way(road, origin, base, first, path, name, desc, opts)
    opts = opts or {}
    local made = rb.path(road, {
        path = path, origin = origin,
        path_id_base = base .. '_%d', path_id_start = first, path_map_name = name,
        path_addendum_list = opts.details, path_spawn_list = opts.lairs,
        path_room_list = opts.last and { [first + #path - 1] = opts.last } or nil,
        spawn = QUIET,
        room_blueprints = {
            room_desc = desc,
            verb_list = { 'runs', 'leads' },
            room_exit_desc = ' The path %s %s.',
            room_exit_addt = ', %s',
            room_exit_addt_final = ' and %s',
        },
    })
    table.move(made, 1, #made, #M.ROOMS + 1, M.ROOMS)
end

-- one more room, `dir` of `from`
local function place(road, from, dir, spec)
    M.ROOMS[#M.ROOMS + 1] = rb.side_room(road, from, dir, spec)
end

local PATH = 'The Old Goatpath'

-- For an hour after a raid anyone can see where it came out, and SEARCH always finds the way in.
function M.trample() sm.saved_world().goatpath_trampled = sm.now() + 60 * 60 end

function M.trampled() return sm.now() < (sm.saved_world().goatpath_trampled or 0) end

-- the rooms have their numbers
function M.ready()
    quest.ready()
    local map = sm.id.map('old_trade_road')
    sm.room.on('after_enter', { map = map, rooms = { sm.id.room('trade_road_17', map) }, who = 'player' },
        function(_, p)
            if M.trampled() then p:tell('The reeds on the west side have been trampled flat, by a lot of feet.') end
        end)
end

local function main_path(road)
    way(road, 'trade_road_36', 'goatpath', 1, { rb.SW, rb.S, rb.S, rb.S, rb.S, rb.S }, PATH,
        [[The goatpath runs along the foot of the crags, just wide enough for two abreast. The mud has
          been trodden by hooves, and by boots that nobody in the army wears.]],
        { details = {
            [1] = 'Goat skulls look back at the road from the tops of their poles.',
            [2] = 'War chants come through the rock to the east, a little out of time.',
            [4] = 'A broken spear has been stuck in the ground to hang a waterskin on.',
            [5] = 'Water drips somewhere off to the west.',
          },
          lairs = { [3] = loner(), [6] = loner() } })
    way(road, 'goatpath_6', 'goatpath', 7,
        { rb.SE, rb.S, rb.SE, rb.SE, rb.E, rb.SE }, PATH,
        [[The path picks its way down between boulders as big as carts. It keeps out of sight of the
          road the whole way, and whoever laid it out knew what they were doing.]],
        { details = {
            [7] = 'Somebody keeps count of something on the biggest boulder, in tally marks.',
            [9] = 'A steep track climbs to a shelf in the rocks.',
            [11] = 'From here you can hear carts, a long way off.',
            [12] = 'There\'s an old dry-stone wall to the southwest, and a smell of goats.',
          },
          lairs = { [9] = loner(), [12] = loner() } })
    way(road, 'goatpath_12', 'goatpath', 13,
        { rb.SE, rb.E, rb.SE, rb.E, rb.E, rb.E }, PATH,
        [[The ground is soft here, and the path is laid with bundles of cut reeds to keep it from
          sinking. They have been walked flat. The air smells of the river.]],
        { details = {
            [14] = 'A row of shields leans against a log, painted grey so that they don\'t shine.',
            [16] = 'The reeds to the south are taller than an orc.',
            [18] = 'Over the reeds you can see the stones of the Western Bridge.',
          },
          lairs = { [15] = loner(), [17] = loner() } })
    -- nobody on the bridge is told of it: SEARCH WEST finds it
    rb.link(road, 'trade_road_17', rb.W, 'goatpath_18', { exit = rb.hidden_exit{
        on = { before_search = function(_, p)
            if M.trampled() or p and p.class ~= nil and quest.knows(p) then return true end
        end } } })
end

local function camp(road)
    way(road, 'trade_road_36', 'raiders_camp', 1, { rb.N, rb.NE, rb.N }, 'A Track in the Crags',
        [[The track climbs between walls of grey rock that have been daubed with black horses, dozens of
          them, some no bigger than a hand.]],
        { details = {
            [1] = 'Smoke hangs in the air above.',
            [3] = 'Tents, cook fires and a tall pole: this is where the tribes sleep.',
          },
          lairs = { [2] = loner(calm) } })   -- the raid has a garrison here
    place(road, 'raiders_camp_3', rb.N, {
        id = 'raiders_banner', name = 'The Banner',
        desc = [[A pole as tall as a ship's mast stands on a heap of stones, and a black horse rears on the
          cloth at its top. The ground in front of it has been stamped hard. The only way out is south.]],
        spawn = den({ { BERSERKER, weight = 3 }, { ORC, weight = 2 }, MAGE }, { MAGE }, calm),   -- the warchief stands here in a raid
    })
    place(road, 'raiders_camp_3', rb.W, {
        id = 'raiders_tents', name = 'The Tents',
        desc = [[Hide tents are pitched so close together that their ropes cross. Mail hangs drying on
          some of them, and there are bedrolls enough here for a great many orcs. The only way out is
          east.]],
        spawn = den({ { ORC, weight = 2 }, BERSERKER }),
    })
    place(road, 'raiders_camp_3', rb.E, {
        id = 'raiders_cook_fires', name = 'The Cook Fires',
        desc = [[Three fires burn in a trench, with a pot over each. What's in the pots was a horse, or
          perhaps an ox, and the army will be missing it. The only way out is west.]],
        spawn = den({ { GOBLIN, weight = 3 }, { MERCENARY, weight = 2 }, SHAMAN }, { SHAMAN }),
    })
end

local function dead_ends(road)
    way(road, 'goatpath_5', 'weeping_cave', 1, { rb.W, rb.SW, rb.W }, 'A Wet Passage',
        [[The rock closes overhead. The walls are wet, and what runs down them is thicker than water.]],
        { last = {
            id = 'weeping_cave', name = 'The Weeping Cave',
            desc = [[The walls of this cave weep, slowly, from a hundred small holes, and it isn't water. The
              floor is slick with it. Somebody has set candles in the wet, and an altar cloth from some
              other god's temple is laid out neatly in the middle. The only way out is east.]],
            spawn = den({ { PRIEST, weight = 3 }, ORC }),
        } })
    way(road, 'goatpath_9', 'overlook_track', 1, { rb.NE, rb.NE }, 'A Steep Track',
        [[The track goes up over bare rock, with handholds cut where it's worst.]],
        { last = {
            id = 'goatpath_overlook', name = 'The Overlook',
            desc = [[A shelf of rock looks out to the east, over the road and the whole of the army's camp behind
              its barricades. The grass has been worn away by people lying on their bellies. The only way
              down is southwest.]],
            spawn = den({ { GOBLIN, weight = 2 }, SHAMAN }, { SHAMAN }),
        } })
    way(road, 'goatpath_12', 'goat_fold', 1, { rb.SW, rb.S }, 'The Goatherd\'s Fold',
        [[Dry-stone walls enclose a fold where somebody kept goats for a long time, and then stopped.]],
        { details = { [2] = 'A stone hut stands on one side, and a pen on the other.' } })
    place(road, 'goat_fold_2', rb.W, {
        id = 'goatherds_hut', name = 'The Hut',
        desc = [[It was a goatherd's hut. The bed has gone for firewood, and the table is covered with burnt
          scraps of parchment and small, careful drawings of the bridge. The only way out is east.]],
        spawn = den({ { MAGE, weight = 2 }, ORC_SENTRY }, { MAGE }),
    })
    place(road, 'goat_fold_2', rb.S, {
        id = 'goat_pen', name = 'The Pen',
        desc = [[The goats are long gone. The pen has been swept, and there are lines scratched in the dirt, for
          standing on. This is where they drill. The only way out is north.]],
        spawn = den({ GOBLIN, ORC }),
    })
    way(road, 'goatpath_16', 'reeds', 1, { rb.S, rb.SW, rb.S }, 'In the Reeds',
        [[Reeds stand over your head on both sides, and the planks underfoot sink a little at every step.]],
        { last = {
            id = 'sunken_barge', name = 'The Sunken Barge',
            desc = [[A river barge lies on the bottom with its deck just out of the water. Bells and bones hang
              from what's left of the mast. The hold has been bailed out, and something is living in it.
              The only way back is north.]],
            spawn = den({ { SHAMAN, weight = 2 }, { GOBLIN, weight = 2 }, PRIEST }, { SHAMAN, PRIEST }),
        } })
end

function M.build(road)
    main_path(road)
    camp(road)
    dead_ends(road)
end

return M
