-- The Clay Pits (design/sub_zones.md): the rim, the terraces, the drowned pit in the bottom, Ned Garrow's kilns along the east side, and
-- the drain that isn't one. Levels 12 to 14.
--
-- A clayman that's broken leaves something wet behind now and then (monsters/clay.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local a = sm.require('packs.red_valley.areas.common')
local people = sm.require('packs.red_valley.monsters.people')
local kinds = sm.require('packs.red_valley.monsters.pits')
local tells = sm.require('packs.red_valley.monsters.tells')
local zone, rb, D = a.zone, a.rb, a.BAND.PITS

local RIM = {
    [[The path runs along the edge of the pit, and the edge is new. There's a fence, and then a gap where there's no fence, and a good deal of fence at the bottom.]],
    [[Hods are stacked here by the hundred, in tens, with a man's care. Not one of them has ever had a brick in it, and more are being made.]],
    [[Brambles, broken jugs, and a view down four terraces to red water. Small figures go to and fro along each of them. None of them stops, or meets, or speaks.]],
    [[The turf's cut back in squares, ready to dig. The squares have been marked with string and pegs, and the pegs go on and on, over the hill, in the direction of
      somebody's farm.]],
    [[Smoke blows across from the kilns, and it smells of hot stone and burnt hair. A row of jugs stands on the wall, each with a face, and all of the faces are the
      same.]],
}
local TERRACES = {
    [[The terrace is as wide as a cart, and paved with footprints: broad, flat, without any toes. They're exactly a yard apart. They go into one another so neatly that
      there's only the one row.]],
    [[Clay has been cut here in blocks, like cheese, and stacked to dry. There's enough to build a town. Somebody has begun building one, a foot high, along the wall.]],
    [[The face of the pit goes up behind you in bands, red, grey and red again. In the grey there's a fish as long as your arm, that's been stone for a good long time.]],
    [[A plank goes down from this terrace to the next, bent like a bow in the middle. It has been mended with planks. It's mostly mends.]],
    [[There's a hollow scooped out of the wall in the shape of a man, arms and all, as if one had been lifted out. There's another beside it, not finished.]],
}
local FLOOD = {
    [[You wade. The bottom of the pit has been under red water since the night it happened, and it's up to your knees, and warm at the top and not at the bottom.]],
    [[The top of a crane stands up out of the water with a gull on it. The gull's made of clay. It turns its head.]],
    [[Planks have been laid on barrels here to make a causeway, and it sinks as you go along it, and comes up behind you with a suck.]],
    [[There's a lamp alight, down under the water, a long way further down than the pit goes. It's moving along at a walk.]],
    [[Red scum has gathered in the corner, with hods in it, and clogs, and a lunch in a spotted handkerchief.]],
}
local BOTTOM = {
    [[The digging's still going on down here. The wall has been cut back since this morning, in clean strokes, and nobody has told anybody what it's for.]],
    [[Rails run along the pit floor to a tub with no wheels. It's been pushed all the same. There's a groove as deep as your knee.]],
    [[Water trickles down the face in a hundred places, and somebody has put a pot under every one. They're all full. They're all being emptied into each other.]],
    [[A tally's scratched on the wall, in fives. It goes along the wall, up it, and round the corner, and then somebody has begun to do it smaller.]],
}
local KILNS = {
    [[Bottle kilns stand along here like a row of fat aunts, with soot up their fronts. There's a glow in the peephole of the nearest, and it winks.]],
    [[Ash is heaped up between the kilns, soft and pink, and it's hot underneath. Something small has been digging itself a bed in it.]],
    [[Shelves of jugs, bowls and basins go up to the top of the wall, and all of them have cracked. There's a crust on the ledge, black with age. It's been licked.]],
    [[The wall's too hot to lean on. Grass has grown up round it and been baked where it stood, and it tinkles.]],
}
local DETAILS = {
    'Slap, goes something round the corner, and slap, and slap.', 'A red hand is pressed into the wall, higher than you can reach.', 'Clay has got into your boots, your ears and your bread.',
    'One figure on the far terrace has stopped, and it\'s looking this way.', 'There\'s a scrap of paper in the mud, with CARRY IT THERE on it.', 'It\'s started to rain, only on this side.',
}

zone:area {
    id = 'pits', at = { 13, -23 },
    rows = {
        '  R-r-r-r',
        ' /       \\',
        'r     t   r',
        '|     |\\   \\',
        'r-t-1 t-t   g',
        ' \\|   |  \\  |',
        '  t t-t   1-r-r',
        '  | |  \\  |    \\',
        '  t-1   f-f-f   r',
        '  |  \\  |X|X|   |',
        '  t   f-f-2-f-t-r',
        '   \\  |X| | |   |',
        '    t-f-f-f-2   K',
        '    |  \\|X|    /|',
        '    D-d-2-f k-k-4-k',
        '    |   |X| |X  |',
        '    d-5-6-f k-3-k-k',
        '     \\|   | |  /|X|',
        '      d-p-p-p W k-3',
        '      |X| |    /|',
        '      p-5-p-6-p-r-r',
        '       \\|X| |  \\|',
        '        p-p-5   r-r-r',
        '         \\|     |  \\',
        '          M     r-r-r',
        '                     \\',
        '                      E',
    },
    legend = {
        r = { name = 'The Rim of the Pits', texts = RIM, details = DETAILS, spawn = a.wander(D) },
        t = { name = 'The Terraces', texts = TERRACES, details = DETAILS, spawn = a.wander(D, D + 1) },
        f = { name = 'The Drowned Pit', texts = FLOOD, details = DETAILS, spawn = a.wander(D + 1, D + 3) },
        d = { name = 'The Bottom of the Pit', texts = BOTTOM, details = DETAILS, spawn = a.wander(D + 1, D + 3) },
        p = { name = 'The Bottom of the Pit', texts = BOTTOM, details = DETAILS, spawn = a.wander(D, D + 1) },
        k = { name = 'Among the Kilns', texts = KILNS, details = DETAILS, spawn = a.wander(D + 2) },
        ['1'] = { like = 't', spawn = a.lair(D, D, 2) },
        ['2'] = { like = 'f', spawn = a.lair(D + 1, D + 1, 3) },
        ['3'] = { like = 'k', spawn = a.lair(D + 2, D + 2, 3) },
        ['4'] = { like = 'k', spawn = a.lair(D + 8, D + 8, 1, 10) },
        ['5'] = { like = 'p', spawn = a.lair(D, D, 3) },
        ['6'] = { like = 'd', spawn = a.lair(D + 3, D + 3, 2) },
        R = { id = 'pits_rim', name = 'The Steps into the Pits', spawn = a.NOTHING,
            desc = [[Steps go down from here that were cut for carts. There's a hut with a board for the men's names, and all of the pegs are on OUT. Under it, very neat, is a row of clay
              thumbs, one for each man that came in after.]] },
        g = { id = 'garrows_pottery', name = 'Ned Garrow\'s Pottery', flags = { 'Protected' }, spawn = a.home(people.GARROW),
            desc = [[It's a long shed with one wheel in it and one stool, and a window over the pit. There's a jug on the wheel. There are squashed jugs in the barrel beside it, all of the one shape. A second
              stool hangs on the wall, dusted.]] },
        K = { id = 'kiln_yard', name = 'The Kiln Yard', spawn = a.NOTHING,
            desc = [[You go down through an arch of green tiles, a really beautiful green, like looking up from the bottom of a pond. Heat comes to meet you. NED AND ISOBEL GARROW, it says over the arch. It hums,
              and you can hear that it isn't the arch.]] },
        D = { id = 'drain_mouth', name = 'The Mouth of the Drain', spawn = a.wander(D + 3),
            desc = [[It's a brick arch as high as a house, in the north wall of the pit, with an iron ladder going down inside. It must have been the finest drain in the kingdom. It goes in under the hill, and it slopes
              the wrong way.]] },
        W = { id = 'kilnwifes_hearth', name = 'The Great Kiln\'s Place', spawn = a.den(kinds.KILNWIFE, 80),
            desc = [[A ring of scorched brick, twenty paces over, where the biggest kiln used to stand. It's about two feet to the left of where it was. There are jugs all round the edge, set out for a child's tea, and
              what's in them has boiled dry. There's a low wall to get behind.]],
            on = { tick = tells.boss {
                kind = kinds.KILNWIFE, every = 5, word = 'duck', all = true, damage = { 28, 52 }, element = 'hot',
                warn = 'The Kilnwife takes a deep breath, and her door swings open. It\'s white in there. Everything above the wall is about to be cooked.',
                safe = 'You duck behind the wall, and the fire goes over like a river.', others = '%s ducks.',
                hit = 'The fire comes out of her door and all over you!',
                phases = { { at = 50, run = function(_, ctx)
                    for _ = 1, 2 do sm.spawn{ kind = kinds.KILN_IMP, map = ctx.room.map, room = ctx.room.room } end
                    sm.room.tell(ctx.room.map, ctx.room.room, 'The Kilnwife rattles her grate, and two imps climb out of it, grinning.', 'red')
                end } },
            } } },
        M = { id = 'drying_shed', name = 'The Drying Shed', spawn = a.lair(D, D, 3),
            desc = [[They make themselves here. It's all laid out: a trough of wet clay, a rack of arms, a bucket of water, and a pile of paper slips with a stone on it. Along the bench sit four that aren't dry yet. They
              turn their heads all the same.]],
            commands = a.reads('Read what? There are the slips.', { slips = 'CARRY IT THERE, it says. PUT IT DOWN. COME BACK FOR MORE. The writing was a man\'s, at first. On the slips at the top it\'s been copied by '
                .. 'something that didn\'t know which way up it went.' }) },
        E = { id = 'pits_moor', name = 'The Last Peg', spawn = a.NOTHING,
            desc = [[One last peg with one last bit of string marks the end of the digging, and the clay men stop here as if there were a wall. East of it is moor, brown and wet, and it goes up to a round bald hill. No bird's
              singing on it, and you notice that none was singing here.]] },
    },
    links = {
        { 'pits_rim', rb.N, 'pits_gate' }, { 'pits_moor', rb.E, 'moor_west' }, { 'drain_mouth', rb.D, 'drain_foot' },
    },
}

-- ---------------------------------------------------------------- the drain

local DRAIN = {
    [[Brick, all round you, a perfect circle of it, and as tight as the day it was laid. A thread of water runs along the bottom, uphill.]],
    [[There are iron rings in the roof every ten paces, for lamps. The lamps are there. They're burning, with water in them.]],
    [[Somebody has hung a coat on a nail and a hat on the coat. It drips, and the drips fall sideways, further in.]],
    [[The bricks have been marked in chalk, yard by yard, and beside each yard is a sum of money. It's a great deal of money for a yard.]],
}
local DRAIN_DETAILS = {
    'A cough comes along the pipe, and goes by you.', 'Your ears pop.', 'It ought to smell. It smells of frost.', 'Shovels are leaning in a row, as if it was dinner time.',
}

zone:area {
    id = 'drain', at = { 12, -25 }, z = -1,
    rows = {
        '    Z-.',
        '      |',
        '  1-. .',
        '   \\|/',
        '    .',
        '    |\\',
        '  2-. .-1',
        '      |X|',
        '      .-.',
        '      |',
        '      F-.-3',
        '        |',
        '        P',
    },
    legend = {
        ['.'] = { name = 'The Drain', texts = DRAIN, details = DRAIN_DETAILS, light = -150, spawn = a.wander(D + 3) },
        ['1'] = { like = '.', spawn = a.lair(D + 3, D + 3, 2) },
        ['2'] = { like = '.', spawn = a.lair(D + 3, D + 3, 3) },
        ['3'] = { like = '.', spawn = a.lair(D + 1, D + 1, 3) },
        F = { id = 'drain_foot', name = 'The Foot of the Ladder', light = -120, spawn = a.wander(D + 3),
            desc = [[The ladder ends in cold water to the ankle. It's a fine wide pipe, big enough to drive a wagon down, and it has rails. No drain has rails. Twelve pairs of boots stand on a ledge, out of the wet.]] },
        P = { id = 'pitmens_bothy', name = 'The Pitmen\'s Bothy', light = -120, spawn = a.lair(D + 3, D + 3, 2),
            desc = [[A room for the men to eat in: a bench, a stove, twelve mugs. A pack of cards has been dealt, and one hand's a good one. There's a foreman's PIT-BOOK on a string by the door, with a pencil. It's
              the only dry thing in here.]] },
        Z = { id = 'drains_end', name = 'The End of the Drain', light = -200, spawn = a.lair(D + 3, D + 3, 3),
            desc = [[It doesn't come out anywhere. It stops, right under the hill, in a round chamber, and in the middle of the floor there's a silver line set in the bricks, in a ring, with old candle ends. The roof's
              gone. Where it was there's nothing but clay, going up.]] },
    },
    links = { { 'drain_foot', rb.U, 'drain_mouth' } },
}
