-- The fenced field behind the ruined farmstead, and the feud in it. The goblins killed all of
-- Olgam's cows and tried for the old bull; now he's running them down.
--
-- - The Old Bull wanders the field: every medium tick (3 seconds) an even chance of a step.
--   He never leaves by the gate, and stands his ground while he's in a fight.
-- - The goblins have camps here and there. A player walking into one finds 2 to 4 of them,
--   unless the bull is there: then each has only a 25% chance to have stayed. If a player is
--   there to see him charge into a camp, the whole camp turns out.
-- - He goes for goblins before players; the goblins go for him or for the players, as it falls.
--
-- Nothing else in the field takes sides: only the Old Bull and the kinds in GOBLINS are ever
-- set on each other (m:attack with wild = true). goblin_feud.lua has the camps and the fighting,
-- which the corn maze shares; the bull's wandering is here.
--
-- Returns { build, ready }: build(road) adds the field to the road's graph, and ready() is called
-- once the road's rooms are defined. (Asking for a room's number before then would give the field
-- the map's lowest numbers, the road's own.)

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local commons = sm.require('packs.commons.commons').at_least(2)
local rb, walk, spawns = commons.rooms, commons.walk, commons.spawns

local feuds = sm.require('packs.old_trade_road.goblin_feud')
local BULL = sm.require('packs.old_trade_road.monsters.olgam_bulls').bull
local TRIBESMAN = sm.require('packs.old_trade_road.monsters.goblin_tribesman')
local HUNTSMAN = sm.require('packs.old_trade_road.monsters.goblin_huntsman')
local RUSTLER = sm.require('packs.old_trade_road.monsters.goblin_rustler')

local MAP = sm.id.map('old_trade_road')
local WIDTH, HEIGHT = 12, 8
local ROOM_ID = 'olgam_bull_yard_%d_%d'

local STEP_PCT = 50          -- the bull's chance of a step each medium tick
local HOLD = 2               -- medium ticks he stands after a blow: longer than a round

-- a camp's goblins: mostly tribesmen, few rustlers
local CAMP = { { TRIBESMAN, weight = 3 }, { HUNTSMAN, weight = 2 }, { RUSTLER, weight = 1 } }
-- the goblins he hunts and who hunt him, wherever in the field they meet
local GOBLINS = { TRIBESMAN, HUNTSMAN, RUSTLER }

-- the camps, by cell: no two side by side, and none at the gate (5,0) or his own ground (6,4)
local CAMPS = { '1,1', '9,1', '3,3', '11,3', '0,5', '8,5', '4,6', '10,7',
    '6,2', '1,7', '7,7', '11,5' }

local CAMP_TEXT = [[The grass has been trampled flat around a cold cookfire here. Snares of
    knotted rope lie half hidden, and the bones of a cow have been picked clean.]]

local field = {}    -- [room number] = true, every room of the field
local feud = feuds.new{ map = MAP, goblins = GOBLINS }

local bull_id       -- the bull's id, while he's known
local look = true   -- look for him: at the start (a restart may leave him anywhere), and when
                    -- he spawns
local hold = 0      -- medium ticks he still stands his ground

-- ---------------------------------------------------------------- who is where

local function bull()
    local m = bull_id and sm.monster(bull_id)
    if m and m.number == BULL then return m end
    bull_id = nil
    if not look then return nil end
    look = false
    for room in pairs(field) do
        for _, o in ipairs(sm.room.monsters(MAP, room)) do
            if o.number == BULL then
                bull_id = o.id
                -- he goes on wandering with nobody near
                o:pin()
                return o
            end
        end
    end
end

feud.bull = bull

-- ---------------------------------------------------------------- the clock

-- a blow by him or at him: he stands and fights
sm.on('hit_roll', function(attacker, defender)
    if attacker.number == BULL or defender.number == BULL then hold = HOLD end
end)

sm.on('medium_tick', function()
    local b = bull()
    if not b then return end
    if hold > 0 then
        hold = hold - 1
        return
    end
    if math.random(100) > STEP_PCT then return end
    -- the ways that stay in the field, in a random order
    local ways, exits = {}, sm.room.exits(MAP, b.room)
    for _, dir in ipairs(walk.shuffled_exits(MAP, b.room)) do
        if field[exits[dir].room] and exits[dir].map == MAP then ways[#ways + 1] = dir end
    end
    -- any_area: a monster of his type (Lair, so the game doesn't wander him too) otherwise
    -- can't walk into the field's Wanderer rooms
    if #ways > 0 and b:walk(ways, { any_area = true }) then feud.bull_enters(b) end
end)

sm.on('round_tick', function()
    local b = bull()
    if b and field[b.room] then feud.take_sides(b) end
end)

-- ---------------------------------------------------------------- the rooms

local M = {}

function M.build(road)
    local spawn_list, addenda, handlers = {}, {}, {}
    for _, cell in ipairs(CAMPS) do
        -- no level band: the camp spawns only what turn_out sends. Room for a few who have
        -- wandered off besides the 4 in it
        spawn_list[cell] = rb.spawn_group{ group = 'Wanderer', minlevel = 0, maxlevel = 0,
            maxmonsters = 6, regendelay = feuds.CAMP_WAIT }
        addenda[cell] = CAMP_TEXT
        handlers[cell] = feud.camp_hooks()
    end
    spawn_list['6,4'] = rb.lair{ group = 'Wanderer', genmonster = BULL, maxmonsters = 1, regendelay = 15 }
    handlers['6,4'] = {
        before_spawn = function(ctx) if ctx.monster == BULL then look = true end end,
    }

    rb.grid(road, {
        width = WIDTH, height = HEIGHT,
        origin = 'olgam_farmstead_farm_path_junction_1', direction = rb.N,
        entry = { x = 5, y = 0 },
        grid_id_base = ROOM_ID,
        grid_map_name = 'Ruined Farmstead, Fenced Field',
        grid_addendum_list = addenda,
        grid_handler_list = handlers,
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 8, maxmonsters = 2, regendelay = 3 },
        grid_spawn_list = spawn_list,
        room_blueprints = {
            room_desc = [[A sturdy wooden fence of dark, weathered oak, its planks reinforced with iron, once a
                symbol of the farm's resilience. The air reeks of trampled grass and fresh blood, the latter
                pooling in earth tramled to bloody mud. Flies buzz around the remains of goblins.]],
            verb_list = { 'turns', 'spreads out' },
            room_exit_noun = 'yard'
        }
    })
end

function M.ready()
    for x = 0, WIDTH - 1 do
        for y = 0, HEIGHT - 1 do field[sm.id.room(ROOM_ID:format(x, y), MAP)] = true end
    end
    for _, cell in ipairs(CAMPS) do
        local x, y = cell:match('(%d+),(%d+)')
        feud.camp(sm.id.room(ROOM_ID:format(x, y), MAP), function(n)
            local out = {}
            for i = 1, n do out[i] = spawns.pick(CAMP) end
            return out
        end)
    end
end

return M
