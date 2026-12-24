-- The griffon cliffs (design/sub_zones.md, 7): the screes under them, the ledges, the nests, and the keepers' perch on the top. For 37 and 38.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.cliffs')
local zone, N = c.zone, c.named
local SAFE = { 'Protected' }

local SCREE = {
    [[Grey stones, sliding. You go up on all fours for a time, and then along, and then down, all without having meant to. Something up there drops a bone, to see what you'll do.]],
    [[The cliff goes up from here until your hat falls off. It's all shelves, and on every shelf there's a bundle of sticks, and from most of the bundles there's a tail hanging down.]],
    [[There's a sheep here, whole, on top of a boulder that you couldn't climb. It's looking about. It's evidently been put down for a moment by somebody who's coming back.]],
    [[White splashes go all down the rocks. Someone's painted a number on a boulder, 14, and next to it a sort of a tally: DOVE. GOAT. GOAT. FARRIER.]],
    [[Shade, all at once, and then sun again. You look up, and there's nothing. It'd be behind you, by now.]],
    [[Broken eggshells are lying among the stones, brown and blue, each bit like a piece of a bath. The edges point in. These didn't hatch, then. They were opened.]],
    [[A frying pan lies here that's four feet across, with a hole in it the shape of a beak.]],
    [[There's a hide here of heaped stones, with a slot to look out of. A keeper's sat in it with a pencil. The wall's covered with little drawings of wings. PRIMULA, it says. BOSWELL. PRIMULA, LEFT, CROSS.]],
}
local SCREE_D = { 'A stone comes down, takes a big hop over your head, and goes on.', 'Something screams, high up, and it\'s answered.', 'A feather comes down past you, turning. It takes a long time.',
    'Your shadow has a shadow on it.', 'The wind\'s got grit in it.', 'You can smell lion, and it smells like a warm cupboard.' }
local LEDGE = {
    [[The ledge is a yard wide. It's a good yard. There's thrift growing in the cracks, pink, and a chain on pins to hold, and past the thrift there's an eagle, below you, going about its business.]],
    [[You shuffle here, with your back to it. The view's magnificent. You can see it all between your toes.]],
    [[Someone's cut handholds, and each has been lined with a scrap of sheepskin. It's the kindest thing that anybody's done in weeks.]],
    [[There's a cave here, a scrape, just deep enough to be out of the wind. Two people have played noughts and crosses down the wall, for years. No one has ever won.]],
    [[A rope comes down here from above, thick as a leg, with knots a long way apart. It's a giant's rope. It's moving, as if there's somebody on the other end of it who's stopped to listen.]],
    [[The rock leans out above, and water's falling off it, clear of you, in a long string of beads. Behind the beads there's a face looking at you. It's got a beak. It pulls its head in, embarrassed.]],
}
local EYRIE = {
    [[It's a nest. It's as big as a cottage, made of whole birches, and the hollow's lined with wool and saddle blankets. Three eggs lie in it, each the size of a bucket. One of them's rocking.]],
    [[The top of a stack, flat, and all white with droppings. Bones are piled up along the edge. They're not being tidy. They're to keep the young ones from rolling out.]],
    [[There's a row of hollows along the shelf here, one to each bird, and every one of them's worn to the shape of its owner. Somebody has a horse-brass in hers. Somebody's got four.]],
    [[This nest's empty. It has a ladle in it, and a footprint across the lining, and there's a feather stuck to the rock with something brown. On the ledge above a hen bird is sitting, with her back to you, and her head down.]],
    [[A half-grown one is standing on the edge here with its wings out, jumping up and down. It sees you, and folds up, and pretends that it was having a scratch.]],
    [[Up here the wind has a floor to it, and you could nearly step out. That's what it's hoping. Swifts go by, at the level of your knees.]],
}

zone:area {
    id = 'scree', at = { -32, 26 },
    rows = {
        '    s-s-B   s-s-s-s        ',
        '   /|   |\\ /|     |\\       ',
        '  s-s   s-s-S     s-s-s-G  ',
        '  |     |  \\      |   |  \\ ',
        'H-s-s   s-s-s-s-s-S-s-s-S-A',
        '    |  /| |     |       |  ',
        '    s-s-s-C-s-s-s       s  ',
    },
    legend = {
        s = { name = 'The Screes', texts = SCREE, details = SCREE_D, spawn = c.hunt(5400, 5401) },
        S = { like = 's', spawn = c.lair(5400, 5401, 2) },
        A = N('scree_east', 'The Foot of the Screes', [[The path comes down off the moor, and the stones begin. A pole's been set up here with a carved griffon at the top. LOOK UP, it says on it. Somebody has worn a hollow in front of it, with their heels, by doing so.]],
            { spawn = c.hunt(5400) }),
        G = N('scaffold_foot', 'The Keepers\' Scaffold', [[Larch poles have been roped together against the cliff, up and up, with planks across them. It's well kept. There's a bucket of sand, a bell with a cord, and a slate that says WIPE FEET, NO RED CLOTHES.]]),
        B = N('bone_fall', 'The Bone Fall', [[This is where they drop things, so as to break them. It's a white hill, all ends and corners. You can climb it, and off the top there's a ledge. A brown puppy of a griffon's asleep half way up, on a horse.]],
            { spawn = c.lair(5400, 5400, 2) }),
        C = N('scree_gap', 'The Gap in the Wall', [[A wall comes along the hill to stop the cattle, and there's a gap where one didn't. Down through it are green fields and smoke. There's a bell lying in the stones on this side, bent, with a bit of a yellow ribbon.]],
            { spawn = c.hunt(5401) }),
        H = N('old_paving', 'The Old Paving', [[There's a road here. It comes up out of the scree as if it had been waiting for you, white stone, and close joints, and it goes west round the shoulder of the hill. It's been swept by nothing but wind. In the middle a daisy's cut.]]),
    },
    links = c.links('scree'),
}

zone:area {
    id = 'ledges', at = { -31, 28 }, z = 1,
    rows = {
        'W-l-L       l-l-l      ',
        '    |      /    |      ',
        '    l-l-l-l   n-l-E-L  ',
        '      |         |    \\ ',
        '      B-w       l-l-l-l',
        '                      |',
        '                      A',
    },
    legend = {
        l = { name = 'The Ledges', texts = LEDGE, details = SCREE_D, spawn = c.hunt(5400, 5402) },
        L = { like = 'l', spawn = c.lair(5401, 5402, 2) },
        A = N('scaffold_top', 'The Top of the Scaffold', [[The planks end and the cliff takes over. There's a hut like a sentry box, with a coat in it, a loaf, and a stick with a leather glove on the end. That's for introducing yourself.]]),
        B = N('bone_ledge', 'Above the Bones', [[You come up over the edge into a smell. There's a litter of hooves here, sorted from the rest. Something's been trying them on.]], { spawn = c.lair(5400, 5400, 2) }),
        E = N('east_crack', 'The East Crack', [[A crack goes up the cliff here, just the width of somebody with their breath held. Wedges have been knocked in for the feet. It's black inside, and halfway up there's a white hand-print, and it's laughing. You can't say how it is, but it is.]],
            { spawn = c.hunt(5402) }),
        W = N('west_crack', 'The West Crack', [[Where the cliff's split, giants have hung a rope down, and tied frying pans along it, so they'd know if it was touched. You go up beside it, with great care. One of the pans has an egg on it still.]],
            { spawn = c.lair(5401, 5401, 2) }),
        n = N('old_watch_hole', 'The Old Watch-Hole', [[A hole in the cliff, with a stool in it and a shelf, and a window with no glass. You can see the gorge, and both the stumps, as small as teeth. Under the window there's a hook, and a string on it, for a book. It gets the sunset.]],
            { spawn = c.hunt(5402) }),
        w = N('tooth_ledge', 'The Tooth', [[One pillar of rock stands out from the cliff by a yard and a half, and someone's laid a plank to it. There's a bench on top. It's where they bring people who say that they'd like to be keepers.]],
            { spawn = c.lair(5400, 5409, 1) }),
    },
    links = c.links('ledges'),
}

zone:area {
    id = 'eyries', at = { -31, 30 }, z = 2,
    rows = {
        'e-E-V-e     e-H-E      ',
        '|     |    /    |      ',
        'n     e-e-e     e-e-e  ',
        '|      \\          |    ',
        'W-e     e-e       F    ',
    },
    legend = {
        e = { name = 'The Eyries', texts = EYRIE, details = SCREE_D, spawn = c.lair(5400, 5402, 2) },
        E = { like = 'e', spawn = c.lair(5400, 5409, 2) },
        n = N('thirtieth_stone', 'Primula\'s Mother\'s Nest', [[This is the oldest nest on the cliff, and she's built it up year on year, till it's as tall as a barn. She likes a good firm bottom to a nest. There's a block of white stone in it, among the birches, and a 30 on that. She's laid an egg against it.]],
            { spawn = c.lair(5400, 5409, 2) }),
        W = N('west_eyrie', 'The Robbed Ledge', [[You come out of the crack on to a shelf that's had everything taken off it. There are eleven nests in a row, all cold. In the last there's a doll made of feathers, put in where an egg would be. That's a keeper's work.]],
            { spawn = c.lair(5401, 5401, 3) }),
        F = N('east_eyrie', 'The Weather Ledge', [[The top of the crack's an open shelf, with a wind vane on it and a bit of seaweed on a nail. Clouds come by underneath. There's one that you could have sworn had seen you.]], { spawn = c.lair(5402, 5402, 2) }),
        H = N('hook_ledge', 'The Hook Ledge', [[Forty iron hooks are driven in along here at shoulder height, and most of them have a glove on. A ladder goes up, bolted to the rock. Each glove has a name inked round the cuff. Some of them have a flower stuck in, too.]]),
        V = N('wind_door', 'The Wind\'s Door', [[There's an arch in the cliff, right through, and all the wind on the fells uses it. You go across on a chain, bent double. A stair's been cut on the other side, going up, very narrow. That's how they used to bring the post.]]),
    },
    links = c.links('eyries'),
}

zone:area {
    id = 'perch', at = { -30, 33 }, z = 3,
    rows = {
        '    t-Q-t        ',
        '    |   |        ',
        't-T-t   t-M-W    ',
        '|       |  \\|    ',
        't-t     t-t-R-k  ',
        '  |         |    ',
        '  S         U    ',
    },
    legend = {
        t = { name = 'The Tops', texts = {
            [[This is the top of the cliff, and it's flat turf, bitten close by the wind. You could ride a horse along it. Somebody did: there's a skid, and a horseshoe, and a small tidy cross.]],
            [[Kites are flying here, tied to a stake, eight of them, red and yellow. They go up on calm days for the young ones to practise on. One of them has been practised on.]],
            [[A long smooth slide goes down the grass to the edge. It's how they learn. At the last yard there's a net, with a griffon in it upside down, being patient.]],
            [[The wind's so strong here that the grass has given up standing. You walk leaning. If it stopped you'd be over on your face, and it knows, and now and then it stops.]],
            [[You can see the hold from here, away to the west. It's a grey hill with a door in it, and no smoke. Someone has set out a chair to look at it, and there's a pile of knitting by the chair, a long way on.]] },
            details = SCREE_D, spawn = c.hunt(5400, 5402) },
        T = { like = 't', spawn = c.lair(5401, 5402, 2) },
        S = N('wind_stair', 'The Post Stair', [[The stair comes out on the top through a little stone porch, with a royal lion on it. There's a letter box in the wall. It's got three letters in it, twenty-two years old, waiting for the next collection.]], { spawn = c.hunt(5401) }),
        U = N('perch_ladder', 'The Head of the Ladder', [[You climb up over the edge into a smell of straw and raw mutton, and a thing like a door slams shut in front of your nose. It was a beak. "He's only saying hello," somebody shouts, from indoors.]], { flags = SAFE }),
        R = N('roost_yard', 'The Roost Yard', [[Perches as thick as masts go all round the yard, and there are griffons on them, thirty, asleep on one leg, with brass rings on the other. They wake up in order as you go by, one eye, one eye, one eye, one eye.]], { flags = SAFE }),
        M = N('the_mews', 'The Mews', [[Stalls, with a name over each, and half-doors that have been bitten. In the straw there's a whole row of little ones, all beak, and all asleep in a heap. The heap breathes. There's a cloak being mended on a rail.]], { who = 'fenn', flags = SAFE }),
        W = N('keepers_hall', 'The Keepers\' Hall', [[A long low room with a fire, and nine chairs at a table for forty. The other chairs have been pushed in, and they're dusted. Over the mantel are the king's colours, gone pink. The watch bill's chalked up fresh this morning.]],
            { who = 'marit_wray', flags = SAFE }),
        k = N('keepers_bunks', 'The Bunks', [[Bunks go up to the roof, each with a sheepskin, and the ones that are being used are all at the end by the stove. Under the window there's a bed that has a telescope for a neighbour. There's a kettle on. There's always been a kettle on.]],
            { who = 'old_tobit', flags = SAFE }),
        Q = N('hasks_camp', 'The Breakfast Fire', [[Someone's made a hearth up here with keepers' stools for firewood. There's a crate with straw in it and holes for eggs, twelve by twelve. Most of the holes are full. The pan has been propped up over the flames on two flagpoles, and it's just begun to smoke.]],
            { spawn = c.den('hask') }),
    },
    links = c.links('perch'),
}
