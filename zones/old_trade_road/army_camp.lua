-- The royal army's camp (design/army_camp.md): fourteen rooms straight north of the road's last bend, behind the
-- gate at room 28. A place to talk, shop and train: only its own people are made in it. What they sell is in
-- army_services.lua.
--
-- Returns { GATE, add(road), ready() }: GATE is the road's room 28, for old_trade_road.lua's path. add adds the rooms
-- behind it, after everything else, so that on a new server the rooms made before keep their numbers. ready is for
-- once the rooms are defined. OUTLAW and staff are for Fourways, which has the same rules (fourways/town.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local people = sm.require('packs.old_trade_road.monsters.camp_people')
local services = sm.require('packs.old_trade_road.army_services')

local M = {}

M.OUTLAW = 40   -- evil points: from here the game's guards attack too

-- Somebody of the camp's, there while a player is, back 10 minutes after they're killed
function M.staff(who, n, group)
    return rb.lair{ type = 'arena-spawn', group = group or 'NPC', always = { who }, monsters = { who },
        min = n or 1, max = n or 1, per_round = n or 1, regendelay = 10 }
end
local staff = M.staff

-- The sentries let everybody in but an outlaw. The army's own soldiers go in and out as they please.
local function past_the_sentries(_, who)
    if who and who.class ~= nil and who.evil >= M.OUTLAW then return 'Not with that face, you don\'t.' end
end

M.GATE = {
    id = 'trade_road_28',
    name = 'Royal Encampment Gate',
    desc = [[The old trade road turns here, under a wall of fresh-cut logs with the bark still on. A gate stands
      open in it to the north, wide enough for a wagon, and the royal army's lion hangs over it on a blue flag.
      Beyond are rows of tents. The road runs west and south.]],
    spawn = staff(people.SENTRY, 2, 'Guard'),
}

function M.add(road)
    -- one room of the camp, `dir` from the room `from`
    local function room(from, dir, spec, who)
        if who then spec.spawn = staff(who, spec.n) end
        spec.n = nil
        rb.side_room(road, from, dir, spec)
    end

    room('trade_road_28', rb.N, {
        id = 'army_camp_gate', name = 'Inside the Gate',
        desc = [[Wagon ruts and boot prints have made one brown soup of the ground inside the gate, and somebody has
          thrown straw on it and given up. A ladder goes up to a watchtower. Wagons are drawn up to the west, and
          the camp's one street leads north between the tents.]],
    }, people.SERGEANT)
    room('army_camp_gate', rb.U, {
        id = 'army_camp_watchtower', name = 'Watchtower',
        desc = [[The platform sways a little. From here you can see the old trade road all the way down to the river
          and the bridge. Behind you, to the west, there's nothing to look at but crags.]],
    }, people.LOOKOUT)
    room('army_camp_gate', rb.W, {
        id = 'army_camp_wagon_yard', name = 'Wagon Yard',
        desc = [[Three wagons stand here with their shafts on the ground. One has arrows in its side that nobody has
          bothered to pull out. The mules look at you as though it had been your idea.]],
    }, people.WAGONER)

    room('army_camp_gate', rb.N, {
        id = 'army_camp_street_south', name = 'Camp Street, South',
        desc = [[Duckboards run up the middle of the camp between two rows of tents. Hammering comes from the east,
          where smoke hangs over an open shed, and to the west a long tent is stacked to the roof with crates.]],
    })
    room('army_camp_street_south', rb.W, {
        id = 'army_camp_quartermaster', name = 'Quartermaster\'s Tent', room_type = 'Shop', shopnum = services.STORE,
        desc = [[Crates, barrels, sacks and more crates, each with a number chalked on it, and a trestle table to
          keep people away from them.]],
    }, people.QUARTERMASTER)
    room('army_camp_street_south', rb.E, {
        id = 'army_camp_smithy', name = 'Smithy', room_type = 'Shop', shopnum = services.SMITHY,
        desc = [[A forge under a tin roof. Broken things come in on the left and go out mended on the right, and the
          pile on the left is much the bigger.]],
    }, people.SMITH)

    room('army_camp_street_south', rb.N, {
        id = 'army_camp_parade_ground', name = 'Parade Ground', n = 3,
        desc = [[A square of trodden earth, with a flagpole in the middle. A handful of recruits march up and down
          it, turning left at the word right. The barracks are to the west and a fenced yard to the east.]],
    }, people.RECRUIT)
    room('army_camp_parade_ground', rb.W, {
        id = 'army_camp_barracks', name = 'Barracks',
        desc = [[Cots in two rows, most of them empty and very neatly made. A few have a folded coat on the blanket,
          and a helmet on the coat. Past the far flap is a cage of logs.]],
    }, people.OFF_DUTY)
    room('army_camp_barracks', rb.W, {
        id = 'army_camp_stockade', name = 'Stockade',
        desc = [[A pen of sharpened logs, roofed with more logs, with one prisoner in it. The chain on his ankle is
          fastened to the best-made post in the whole camp.]],
    }, people.PRISONER)
    room('army_camp_parade_ground', rb.E, {
        id = 'army_camp_training_yard', name = 'Training Yard', trainer = services.YARD,
        desc = [[Straw men on poles stand in a row along the fence. Each has been killed several times, and somebody
          has painted a small black horse on every one.]],
    }, people.DRILLMASTER)

    room('army_camp_parade_ground', rb.N, {
        id = 'army_camp_street_north', name = 'Camp Street, North',
        desc = [[It's quieter at this end of the camp. There's a smell of vinegar from the long tent to the west,
          and candles are burning in the small one to the east. The largest tent of all stands to the north.]],
    })
    room('army_camp_street_north', rb.W, {
        id = 'army_camp_infirmary', name = 'Infirmary', room_type = 'Shop', shopnum = services.INFIRMARY,
        desc = [[Every cot is taken. The floor has been scrubbed until the boards are white, all but one corner,
          where they've stopped trying.]],
    }, people.SURGEON)
    room('army_camp_street_north', rb.E, {
        id = 'army_camp_chapel', name = 'Field Chapel',
        desc = [[A crate with a clean cloth on it is the altar. Candles stand on it, and round it, and on every
          other flat thing in the tent.]],
    }, people.CHAPLAIN)
    room('army_camp_street_north', rb.N, {
        id = 'army_camp_pavilion', name = 'Command Pavilion',
        desc = [[Carpets have been laid over the mud, and the mud is coming through. A map covers a table as long as
          a man, with lead soldiers standing on it. There are a good many more black ones than blue.]],
        commands = {
            read = {
                usage = 'Read what? There\'s a map on the table.',
                ways = {
                    map = {
                        you = {
                            'The old trade road runs from Silvermere over the river to the camp, and on to',
                            'the northwest. Blue soldiers stand on the bridge and on the camp. Black ones',
                            'stand in a crowd at the top of the map. Between them and the river there\'s',
                            'only the road, the camp, and to the west of it a blank with "rocks" written',
                            'on it.',
                        },
                        room = '%s studies the map on the table.',
                    },
                },
            },
        },
    }, people.CAPTAIN)
end

function M.ready()
    local map = sm.id.map('old_trade_road')
    sm.exit.on('before_pass', { map = map, room = sm.id.room('trade_road_28', map), dir = 'north' }, past_the_sentries)
end

return M
