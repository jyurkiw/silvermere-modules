-- Vail Manor (design/sub_zones.md): the gardens, which have got away, then the house, which hasn't. Levels 13 to 16.
--
-- Two ways in: the front door, which is the steward's key's, and the coal hatch in the kitchen yard, which has to be looked for. The house is
-- four areas, one to a floor.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local a = sm.require('packs.red_valley.areas.common')
local people = sm.require('packs.red_valley.monsters.people')
local kinds = sm.require('packs.red_valley.monsters.manor')
local tells = sm.require('packs.red_valley.monsters.tells')
local zone, rb, G, H = a.zone, a.rb, a.BAND.GARDENS, a.BAND.HOUSE

-- ---------------------------------------------------------------- the gardens

local WALK = {
    [[The long walk goes on between hedges twice your height. They've been cut into shapes: a chessman, a swan, a lady with a parasol. The lady's facing you. She was facing the
      other way.]],
    [[White pebbles, raked in lines. There are lantern hooks all along on the left side, and on the right there are places in the hedge where something came out, and places where it
      went back in.]],
    [[An urn stands on either side of the walk, full of black soil. Someone has been putting the weeds in and pulling the flowers out.]],
    [[A sundial says that it's ten to seven. The sun says otherwise. The shadow on the dial shakes a little when you look at it.]],
}
local GARDEN = {
    [[The lawn has grown up and seeded and fallen over, year on year, until it's like walking across a bed. Croquet hoops catch your feet. A ball rolls out from somewhere, slowly, and
      stops.]],
    [[Marble people stand about in the long grass, with hardly a thing on. Some of the plinths have nobody on them. There's a path from one of those down to the water, of very small deep
      footprints.]],
    [[This was a herb garden, with a box hedge round every bed. The box has gone on without the herbs. There are green dogs asleep all over it, till you see that they're hedge, and till
      you see that they're asleep.]],
    [[A summerhouse leans in the nettles. There's a book face down on the bench, and a cushion with a dent. The dent goes in a little further as you watch, and somebody sighs.]],
    [[White feathers lie across the grass, each with an eye at the end. They all look the same way. It's behind you.]],
}
local MAZE = {
    [[It's a maze. It always was, though it had fewer corners in it. The hedge has closed up behind you, not quite all the way, like a door left on the latch.]],
    [[Left, or right, or back. There's a glove on the ground, to mark the way, and a yard further on there's another glove, and further on there's what the owner tried after gloves.]],
    [[The hedge here has been cut lately: small, quick bites, at the height of your throat. The clippings are swept into a pile.]],
    [[A child's hoop hangs in the leaves, higher every year. From here you can hear the fountain, on your left. A step further on it's on your right.]],
}
local POND = {
    [[There's a long pool here, with a stone rim to sit on, and lilies as big as tables. A nymph with a jug's meant to be pouring water into it. She has put the jug down.]],
    [[Steps go down under the green water, and there's a boat on the bottom of the pool, a pretty one, with cushions. The oars are shipped.]],
    [[Reeds stand along the edge of the pool as straight as a guard. The carp come up when they see you. They're used to crumbs, and they're used to being thrown other things.]],
}
local TERRACE = {
    [[A stone terrace runs along under the south windows, with a view of a bald red hill. The curtains are drawn on the inside. A hand comes through one of them, wipes a pane, and goes
      in.]],
    [[Iron chairs have been put out along the terrace, one to every window, and there's a rug folded on each. It's what you'd do for a lot of old people, on a fine evening, to see the
      view.]],
    [[Vines have come up over the balustrade, and there's a white line painted on the flagstones, and the vines have stopped at that. Somebody has been quite firm with them.]],
}
local OUT = {
    'A hedge rustles, and the one across from it answers.', 'A peacock screams like an aunt who has found a mouse.', 'There\'s a smell of box and cold soup.',
    'Something wet and stony is walking on gravel.', 'A window lights up on the first floor, and goes out.', 'A trowel is stuck in the bed. It wasn\'t there when you looked before.',
}

zone:area {
    id = 'gardens', at = { 29, -19 },
    rows = {
        '  L g-R-g',
        ' /  |X  |',
        'G-w-w-w-w-w',
        '  | | |\\  |',
        '  g-1 g m-m',
        '  |  \\|X| |',
        '  g   m-3-m',
        ' /|   |X  |',
        'p-2-p-m-m g',
        '|  \\  |  /|',
        'p-p-p g-B-g-1',
        '|X| |X| |  \\',
        'p-2 p-g-t-4-t-t-t-t-t',
        '  |   |   |',
        '  p-g-k-k-k',
        '     \\|',
        '      k',
        '      |',
        '      S',
    },
    legend = {
        w = { name = 'The Long Walk', texts = WALK, details = OUT, spawn = a.wander(G) },
        g = { name = 'The Manor Gardens', texts = GARDEN, details = OUT, spawn = a.wander(G, G + 2) },
        m = { name = 'The Maze', texts = MAZE, details = OUT, spawn = a.wander(G) },
        p = { name = 'The Lily Pool', texts = POND, details = OUT, spawn = a.wander(G + 1, G + 2) },
        t = { name = 'The South Terrace', texts = TERRACE, details = OUT, spawn = a.wander(G + 1, G + 2) },
        ['1'] = { like = 'g', spawn = a.lair(G, G, 2) },
        ['2'] = { like = 'p', spawn = a.lair(G + 1, G + 1, 2) },
        ['3'] = { like = 'm', spawn = a.lair(G, G, 3) },
        ['4'] = { like = 't', spawn = a.lair(G + 2, G + 2, 2) },
        k = { name = 'The Kitchen Garden', details = OUT, spawn = a.wander(G, G + 1), texts = {
            [[Cabbages have been let grow here for twenty-two years, and stand up on stalks like palm trees. Somebody has stuck a fork in the ground to dig one row, and it's still
              digging it.]],
            [[A brick wall keeps the wind off this bed. There are pear trees nailed to it with their arms out, all in a line, and they've all pulled one hand free.]],
            [[Bell jars stand over the seedlings, and there's a small face in each. They're cauliflowers, on the whole.]],
        } },
        G = { id = 'manor_gate', name = 'The Gate of Vail Manor', spawn = a.NOTHING,
            desc = [[Two stone pears on two stone posts, and a gate that's been painted this year. It's open. VAIL, it says, and under it on a card, SUPPER AT SEVEN, CARRIAGES NOT REQUIRED. There's a
              lodge on the left with a lamp in the window, and somebody's looking at you over the top of a book.]] },
        L = { id = 'the_lodge', name = 'The Steward\'s Lodge', flags = { 'Protected' }, spawn = a.home(people.LISLE),
            desc = [[It's a small brown room, with a clock, a desk and one good chair, and a rail with forty walking sticks in it that visitors have left. The visitors' book lies open on the desk with a
              ruler across it. From the window you can see the gate, and the hill, and he has turned the chair to the gate.]] },
        R = { id = 'rose_garden', name = 'The Rose Garden', spawn = a.home(people.AMERY),
            desc = [[Here somebody's winning. The beds are weeded, the paths are swept, and there are roses in every red there is, down to one that's nearly black. All round the edge, the hedge has got its
              shoulders over the wall.]] },
        B = { id = 'the_bulls_lawn', name = 'The Bull\'s Lawn', spawn = a.lair(G + 8, G + 8, 1, 10),
            desc = [[It's a round lawn, as smooth as cloth, in the middle of the maze's south side. There's a ring trodden in it, and a plinth of earth in the centre with four deep holes where the roots
              were. A pair of garden shears lies here. They've been stepped on.]] },
        S = { id = 'manor_moor_gate', name = 'The Garden\'s End', spawn = a.NOTHING,
            desc = [[A plain wooden gate goes out of the kitchen garden onto the moor. There's a boot scraper, and a peg with a grey cloak on it, a lady's, for bad weather. It's been hanging there for
              a while. From the gate, one line of old footprints has been kept clear of grass, all the way up the hill, and there's no line back.]] },
    },
    links = {
        { 'manor_gate', rb.W, 'balustrade' }, { 'gardens_5_1', rb.E, 'front_steps' }, { 'gardens_10_6', rb.E, 'kitchen_yard' },
        { 'manor_moor_gate', rb.S, 'moor_gate' },
    },
}

-- ---------------------------------------------------------------- the house

local PASSAGES = {
    [[The passage is lit by candles in silver hands, and the hands turn to follow you. There's not a speck of dust. A duster comes round the corner by itself, sees you, and goes back.]],
    [[Portraits hang down both sides, Vails for three hundred years, all with the same nose. There are more frames than there are people in them.]],
    [[A runner of red carpet's been laid here for boots. A tray stands on a side table, with a hundred and one gilt cards on it, a silver pencil, and ticks beside most of the names.]],
    [[There's a row of pegs along the wall with outdoor things on them: shawls, caps, a small pair of clogs. They're hung up wet. They've been wet for twenty-two years.]],
    [[You can smell soup. Somebody's humming, and somebody's laying forks, and it's always in the next room.]],
}
local ROOMS = {
    [[Chairs from all over the house have been set out in rows here, down to the nursery's. There's a card on each, with a name. Some of the cards have been turned over.]],
    [[This is a drawing room, with its shutters closed and its fire lit. A game of draughts has been left on the table. It's black's move. After a moment, black moves.]],
    [[Blankets are stacked to the ceiling, and pillows, and forty chamber pots. She'd thought of everything. There's a list pinned to the door, headed IF THEY CAN'T GO HOME.]],
    [[Under the dust sheets there are shapes, sitting. You lift a corner, and it's only a chair. The next one along has let its breath out.]],
    [[A long looking glass takes up one wall. It shows the room, the candles, and a good many people standing about with plates in their hands. It doesn't show you.]],
    [[Somebody has put all the clocks in here, thirty or so, and shut the door on them. They're all striking seven, not very loudly, one after another.]],
}
local INDOORS = {
    'A bell rings, below. Feet go by, with nobody on them.', 'The candles lean over, as if someone had passed.', 'A picture has been straightened since you came in.',
    'Someone has put out a napkin for you.', 'There\'s a dog somewhere, and it has heard you.', 'A floorboard gives, in the room above.',
}

zone:area {
    id = 'house', at = { 35, -17 },
    rows = {
        '  r-r   L-r',
        '  |     |',
        '  p-p-p-p-p',
        '  |   |   |',
        '  1   p   2',
        '      |   |',
        'FdH-A-p-B-p-p',
        '  |   |   | |',
        '  3   p   q-Q',
        '      |   |',
        '  1-p-p-p-p',
        '  |   |   |',
        '  r   K-s 2',
        '      |  \\|',
        '      P   C',
        '          h',
        '          Y',
    },
    ways = { d = rb.door{ lock = 'locked', key = sm.id.item('house_key'), bonus = -40, open_steps = 12 }, h = rb.hidden_exit{ bonus = 10 } },
    legend = {
        p = { name = 'A Passage in Vail Manor', texts = PASSAGES, details = INDOORS, spawn = a.wander(H, H + 3) },
        r = { name = 'A Room in Vail Manor', texts = ROOMS, details = INDOORS, spawn = a.wander(H + 1, H + 3) },
        ['1'] = { like = 'r', spawn = a.lair(H, H, 2) },
        ['2'] = { like = 'r', spawn = a.lair(H + 1, H + 1, 2) },
        ['3'] = { like = 'r', spawn = a.lair(H + 3, H + 3, 2) },
        F = { id = 'front_steps', name = 'The Front Steps', spawn = a.NOTHING,
            desc = [[Seven white steps, scrubbed this morning, go up to a black door with a lion on it. The lion has a ring in his teeth. The lamps on either side are lit. If you listen at the door you can hear
              plates.]] },
        H = { id = 'great_hall', name = 'The Great Hall', spawn = a.lair(H, H, 2),
            desc = [[Black and white squares go off in every direction to a stair as wide as a street. A hundred and forty coats hang here, with a ticket on each. There's a table with a box of tickets, a bowl of
              peppermints for the children, and a footman. That's to say, there's his coat.]] },
        A = { id = 'grand_stair', name = 'The Foot of the Stair', spawn = a.wander(H, H + 2),
            desc = [[The stair goes up, divides under a great portrait, and goes on up. It's a small upright woman in grey, with her hand on a stone wall. The label says HESPER, WITH HER PEARS. The pears
              are beautifully done. She's looking past them, out of the window, at the hill.]] },
        B = { id = 'the_serving_room', name = 'The Serving Room', spawn = a.lair(H + 1, H + 1, 2),
            desc = [[Sixty-three plates stand here along a hot shelf, with a cover on every one. There's a name on each cover. Now and then a grey hand comes out of the air and turns one round, so that it won't
              stick.]] },
        L = { id = 'the_library', name = 'The Library', spawn = a.lair(H + 3, H + 3, 3),
            desc = [[There are books up to the ceiling, and a ladder on a rail, and aunts between the windows. It's mostly fruit. One shelf's all letters, tied up in green ribbon, and the label says THE
              WOOD, W. OF FOURWAYS. ON GRAFTS. They've been read until the folds gave.]] },
        q = { id = 'supper_foot', name = 'The Foot of the Table', spawn = a.NOTHING,
            desc = [[The supper room's laid for two hundred and three. The table goes away from you like a road, with a pie to every six places. There are people in most of the chairs, or there's a way the
              light falls, and they've all got the look of having been told that they mustn't go home yet.]] },
        Q = { id = 'supper_head', name = 'The Head of the Table', spawn = a.den(kinds.HOUSEKEEPER, 90),
            desc = [[One chair's empty at the head of the table. A tureen as big as a bath is steaming at the sideboard, and beside it a bell rope comes down out of the ceiling, red, with a tassel. There's a
              window, painted over on the inside, on the side that looks to the village.]],
            on = { tick = tells.boss {
                kind = kinds.HOUSEKEEPER, every = 5, word = 'cut', damage = { 24, 44 },
                warn = 'Mrs Harbottle looks at you, and reaches for the bell rope. It comes down right beside you. "Would somebody," she says, "see to this person?"',
                room = 'Mrs Harbottle reaches past %s for the bell rope.',
                safe = 'You cut the bell rope through. She pulls it, and gets a lapful.', others = '%s cuts the bell rope. In a moment there\'s another.',
                hit = 'The bell rings, and a tray of hot fat comes out of the wall at you, very fast!', element = 'hot',
                phases = {
                    { at = 70, run = function(_, ctx)
                        for _ = 1, 2 do sm.spawn{ kind = kinds.FOOTMAN, map = ctx.room.map, room = ctx.room.room } end
                        sm.room.tell(ctx.room.map, ctx.room.room, '"Footmen!" says Mrs Harbottle. Two coats get up from the table.', 'red')
                    end },
                    { at = 35, run = function(_, ctx)
                        for _ = 1, 2 do sm.spawn{ kind = kinds.MAID, map = ctx.room.map, room = ctx.room.room } end
                        sm.room.tell(ctx.room.map, ctx.room.room, '"Girls!" says Mrs Harbottle, and she isn\'t humming any more.', 'red')
                    end },
                },
            } } },
        K = { id = 'manor_kitchen', name = 'The Kitchen', spawn = a.lair(H + 2, H + 2, 2),
            desc = [[Six ranges are roaring, and there's nobody at any of them. Spoons stir. A knife goes through onions like rain. Dogs lie on the hearthstones as big as calves, with their chins on their paws, and their
              eyes go from you to the joint and back.]] },
        s = { id = 'scullery', name = 'The Scullery', spawn = a.wander(H + 1),
            desc = [[The plates come in here from supper, all of them clean, and they're washed. There's a sink you could launch, and a mangle, and a line of grey aprons that aren't quite hanging from the
              line.]] },
        P = { id = 'the_pantry', name = 'The Pantry', spawn = a.NOTHING,
            desc = [[Hams, jars, and a marble slab with a pie on it that has HARBOTTLE'S BEST pricked in the crust. A stone stair goes down behind the door, and there's a cold breath on it with a good deal of wine in
              it.]] },
        C = { id = 'coal_store', name = 'The Coal Store', light = -80, spawn = a.NOTHING,
            desc = [[It's black in here, and it slides. There's a line of light along the bottom of a hatch in the south wall, and a chute goes down through the floor. Someone has written on the wall in chalk: WIPE
              YOUR FEET. MRS H.]] },
        Y = { id = 'kitchen_yard', name = 'The Kitchen Yard', spawn = a.NOTHING,
            desc = [[It's a brick yard with a pump and a kennel, and a door without a handle on this side. It's swept, all but for a trail of coal dust that comes in at the gate, crosses the bricks, and stops at a
              blank bit of the north wall.]] },
    },
    links = {
        { 'front_steps', rb.W, 'gardens_5_1' }, { 'kitchen_yard', rb.W, 'gardens_10_6' }, { 'grand_stair', rb.U, 'stair_head' },
        { 'the_pantry', rb.D, 'cellar_foot' }, { 'coal_store', rb.D, 'coal_cellar' },
    },
}

local BEDROOMS = {
    [[A four-poster stands here with its curtains drawn, and there are eight pairs of shoes lined up outside them, from a man's down to a baby's. Somebody inside turns over.]],
    [[Every bed in this room's been pushed together to make one. It'd sleep twenty. It has been warmed, and there's a warming pan going slowly up and down it.]],
    [[A washstand, a jug, and a window that looks out at the gardens. There's a face drawn in the breath on the glass, on the outside, and this is the first floor.]],
    [[Wardrobes stand along the walls with their doors ajar, and nothing in them but hangers. The hangers are swinging. It's a gentle sort of noise, like cutlery.]],
}

zone:area {
    id = 'upstairs', at = { 36, -18 }, z = 1,
    rows = {
        'b-1 g b-2',
        '|   |   |',
        'g-g-3-g-g',
        '|   |   |',
        'b T-g   N',
        '    |   |',
        '1-g-g-3-g',
        '    |   |',
        '    S a-M',
    },
    legend = {
        g = { name = 'The Upstairs Gallery', texts = PASSAGES, details = INDOORS, spawn = a.wander(H, H + 3) },
        b = { name = 'A Bedroom', texts = BEDROOMS, details = INDOORS, spawn = a.wander(H + 1) },
        ['1'] = { like = 'b', spawn = a.lair(H + 1, H + 1, 2) },
        ['2'] = { like = 'b', spawn = a.lair(H + 1, H + 1, 3) },
        ['3'] = { like = 'g', spawn = a.lair(H + 3, H + 3, 2) },
        T = { id = 'stair_head', name = 'The Head of the Stair', spawn = a.wander(H, H + 3),
            desc = [[You come up under the eyes of eleven aunts. They've been hung round the stairwell so that nobody can use it without being looked at. A twelfth frame, over the door, is empty, and
              the paint's wet.]] },
        N = { id = 'the_nursery', name = 'The Nursery', spawn = a.lair(H, H, 3),
            desc = [[A rocking horse, a doll's house, and forty small beds that don't belong here. There's a night light burning in a saucer. In the doll's house it's evening, and there's a long table,
              and they're all sitting at it.]] },
        S = { id = 'the_study', name = 'The Dame\'s Study', spawn = a.lair(H + 3, H + 3, 3),
            desc = [[It's a small, plain room, much the coldest in the house. There's a big desk with one DRAWER, a chair, a map of the valley with a red thumbprint on the pass, and a candle that has been burned right
              down, all in one night. No one has dusted in here. They come as far as the door.]] },
        M = { id = 'dames_bedroom', name = 'The Dame\'s Bedroom', spawn = a.NOTHING,
            desc = [[There's a narrow bed, made, and a pair of muddy shoes that nobody has cleaned. She got as far as the chair by the window. The arms of it are scratched, in fours, right down to the
              wood.]] },
        a = { id = 'attic_stair', name = 'The Attic Stair', spawn = a.wander(H + 1),
            desc = [[A steep little stair goes up behind a door that's papered to look like wall. It's for the maids. It's worn hollow, and you can hear them coming down it, in step, and there's a
              draught, in step, and then they've gone by.]] },
    },
    links = { { 'stair_head', rb.D, 'grand_stair' }, { 'attic_stair', rb.U, 'attic_landing' } },
}

zone:area {
    id = 'attics', at = { 37, -20 }, z = 2,
    rows = {
        '  .-1',
        ' /  |',
        '.   .-.',
        '|   |',
        '2-.-L',
    },
    legend = {
        ['.'] = { name = 'The Attics', details = INDOORS, spawn = a.wander(H + 1, H + 3), texts = {
            [[Iron bedsteads go along under the slates, each with a grey dress laid out on it, and each dress gets up as you come in, and sits down again when it sees you're nobody.]],
            [[Trunks, a harp, a stuffed bear with a tray. The best of three hundred years has been put up here to make room for blankets. There are aunts stacked against the chimney, face to the wall, and one of
              them's knocking.]],
            [[The rain's got in, and something has been put under it to catch the drip: a soup tureen, with a pear on the lid. A bat's hanging from the pear.]],
            [[A round window looks north over the whole valley to the slide. There's a chair in front of it, a lady's, and a spyglass on the sill. The glass is trained on where Redford was.]],
        } },
        ['1'] = { like = '.', spawn = a.lair(H + 1, H + 1, 3) },
        ['2'] = { like = '.', spawn = a.lair(H + 3, H + 3, 2) },
        L = { id = 'attic_landing', name = 'Under the Slates', spawn = a.wander(H + 1),
            desc = [[The maids' stair comes up in the middle of the attics, by a row of bells on springs, each with the name of a room. The one for STUDY is wrapped in a stocking.]] },
    },
    links = { { 'attic_landing', rb.D, 'attic_stair' } },
}

zone:area {
    id = 'cellars', at = { 37, -22 }, z = -1,
    rows = {
        'W-.-1-.',
        '|  \\|  \\',
        '.   .-.-2',
        '|  /   \\|',
        '.-F-.-C-.',
    },
    legend = {
        ['.'] = { name = 'The Manor Cellars', details = INDOORS, light = -120, spawn = a.wander(H, H + 2), texts = {
            [[Barrels go off into the dark on both sides, as high as the vault. There's a slate on each with a year on it. They stop at one year, and there's a barrel after that with a slate, and no
              year.]],
            [[Salt pork, candles, coal, and sacks and sacks of flour. You could stand a siege here. That's what it's for. She'd laid in enough for a hundred and forty people, for as long as it took.]],
            [[A gutter runs down the middle of the floor. The rats have been told to use it, by the look of them, and to keep to the left.]],
            [[Empty bottles lie in racks with their necks all one way. Something sighs in one of them when you go by, and it's answered along the row.]],
        } },
        ['1'] = { like = '.', spawn = a.lair(H + 2, H + 2, 2) },
        ['2'] = { like = '.', spawn = a.lair(H + 2, H + 2, 3) },
        W = { id = 'wine_cellar', name = 'The Best Cellar', light = -120, spawn = a.lair(H + 8, H + 8, 1, 10),
            desc = [[There's sand on this floor, combed into waves, and a table with one candle, one glass and one white napkin. The bottles lie in alcoves with a pear tree on every cork. A chair's been drawn up to the
              table, and there's a tailcoat over the back of it, with its arms folded.]] },
        F = { id = 'cellar_foot', name = 'The Foot of the Cellar Stair', light = -80, spawn = a.wander(H),
            desc = [[The stair comes down among hams and strings of onions. There's a hook for a lantern, and a board of hooks for keys, and all of the keys have gone with somebody.]] },
        C = { id = 'coal_cellar', name = 'The Coal Cellar', light = -120, spawn = a.NOTHING,
            desc = [[You come down the chute on a slope of coal. There's a shovel, a bath, and a long trail of paw prints, black on the flags, each the size of a saucer. They go off, and they come back, and there's a
              coal-black patch by the wall that's still warm.]] },
    },
    links = { { 'cellar_foot', rb.U, 'the_pantry' }, { 'coal_cellar', rb.U, 'coal_store' } },
}
