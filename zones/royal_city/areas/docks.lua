-- The Docks (design/sub_zones.md, section 3): the river's quays, from the pool up to the water gate, and the rope-walks and
-- lodgings behind. No ship has come in for twenty-two years.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.docks')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'docks', at = { 28, 30 }, z = 0,
    rows = {
        '  o A ,   u   B   o u , C   o ; o',
        '  | | |   |   |   | | | |   | | |',
        ',-,-;-,-,-;-,-,-,-;-,-,-,-,-;-,-,-,',
        '  | | | |   | |   |   |   |   |   |',
        '  o u , o   D ,   u   ;   E   ;   o',
        '      |       |       |       |',
        ',-;-,-q-q-q-k-q-q-q-k-q-q-q-,-;-,-,',
        '  | | |     |       |     |   |   |',
        '  F u q     p       p     k   G   u',
        '      |     |       |     |',
        'o-o-o-k-p-p p-b   b-p-b   q-o   o-o',
        '      |   |               |       |',
        ';-,-,-q   b               q-,-;-,-,',
        '  | | |                   |   | |',
        '  u H q         i-i       k   o J',
        '      |         | |       |',
        '.-.-.-q         i-i       q-.-.-.-K',
        '| |   |         |         |   | | |',
        'o L   k         p     p-p-q   M o u',
        '      |         |         |',
        '  o-o-q-q-k-q-q-q-k-q-q-k-q-o-o   o',
        '      |         |       | |       |',
        'N   u ,   O   u , P   o , q u R-q-W',
        '|   | |   |   | | |   | | | |  /',
        ',-;-,-,-;-,-,-;-,-,-;-,-,-;-q-q',
        '| | |   |   |   | |        /',
        ', o S   u   T   , o   q-q-q',
        '|               |    /',
        ',   o o V o   u ,-q-q',
        '|   | | | |   | |/',
        ';-,-,-;-,-,-q-q-q',
        '| | | | | |/',
        'q-q-q-k-q-q',
    },
    legend = {
        ['.'] = { name = 'Customs Row', spawn = c.FOLK, flags = SAFE, texts = {
            [[Customs Row is all brass plates and scrubbed steps. Clerks go in at nine with empty bags. There's been nothing to pay duty on since before the
              younger ones were born.]],
            [[A long shed with the king's lion over the door, and a queue of barrows painted on the wall, life size, to show how it used to
              be.]],
            [[The lamps here are lit early. Past the last one you can hear water. Nobody on the Row walks beyond the last one.]],
            } },
        [','] = { name = 'A Dockside Lane', spawn = c.hunt(4300, 4303), texts = {
            [[Sail lofts and lodging houses lean together over the lane, till only a crack of sky's left. It's the shape of a river.]],
            [[Coils of rope as high as your chest line the lane. They've rotted into one lump. A boy could live in the middle of one, and has
              done.]],
            [[A ship's figurehead has been set up at the corner, a lady with a blue dress and no nose. Somebody's put a shawl on her, and a pair of real
              shoes.]],
            [[Tar has run down the walls and set. There's a glove stuck in it, and a feather, and a set of finger marks that go on up to the
              eaves.]],
            [[All the doors have been painted with an eye, to see off drowned men. Most have had a second painted under it. One has nine.]],
            [[Barrels lie on their sides across the way. BALLAST, they say. One has rolled open, and the ballast is salt beef.]],
            [[The lane goes down steps with weed on them, and up again. That's as high as the river comes. The marks on the wall say that it's been coming
              higher.]],
            [[Nets hang across from wall to wall to dry. There's no fish in them, and there's no wind, and one of them is swinging.]],
            }, details = {
            'Wet footprints cross the stones, and stop at a door.',
            'It smells of tar, eels and old rope.',
            'A lantern goes along the quay with its shutter down.',
            'Somebody is being sick over a wall, or something is.',
            'An oar has been propped under a door handle from outside.',
            'A bell buoy clanks, where there\'s no buoy.' } },
        [';'] = { like = ',', spawn = c.lair(4300, 4303, 3) },
        q = { name = 'The King\'s Quay', spawn = c.hunt(4300, 4303), texts = {
            [[The quay's broad and black, and slopes a little, to help things roll. Iron rings as big as cartwheels lie along the edge of it. Weed has grown
              through them.]],
            [[The river slides by, brown and thick, without a ripple. It comes in under the wall by one grating and goes out by another. It takes its time in
              between.]],
            [[Cranes stand along the water with their necks bent, like herons that have died of waiting. A rope hangs from one. The end of it's in the river, and
              pulls.]],
            [[Fresh wheel marks run from the edge of the quay to a blank wall. There's a line of light along the bottom of the wall.]],
            [[A row of ships' boats has been turned upside down, and people were living under them. The people have gone. They've left the kettle, and one of the
              boats has been bitten.]],
            [[Pennies have been set along the edge of the quay, one on each stone. They're green. Some are missing.]],
            [[The stone's scored in long grooves, side by side, as if somebody'd dragged a harrow up out of the water.]],
            }, details = {
            'Something turns over, out in the middle.',
            'An orange floats by.',
            'The chain at the water gate groans, a long way off.',
            'Mooring ropes lead down into the water, and there\'s nothing on them.',
            'A hand has been drawn on the stone in tar, shut.' } },
        k = { like = 'q', spawn = c.lair(4300, 4303, 3) },
        p = { name = 'A Rotten Pier', spawn = c.hunt(4301, 4303), texts = {
            [[The pier goes out on black legs over the water. Every third plank has gone. The ones that are left have been wedged from
              underneath.]],
            [[You can see the river between the boards, and a good way down into it. There's a street lamp on the bottom. It's lit.]],
            [[Posts stand up out of the water where the pier used to go on. There's a coat on each, buttoned.]],
            [[The rail's been broken outwards. A row of boots stands beside the gap, side by side, with a sock in each.]],
            }, details = { 'The boards are wet, and it hasn\'t rained.', 'Something bumps along underneath, from leg to leg.', 'A rope ladder goes down. It\'s taut.' } },
        b = { name = 'A Moored Barge', spawn = c.lair(4300, 4304, 3, 5), texts = {
            [[The barge rides low, though the hold's marked EMPTY. The hatch has a new lock. A deck lamp hangs under a bucket, so that it only lights a circle
              the size of a plate.]],
            [[Sacks and barrels are lashed down under black canvas. There's a chart on the hatch with the river running on past the wall, and soundings, dated last
              week.]],
            [[A supper of beef and oranges has been laid out on a cask. The knives are stuck in the deck, in a ring, as if they'd been playing at
              something.]],
            } },
        i = { name = 'Crane Island', spawn = c.lair(4301, 4303, 3), texts = {
            [[A little island of stone in the pool, with a crane on it. The crane driver's hut has been filled to the window with pebbles, one for each
              day.]],
            [[Reeds have grown up between the stones here, and something has made a bed in them. It's a long bed. It goes all round the crane.]],
            } },
        o = { name = 'A Lodging House', spawn = c.HOUSEHOLD, texts = {
            [[Hammocks hang in three tiers. The sailors in the top one are old men, and have been waiting to be paid off since they were young ones.]],
            [[A net maker's room. She's got no orders, so she has netted the ceiling, the bed and the stove.]],
            [[There's a ship in a bottle on the sill, and a bottle in the ship, and a letter in that. The man who made it can't remember what it
              says.]],
            [[Someone has painted the sea on all four walls, up to the height of a man's chin. The furniture's on legs.]],
            [[A family of nine sits round a barrel, eating one eel. It's been cut in nine, with a ruler.]],
            } },
        u = { name = 'A Smugglers\' Store', spawn = c.lair(4300, 4304, 3, 5), texts = {
            [[Tea, lace and white candles are stacked to the rafters, each marked with a rose. A tally on the door says what's owed on them, and to
              whom.]],
            [[This was a chapel hall. The benches have been pushed back for a heap of hams. Someone has turned the picture of the saint to the wall, so that he shan't
              see.]],
            [[A trapdoor stands open over the river, with a winch above it. The floor's wet round the edge. So's the ladder.]],
            } },
        A = N('sail_loft', 'The Sail Loft', [[One enormous sail covers the floor from wall to wall, and four old men sit on it, sewing. It'll be ready for the first ship out. They've done it
              eleven times.]], { spawn = c.HOUSEHOLD }),
        B = N('rope_walk', 'The Rope Walk', [[A shed a furlong long, and not a rope in it. A man walks up and down it backwards, with his hands out, so as not to lose the
              knack.]], { spawn = c.HOUSEHOLD }),
        C = N('drowned_chapel', 'The Chapel of the Drowned', [[The roof is a ship's keel, upside down. Names are cut into the ribs, with dates. Past a certain year they've stopped putting the ship, and only put
              "swimming".]], { flags = SAFE }),
        D = N('net_loft', 'A Net Loft', [[Nets hang in grey curtains, and you have to push through them. They've been weighted along the bottom with little lead men.]],
              { spawn = c.lair(4300, 4302, 3) }),
        E = N('tattooist', 'The Tattooist\'s', [[Anchors, hearts and ships are pinned up along the wall. The new ones are all of a door, standing open. She does two or three a
              week.]], { spawn = c.HOUSEHOLD }),
        F = N('eel_shop', 'Eels, Hot and Cold', [[There's a tank along one side with a lid, and bricks on the lid. The bricks are moving a little. The cook says that they're very
              fresh.]], { spawn = c.HOUSEHOLD }),
        G = N('cooper_dock', 'The Dock Cooper\'s', [[Half-made barrels stand about like people who've lost their coats. The cooper makes them with a false bottom, since that's what's
              asked for.]], { spawn = c.HOUSEHOLD }),
        H = N('low_tide', 'The Low Tide', [[A tavern made out of the back half of a ship. The windows are the captain's. The floor's got a list to it, and people who've been here all night walk straight
              when they're in it.]], { who = 'low_tide_kate', flags = SAFE }),
        J = N('nell_strands', 'Nell Strand\'s Room', [[A bare room over the water, with a table in the window, two cups and a lamp. The lamp's on this side of the glass, and turned up. Three hammocks are rolled in the
              corner.]], { who = 'nell_strand', flags = SAFE }),
        K = N('customs_house', 'The Customs House', [[A hall with a counter for every port in the realm. The clerks are all at their desks. They've been checking each other's sums, and have found a mistake, and it's made
              their year.]], { flags = SAFE }),
        L = N('reeds_shed', 'Abel Reed\'s Shed', [[Floats, corks and a smell of tar. Something's been nailed up over the door: a tooth, as long as a bread knife, with a barnacle on it.]],
              { who = 'abel_reed' }),
        M = N('harbour_reeve', 'The Harbour Reeve\'s', [[A round window looks up the river. Tide tables hang under it, still made up by hand each month. A chalkboard says ARRIVALS, and under that, very small, somebody has written
              seven little ticks.]], { who = 'moll_carver', flags = SAFE }),
        R = N('chain_house', 'The Chain House', [[A capstan for forty men, with the river chain wound on it. The last yards of it go out through a slot in the wall. The links there are bright. They're worn on the
              outside.]], { spawn = c.lair(4301, 4304, 4, 5) }),
        W = N('water_gate', 'The Water Gate', [[The river goes out here, under an arch as high as a house, through a gate of iron bars. The ledge is a yard wide. The chain comes out of the water, and over the stone,
              and back in. It's moving, and the river isn't.]], { spawn = c.den('old_chain') }),
        N = N('quay_chandlery', 'Quayside Chandlery', [[Everything for a voyage, from fish hooks to sea chests. A dusty path has been worn in front of the counter, and there's a clean one behind
              it.]], { who = 'chandler_oakes', shop = 'chandlery', flags = SAFE }),
        O = N('boat_shed', 'A Boat Shed', [[A boat is being built in here, thirty feet long. The door's eight. The man who's building it says that he'll think about that when he comes to it.]], { spawn = c.HOUSEHOLD }),
        P = N('oyster_cellar', 'The Oyster Cellar', [[Shells crunch underfoot, a yard deep. They're fresh. A silver fork has been dropped among them, with a fish on the handle.]], { spawn = c.lair(4300, 4304, 3, 5) }),
        S = N('pilots_hall', 'The Pilots\' Hall', [[Portraits of pilots go up the stairs. On the table there's a model of the river from the hills to the sea, with every shoal in it, and a small cork ship. It's been pushed as far as the
              sea.]]),
        T = N('sugar_house', 'The Old Sugar House', [[The vats are dry. The walls are still sweet, though, and people have licked them clean up to the height of a tall man on a chair.]], { spawn = c.lair(4300, 4304, 3, 5) }),
        V = N('mission_hall', 'The Seamen\'s Mission', [[Soup's given out here on Sundays, to seamen. Everybody in the queue has learned to say "aye". A map of the stars covers the ceiling, and has been
              kept up.]], { spawn = c.HOUSEHOLD }),
    },
    links = c.links('docks'),
}
