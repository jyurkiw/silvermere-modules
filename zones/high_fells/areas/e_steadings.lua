-- The steadings (design/sub_zones.md, 4): the giants' farm, from the drove road up to the top pasture. For 35 and 36.
--
-- d is the drove road, f the fields, y the yard, b the byre, h the house, o the pens, c the steading that was left.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.steadings')
local zone, N = c.zone, c.named

local DROVE = {
    [[The drove road goes along between its walls. The ruts are a yard deep, and there are ducks in them. Somebody very large has been this way in clogs, carrying something that kicked.]],
    [[A milestone here says NEXT MARKET FRIDAY. It's a real one. It came off the king's road, and they've stood it up for a joke, or to sit on.]],
    [[The walls are made out of boulders, with small ones on the top, and the small ones are as big as you. There are gaps to go through, for the dogs.]],
    [[Something has dripped all along here, white, in splashes the size of ponds, going the same way as you. It's milk. A cat with six kittens has made up her mind to live by it.]],
    [[Here the road forks round a boulder, and the boulder has a face drawn on it in tar, with its tongue out. Below, much lower down, there's another. It's cruder. The second one was done by somebody your height.]],
}
local DROVE_D = { 'A gate bangs, over the hill. It takes a while for the sound to be over.', 'Your feet can feel somebody walking, in another field.', 'There\'s a smell of warm cow, and then a great deal more of it.',
    'Rooks go over, and keep well up.', 'A dog barks once, low, like a cellar door.' }
local FIELDS = {
    [[A field of turnips. Each of them comes up to your waist, and the rows are ten paces apart. You go along in the furrow like a mouse in a drawer.]],
    [[Clover up to your ribs, with bees in it. There's a crushed place, forty feet long, where somebody's lain down on their back and looked at the sky. One hand was behind the head.]],
    [[Pasture, bitten short. A cowpat has set hard enough to stand on, and you've a good view from there. A cow's looking at you from the far wall. She's got a brand on, GARRICK, and a bell that's a bucket.]],
    [[Someone's ploughed here with a tree. The furrows go straight up the hill and over it, dead level, one after another. It's lovely work. You could bury a street in it.]],
    [[There's a heap of field stones in the corner, forty years' worth, carried off by hand. The lowest are the size of a loaf, from when somebody was little.]],
    [[Barley, over your head, going in the wind like the sea. There are paths in it, trodden by something with a good many toes, and none of them's straight.]],
    [[A dead ash stands by itself in the middle of the grass, with a swing on it. The seat's a barn door. It goes backwards and forwards a little, and it isn't the wind that's doing it, it's only stopping.]],
    [[Washing's been hung over the wall to dry: smocks you could sail to sea in, and among them, on a peg by itself, a very small yellow scarf. It would only go round your neck four times.]],
    [[Hay's been cut and cocked here, in cocks as high as a church. A wooden rake's lying in it, tines up. It's got a mousetrap's look about it, at that size.]],
    [[The spring comes out in a trough that was somebody's boat. The cattle have worn the ground round it to a bowl, and in the mud there's one line of footprints like yours, going in under the trough, and not out.]],
}
local COLD = {
    [[The roof's come off this one, and lies in the nettles, all in a piece, like a hat. There's a table standing, with four places laid. You walk about underneath it.]],
    [[Whoever lived here went away on foot, in a line, a big one and a less big and two small. The tracks are twenty years old, in what was mud. They go up the hill, to the stones. They don't hurry.]],
    [[There's a cradle here that would do for a hay wain. It's been filled in with earth, and planted, and it's all over heartsease.]],
}
local BYRE = {
    [[Stalls go off into the dark on both sides. The partitions are ships' planks. It's warm, and there's breathing, a lot of it, slow, up over your head, and now and again a drip that's as big as a hat.]],
    [[A gutter runs down the middle of the byre with a brook in it. You won't fall in twice. A lantern the size of a sentry box hangs from the beam, and swings.]],
}
local YARD = {
    [[Cobbles, each a boulder, and between them runs a small lake. There's a pump here, with a tree for a handle. Hens the size of hens look very silly in the middle of it.]],
    [[There's a mounting block that you'd need a ladder for. A cart's been set down by it, one of the drovers' own, whole, with the shafts up. It's got geraniums in it.]],
    [[A row of clogs stands along the house wall, toes out. Something's asleep in the end one. It opens an eye, and it's only a goose, but it was a long moment.]],
    [[The midden steams. It's got a path up it, and a view, and there's a cock on the top who believes that he did all this.]],
}
local HOUSE = {
    [[The kitchen floor goes on like a town square, sanded and swept. There's a dresser against the wall, a long way off, with plates up it like a row of moons, and a mouse on the third shelf, sitting up.]],
    [[Under the table it's dry and dark. Four legs go up like oaks. There are crumbs as big as loaves, and there's a pile of small boots, in a corner where the broom doesn't go.]],
    [[The fire's on a hearth that you could drill a company on. A pot hangs over it with a lid going up and down. It's porridge. You look, to be certain, and it is, it's only porridge.]],
}

zone:area {
    id = 'steadings', at = { -31, 22 },
    rows = {
        'f-F-f   f-f-T-f            ',
        '|   |   |     |            ',
        'f   f-f-f   f-f-f-F-f      ',
        '|     |         |   |      ',
        'K-f   b-B-b   D-P   f-f    ',
        '  |     | |   |       |    ',
        'f-f-f   y-y-y-k-h   F-f    ',
        '|   |   | |   | |    \\|    ',
        'f-F f-o-O y-y H-h     f    ',
        '  |   |   |  \\        |    ',
        '  f-f-f   g-d-d-f-F-f-f-C  ',
        '    |     |   |     |   |  ',
        '    f-F-f-d-f-d-d-f-f c-n  ',
        '    |   |  /    |  \\  |    ',
        '    f-f-f-f   f-d-f f-c-c  ',
        '      | |     |  \\  |   |  ',
        '      f-F-f-f-f   d-f-f-f  ',
        '        |   |     |  \\  |  ',
        '        f-f-F-f-f-d-d-d-f  ',
        '            |   |     |\\|  ',
        '            f-f-F-f   Z-d-f',
        '                         \\|',
        '                          A',
    },
    legend = {
        f = { name = 'The Giants\' Fields', texts = FIELDS, details = DROVE_D, spawn = c.hunt(5200, 5202) },
        F = { like = 'f', spawn = c.lair(5200, 5202, 2) },
        d = { name = 'The Drove Road', texts = DROVE, details = DROVE_D, spawn = c.hunt(5200, 5201) },
        y = { name = 'The Yard', texts = YARD, details = DROVE_D, spawn = c.lair(5201, 5203, 2) },
        b = { name = 'The Byre', texts = BYRE, details = DROVE_D, light = -80, spawn = c.lair(5202, 5202, 2) },
        B = { like = 'b', spawn = c.lair(5200, 5209, 2) },
        h = { name = 'The Farmhouse', texts = HOUSE, details = { 'A clock ticks, about once for your every six.', 'Somebody upstairs turns over in bed.', 'A cat looks round a table leg. It\'s the right size for the table.' }, spawn = c.lair(5203, 5203, 2) },
        H = { like = 'h', spawn = c.lair(5200, 5203, 2) },
        c = { name = 'The Cold Steading', texts = COLD, details = { 'Nettles have come up through the hearth.', 'It isn\'t a sad place, exactly. It\'s finished.', 'A door swings, and thinks better of it.' }, spawn = c.hunt(5205) },
        C = { like = 'c', spawn = c.lair(5205, 5205, 2) },
        n = N('orms_mothers', 'The Swept Hearth', [[One room of the cold steading has been kept. The floor's swept. There's a chair by the hearth, with a dent in the cushion, and a pair of knitting needles stuck in the wall like spears. The wool on them's yellow.]]),
        A = N('drove_foot', 'The Foot of the Drove', [[The walls begin here, and there's a sign nailed across them, in letters as long as your arm: NO. Someone's added underneath it in charcoal, at about the level of your knee, PLEASE.]]),
        Z = N('odds_hut', 'Odd\'s Hut', [[It's a shed, by giants' notions, and he has to come in on his knees. He's made it nice. There's a rug, and a calf on the rug, and a window cut low down, at the height of somebody who might come to visit.]],
            { who = 'odd' }),
        T = N('top_pasture', 'The Top Pasture', [[The grass goes up to a gap in the wall, and past that it's all grey stones and cloud. Bells sound from up there, off the cliffs, only they aren't bells. It's something shouting. It has a view that goes to the sea.]],
            { spawn = c.hunt(5202) }),
        K = N('bull_pen', 'The Bull\'s Corner', [[A wall goes round this corner that's twice as high as the others, and it's been hit from the inside. There's a stile over it. Somebody's cut names along the step, with dates. Most of them are for a bet.]],
            { spawn = c.lair(5202, 5202, 3) }),
        k = N('kail_yard', 'The Kail Yard', [[Cabbages, like a crowd of people sitting down. A path's been laid between with the backs of plates. There are a dozen small scarecrows, with real hats, and each has a name on it in chalk. COLM, says the nearest.]],
            { spawn = c.lair(5203, 5203, 1) }),
        g = N('yard_gate', 'The Yard Gate', [[Six gates have been hung here side by side, to make one. They're all small, and all different. TOLL, says one. PLEASE SHUT, says another, and it's been shut. You go through the cat's door.]]),
        o = N('breeding_pens', 'The Breeding Pens', [[The hurdles here are iron, and they've been bent outwards. Boards hang on them, neatly written: GOAT AND WOLF. GOAT AND EEL. GOAT AND ???. In the last pen there's only a goat, with an expression.]],
            { spawn = c.lair(5205, 5205, 2) }),
        O = N('pens_end', 'The End Pen', [[Straw, to your chest, and it's moving in two places. A bucket hangs on the rail for milking, with a pair of gauntlets in it, and a leather mask. SHE'S ALL RIGHT IF YOU SING, says the board.]],
            { spawn = c.lair(5205, 5205, 3) }),
        D = N('the_dairy', 'The Dairy', [[It's cold, and white, and tiled with tombstones, wrong side up. Pans of cream stand all round, with the light on them, like a lot of quiet ponds. Behind them on a slate bed there's one cheese. It goes up into the dark.]],
            { spawn = c.den('mother_thrum') }),
        P = N('fourteenth_stone', 'The Press Room', [[The cheese press is two oaks and a screw. What sits on the top to weigh it down is a block of fine white stone, cut like a slice of cake, with a 14 on it. There's a drain in the floor, for the whey, and there's a hat in that.]]),
    },
    links = c.links('steadings'),
}
