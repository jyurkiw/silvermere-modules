-- The gorge (design/sub_zones.md, 1): the river, what fell in it, and the masons' ladder on the far wall. For 33 and 34.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.gorge')
local zone, N = c.zone, c.named

local NEAR = {
    [[The floor of the gorge is all boulders on this side, each as big as a cottage, with rooms between them and no doors. Ferns drip. The sky's a grey ribbon that somebody has dropped.]],
    [[A cart came down here with the bridge. It landed on its wheels. There's a dead ox in front of it, or the harness of one, still with its feathers on, all ready to be looked at on market day.]],
    [[You have to go sideways between two wet rocks. They're smooth on the inside, at about the height of a very big shoulder, as if something else did it too, and oftener.]],
    [[A beach of black shingle lies under the wall. Things that fall off a road are laid out along it in rows: hats here, buckets there. A row of left shoes goes by size.]],
    [[Water runs down the wall here in a sheet, without a sound, and goes in under the stones. Behind it somebody has scratched a very large bridge, and a stick man under it with a smile.]],
    [[Pine trunks have jammed in the rocks, stripped white by the river. There's a nest in the top of the pile, as wide as a bed, made of reins and rope and petticoat.]],
    [[The rock's hung with long green weed, up to twice your height, and there are twigs in it. That's how high the river comes. It's not said when.]],
    [[Someone has built a wall of river stones across a gap, and roofed it with a flat one. It comes up to your knee. It's a try at something. There are eleven more of them, and they've all fallen in.]],
}
local NEAR_D = { 'It smells of wet slate.', 'A button rolls out from under your foot.', 'High up, a rope creaks, and somebody whistles.', 'There\'s a print in the shingle that you could have a bath in.',
    'Something with feathers looks over an edge, and draws its head in.', 'A stone goes into the water, some way off. It\'s a big one, and it was thrown.', 'It\'s cold enough down here to see what you say.' }
local RIVER = {
    [[The river comes down through here in steps, white and grey, and loud enough that you see your own feet splash and don't hear them. Bits of dressed stone stick up out of it like a dropped plate.]],
    [[You go over from one block to the next, with the water going by between. They're cut on a curve. If you look at them all together you can see which way round they went.]],
    [[It's only knee deep, and it wants to have your knees. A row of grey stepping stones goes across, a good deal more regular than you'd expect. One of them has a tail.]],
    [[A deep green place, quite still, with the river sliding round the outside of it. A lamp bracket stands up out of the middle. There's a wagtail on it, bowing.]],
    [[Spray hangs over the water, and there's a small, perfect rainbow, and under that there's a drowned wagon full of turnips. They've grown.]],
    [[Half a parapet lies in the shallows. The masons cut daisies along the inside of it, where only somebody leaning over would ever see them. The river's leaning over now.]],
}
local RIVER_D = { 'The cold comes up through your boots, and stays.', 'Something long lets go of a stone downstream, and takes hold of a nearer one.', 'There\'s ice round the edges of everything, in all weathers.',
    'A number\'s cut in the block underfoot, and it isn\'t one of the good ones. That\'s only the pier.', 'A trout looks at you, and is suddenly not there.' }
local FAR = {
    [[The far bank's one long slope of broken rock, still settling. You take two steps up it, and it takes you one step down. Goats have made it look easy, and left their opinion.]],
    [[There were masons here. You can see the holes for their scaffolding, going up the wall in a line, square and dry, with a wren living in the lowest. Someone's left a wooden mallet, gone soft.]],
    [[Giants have been tipping things off the top. There's a hill of bones and broken plates, the plates as big as shields. A cow's skull has been set on it for the look of the thing.]],
    [[Alder scrub grows along the foot of the wall. It's been grazed into the shape of a table, and there's a goat on it. He looks at you the way that a landlord does.]],
    [[Overhead the wall leans out, so there's a dry strip under it. Something has lived in that for a week, and been too tall. The roof has hair on it.]],
}
local BANK = { name = 'The Bottom of the Gorge', texts = NEAR, details = NEAR_D, light = -30 }

zone:area {
    id = 'gorge', at = { -11, 12 }, z = -3,
    rows = {
        '        f-f-A    ',
        '        | |/|    ',
        '        F-r-r    ',
        '       /| | |    ',
        '      f-f R-.    ',
        '      | |/| |\\   ',
        '      F-r-r .-,  ',
        '     /| |   |\\|  ',
        '    f-f-r   .-G  ',
        '    | |/|  /| |\\ ',
        '    F-r-R .-,-. b',
        '   /| |  \\|\\  | |',
        '  X-f-r-K-.-n-.-.',
        ' /| |\\| |/  | |  ',
        'F-f-r-r ,-.-. .-.',
        '    | |   |  \\|\\|',
        '    P-r-.-,-.-.-L',
        '        | |/| |  ',
        '        D .-. c  ',
    },
    legend = {
        ['.'] = { name = 'The Bottom of the Gorge', texts = NEAR, details = NEAR_D, light = -30, spawn = c.hunt(5000, 5001) },
        [','] = { like = '.', spawn = c.lair(5000, 5001, 2) },
        r = { name = 'In the River', texts = RIVER, details = RIVER_D, light = -20, spawn = c.hunt(5002) },
        R = { like = 'r', spawn = c.lair(5002, 5002, 3) },
        f = { name = 'Under the Far Wall', texts = FAR, details = NEAR_D, light = -30, spawn = c.hunt(5000, 5001) },
        F = { like = 'f', spawn = c.lair(5000, 5009, 2) },
        L = N('chair_foot', 'Where the Chair Comes Down', [[There's a flat rock with a cross on it in whitewash, and a hoop of rope to aim for. It's in sight of the river and well back from it. Above you, the chair turns round slowly at the end of
          its line. A cord hangs beside it, with a cowbell at the top, very small and far off.]], { light = -30 }),
        G = N('goat_foot', 'The Foot of the Goat\'s Way', [[Droppings come down the rock here, one at a time, from a very great height. There's a tuft of white hair on every corner. It's a way up, if you've a use for the outsides of your feet.]],
            { light = -30 }),
        A = N('the_spout', 'The Spout', [[The river comes into the gorge here, all at once, out of a slot in the rock that you could put your arms across. It doesn't fall so much as arrive. Behind it, when the wind takes the water aside, there's a
          shelf, and somebody's bed on it. It's twelve feet long.]], { light = -30, spawn = c.lair(5009, 5009, 1, 8) }),
        K = N('whole_span', 'The Piece That Didn\'t Break', [[Seven stones of the arch came down together, and they've stayed together, lying on their backs across the river, still holding hands. You can walk over on them. Underneath each there's a socket
          cut, three-cornered, narrow at the top and wide at the bottom, so that something could get hold of it.]], { light = -20 }),
        n = N('fallen_lamp', 'The Lamp at the Bottom', [[One of the bridge's lamps stands here on its post, straight up, between two rocks, as though it had been planned. It's lit. There's a jug of oil by it, and a wreath of ferns. The wreath's fresh.
          The ferns have been put together by very big fingers.]], { light = 60, spawn = c.hunt(5000) }),
        b = N('shoe_beach', 'The Hag\'s Shop', [[Everything that the road ever dropped is hung up on this bit of wall, from pegs: spoons, a fiddle, a wooden leg with a sock on. Nothing's for sale. The nests are on the ledge above, five of them, and
          they've all got curtains.]], { light = -30, spawn = c.lair(5001, 5001, 3) }),
        c = N('masons_works', 'The Masons\' Trial Piece', [[Cut into the near wall there's a niche, and an iron ladder in it that goes up about ten feet and stops. A chain runs from the ladder, over a wheel, to a lump of rock. Someone small has scratched
          the wall by the chain with a nail: PULL. And under that: AGAIN. And then: AGAIN GRANDMA.]], { light = -30 }),
        X = N('far_wall', 'Under the Smooth Wall', [[The far wall goes straight up from here, dressed as flat as a table, for sixty feet. There's nothing to climb. An iron chain comes out of a hole in it at about head height, with a ring at the end, and
          goes back in at another. High up there's a ledge, with a big square stone sitting on it for no reason.]], { light = -30 }),
        P = N('ninth_stone', 'The Pool Under Nothing', [[The river goes round a deep place here, under a roof that somebody's made from two wagons, a church door and most of a tree. It leaks. Bones are stacked along the back, tidily. In the middle, white
          and square and very clean, there's a block with a 9 on it, and a dent worn in the top from being sat on.]], { light = -60, spawn = c.den('under_toll') }),
        D = N('undercut_mouth', 'A Hole Under the Rocks', [[Cold air comes out from under a slab, and goes in again, slowly, like somebody asleep. You can get down there if you let your legs go first. A child's hoop has been hung up beside the hole, as you'd
          hang a wreath on a door.]], { light = -50 }),
    },
    links = c.links('gorge'),
}

local CUT = {
    [[The river lived in here before it moved. The walls are scooped and fluted, and they're as smooth as the inside of a shell, and as cold as the inside of a fish.]],
    [[A shelf goes along at waist height, with sleepers' shapes worn in it, side by side, from very large to not so large. They've been lined with cart curtains.]],
    [[You're walking on spokes. Hundreds, all sorted, and the best of them leaning on the wall with a rag beside them. There isn't one whole wheel.]],
    [[Somebody has been drawing on the wall in blood and soot. It's bridges, bridges, bridges. There's one with a sun over it, and under that a family, all sizes, with their hands up, and it's dry.]],
    [[There's a drip here that comes down on a tin plate, with a note like a bell. A ring of flat stones has been set round it. They come and listen to it.]],
}

zone:area {
    id = 'undercut', at = { -9, 6 }, z = -4,
    rows = {
        'q-q   q-Q',
        '|  \\  |  ',
        'Q   q-q  ',
        '    |\\   ',
        '    q q  ',
        '    |    ',
        '    d    ',
    },
    legend = {
        q = { name = 'The Undercut', texts = CUT, details = NEAR_D, light = -150, spawn = c.hunt(5000, 5002) },
        Q = { like = 'q', spawn = c.lair(5000, 5009, 3) },
        d = N('undercut_foot', 'Under the Slab', [[You come down on something soft, and it's hats. The passage goes on north, a good height, and wide, and there's a row of coat hooks. They're ten feet up.]], { light = -120 }),
    },
    links = c.links('undercut'),
}

zone:area { id = 'ladder_low', at = { -9, 6 }, z = -2, rows = { 's' }, links = c.links('ladder_low'), legend = {
    s = N('staples_low', 'On the Masons\' Ladder', [[The ladder brings you to a slot in the rock, three feet wide, where the masons had iron staples let in for hands and feet. The square stone's sitting here on its ledge, with a chain through it, breathing hard.
      Down, if you stand on the top rung, the ladder goes. Up, the staples do.]]) } }
zone:area { id = 'ladder_high', at = { -7, 6 }, z = -1, rows = { 's' }, links = c.links('ladder_high'), legend = {
    s = N('staples_high', 'The Masons\' Half-Way', [[They stopped here for their dinners. There's a bench cut in the rock and a hundred names over it, with a view of the other side: a shelf, and smoke, and a chair going down. Two of the names have a heart round them. One's
      BRUNNA. The other's been left out, and there's a dash.]]) } }
