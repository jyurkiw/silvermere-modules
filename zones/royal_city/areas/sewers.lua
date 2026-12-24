-- The sewers (design/sub_zones.md, section 7): under the Market, the Docks and the Warrens, from the dry fountain to the river.

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.below')
local N = c.named

local DARK = -120

c.zone:area{
    id = 'sewers', at = { 10, 44 }, z = -1,
    rows = {
        '                                                    k-s-s',
        '                                                        |',
        '                                                        A-s-k',
        '                                                            |',
        '                                                s-s-W-s     s',
        '                                                |     |     |',
        '                                                k     s-k-s-s-s-k',
        '                                                |       |       |',
        '                                                s       s       s',
        '                                                |       |       |',
        '                                        s-k-s-s-d       B       s-s-k',
        '                                        |       |       |           |',
        '                                        s       d       s           s',
        '                                        |       |       |           |',
        '                                    k-s-s       d-d-d-d-d-d-d       s',
        '                                    |   |       |     |     |       |',
        '                                    s   k       d     k     d-s-k-s-s',
        '                                    |   |       |     |',
        '                                    s   s       d     s-s   d',
        '                                    |   |       |       |   |',
        '                                s-C-s-s-s-s-s-s-d       k   d',
        '                                |         |     |       |   |',
        '                                k         s     d       s-s-d',
        '                                |         |     |           |',
        '                                s         k     d-k         d-s-s',
        '                                |         |     | |         |   |',
        '                            s-s-s         s-s-s-d s         d   k',
        '                            |   |               | |         |   |',
        '                            s   k               d E         d   s',
        '                            |   |               |           |   |',
        '                        k-s-s   s-s-s-s-s-d-d-d-d       s-s-d-s-s',
        '                        |   |             |     |       |   |',
        '                        s   s             d     s       k   d',
        '                        |   |             |     |       |   |',
        '                s-s-s-s-s   k-s-s         d     k-s-s-s-s   F',
        '                |       |       |         |',
        '                s       d-d-d-d-d-d-d-d-d-d',
        '                |       |           |     |',
        '                k       d           s     s',
        '                |       |           |     |',
        '            s-s-s       d           k-s-s-s',
        '            |           |           |',
        '            s           d           s',
        '            |           |           |',
        '        H-s-k-s-s-s-d-d-d           s-k',
        '        |       |   |   |',
        '        s       s   s   s',
        '        |       |   |   |',
        'V-s-s-k-s       k   s-G s-k',
        '                |',
        '                s',
    },
    legend = {
        s = { name = 'A Side Drain', light = DARK, spawn = c.hunt(4900, 4902), texts = {
            [[The drain's an egg of old brick, just too low to stand up in. A trickle runs down the middle. It's better not to look at what goes by on it. Some of it has got a
              wake.]],
            [[White fat hangs from the roof in teeth. It's set hard. Somebody has carved his initials in the longest, and a date, and a heart.]],
            [[A grating lets in a bar of light, and noise, and the wheels of a cart. A penny comes through, and somebody's fingers, a long way short.]],
            [[The bricks have been picked out of one side here, and a hole goes in for a dozen yards, propped up with bed ends. It stops at rock. A row of candles has burned down
              in front of it.]],
            [[An iron ladder goes up to a plate that's been bolted down. The rungs are bright. There's a small shoe at the bottom.]],
            [[The drain forks round a pillar, and there's a shelf cut in it, with a mattress, a shaving glass and a picture of a cow. The mattress is wet.]],
            [[A pipe as wide as a barrel comes out of the wall, and it's marked with a rose. It's warm. What runs out of it smells of duck.]],
            [[Mushrooms grow on the ledge here in rows, too straight to be wild. They're the size of plates, and there's a scarecrow.]],
            [[Two lines are cut on the wall. HIGH WATER, says the lower one. The upper one doesn't say anything, and it's over your head.]],
            }, details = {
            'Something slides off a ledge, into the water, without a splash.',
            'A pick\'s knocking, a long way in, and it stops to listen.',
            'Your light goes blue, and then thinks better of it.',
            'There are claw marks along the brick, at the height of your knee.',
            'A pink ribbon goes by on the water.',
            'The echo comes back with a bit added.',
            'Iron boots walk past, overhead or underneath.' } },
        k = { like = 's', spawn = c.lair(4900, 4903, 3) },
        d = { name = 'The Great Drain', light = DARK, spawn = c.hunt(4900, 4902, 3), texts = {
            [[This is as big as a church, and older than the city, with a river running down it, thick and slow. There's a path along each side for a man with a lantern. It's been
              worn by something with no feet.]],
            [[Brick arches go away into the dark, one behind another. There's a tidemark of grease on them, and it's as high as a house.]],
            [[A boat's been drawn up on the ledge, a neat little one, painted green, with INSPECTOR on it. There's a hat on the seat.]],
            [[A bridge of one plank goes over the stream. The plank's new. So are the tooth marks.]],
            [[The river goes over a sill here, and drops the length of a man, and makes a noise as if it had a great deal to say. Foam stands on the pool below as stiff as
              cream.]],
            [[Iron spikes stick out from the arch in a ring, to stop somebody from coming. They point back up the drain, at the city.]],
            }, details = { 'A log goes by. It goes by upstream.', 'A yellow light\'s moving, down at the far end, and then it isn\'t.',
            'Fat drips off the roof, and sets where it lands.', 'It\'s warmer here than it has any right to be.' } },
        A = N('nightmens_hut', 'The Nightmen\'s Hut', [[A brick room, whitewashed, with a stove, and a line of long boots standing along the wall as if somebody was in them. There's a
              geranium. Six men used to work out of here. Five pairs have their toes turned to the wall.]], { who = 'gil_sparrow', flags = { 'Protected' } }),
        W = N('foot_of_the_well', 'Under the Well', [[Daylight comes down the shaft, the size of a coin. An old wash-house drain opens beside it, wide enough for a man if he breathed in.
              The grating's off, and it's dry, and clear all the way. Somebody has cut TANS on the brick, and an arrow, up.]]),
        B = N('broken_sluice', 'The Broken Sluice', [[An oak sluice gate has been jammed half open with a tree trunk. There's a bag of bones hung on it, to mark whose it is. The water
              shoots through underneath.]], { light = DARK, spawn = c.lair(4900, 4903, 4, 5) }),
        C = N('great_bend', 'Where the Drain Bends', [[The drain's roof was forty feet up. It's four, now. White fat has filled it from side to side, with a hollow down the middle like
              the inside of a bed. A chandelier hangs in it, upside down. The walls are breathing, about as fast as you'd do asleep.]],
              { light = DARK, spawn = c.den('mother_suet') }),
        E = N('tunnellers_camp', 'The Tunnellers\' Camp', [[Picks, props and a barrow, and a wall covered with sums. They've worked out how far they've come. It's three miles.
              Somebody's scratched underneath that he can still hear the fish market.]], { light = DARK, spawn = c.lair(4902, 4902, 4) }),
        F = N('outfall', 'The Outfall', [[The Great Drain falls into the river here, through a round iron grille as high as a house. One bar has been sawn through, by a patient man. The
              river's just beyond. So's the shadow that goes up and down in it.]], { light = DARK, spawn = c.lair(4901, 4901, 3) }),
        G = N('pearl_cistern', 'The Old Cistern', [[Forty pillars stand up to their waists in clear black water. It's from before the city. There's a face on each, and the water's worn
              them all to the same expression.]], { light = DARK, spawn = c.lair(4901, 4903, 3, 5) }),
        H = N('lost_property', 'The Nightmen\'s Shelf', [[All the city's lost things come to rest on this ledge: spoons, rings, a christening mug, forty-one single gloves. They've been
              set out by the nightmen, with a card. PLEASE TAKE ONLY YOUR OWN.]]),
        V = N('under_the_fountain', 'Under the Fountain', [[A rope hangs down the shaft from the Market, with a loop at the end. The basin's drain comes in here, dry as a bone. A few
              green pennies lie about from the days when people threw them in and wished.]]),
    },
    links = c.links('sewers'),
}
