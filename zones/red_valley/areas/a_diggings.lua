-- The Diggings (design/sub_zones.md): the propped tunnel through the landslide, the diggers' camp on its far side, the slip on top of
-- it all and the old road underneath. Levels 10 to 11.
--
-- The way between the_wet_place and the_long_props is the one that falls (events/fall.lua). There's always the rope: from the side cut up
-- to the slip, and down the ladder into the camp.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local a = sm.require('packs.red_valley.areas.common')
local people = sm.require('packs.red_valley.monsters.people')
local kinds = sm.require('packs.red_valley.monsters.diggings')
local shops = sm.require('packs.red_valley.items.shops')
local tells = sm.require('packs.red_valley.monsters.tells')
local zone, rb, D = a.zone, a.rb, a.BAND.DIGGINGS

zone:open_road {
    name = 'The Foot of the Landslide', to = 'tunnel_mouth',
    desc = [[Half a hillside has sat down in the road. Red earth, boulders and whole trees are heaped to the top of the cutting, and it's still
      settling. Somebody has dug a hole in the bottom of it, no bigger than a barn door, and held it open with wagon axles. The road runs
      northwest, and a lantern hangs just inside the hole, to the southeast.]],
}

-- ---------------------------------------------------------------- the tunnel and the camp

zone:area {
    id = 'cut', at = { 1, -1 },
    rows = {
        'A',
        ' \\',
        '  b',
        '   \\',
        '    c-k',
        '     \\',
        '      D   h',
        '     / \\ /',
        '    g   e',
        '    |    \\',
        '    s     f-n',
        '           \\',
        '            m   U K H',
        '             \\  |  \\|',
        '              L-C-M-V-E',
        '                |\\| |',
        '                Z T-S',
        '                  |',
        '                B-Q',
    },
    legend = {
        A = { id = 'tunnel_mouth', name = 'The Propped Way', light = -50, spawn = a.NOTHING,
            desc = [[Wagon axles hold up the roof, and wagon boards hold up the sides. A plank has WALK burned into it with a hot iron, and under that, by
              another hand, DON'T RUN. Red dust sifts down between the boards the whole time, with a noise like somebody whispering.]],
            commands = a.reads('Read what? There\'s a plank.', { plank = 'WALK, it says. And under that, DON\'T RUN. And under that, very small, '
                .. '"Thomas ran."' }) },
        b = { id = 'tunnel_2', name = 'The Propped Way', light = -50, spawn = a.NOTHING,
            desc = [[The tunnel goes down a step and under a boulder as big as a cottage. Nobody has propped the boulder. They've drawn a face on it, and
              the mouth's a crack, and there are crusts on the lip.]] },
        c = { id = 'tunnel_3', name = 'The Propped Way', light = -50, spawn = a.wander(D),
            desc = [[Tree roots hang through the roof here, still with leaves on. The tree must be up there somewhere, upside down. A side cut goes off to
              the east, where somebody followed a wagon and then stopped.]] },
        k = { id = 'side_cut', name = 'A Side Cut', light = -50, spawn = a.NOTHING,
            desc = [[The cut ends at a wagon's back axle with nothing on it. There's daylight in here, a grey smudge of it, coming down a crack in the roof
              with a knotted rope. The knots are red, and shiny with hands.]] },
        D = { id = 'the_wet_place', name = 'The Wet Place', light = -50, spawn = a.NOTHING,
            desc = [[They call it that because it's bone dry. The props are twice as thick here, and half of them are new, and there are shovels leaning all
              along the wall on this side and on the other. A side working goes down to the southwest.]] },
        e = { id = 'the_long_props', name = 'The Long Props', light = -50, spawn = a.NOTHING,
            desc = [[The roof's higher, and the props are whole trees with the bark on. Each has a name chalked on it. When a prop goes they chalk the name
              on the next. ANNIE is new. ANNIE has been new nine times.]] },
        h = { id = 'props_store', name = 'A Side Working', light = -50, spawn = a.lair(D, D, 2),
            desc = [[Props are stacked here ready to use, and they've been used, though not by the diggers. Each one is waisted like an apple core. The
              sawdust is ankle deep and has been made into beds.]] },
        f = { id = 'tunnel_6', name = 'The Propped Way', light = -50, spawn = a.wander(D),
            desc = [[There's air moving, with a smell of woodsmoke and turnips on it. The wall on one side is the side of a hay wain, and you can read the name
              of the farm, and half the name of the farmer.]] },
        n = { id = 'hay_wain', name = 'Inside the Hay Wain', light = -50, spawn = a.lair(D, D + 1, 2),
            desc = [[You're standing in a load of hay that was cut twenty-two summers ago. It still smells of June. There are tunnels through it, round ones,
              about as wide as your head.]] },
        g = { id = 'working_1', name = 'The Lower Working', light = -80, spawn = a.wander(D, D + 2),
            desc = [[This is a working that nobody's proud of. It goes down much too steeply, the props lean, and the last man out took the lantern with him
              and didn't stop to coil the rope.]] },
        s = { id = 'working_shaft', name = 'The Head of the Shaft', light = -80, spawn = a.wander(D, D + 2),
            desc = [[The digging broke through here. There's a hole in the floor with a ladder in it, and cold comes out of the hole, and a smell of old
              leather. Someone has laid two boards across it, and something has moved them.]] },
        m = { id = 'tunnel_7', name = 'The Propped Way', light = -20, spawn = a.NOTHING,
            desc = [[Grey light comes round the corner. A row of hooks has been hammered into the last props for coats, with a name over each. Three of the
              names have a line through them, and nobody has taken those hooks.]] },
        L = { id = 'daylight', name = 'Daylight', spawn = a.home(people.CORRIE),
            desc = [[The tunnel comes out in the open under a beam with a horseshoe on it. Behind you the hill goes up like a wave that has stopped to think.
              In front is a valley, all red and green, a good deal bigger than you'd have guessed.]] },
        C = { id = 'camp_ladder_foot', name = 'The Diggers\' Camp', spawn = a.NOTHING,
            desc = [[Barrows, sieves and boots lie about in the red mud. A row of ladders lashed end to end goes up the face of the slip to the north. There's a
              dog's skull nailed over the bottom rung, looking up.]] },
        M = { id = 'camp_middle', name = 'The Middle of the Camp', spawn = a.home(people.DIGGER, 2),
            desc = [[A dozen huts made of wagon sides stand round a fire pit, and each still says whose wagon it was. It's like living in a street of adverts.
              Washing hangs across from hut to hut. It's all pink.]] },
        V = { id = 'camp_east', name = 'The Diggers\' Camp', spawn = a.NOTHING,
            desc = [[A tent with a red rag on its pole stands to the north, and there's nobody in the queue. A counter has been set up to the south under half a
              wagon's hood. The track goes on east, between two walls of barrels.]] },
        E = { id = 'camp_east_gate', name = 'The Camp\'s East Gate', spawn = a.NOTHING,
            desc = [[It's a wagon on its side, with a gap left between the wheels for people. On the far side is long grass, then trees, and a sweet, sour smell
              that gets into the back of your nose. Apples. A great many, and not lately.]] },
        U = { id = 'camp_ladder', name = 'On the Ladders', spawn = a.NOTHING,
            desc = [[The ladders lean against the raw face of the slip. They've been tied to a buried tree halfway, and the tree has moved since, so there's a rung
              that you have to do without. Up is the top of the hill. Down there's mud.]] },
        K = { id = 'cook_fire', name = 'Bet\'s Fire', spawn = a.home(people.COOK),
            desc = [[The biggest pot you've ever seen hangs over a fire of broken spokes. There's a ring of stones to sit on, and a ring of bones round that, and
              at the edge of the light a ring of eyes that goes out when you look at it.]] },
        H = { id = 'healer_tent', name = 'Ansa Reed\'s Tent', room_type = 'Shop', shopnum = shops.HEALER, flags = { 'Protected' },
            spawn = a.keeper(people.HEALER),
            desc = [[It's a wagon hood on hazel poles, and it's the only thing in the camp that's white. She boils it. Bandages hang from a line, splints stand in a
              churn, and there are two cots, with a lump of the hill chocking up each short leg.]] },
        Z = { id = 'spoil_heap', name = 'The Spoil Heap', spawn = a.NOTHING,
            desc = [[Twenty-two years of digging has gone over this edge, and it has made a small red hill to go with the large one. Children's kites are caught in
              a thorn at the top. There aren't any children in the camp.]] },
        T = { id = 'camp_south', name = 'The Diggers\' Camp', spawn = a.NOTHING,
            desc = [[Shovels stand in a rack here by the hundred, worn down to all sizes, like a family. The track goes down between the huts to the south, and
              the ground shakes, very slightly, every time somebody in the hill drops something.]] },
        S = { id = 'camp_store', name = 'Dolan\'s Counter', room_type = 'Shop', shopnum = shops.STORE, spawn = a.keeper(people.STOREMAN),
            desc = [[A tailboard on two barrels makes a counter. Behind it is everything that ever fell off a wagon: hats, hinges, a crate of left boots, a church
              clock's hands. A card says NO QUESTIONS, and under it, NO CREDIT.]] },
        B = { id = 'bunk_house', name = 'The Bunks', flags = { 'Protected' }, spawn = a.NOTHING,
            desc = [[Two wagons have been set side by side with the wheels off, and the bunks go up four high. It's warm, and it smells of feet and lamp oil.
              Somebody has written on the ceiling over the top one: STILL HERE. You could sleep, if you've nothing against snoring.]] },
        Q = { id = 'camp_south_gate', name = 'The Camp\'s South Gate', spawn = a.NOTHING,
            desc = [[Hurdles have been set across the track, with a bell on them, on the inside. South, the ground goes down in long red folds, with a line of
              posts to follow. There are chimneys down there. There aren't any houses.]] },
    },
    links = {
        { 'side_cut', rb.U, 'slip_rope' }, { 'camp_ladder', rb.U, 'slip_ladder' }, { 'working_shaft', rb.D, 'road_shaft' },
        { 'camp_east_gate', rb.E, 'orchard_gate' }, { 'camp_south_gate', rb.S, 'redford_track' },
    },
}

-- ---------------------------------------------------------------- the slip, over the top

local SLIP = {
    [[The hill lies about in lumps, some as big as houses, and grass has grown on them at whatever angle they stopped. You go round, or over, and
      either way it moves a little.]],
    [[Dead trees stick out of the clay upside down, with their roots in the air. Birds nest in the roots. They seem to think that it's quite usual.]],
    [[There's a crack in the ground here too long to see the end of and too deep to see the bottom of. A plank goes over it, and the plank has tooth marks
      in it.]],
    [[A flat place, with a hedge across it that begins nowhere and ends in the air. There's a gate in the hedge. It's shut, and somebody has tied it with
      string.]],
    [[Red water stands in the hollows, as still as paint. The rims are printed all over with paws, going down, coming up and standing about.]],
    [[The clay has dried into plates with curled edges, and they crunch. There's no walking quietly on it. Something else that's crunching stops when you
      do.]],
    [[Boulders are piled up here like a giant's washing. Wind goes through the gaps, and each gap has its own note, and one of them isn't the wind.]],
    [[Half a sheepfold stands on the slope: two walls, a trough and a view. The sheep went down with the other half.]],
}
local SLIP_DETAILS = {
    'A kennel lies on its roof, with a chain that goes into the ground.', 'Far down, very faint, somebody\'s knocking in a prop.',
    'A bone has been carried to the top of a rock, and guarded there.', 'Fourways is a smudge of smoke to the northwest.',
    'There\'s dog hair on the thorns, red to the root.', 'Your foot goes in to the ankle, and it takes some time to get it back.',
    'A bootlace goes round and round between two trees, at knee height. It has caught something once.',
}

zone:area {
    id = 'slip', at = { 4, -3 }, z = 1,
    rows = {
        'r-.-.',
        ' \\|X|',
        '  .-1 .-.',
        '    |X| |',
        '    .-.-2-.',
        '      |  \\|',
        '      . .-T',
        '      |  X|\\',
        '      3-.-u O',
        '      |X  |/',
        '      .-. 4',
        '         \\|',
        '          .-.',
    },
    legend = {
        ['.'] = { name = 'The Slip', texts = SLIP, details = SLIP_DETAILS, spawn = a.wander(D + 1) },
        r = { id = 'slip_rope', name = 'The Top of the Rope', spawn = a.NOTHING,
            desc = [[A knotted rope is tied to a stump, and goes down a crack in the ground that you could lose a cow in. Beside it there's a tin mug on a nail, a
              jar of matches and a card that says: IF YOU CAN READ THIS IT HAS GONE AGAIN.]] },
        u = { id = 'slip_ladder', name = 'The Top of the Ladders', spawn = a.NOTHING,
            desc = [[The ladder comes up through a gap in a buried hedge. A broom stands by it, with a sharpened handle. From here the camp's a handful of
              pink washing.]] },
        ['1'] = { like = '.', name = 'A Hollow in the Slip', spawn = a.lair(D + 1, D + 1, 2) },
        ['2'] = { like = '.', name = 'A Hollow in the Slip', spawn = a.lair(D + 1, D + 1, 3) },
        ['3'] = { id = 'slip_farmyard', name = 'Somebody\'s Yard', spawn = a.lair(D + 1, D + 1, 3),
            desc = [[A cobbled yard has come down the hill in one piece, pump and all, like a tray that somebody's carrying. Dogs lie about in it, each in its own place.
              One's at the back door. There isn't a back door, only the step.]] },
        ['4'] = { like = '.', name = 'A Hollow in the Slip', spawn = a.lair(D + 1, D + 2, 2) },
        T = { id = 'slip_tree', name = 'The Tree That Stayed', spawn = a.wander(D + 1),
            desc = [[One great ash tree rode the whole hill down standing up, and it's still growing, with a swing on it. The seat's a wagon board. It's
              polished, and there's a groove worn in the ground beneath by somebody's heels.]] },
        O = { id = 'slip_lookout', name = 'Looking Down the Valley', spawn = a.NOTHING,
            desc = [[The clay ends in a cliff, and the whole valley's in front of you: chimneys in a red flood, then miles of trees that used to be in rows. There are kilns
              smoking in the south. A long way southeast there's a big house with one window lit, and behind it a bald hill.]] },
    },
    links = { { 'slip_rope', rb.D, 'side_cut' }, { 'slip_ladder', rb.D, 'camp_ladder' } },
}

-- ---------------------------------------------------------------- the old road, under it

local ROAD = {
    [[The old road's down here still, with its cobbles and its gutters. The hill made itself a roof out of wagons and tree trunks, and stopped. It could
      think again at any time.]],
    [[You have to stoop. Clay has squeezed between the trunks overhead in long red tongues, and dried. One of them has a hoof in it.]],
    [[A wagon stands squashed to half its height, still in line, still waiting for the one in front. The whip's in its socket.]],
    [[The gutter runs with a thread of clear water, the first you've seen in this hill. Things with a great many legs come down to it to drink, going by
      the tracks.]],
    [[Sacks of nails have burst here and rusted into one long brown hedgehog. There must be a hundred thousand of them. It's a lot of nails for a small
      valley.]],
    [[A milestone says REDFORD 1. Somebody's hat is on it, set down straight, the way you'd put it there yourself while you had a look at a wheel.]],
    [[An ox lies in its yoke. There's nothing left but the hide and the yoke, and the hide has been emptied neatly from one end.]],
}
local ROAD_DETAILS = {
    'Dust comes down in a line, as though something had walked across above you.', 'A child\'s wooden horse is stuck in the wall, up to the saddle.',
    'A lantern hangs from a shaft. The glass isn\'t even cracked.', 'The air tastes of pennies.', 'Something has polished a path along the middle of the cobbles.',
    'There\'s a round hole in the wall, and the sides of it are smooth.',
}
local ROAD_ROOM = { name = 'The Buried Road', texts = ROAD, details = ROAD_DETAILS, light = -150, spawn = a.wander(D + 2, D + 3) }

zone:area {
    id = 'road', at = { 2, -3 }, z = -1,
    rows = {
        'H .',
        ' \\|',
        '  .-1',
        '  |  \\',
        '  .   .',
        '  |  /|\\',
        '  s-. . .',
        '     \\|X|',
        '      W-2-.',
        '      |  \\ \\',
        '    P-.   . 3',
        '      |   |/',
        '      .-Y-.',
        '        |  \\',
        '      R-.   4-.',
        '      |      \\|',
        '      .       G',
    },
    legend = {
        ['.'] = ROAD_ROOM,
        ['1'] = { like = '.', spawn = a.lair(D + 2, D + 3, 2) },
        ['2'] = { like = '.', spawn = a.lair(D + 3, D + 3, 2) },
        ['3'] = { like = '.', spawn = a.lair(D + 2, D + 2, 2) },
        ['4'] = { like = '.', spawn = a.lair(D + 2, D + 3, 3) },
        s = { id = 'road_shaft', name = 'The Foot of the Shaft', light = -100, spawn = a.wander(D, D + 2),
            desc = [[The ladder stands in the bed of a cart. When you step down off the tail, there are cobbles under you, and a gutter, and a dandelion pressed as flat as
              paper. It's the road. It's been here all this time.]] },
        H = { id = 'road_head', name = 'The Head of the Line', light = -150, spawn = a.lair(D + 3, D + 3, 2),
            desc = [[The first wagon of the twelve had nearly got out. Its horses did. The traces have been cut through with one stroke each, and the driver's glove is on the
              brake, with the hand still in it. A boy's red kite's folded up under the seat.]] },
        W = { id = 'dabneys_wagon', name = 'A Carter\'s Wagon', light = -150, spawn = a.wander(D + 2, D + 3),
            desc = [[A small wagon, very neat, painted yellow under the clay. DABNEY OF REDFORD is on the side in curly letters, and AND CHILD has been added after it, in
              chalk. The driver's still on the box. He has his arm over his eyes. A tally stick and a bag hang by him on a peg.]] },
        P = { id = 'toll_house', name = 'The Toll House', light = -150, spawn = a.lair(D + 3, D + 3, 2),
            desc = [[It's a stone box with a window, and it has held up a good half of the hill for twenty-two years. A bed, a stove, a shelf of jam. The toll book's open at the last
              day, and the last line says: Wizard, on foot, no charge, agitated.]] },
        Y = { id = 'road_nine', name = 'The Ninth Wagon', light = -150, spawn = a.lair(D + 3, D + 3, 3),
            desc = [[Somebody has been living in this one. There's a blanket, a candle, a heap of flattened candlesticks and a sack marked SHARE, and another marked MY SHARE.
              A pick leans by the way in, where you'd be sure to reach it.]] },
        R = { id = 'rats_nest', name = 'Under the Nursery Cart', light = -150, spawn = a.lair(D + 8, D + 8, 1, 10),
            desc = [[It was a load of cradles for the market. They've all been used. There's straw in every one, and wool, and bits of glove, and the biggest cradle's in the
              middle with its rockers splayed.]] },
        G = { id = 'moulds_hall', name = 'Where the Road Goes Through', light = -200, spawn = a.den(kinds.MOULD, 75),
            desc = [[The road comes into a round hall that nobody built. The walls are packed as smooth as a pot, by hand, and the prints of the hand are as long as you are. Earth's
              heaped up on every side but the middle, and the middle has been slept in.]],
            on = { tick = tells.boss {
                kind = kinds.MOULD, every = 4, word = 'jump', damage = { 14, 26 },
                warn = 'The ground humps up in a line, and the line\'s running straight for your feet!',
                room = 'The ground humps up in a line that runs straight at %s!',
                safe = 'You jump, and the cobbles you were standing on go down a hole.', others = '%s jumps.',
                hit = 'The cobbles drop from under you, and something pink closes on your legs!',
            } } },
    },
    links = { { 'road_shaft', rb.U, 'working_shaft' } },
}
