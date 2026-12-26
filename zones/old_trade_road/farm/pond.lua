-- The pond of the ruined farmstead (design/farm.md): a track north from the farm's path, just before the barn,
-- along the outside of the pasture's west fence, and at the end of it an old cattle pond, northwest of the
-- pasture. In the middle of it is the goblin bog warlock (farm/toad_rider.lua).
--
-- The outline and the cells are drawn below, north up. The track comes in at 6,0. That cell lies 6 rooms east
-- of the pond's west edge and 5 north of the farm's path, so the pond passes over the pasture's northwest corner
-- (its top row is 8 north of the path) without touching it: nothing east of 7 is lower than y 4.
--
--   y 10  . . . . . o . . . .
--   y 9   . . o o o o o o . .
--   y 8   o o o ~ ~ o o o o .      ~ a hole: open water, too deep
--   y 7   o o o o o o ~ o o o      W the warlock
--   y 6   o o ~ o o o o ~ o o
--   y 5   o ~ o o W o o o o o
--   y 4   o o o o o o ~ o . .
--   y 3   o o ~ o o o o . . .
--   y 2   . o o o o ~ o . . .
--   y 1   . . o o o o o . . .
--   y 0   . . . o o o o . . .
--
-- Returns { TOADS, build(graph), ready() }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local WARLOCK = sm.require('packs.old_trade_road.monsters.pond_warlock').WARLOCK
local rider = sm.require('packs.old_trade_road.farm.toad_rider')
local CANE_TOAD = sm.require('packs.old_trade_road.monsters.giant_cane_toad')
local POISON_TOAD = sm.require('packs.old_trade_road.monsters.giant_poison_toad')

local MAP = sm.id.map('old_trade_road')
local ID = 'olgam_pond_%d_%d'
local BOSS = '4,5'

local M = {}

-- where the poison toads live
M.TOADS = { '5,1', '1,3', '8,7', '3,9' }

local function toads()
    return rb.lair{ type = 'den', group = 'Wanderer', monsters = { { CANE_TOAD, weight = 2 }, POISON_TOAD },
        count = { [2] = 2, [3] = 1 }, delay = 5 }
end

function M.build(road)
    local toad_rooms = {}
    for _, cell in ipairs(M.TOADS) do toad_rooms[cell] = toads() end
    rb.path(road, {
        path = { rb.N, rb.N, rb.N, rb.N },
        origin = 'olgam_farmstead_farm_path_12',
        path_id_base = 'olgam_pond_track_%d',
        path_map_name = 'Muddy Track',
        path_addendum_list = {
            [2] = [[A cow's jawbone has been stuck on a fence post, and wears a very small hat.]],
            [4] = [[The mud has webbed prints in it as wide as a cart wheel.]],
        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 3 },
        room_blueprints = {
            room_desc = [[A track trodden by cattle runs along the outside of the pasture's west fence. The
                ground gets softer the further north you go, and so does the croaking stop when you
                listen for it.]],
            verb_list = { 'continues', 'continues' },
            room_exit_noun = 'track'
        },
    })
    rb.polygon(road, {
        vertices = { { 3, 0 }, { 6, 0 }, { 7, 4 }, { 9, 5 }, { 9, 7 }, { 7, 9 }, { 5, 10 }, { 2, 9 },
            { 0, 7 }, { 0, 3 } },
        holes = { '2,3', '5,2', '6,4', '2,6', '1,5', '6,7', '7,6', '3,8', '4,8' },
        origin = 'olgam_pond_track_4', direction = rb.N,
        entry = { x = 6, y = 0 },
        grid_id_base = ID,
        grid_map_name = 'Olgam\'s Pond',
        grid_addendum_list = {
            ['4,4'] = [[Lily pads the size of tables have been lashed together here with reins.]],
            ['8,6'] = [[A drowned cow floats on its side, and something under it is eating.]],
            ['1,7'] = [[A rowing boat lies on the bottom, with a pair of boots still in it.]],
            ['5,10'] = [[A plank jetty runs out from the north bank and stops where it was bitten off.]],
        },
        spawn = rb.spawn_group{ group = 'Wanderer', genmonster = CANE_TOAD, minlevel = 4, maxlevel = 4,
            maxmonsters = 2, regendelay = 3 },
        grid_spawn_list = toad_rooms,
        grid_room_list = {
            [BOSS] = {
                id = ID:format(4, 5),
                name = 'Olgam\'s Pond, the Middle',
                room_blueprint = {
                    room_desc = [[A hump of mud and trampled reeds stands clear of the water in the middle of the
                        pond. Somebody has set stakes round it with frogs' skulls on them, all facing
                        inward, like an audience.]],
                    room_exit_noun = 'water', verb_list = { 'lies', 'lies' },
                },
                spawn = rb.lair{ type = 'den', monsters = { WARLOCK }, count = 1, delay = 60,
                    when = function() return not rider.busy() end },
            },
        },
        room_blueprints = {
            room_desc = [[Green water stands up to your knees, with a skin on it that closes again behind
                you. Reeds and drowned fence posts stick out of it. Here and there it goes black, where
                the bottom drops away.]],
            verb_list = { 'goes on', 'spreads out' },
            room_exit_noun = 'pond'
        },
    })
end

function M.ready() rider.ready(sm.id.room(ID:format(4, 5), MAP)) end

return M
