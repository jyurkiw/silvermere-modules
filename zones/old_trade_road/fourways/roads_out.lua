-- The six roads out of Fourways besides the old trade road (design/trade_town.md, section 3, "The six dead ends"),
-- 20 rooms each. Each stops in its last room, for a reason a later zone can take away.
--
--   west_road_1 to _20         from the west gate: a forest that has closed over the road
--   northwest_road_1 to _20    from the west gate: the gorge again, with no bridge
--   pass_road_1 to _20         from the north gate: a pass shut by snow (north_road_ is the old trade road's)
--   northeast_road_1 to _20    from the east gate: a wall, and a gate with no handle on this side
--   east_road_1 to _20         from the east gate: a ferry landing with no ferry
--   southeast_road_1 to _20    from the east gate: a landslide
--
-- Room 1 is next to the gate. Rooms 1 to 4 have no dens, and are kept for the war bands and the patrols (siege.lua).
--
-- Returns { ROADS, add(road) }: ROADS is, for each road in the order above, { id = the rooms' ids with %d, gate =
-- its gate's id, path = its 20 directions from the gate, into = the way from room 1 back into the gate }. add goes
-- after town.add, which makes the gates.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms

local fighters = sm.require('packs.old_trade_road.monsters.tribe_fighters')
local ORC, BERSERKER = fighters.ORC_WARRIOR, fighters.ORC_BERSERKER
local northern = sm.require('packs.old_trade_road.fourways.road').NORTHERN
local SCOUT, AXEMAN, HOBGOBLIN = northern.GNOLL_SCOUT, northern.GNOLL_AXEMAN, northern.HOBGOBLIN

local N, NE, E, SE, S, SW, W, NW = rb.N, rb.NE, rb.E, rb.SE, rb.S, rb.SW, rb.W, rb.NW

local QUIET = rb.spawn_group{ group = 'Lair', minlevel = 0, maxlevel = 0 }
local DELAY = 5   -- minutes from the last one's death until a den may fill again

local function den(monsters, count)
    return rb.lair{ type = 'den', group = 'Lair', monsters = monsters, count = count, delay = DELAY }
end

local function gnolls()
    return den({ { SCOUT, weight = 3 }, { AXEMAN, weight = 4 } }, { [2] = 2, [3] = 1 })
end
local function orcs()
    return den({ { ORC, weight = 3 }, { BERSERKER, weight = 3 }, { SCOUT, weight = 1 } }, { [2] = 1, [3] = 1 })
end
local function hobgoblins()
    return den({ { HOBGOBLIN, weight = 2 }, { AXEMAN, weight = 2 }, { BERSERKER, weight = 1 } }, { [1] = 1, [2] = 2 })
end

local M = {}

-- A road: `name` of every room but the last, `stretches` = { { first room, description }, ... }, `addenda` and
-- `lairs` by room number, and `last` the name and description of room 20.
M.ROADS = {
    {
        id = 'west_road_%d', gate = 'fourways_west_gate', into = E, name = 'The West Road',
        path = { W, W, NW, W, W, SW, W, W, NW, W, SW, W, W, NW, NW, W, W, SW, W, W },
        stretches = {
            { 1, [[The hedges along the road have been cut off at the ankle, a bowshot deep. There's nothing to
              hide behind out here, and that goes for everybody.]] },
            { 5, [[The road runs between old orchards. The fruit has been left to drop, and the wasps are very
              pleased. Branches meet overhead in places.]] },
            { 12, [[Young trees stand in the road itself, as thick as your leg. Roots have heaved the paving up,
              and it's as dim as early evening under here.]] },
        },
        addenda = {
            [4] = 'A line of white stakes crosses the road. Arrows stand on the far side of it only.',
            [7] = 'A ladder still leans in one of the apple trees.',
            [11] = 'A milestone has a sapling growing up through a crack in it.',
            [15] = 'There\'s no birdsong. There are birds. They\'re watching.',
            [19] = 'Somebody has tried an axe here, and left it in the wood.',
        },
        lairs = { [8] = orcs(), [13] = gnolls(), [18] = orcs() },
        last = { 'Where the Forest Closes',
            [[The road goes into the trees and doesn't come out. Trunks stand shoulder to shoulder across it,
              laced with bramble, and the axe marks on them have healed over. You couldn't put your arm
              through.]] },
    },
    {
        id = 'northwest_road_%d', gate = 'fourways_west_gate', into = SE, name = 'The Northwest Road',
        path = { NW, NW, N, NW, NW, W, NW, NW, N, NW, W, NW, N, NW, NW, W, NW, NW, N, NW },
        stretches = {
            { 1, [[Ditches and old cooking fires line the road. The turf is pocked with holes where stakes have
              been driven in and pulled out again.]] },
            { 5, [[The road climbs over thin, stony pasture. Sheep bones lie about, very clean, and the grass has
              grown long since there was anything to eat it.]] },
            { 13, [[Bare rock shows through the turf, and the wind comes from below as much as from anywhere. The
              road is scored with old wheel ruts.]] },
        },
        addenda = {
            [4] = 'A row of white stones crosses the road. The arrows all lie beyond it.',
            [8] = 'A shepherd\'s hut stands with its door off and its stove gone.',
            [12] = 'A signpost has lost its arm, and somebody has lost a boot kicking it.',
            [16] = 'You can hear water, a very long way down.',
            [19] = 'The wheel ruts stop being careful here. They swerve.',
        },
        lairs = { [9] = gnolls(), [15] = hobgoblins() },
        last = { 'The Lip of the Gorge',
            [[The paving runs out over the edge for a yard and ends. Across the gorge it starts again, neat as
              you like. Two stumps of stone show where a bridge stood. It's much too far to jump.]] },
    },
    {
        id = 'pass_road_%d', gate = 'fourways_north_gate', into = S, name = 'The North Road',
        path = { N, N, NE, N, N, NW, N, N, NE, N, N, N, NW, N, NE, N, N, NW, N, N },
        stretches = {
            { 1, [[The ground has been cleared and trodden flat. Broken arrows lie in the ruts, and the smoke of
              many fires hangs low over the country to either side.]] },
            { 5, [[The road goes up into the foothills, turning to find the easy way. Heather and grey boulders
              rise on both sides, and somebody could be behind any of them.]] },
            { 12, [[It's cold up here. Old snow lies in the hollows, grey on top, and the walls of the valley have
              drawn in close about the road.]] },
        },
        addenda = {
            [4] = 'A row of painted stones crosses the road. It\'s bristling with arrows past them.',
            [8] = 'A cairn has a helmet on top of it, and the helmet has a dent.',
            [11] = 'Your breath smokes.',
            [14] = 'Big paw prints go up the snow. They come down again beside drag marks.',
            [18] = 'Wagon poles stick out of a drift, all pointing uphill.',
        },
        lairs = { [7] = gnolls(), [13] = hobgoblins(), [17] = gnolls() },
        last = { 'The Snowed Pass',
            [[Snow fills the pass from one wall of rock to the other, higher than a house. A tall post by the
              road is buried to its last notch. The wind has packed it all hard, and there is no way
              over.]] },
    },
    {
        id = 'northeast_road_%d', gate = 'fourways_east_gate', into = SW, name = 'The Northeast Road',
        path = { NE, NE, E, NE, NE, NE, N, NE, NE, E, NE, NE, N, NE, E, NE, NE, NE, N, NE },
        stretches = {
            { 1, [[Trenches run across the fields on either hand, and planks have been laid over the road's ditch
              in a hurry. The mud is full of footprints, not all of them shod.]] },
            { 5, [[This was a fine road once, broad and well drained, with a low stone kerb. Lines of poplars
              stood along it. Now it's lines of stumps.]] },
            { 13, [[The paving is better the further you go, and nothing at all has been along it. The grass in
              the joints stands upright, without a track through it.]] },
        },
        addenda = {
            [4] = 'White stones have been set across the road, and past them it\'s all arrows.',
            [7] = 'A toll board lies face down. Nobody has wanted to know the toll.',
            [12] = 'A statue of somebody important has had its head knocked off.',
            [16] = 'You can see the wall now, running over the hills both ways.',
            [19] = 'A pile of old letters rots under a stone, against the foot of the kerb.',
        },
        lairs = { [8] = hobgoblins(), [14] = orcs(), [18] = hobgoblins() },
        last = { 'The Gate in the Wall',
            [[A wall of fitted stone crosses the road, five times your height, with a gate of black oak in it.
              There's no handle, no keyhole and no bell. The hinges are on the other side. Knocking doesn't
              sound like much.]] },
    },
    {
        id = 'east_road_%d', gate = 'fourways_east_gate', into = W, name = 'The East Road',
        path = { E, E, SE, E, E, NE, E, E, E, SE, E, E, NE, E, SE, E, E, E, NE, E },
        stretches = {
            { 1, [[Burned hurdles and split shields lie along the verges. The wall behind has been patched many
              times, and the ground in front of it has not been patched at all.]] },
            { 5, [[The road runs on a bank across flat, wet meadows. There's a ditch full of green water on either
              side, and no shade anywhere.]] },
            { 13, [[Reeds stand higher than your head, and the road is soft underfoot. The air is thick with
              midges and the smell of mud.]] },
        },
        addenda = {
            [4] = 'A rope on posts crosses the road, knee high. Past it the arrows are thick.',
            [8] = 'A hay wagon has slid off the bank and stayed there.',
            [12] = 'Herons stand in the meadow, taking no side.',
            [16] = 'A board nailed to a willow says FERRY, and an arrow has been shot into the F.',
            [19] = 'You can smell the river.',
        },
        lairs = { [9] = orcs(), [15] = gnolls() },
        last = { 'The Ferry Landing',
            [[The road goes down stone steps into a wide, brown river. A thick rope is made fast to a post, and
              trails off into the water. There's a bell, a bench and a table of fares. There is no
              ferry.]] },
    },
    {
        id = 'southeast_road_%d', gate = 'fourways_east_gate', into = NW, name = 'The Southeast Road',
        path = { SE, SE, E, SE, S, SE, SE, E, SE, SE, S, SE, E, SE, SE, SE, E, SE, S, SE },
        stretches = {
            { 1, [[The fields here were ploughed once, then trampled, then ploughed again by something that wasn't
              a plough. Crows walk about in the furrows.]] },
            { 5, [[The road drops by easy steps into a valley. Dry-stone walls line it, pulled down in places to
              let a lot of feet through.]] },
            { 12, [[The valley has narrowed to a cutting. The banks are steep, loose and red, and pebbles keep
              coming down them for no reason you can see.]] },
        },
        addenda = {
            [4] = 'Lime has been splashed across the road. The arrows all fell beyond it.',
            [9] = 'A wayside shrine has had its offerings eaten.',
            [13] = 'A tree leans out from the top of the bank, hanging on by two roots.',
            [16] = 'Stones as big as sheep lie in the road, and wheels have gone round them.',
            [19] = 'Somewhere overhead, a small stone starts to roll, and thinks better of it.',
        },
        lairs = { [8] = gnolls(), [14] = orcs(), [18] = hobgoblins() },
        last = { 'The Landslide',
            [[Half a hillside has sat down in the road. Red earth, boulders and whole trees are heaped to the
              top of the cutting, and it's still settling. A wagon's tailboard sticks out near the
              bottom.]] },
    },
}

local function blueprint(desc)
    return {
        room_desc = desc,
        verb_list = { 'runs', 'goes on' },
        room_exit_desc = ' The road %s to the %s.',
        room_exit_addt = ', the %s',
        room_exit_addt_final = ', and the %s',
    }
end

function M.add(road)
    for _, r in ipairs(M.ROADS) do
        local origin = r.gate
        for i, s in ipairs(r.stretches) do
            local first = s[1]
            local past = r.stretches[i + 1] and r.stretches[i + 1][1] or #r.path
            local path, addenda, lairs = {}, {}, {}
            for n = first, past - 1 do
                path[#path + 1] = r.path[n]
                addenda[n], lairs[n] = r.addenda[n], r.lairs[n]
            end
            rb.path(road, {
                path = path, origin = origin,
                path_id_base = r.id, path_id_start = first,
                path_map_name = r.name,
                path_addendum_list = addenda, path_spawn_list = lairs, spawn = QUIET,
                room_blueprints = blueprint(s[2]),
            })
            origin = r.id:format(past - 1)
        end
        local n = #r.path
        rb.side_room(road, origin, r.path[n], {
            id = r.id:format(n), name = r.last[1],
            room_blueprint = blueprint(r.last[2]),
            spawn = QUIET,
        })
    end
end

return M
