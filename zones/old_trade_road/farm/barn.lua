-- The barn of the ruined farmstead (design/farm.md): six rooms by three, west of the farm's path, and a hay
-- loft over all of it.
--
--   y 2   stall  stall  stall  stall   floor  floor
--   y 1   ladder floor  floor  floor   floor  entrance  <- the path
--   y 0   stall  stall  stall  stall   floor  floor
--
-- A stall opens only on the middle of the barn. Now and then there's a horse in one, what's left of it.
-- The loft is reached from the ladder; JUMP EAST from its loading door is the quick way out.
--
-- Returns build(graph).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local RAVENS = sm.require('packs.old_trade_road.monsters.murder_of_ravens')
local RATS = sm.require('packs.old_trade_road.monsters.plague_of_rats')
local HORSE = sm.require('packs.old_trade_road.monsters.skeletal_horse')

local ID = 'olgam_farmstead_barn_%d_%d'
local LOFT_ID = 'olgam_farmstead_loft_%d_%d'

local STALL = [[A narrow stall of heavy oak boards, chewed along the top and kicked half through at the
    back. The straw on the floor is black and stuck together.]]
-- by cell: whose each was
local STALLS = {
    ['0,0'] = [[A name is burned into the post, "Bramble", and under it hangs a child's braided halter.]],
    ['1,0'] = [[The hay rack has been pulled off the wall from the inside.]],
    ['2,0'] = [[A milking stool lies here with one leg gone, beside a pail crusted brown.]],
    ['3,0'] = [[A cow's skull sits in the manger, licked clean.]],
    ['0,2'] = [[A name is burned into the post, "Duke". Something has gouged it with a hoof, again and again.]],
    ['1,2'] = [[A set of harness hangs from its peg, oiled and ready for a morning that never came.]],
    ['2,2'] = [[Hoofprints go round and round in the filth, and none of them lead out.]],
    ['3,2'] = [[A calf's bell on a rotten strap swings from a nail, though there's no draft.]],
}

local function stalls()
    local rooms, walls = {}, {}
    for cell, detail in pairs(STALLS) do
        local x, y = cell:match('(%d+),(%d+)')
        rooms[cell] = {
            id = ID:format(x, y),
            name = 'Ruined Farmstead, Stall',
            room_blueprint = { room_desc = STALL, room_exit_noun = 'gate', verb_list = { 'opens', 'opens' } },
            adder_detail = detail,
            -- a horse in fewer than half of them, looked for anew every 10 minutes
            spawn = rb.lair{ type = 'den', monsters = { HORSE }, count = 1, chance = 40, delay = 10 },
        }
        walls[cell] = { rb.E, rb.W }
    end
    return rooms, walls
end

local function ground_floor(road)
    local rooms, walls = stalls()
    rooms['5,1'] = {
        id = 'olgam_farmstead_barn_entrance',
        name = 'The Ruined Barn Entrance',
        desc = [[The barn's interior is dark and smells of a mix of manure, horses, and blood. This barn
            once housed stalls for eight horses, and now houses nothing but rotting meat.]],
    }
    rb.grid(road, {
        width = 6, height = 3,
        origin = 'olgam_farmstead_farm_path_12', direction = rb.W,
        entry = { x = 5, y = 1 },
        grid_id_base = ID,
        grid_map_name = 'Ruined Farmstead, Barn',
        grid_room_list = rooms,
        grid_wall_list = walls,
        grid_addendum_list = {
            ['0,1'] = [[A ladder is nailed to the west wall, and its rungs are streaked white with bird droppings.]],
            ['2,1'] = [[Something has been dragged along here, and up over the boards of a stall.]],
            ['4,0'] = [[A grindstone stands in the corner, its wheel worn hollow by scythes and sickles.]],
            ['4,2'] = [[Feed sacks are heaped against the wall, and every one has been gnawed open at the bottom.]],
            ['5,0'] = [[A cart stands here on three wheels, half loaded with somebody's furniture.]],
            ['5,2'] = [[Pitchforks and rakes hang in a neat row on the wall, with one gap in the middle.]],
        },
        spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4, maxlevel = 6, maxmonsters = 2, regendelay = 3 },
        room_blueprints = {
            room_desc = [[Gray light comes between the warped boards of the barn and stops short of the
                floor. The packed earth is littered with straw and splinters, and flies crawl over all of
                it. Up in the dark, something shifts its weight.]],
            verb_list = { 'continues', 'opens out' },
            room_exit_noun = 'barn'
        }
    })
end

local function loft(road)
    local blueprint = {
        room_desc = [[Hay is heaped to the rafters, gray and slick with rot, and it's warm, as rotting things
            are. The boards sag underfoot. White droppings streak the beams, and the hay rustles where
            nobody has touched it.]],
        verb_list = { 'continues', 'spreads out' },
        room_exit_noun = 'loft'
    }
    -- mostly quiet: a flock half the time in two rooms of three
    local flocks = rb.lair{ type = 'den', monsters = { RAVENS, RATS }, count = 1, chance = 50, delay = 8 }
    -- never one in the rest: every third along each row, a step back in the next, so no two are side by side and
    -- one is where the ladder comes up
    local quiet = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }
    local gaps = {}
    for x = 0, 5 do
        for y = 0, 2 do
            if (x + y) % 3 == 1 then gaps[('%d,%d'):format(x, y)] = quiet end
        end
    end
    rb.grid(road, {
        width = 6, height = 3,
        origin = ID:format(0, 1), direction = rb.U,
        entry = { x = 0, y = 1 },
        grid_id_base = LOFT_ID,
        grid_map_name = 'Ruined Farmstead, Hay Loft',
        grid_addendum_list = {
            ['2,0'] = [[A blanket and a candle stub are tucked behind a beam, somebody's hiding place.]],
            ['3,2'] = [[Part of the roof has come down, and a dead owl hangs in the hole by one wing.]],
        },
        grid_room_list = {
            ['5,1'] = {
                id = LOFT_ID:format(5, 1),
                name = 'Ruined Farmstead, Hay Loft',
                room_blueprint = blueprint,
                adder_detail = [[The loading door in the east wall hangs open over the farm path. It's a
                    long way down, but you could jump.]],
                spawn = flocks,
                commands = { jump = {
                    usage = 'Jump which way? The loading door is to the east.',
                    ways = { east = {
                        to = { 'olgam_farmstead_farm_path_12', 'olgam_bull_yard_0_0' },
                        you = 'You take a run at the loading door and jump!',
                        room = '%s takes a run at the loading door and jumps!',
                        arrive = '%s comes flying out of the barn loft and lands in a heap!',
                        land = 'You land with a thump. Ouch!',
                        damage = { 20, 30 },
                    } },
                } },
            },
        },
        spawn = flocks,
        grid_spawn_list = gaps,
        room_blueprints = blueprint,
    })
end

return function(road)
    ground_floor(road)
    loft(road)
end
