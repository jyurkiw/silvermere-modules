-- Fourways, the trade post at the end of the road (design/trade_town.md, section 3): one long street of 9 rooms from
-- gate to gate, a short lane north and south from its middle, and 12 buildings, six a side.
--
--                                 north_gate
--   stables chandler tower_hall   north_lane   inn       bank       healer
--   street_w3   _w2     _w1       crossroads   street_e1    _e2       _e3
--   tannery smithy  general_store south_lane   guildhall wagon_yard guard_house
--                                 south_gate
--
-- west_gate and east_gate are at the street's ends. Every name starts with fourways_.
--
-- Only its own people are made in it. Nothing follows anybody in: the gates are rooms of the type Guard, and the
-- game keeps every other type out of those. Outlaws are turned away as at the royal army's camp, on all seven ways
-- in: the old trade road's, and those of the six roads out (roads_out.lua).
--
-- Returns { add(road), watch(room, dir), ready() }:
--   add    adds the 25 rooms to the road's graph
--   watch  sets the guards on the way `dir` out of the road's room `room`, into a gate. For ready() time
--   ready  for once the rooms are defined

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local camp = sm.require('packs.old_trade_road.army_camp')
local people = sm.require('packs.old_trade_road.monsters.fourways_people')
local roads_out = sm.require('packs.old_trade_road.fourways.roads_out')
local services = sm.require('packs.old_trade_road.fourways.services')

local M = {}

local function at_the_gate(_, who)
    if who and who.class ~= nil and who.evil >= camp.OUTLAW then
        return '"We\'ve enough of your sort outside," says the guard on the gate.'
    end
end

function M.watch(room, dir)
    local map = sm.id.map('old_trade_road')
    sm.exit.on('before_pass', { map = map, room = sm.id.room(room, map), dir = dir }, at_the_gate)
end

local function reads(usage, what, lines, seen)
    return { read = { usage = usage, ways = { [what] = { you = lines, room = seen } } } }
end

function M.add(road)
    -- one room of the post, `dir` from `from`, with `who` in it, `n` of them
    local function room(from, dir, id, name, desc, who, n, more)
        local spec = more or {}
        spec.id, spec.name, spec.desc = 'fourways_' .. id, name, desc
        if who then spec.spawn = camp.staff(who, n, who == people.GUARD and 'Guard' or nil) end
        if from then
            rb.side_room(road, 'fourways_' .. from, dir, spec)
        else
            rb.room(road, spec)
        end
    end

    local function sells(shopnum) return { room_type = 'Shop', shopnum = shopnum } end

    -- the lane, from the south gate to the north
    room(nil, nil, 'south_gate', 'Fourways, South Gate',
        [[The gate is oak, and has been mended with whatever there was: a church door, a shop counter, half a boat.
          Arrows stand in it as thick as bristles. A tall signpost just inside points back the way you came. The
          road runs south, and a lane leads north into the post.]],
        people.GUARD, 2, { commands = reads('Read what? There\'s a signpost by the gate.', 'sign',
            'In tall white letters: "SOUTH ROAD LEADS TO SILVERMERE!" Somebody has scratched "good luck" under it.',
            '%s reads the signpost.') })
    room('south_gate', rb.N, 'south_lane', 'South Lane',
        [[A lane between two high blank walls, just wide enough for a wagon. An overturned cart has been left ready
          to be dragged across it. The crossroads are to the north, and the south gate behind it.]])
    room('south_lane', rb.N, 'crossroads', 'The Crossroads',
        [[This is the middle of Fourways, and of everything for miles. A fingerpost stands here with more arms than
          it was made for. Buckets of sand and water are lined up round its foot. The street runs east and west, and
          lanes lead north and south.]],
        people.TOWNSMAN, 1, { commands = reads('Read what? There\'s a fingerpost.', 'post',
            { 'FOURWAYS, says the board on top, and under it are seven arms. The four old ones are',
              'carved. The other three have been nailed on since, wherever there was room.' },
            '%s counts the arms on the fingerpost.') })
    room('crossroads', rb.N, 'north_lane', 'North Lane',
        [[The lane runs along the foot of a short stone tower, and the ground in front of it is scorched. The
          shutters in the houses are nailed closed. The north gate is just ahead, and the crossroads south.]])
    room('north_lane', rb.N, 'north_gate', 'Fourways, North Gate',
        [[The north gate stands open just wide enough for a man and a pike. A tree trunk lies beside it, ready to
          drop across, with a heap of paving stones. Cold air comes through. A road goes out to the north, and
          the lane leads back south.]],
        people.GUARD, 2)

    -- the street, west of the crossroads and east
    room('crossroads', rb.W, 'street_w1', 'Fourways Street',
        [[Arrows stick out of the roofs like stubble, and nobody has gone up to get them. A tower, not a tall one,
          stands to the north, and to the south is a shop with its shutters half down. The street runs east to the
          crossroads, and west.]])
    room('street_w1', rb.W, 'street_w2', 'Fourways Street',
        [[A cart lies on its side across the mouth of an alley, with sandbags on it, and a cat on the sandbags.
          There's a smell of tar from the chandler's to the north, and hammering to the south. The street runs east
          and west.]], people.TOWNSWOMAN)
    room('street_w2', rb.W, 'street_w3', 'Fourways Street',
        [[It smells of horses to the north and of something a good deal worse to the south. The street has been
          swept anyway. It runs east, and west to the gate.]])
    room('street_w3', rb.W, 'west_gate', 'Fourways, West Gate',
        [[The west gate has been dragged open, and two wagons with their wheels off wait to be rolled across the
          gap. Buckets along the wall catch the rain, for the fires. Two roads go out, west and northwest. The
          street runs east.]],
        people.GUARD, 2)
    room('crossroads', rb.E, 'street_e1', 'Fourways Street',
        [[Two big houses face each other here. The inn is to the north, with every lamp lit. To the south is the
          merchants' guildhall, with a gilded wagon wheel over its door. The street runs west to the crossroads, and
          east.]], people.TOWNSMAN)
    room('street_e1', rb.E, 'street_e2', 'Fourways Street',
        [[The cobbles have been worn into two grooves by wheels, and both turn in at a yard to the south. A squat
          stone house with one small window stands to the north. The street runs east and west.]])
    room('street_e2', rb.E, 'street_e3', 'Fourways Street',
        [[A lantern hangs outside a house to the north, with a bench under it for those who are waiting. Boots go in
          and out of the guard house to the south. The street runs west, and east to the gate.]])
    room('street_e3', rb.E, 'east_gate', 'Fourways, East Gate',
        [[The east gate is open, and its bar stands against the wall with a horseshoe hung on it. A sail covers
          what's left of the gatehouse roof. Three roads go out, northeast, east and southeast. The street runs
          west.]],
        people.GUARD, 2)

    -- north of the street
    room('street_w3', rb.N, 'stables', 'Stables',
        [[There are stalls here for forty, and nine are taken. The mules in them have heard all of it before, and go
          on eating. The way out is south.]], people.OSTLER)
    room('street_w2', rb.N, 'chandler', 'The Chandlery',
        [[Rope hangs in coils from the beams, with lanterns, harness, buckets and hats between them, and you have to
          go sideways. The way out is south.]], people.CHANDLER, 1, sells(services.CHANDLERY))
    room('street_w1', rb.N, 'tower_hall', 'The Wizard\'s Hall',
        [[It's a small round hall with a very large chair in it. The walls are hung with framed letters. They're from
          other towers, and most of them begin "We regret." A stair goes up. The way out is south.]], people.WIZARD)
    room('street_e1', rb.N, 'inn', 'The Fifth Way',
        [[The common room is full, and nobody in it is going anywhere. Their trunks are stacked along one wall, and
          have been there long enough to be used as tables. The way out is south.]], people.INNKEEPER)
    room('street_e2', rb.N, 'bank', 'The Counting House',
        [[A counter runs from wall to wall, with iron bars from the counter to the ceiling. Behind them is a door
          with three locks. The way out is south.]], people.BANKER, 1, sells(services.BANK))
    room('street_e3', rb.N, 'healer', 'The Healer\'s House',
        [[It was somebody's parlour. There are cots where the chairs were, and bandages drying in front of the fire,
          and a clock that has been stopped. The way out is south.]], people.HEALER, 1, sells(services.HEALER))

    -- and south
    room('street_w3', rb.S, 'tannery', 'The Tannery',
        [[Hides are stretched on frames all round the walls, and more are soaking in pits you'd do well not to look
          into. Your eyes water. The way out is north.]], people.TANNER, 1, sells(services.TANNERY))
    room('street_w2', rb.S, 'smithy', 'The Smithy',
        [[Two forges are going, and arrowheads stand about in barrels. There are blades racked along one wall,
          and a long row of pegs for armour along the other. The way out is north.]], people.SMITH, 1, sells(services.SMITHY))
    room('street_w1', rb.S, 'general_store', 'The General Store',
        [[There are more empty shelves than full ones. Each has a card, and on each card the price has been crossed
          out, and written again higher up, several times. The way out is north.]], people.STOREKEEPER, 1, sells(services.STORE))
    room('street_e1', rb.S, 'guildhall', 'The Merchants\' Guildhall',
        [[A long table stands under a painted ceiling. The painting shows wagons going out to all the ends of the
          world, and a good many of them have been crossed off in chalk. The way out is north.]], people.GUILDMASTER)
    room('street_e2', rb.S, 'wagon_yard', 'The Wagon Yard',
        [[The yard would hold a dozen wagons with room to turn. Wheels lean along the fence, sorted by size, and
          somebody has chalked a tally on the gatepost with two long columns and a short one. The way out is
          north.]], people.YARDMASTER)
    room('street_e3', rb.S, 'guard_house', 'The Guard House',
        [[Royal blue hangs over the fire, with a scorch mark on it. There are pikes in racks, and names on a slate,
          and beds in the back room that never get cold. The way out is north.]], people.CAPTAIN)
end

function M.ready()
    M.watch('north_road_60', 'north')
    for _, r in ipairs(roads_out.ROADS) do M.watch(r.id:format(1), r.into) end
end

return M
