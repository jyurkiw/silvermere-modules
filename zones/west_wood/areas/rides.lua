-- The Bramble Rides (design/sub_zones.md, 2): seven rides from one fingerpost, the tangle between them, and Gib Rooker's camp at the end
-- of the one that goes nowhere, for 15 to 17. Some of the rides move (events/moving.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local people = sm.require('packs.west_wood.monsters.people')
local kinds = sm.require('packs.west_wood.monsters.rides')
local ROOKER = sm.require('packs.west_wood.monsters.rooker')
local rb = kit.rb

local WILD, MIXED = kit.wild(2000, 2002, 2), kit.wild(2000, 2011, 1)
local THORNS, KERNS = kit.lair(2000, 2002, 3), kit.lair(2010, 2011, 2)
local ELITE = kit.elite(kinds.KERN_REEVE, { kinds.WOODKERN, kinds.KERN_ARCHER }, 2)
local DIM = -50

local area = zone:area{
    id = 'rides', at = { -34, 8 }, z = 0,
    rows = {
        '              3-.-1-v',
        '             /      |',
        '        l   .   .-1-v     C',
        '       /    |   |   |    /',
        '      L   1-1   e   v-.-1',
        '       \\ /   \\ /    |   |',
        '        l     1     v   1-1-2-G',
        '        |     |     |  /     / \\',
        '        l 1-.-1     v-1   . g   .',
        '         X     \\   /       X    |',
        '      1-1 l-l   .-v     g-g A-. 1',
        '     /  |    \\    |    /      |/',
        '    F   1     l   v   g       3',
        '    |    \\     \\  |  /         \\',
        '    1     .-e   l v g           .',
        '     \\           \\|/            |',
        'k-k-k-k       k-k-H-k-k-k-M-k-k-k-k',
        '       \\     /   /|\\          |  \\',
        '        N-k-k   s t b         1   1',
        '       /       /  |  \\       /    |',
        '      2       s   t   b .-2-e     2',
        '      |       |   |    \\         /',
        '      .-1     S 2-T     b-b   Q .   Y',
        '       / \\   / /  |        \\  |     |',
        '      e   1-s .   t-1-2     EhK     q',
        '      |    /  |    \\   \\       \\   /',
        '      1   s   e     t   2       R-B',
        '       \\  |  /      |   |       |',
        '        3 s .     2-T   .       D',
        '         \\|  \\   /  |  /',
        '          W   .-3   t-.',
        '                    |',
        '                    t',
    },
    ways = { h = rb.hidden_exit{ bonus = 40 } },
    legend = {
        H = { id = 'seven_rides', name = 'The Seven Rides', light = 0, spawn = MIXED, desc = [[Seven broad green rides
            meet here, straight as spokes, in a clearing somebody laid out with a compass for a king to sit in. The
            fingerpost has seven arms. The names are cut deep. They all point the right way, and it hasn't helped
            anybody for years.]],
            commands = kit.reads{ post = { room = '%s reads the fingerpost, all the way round.', you = {
                'East, KING\'S RIDE and the road. West, KING\'S RIDE and HOLLINBY.',
                'North, VERDERER\'S. Northeast, GALLOWS. Northwest, LADIES\'. Southwest, SOW\'S.',
                'South used to say HOLLOW LANE. Somebody has cut that off, and burned in GREY.',
                'Southeast says BLIND, and under it, in charcoal: "goes nowhere. SO THEY SAY."' } } } },

        k = { name = 'The King\'s Ride', spawn = MIXED, light = DIM, texts = {
            [[This was the road. The paving's still there, under the moss, and you can feel the camber of it in your
                ankles. Oaks have come up through the crown of it in a line, like people waiting for a cart.]],
            [[The ride is wide and green, and the grass is as short as a lawn. Nothing you've seen in here eats grass.
                The bramble on either hand has been clipped off square, at the height of your chest.]],
            [[A ditch runs along each side, with stone in the bottom, laid by people who expected the road to be here
                for ever. A hat floats in one of them. It turns round, slowly, to follow you.]],
            [[Hoofprints go down the middle of the ride, a great many, all going west, pressed into mud that's been
                dry for years. Every one has a violet growing in it.]],
            [[The branches have met overhead and gone on growing, down the other side. It's like walking through a rib
                cage, only greener, and with more pigeons.]] },
            detail_pct = 40, details = { 'A long way ahead something crosses the ride. It doesn\'t hurry.',
            'There\'s moss on the north side of the trees, and the east, and the west.',
                'A wheel rut starts here from nothing.', 'You\'ve a feeling the ride was straighter a minute ago.' } },
        M = { id = 'kings_milestone', name = 'The King\'s Ride', spawn = MIXED, light = DIM, desc = [[A milestone
            stands by the ride: FOURWAYS 2, and on the other face HOLLINBY 1. The 1 has been scratched out, and a 3
            put. Then that's been scratched out too. Whoever it was gave up numbers after that, and has drawn a small
            face.]] },
        N = { id = 'fallen_beech', name = 'The Fallen Beech', spawn = MIXED, light = DIM, desc = [[A beech lies right
            across the ride, six feet through, and steps have been cut in it to go up and over. On top there's a place
            worn smooth by sitting. The tree's in full leaf. It seems to have only lain down.]] },

        v = { name = 'Verderer\'s Ride', spawn = WILD, light = DIM, texts = {
            [[A narrow, proper sort of ride, going north. There's a white-painted stake every hundred paces, with a
                number on it. The numbers are in order. Somebody has seen to it, and recently.]],
            [[The ride goes up gently through birch and holly. A dead crow has been hung on a stake, and a dead stoat,
                and a pair of gloves, as a caution to all three.]],
            [[It's drier up here, and there's sand in the path. Wolf tracks come down it as far as this, side by side,
                and turn round.]],
            [[A gate stands across the ride, shut and latched, without any fence on either side of it. The moss has
                been worn off the latch.]] } },

        g = { name = 'Gallows Ride', spawn = MIXED, light = DIM, texts = {
            [[The ride's all roots, and it goes up like a badly made stair. Everything leans a little to the right,
                away from whatever's at the top.]],
            [[Someone has nailed horseshoes to the trees, a pair to each, points upward. The trees have closed over
                most of them. You can see a row of small iron smiles.]],
            [[The bramble's thin here, and there are no birds at all. It's a good view back down the ride, with a
                stump to sit on. There's an apple core on the stump, and it's still white.]] } },
        G = { id = 'gallows_oak', name = 'The Gallows Oak', spawn = kit.wild(2002, 2002, 1), light = DIM, desc = [[It's
            the biggest oak you've ever seen, and it's hollow, and it has a rope on it, worn into a groove. Under the
            longest bough a man's sitting with his back to the trunk and an axe across his knees. He's a good way into
            the trunk by now. The bark has come round him as far as the ears.]] },
        A = { id = 'lost_sled', name = 'A Burner\'s Sled', spawn = WILD, light = DIM, desc = [[A sled stands here
            loaded with cordwood, roped and ready, with the drag rope laid out in front for somebody to pick up.
            There's grass through the runners. A supper's been left on top in a cloth, and it's been eaten from the
            inside.]] },
        C = { id = 'cold_well', name = 'The Cold Well', spawn = WILD, light = DIM, desc = [[Water comes up through
            white sand in a stone ring, and makes the sand dance. It's so cold it hurts your teeth. Rags are tied to
            the thorn over it, one for every wish, and most of them are red wool.]],
            commands = { drink = { usage = 'Drink what? There\'s only the well.', ways = { well = {
                you = { 'You drink. It\'s like swallowing a key.', 'For a moment you know exactly which way is north.' }, room = '%s drinks from the well, and shivers.' },
                water = { you = { 'You drink. It\'s like swallowing a key.',
                'For a moment you know exactly which way is north.' }, room = '%s drinks from the well, and shivers.' } } } } },

        s = { name = 'Sow\'s Ride', spawn = kit.wild(2001, 2001, 2), light = DIM, texts = {
            [[The ride's been rooted up from side to side, and turned over like a field. Acorns by the bushel have
                been missed. That was a big animal, and it wasn't hungry.]],
            [[Mud to the shins. There's a trough of it down the middle, as wide as a cart and quite smooth, where
                something goes up and down on its belly.]],
            [[The trees along here have been rubbed to the bare wood, to a height well over your head. Bristles are
                stuck in the sap, as long as knitting needles.]],
            [[Small striped shapes go across the ride in single file. They go on and on. The last one stops to look at
                you, and squeals.]] } },
        W = { id = 'sows_wallow', name = 'The Sow\'s Wallow', light = DIM, spawn = kit.boss(kinds.OLD_SOW), desc = [[A
            basin of black mud, the size of a barn, steams in the cool. There's a bank of clean bracken along the dry
            side, trodden into a bed as long as a wagon. Eleven smaller ones have been trodden along the edge of it,
            in a row.]] },

        t = { name = 'The Grey Ride', spawn = WILD, light = DIM, texts = {
            [[It's all ivy down here, on the ground and up the trunks and hanging. A single grey thread runs along the
                ride at the height of your knee. It isn't tied to anything you can see.]],
            [[The ride goes down between banks, and the air's damp and still. Leaves hang in the middle of it with
                nothing holding them. They turn when you go by.]],
            [[There's a scarecrow in the ride, with its back to you. When you come round to the front it's a coat, and
                a hat, and a lot of grey silk in between, in the right shape.]],
            [[You can hear a hum, very low, like bees in a wall. If you stop walking, it stops too, a moment after.]] } },

        l = { name = 'Ladies\' Ride', spawn = WILD, light = DIM, texts = {
            [[Limes were planted along here for the scent, and roses, and it's all gone up together. The roses are
                thirty feet overhead. Petals come down one at a time, brown at the edges.]],
            [[A row of mounting blocks stands along the ride, each with a name on it: Alys, Maude, the Lady Joan.
                There's a slipper on the last, full of rain.]],
            [[The turf's soft, and goes in easy curves so as not to jolt anybody. A silver bell is hanging in a bush.
                A bramble has got its thorns round the clapper.]] } },
        L = { id = 'ladies_seat', name = 'The Ladies\' Seat', spawn = WILD, light = DIM, desc = [[A half-circle of
            white stone, for looking at the view. There's a holly hedge a yard in front of it. The seat's been carved
            with initials along the back, in pairs, and the last pair is J.H. and W.P., with a date twenty-three years
            gone.]] },

        b = { name = 'The Blind Ride', spawn = MIXED, light = DIM, texts = {
            [[This ride isn't going anywhere, and it knows it. It gets narrower with every few yards. Someone's been
                along it all the same, and has troubled to walk on the stones.]],
            [[Bramble has met across the ride at the height of your face. Lower down there's more room than you'd
                think. You could take a barrow through, if you kept your head down.]],
            [[The ride wanders, doubles back, and thinks better of it. There's a smell of onions.]] } },
        E = { id = 'blind_end', name = 'The End of the Blind Ride', spawn = MIXED, light = DIM, desc = [[And that's
            the end of it: a wall of blackthorn from one side to the other. It's a very good wall. The rest of the
            blackthorn in the wood is in flower, and this isn't. There are bootprints going up to it, and none of them
            have turned round.]] },

        ['.'] = { name = 'A Bramble Tangle', spawn = WILD, light = DIM, detail_pct = 60, texts = {
            [[Bramble stems as thick as your arm go over and under each other like something being knitted. The way
                goes through it as a hole goes through a stocking.]],
            [[An old badger path, just about wide enough, winds between thorn banks. It's been swept. There's a pile
                of clean leaves by the hole, and a small brush.]],
            [[A clearing the size of a room, with foxglove round the walls and a floor of moss. It's so neat that you
                look round for the door. The door's not where you came in.]],
            [[Blackthorn, and a great deal of it. The thorns are as long as your finger, and each has something on it:
                a beetle, a mouse, a bit of blue cloth.]],
            [[The holly has grown so thick here that no rain gets in. It's dry underfoot, and dim, and a hundred
                candle stubs are stuck to a flat stone, no bigger than acorns.]],
            [[Two trees have fallen against each other and carried on. You go in under them bent double. There's a
                coat of arms on a bit of board in there, off the door of a carriage.]],
            [[A bank of nettles, taller than you, has a path through it that goes like a snake, for no reason. The
                reason's on the left. It's a pit, with stakes in it, and leaves laid over the most of it.]],
            [[Wild clematis has come down off the trees like a sail and covered everything. Whatever's under it has
                corners. One of the corners is a chimney.]],
            [[The path forks here, and forks again, and all four of them join up behind a tree. Somebody's scratched
                on the bark: BEEN HERE. Under it, in the same hand: AND HERE.]] },
            details = {
                'A jay laughs at something.', 'There\'s red wool on a thorn, and the end of it has been chewed.',
                'You can hear an axe, a long way off. It stops.',
                'Somebody small has been sitting here, eating beetles.', 'It smells of fox, and under that of roses.',
                'The hole you came in by looks smaller.',
                'A bird\'s nest has a ring in it. It\'s tin.', 'Leaves patter down. There isn\'t any wind.',
                'An arrow stands in a trunk, too high for anybody to have wanted.',
                'The moss has been combed.' } },
        e = { name = 'An Elder Stump', spawn = WILD, light = DIM, texts = {
            [[An elder has been cut down here, and it was a mistake. The stump's gone black, and all round it the
                ground is soft. Brown frilled things are growing out of the bark in rows. They look a good deal like
                ears.]],
            [[There's a rotten elder leaning on a bank with its roots in the air. Along the underside, out of the
                rain, hang thirty or forty brown ears. When you speak they shake a little.]] } },
        ['1'] = { like = '.', spawn = THORNS },
        S = { like = 's', spawn = kit.lair(2001, 2001, 2) },
        T = { like = 't', spawn = THORNS },
        ['2'] = { like = '.', name = 'A Trodden Hollow', spawn = KERNS, texts = {
            [[The bracken's been flattened in here, and there's a ring of stones with ash in it, and a pot with a
                hole. The holly round about has been cut to look over, and to put an arrow through.]],
            [[Green rags have been hung out to dry on a bramble. There are five beds made of leaves, and boot
                blacking. It's the only tidy place you've come across, and it smells of men.]],
            [[A rope runs across at the height of your shins, and there's a row of tin cups strung on it. Past that
                there's a log with notches in it, one for every cart. The last is twenty-two years old.]],
            [[A lean-to of bark stands against the bank, with a wagon seat in it, green leather, brass studs. In front
                somebody's marked out a skittle alley. The skittles are shins.]] } },
        ['3'] = { like = '2', spawn = ELITE },
        F = { id = 'deers_leap', name = 'The Deer\'s Leap', spawn = WILD, light = DIM, desc = [[The ground drops away
            six feet, all along, into a ditch with a paling on the far side: a deer can jump in from there, and never
            out. So the king got his venison. The ditch is full of antlers.]] },

        K = { id = 'kern_gate', name = 'Behind the Blackthorn', spawn = kit.wild(2010, 2011, 2), light = DIM, desc = [[The
            blackthorn's a hurdle, with branches woven into it, and it swings to on a leather hinge. Behind it there's
            a lane between two rows of stakes. A slate hangs on the first, with prices: MAN 5. WOMAN 5. HORSE, and
            that's been rubbed out.]],
            commands = kit.reads{ slate = { you = { 'MAN 5. WOMAN 5. HORSE (rubbed out). GOAT ask.',
            'BURNERS go free if they bring bread. By Order, G. ROOKER, Tollkeeper to the Wood.' }, room = '%s reads the slate.' } } },
        Q = { id = 'kern_lookout', name = 'The Lookout\'s Tree', spawn = kit.lair(2011, 2011, 2), light = DIM, desc = [[Slats
            have been nailed up a straight ash to a platform, with a cushion on it and a string that goes off through
            the leaves to a bell. You can see the whole of the King's Ride from the foot of it, through a gap no
            bigger than a plate.]] },
        R = { id = 'kern_fire', name = 'The Woodkerns\' Fire', spawn = ELITE, light = DIM, desc = [[A fire in a pit,
            with no smoke. Benches stand round it, and they've come out of a church. A deer is on the spit. A long
            table's been laid for forty, with forty different plates, and about a dozen of them are clean.]] },
        D = { id = 'kern_store', name = 'What Rooker Has Kept', spawn = kit.person(people.DICKON), light = DIM, desc = [[It's
            under an awning made of somebody's best curtains: wheels, saddles, a crate of clocks, a harp, a pulpit.
            Nothing's been sold. There's been nobody to sell it to. A tent pole holds the middle up.]] },
        B = { id = 'kern_beds', name = 'The Woodkerns\' Beds', spawn = KERNS, light = DIM, desc = [[Forty beds, off
            forty wagons, stand out under the trees in rows. Some have posts. There's a cradle at the end of one row,
            home-made, and a wooden horse on the pillow. The bramble has been let come up round that one, and trained
            over.]] },
        q = { id = 'kern_row', name = 'The Toll Lane', spawn = kit.lair(2010, 2011, 3), light = DIM, desc = [[A lane
            between carts that have been turned on their sides, wheel to wheel, for a wall. The canvas has been cut
            into green rags. Somebody's kept a list on a tailboard of what they'll do when they get out. BEER is on it
            eleven times.]] },
        Y = { id = 'rookers_chair', name = 'Rooker\'s Chair', light = DIM, spawn = kit.boss(ROOKER), desc = [[A
            carriage door hangs in a frame of saplings, all by itself, and you're to knock. Beyond it there's a
            high-backed chair with rooks' feathers stuck all over it. The ground's covered in maps, drawn in charcoal
            on sheets and shirts and bark. They're all of the same place, and no two are alike.]] },
    },
    links = { { 'rides_17_8', rb.E, 'camp_1_5' }, { 'rides_10_0', rb.N, 'wolf_26_9' }, { 'rides_4_1', rb.N,
    'pale_break_1' },
        { 'rides_10_16', rb.S, 'hollow_lip' }, { 'sows_wallow', rb.SW, 'hollows_14_0' }, { 'rides_0_8', rb.W,
        'hollinby_gate' } },
}

-- the lady's ears on the elder stumps (story/camp.lua)
return { STUMPS = area.by.e }
