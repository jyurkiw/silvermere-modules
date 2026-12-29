-- Hollinby (design/sub_zones.md, 5): eighty hearths, a church and a mill, and the wood came up through the floors of it in one night,
-- for 18 to 20. The mill's safe, for the wheel has never stopped.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local rb = kit.rb

local WILD, STREET = kit.wild(2300, 2302, 1), kit.wild(2300, 2302, 2)
local ABED, HOUNDS = kit.lair(2300, 2301, 2), kit.lair(2302, 2302, 2)
local WARDENS = kit.elite(sm.id.monster('west_wood_monsters:churchwarden'), { sm.id.monster('west_wood_monsters:rooted_neighbour'), sm.id.monster('west_wood_monsters:ivied_goodwife') }, 2)
local DIM = -50

zone:area{
    id = 'hollinby', at = { -48, 6 }, z = 0,
    rows = {
        '                      b',
        '                     /',
        '            V-C     b',
        '              |     |',
        '          6   N-T y-7',
        '          |   |   | |',
        '  c-c   3-y   P   y b',
        '  |  \\ /   \\  |  /   \\',
        '  3   3 R   6-L-y   J 7',
        '  |   | |     |     | |',
        '  c S c H   W-g-O   I b K',
        '  | | | |   |   |   | | |',
        'B-1-s-s-1-s-s-s-1-s-s-1-s-G',
        '   \\  |   |   |   | | | |',
        '    r 2   r-2 2   m a 2 a',
        '    |     |       | |   |',
        '    8   Q-r       5 4   a',
        '     \\   /       /  |    \\',
        '      8-r       m   a     A',
        '      |         |    \\   /',
        '      D         m     4-a',
        '                |',
        '            F-M-m',
        '                 \\',
        '                  5',
        '                   \\',
        '                    m',
    },
    legend = {
        G = { id = 'hollinby_gate', name = 'The Village Gate', spawn = kit.wild(2302, 2302, 1), light = DIM, desc = [[The
            hedge goes right over the road here, in an arch, clipped. Under it there's a white gate with a stone on
            each side. The sign says HOLLINBY, and PLEASE SHUT THE GATE. It's shut. Beyond it there's a street, with
            houses, and all the doors are green, for they've got leaves.]] },
        s = { name = 'Hollinby Street', spawn = STREET, light = DIM, detail_pct = 60, texts = {
            [[Holly has come up through the cobbles and lifted them like a rug. The houses are still in line. Each has
                a tree standing up through the thatch, and they're all about the same age as each other.]],
            [[A broom leans by a door. There's a milk pail on the step, with a birch in it. The street's been swept.
                It's been swept every morning, right up to the roots and round them.]],
            [[The washing's out. It's been out for twenty-two years, and it's mostly leaves now, but they've been
                pegged. A nightshirt turns over as you go by, and there's an arm in it.]],
            [[Behind every window there's green, pressed flat to the glass. In one a clear patch the size of a hand
                has been rubbed. It's been rubbed from the inside.]],
            [[A row of front gardens, each with its gate. Somebody was proud of his roses. You can see the top of his
                head, a little to the left of the best one.]] },
            details = { 'A door closes, further up.', 'Somebody\'s humming, in time with a broom.',
            'All the weathercocks point in.', 'You smell bread. There isn\'t any bread.',
                'A curtain moves.', 'Someone\'s chalked a hopscotch, and the holly has gone round it.' } },
        ['1'] = { like = 's', name = 'Hollinby Street', spawn = kit.lair(2300, 2302, 2) },
        B = { id = 'west_end', name = 'The West End', spawn = STREET, light = DIM, desc = [[The last house in the
            street has a bench outside, facing the sunset, and there are two people on it, holding hands. It takes a
            good look to see which hand is whose. A path leaves the road to the northwest. The road doesn't notice,
            and runs on into the trees, and stops.]] },
        W = { id = 'village_well', name = 'The Village Well', spawn = STREET, light = DIM, desc = [[The well has a
            tiled roof and a good chain. There's no water in it that you can hear. Roots have gone down over the lip
            on every side, thick as a man's leg, like people looking in. With those, and the chain, you could climb.]] },
        g = { id = 'the_green', name = 'The Green', spawn = kit.lair(2300, 2302, 3), light = DIM, desc = [[The green
            has a chestnut, and a seat round it. It was the only tree in the place, once. A lad is asleep on the seat,
            black to the eyes with charcoal, with red wool round his wrist. He's not been here long. It's only up to
            his knees.]] },
        O = { id = 'the_stocks', name = 'The Stocks', spawn = STREET, light = DIM, desc = [[The stocks have put out
            leaves. There's a board by them for notices, and just one on it: MEETING SUNDAY AFTER CHURCH about the
            SOLDIERS and who is to PAY FOR THE GEESE. A. Stott, Reeve.]] },
        L = { id = 'lychgate', name = 'The Lychgate', spawn = WILD, light = DIM, desc = [[A roofed gate, with a slab
            to rest a coffin on. Everybody who was ever carried through here has their name on a slate, and it goes
            back four hundred years. The last eighty have all been written on the same day, small, in one hand.]] },
        P = { id = 'church_porch', name = 'The Church Porch', spawn = WARDENS, light = DIM, desc = [[Stone benches run
            down each side, and someone's muddy boots have been left under one. A wreath's on the door. It was put up
            for harvest, and it's taken. It goes right round the door now, and into the wall.]] },
        N = { id = 'the_nave', name = 'The Nave', spawn = kit.lair(2300, 2301, 4), light = -100, desc = [[They've come
            to church. They're in their pews, with their heads bent, and a wood stands among them, holding up the
            roof, for the pillars went years ago. All the hymn books are open at the same place. There's a gap in the
            second row.]] },
        C = { id = 'the_chancel', name = 'The Chancel', spawn = WARDENS, light = -100, desc = [[Green light comes
            through the east window, which has no glass in it, only leaves, and those have arranged themselves.
            There's a saint, and a lamb. The floor's been heaved up, and a flight of steps goes down under it, into
            the dark, with roots for a rail.]] },
        V = { id = 'the_vestry', name = 'The Vestry', spawn = kit.wild(2301, 2301, 2), light = -100, desc = [[Robes
            hang on their pegs with somebody still in one of them. The register's on the table. The last wedding is W.
            Pask to J. Hale, eleven weeks before the last entry of all, which is a big ink blot, and a leaf pressed in
            it.]] },
        T = { id = 'tower_foot', name = 'Under the Tower', spawn = WILD, light = -100, desc = [[A square room with a
            hole in the ceiling for a rope, and no rope. It's been drawn up. Rungs go up the wall. Something's been
            cut round the stone, by a mason who had all the time he wanted: I CALL THE LIVING.]] },
        y = { name = 'The Graveyard', spawn = WILD, light = DIM, texts = {
            [[The graves of Hollinby are very well kept. The grass is short, there are fresh flowers in the jars, and
                there isn't a root in any of them. The trees have left the dead alone.]],
            [[A yew was here before the church. It's got a door in it, and a bench inside, for the sexton to eat his
                dinner. A spade leans in there, bright with use.]],
            [[Here's a row of small ones, with a wooden lamb to each, and a new coat of white paint. The paint's still
                wet.]] } },
        ['6'] = { like = 'y', spawn = kit.lair(2300, 2302, 2) },
        b = { name = 'Back Lane', spawn = WILD, light = DIM, texts = {
            [[It's a lane between back gates, with nettles, and a cat. The cat's real. She walks along a wall, stops
                to look at something behind you, and goes on, faster.]],
            [[Beanpoles stand in the back gardens, and beans are on them, picked clean as high as somebody could reach
                without moving their feet.]],
            [[A swing hangs from a branch. It's going. The child on it went to sleep a long time ago, with her cheek
                against the rope, and the ivy pushes her.]],
            [[The backs of the houses have burst. Beds, stairs and a dresser are up in the branches, all quite level,
                with the plates on.]] } },
        ['7'] = { like = 'b', spawn = HOUNDS },
        U = { name = 'Back Lane', like = 'b' },
        c = { name = 'The Crofts', spawn = WILD, light = DIM, texts = {
            [[Strips of plough land lie side by side, all oak saplings now, dead straight, in the furrows. At the end
                of one an ox stands in the yoke. He's got moss on him, and he's chewing.]],
            [[There's a scarecrow in this croft. It's the only thing in Hollinby in a hat, and the only one that isn't
                looking at you.]],
            [[A stile, and a path over the crofts. A man has stopped on top of the stile with one leg over, and an
                elm's grown up under the other.]] } },
        ['3'] = { like = 'c', spawn = kit.lair(2300, 2302, 2) },
        m = { name = 'Mill Lane', spawn = WILD, light = DIM, texts = {
            [[You can hear water, and something wooden that knocks, over and over, quite cheerfully. The trees lean
                away from the sound on both sides of the lane.]],
            [[The lane's white with old flour, trodden into the dirt. There's a double line of prints in it, one
                woman's, up to a certain stone and back. She's never gone past the stone.]],
            [[Willows, and a stream running quick beside the lane. It's the only thing in the village in a hurry.
                Nothing's rooted within a yard of it.]] } },
        ['5'] = { like = 'm', spawn = HOUNDS },
        M = { id = 'the_mill', name = 'The Mill', flags = kit.SAFE, desc = [[The whole room shakes. Wheels turn
            wheels, up through the floor and out through the ceiling, black with grease, and there isn't a leaf in the
            place. A line of flour has been laid along the doorsill. A ladder goes up into the loft.]] },
        F = { id = 'mill_race', name = 'The Mill Race', flags = kit.SAFE, desc = [[The water comes down a stone
            channel and goes under the wheel with a thump. The wood has stopped on the other bank, in a row, like
            cattle at a gate. One long root has come as far as the water. The end's been washed quite white.]] },
        r = { name = 'Smith\'s Row', spawn = WILD, light = DIM, texts = {
            [[A row of low houses, with a trade to each. A wooden boot hangs over one, a wooden fish over another.
                They've both budded.]],
            [[Ash trees grow all along here, straight up the middle of the row, with horses tied to them. The horses
                are wood too, down to the nails. You can't tell whether they always were.]],
            [[A cart stands with one wheel off. The wheelwright's under it, on his back. Ferns have come up all round
                him, and he's got a mallet in his hand. It moves.]] } },
        ['8'] = { like = 'r', spawn = kit.lair(2300, 2302, 2) },
        a = { name = 'The Bee Garth', spawn = WILD, light = DIM, texts = {
            [[Apple trees, and under them straw hives on stools, in rows, and every one alive. The noise is like a big
                soft bell. The bees are the only people in Hollinby who've gone out to work.]],
            [[A path goes between two hedges of rosemary, down to more hives. A black ribbon has been tied to one, a
                long time ago, for somebody else's funeral.]],
            [[The apples have come down and nobody has picked them up, and they've come up as apple trees. There's a
                smock on the grass with a ladder through it.]] } },
        ['4'] = { like = 'a', spawn = kit.lair(2300, 2301, 2) },
        A = { id = 'eldest_hive', name = 'The Eldest Hive', spawn = WILD, light = DIM, desc = [[This hive's as big as
            a dog kennel, and black with age, with a little tiled roof of its own. You're supposed to TELL THE BEES,
            when anything happens. A marriage, or a death. They take it very badly if they aren't told, and nobody's
            told them.]] },
        ['2'] = { name = 'A House in Hollinby', spawn = ABED, light = -100, texts = {
            [[The table's laid for breakfast. Four bowls, four spoons. There's a holly through the middle of it, and
                the cloth has been cut and hemmed to go round. They're upstairs. You can see their feet.]],
            [[One room, one bed, and an oak in the bed. It has the blankets pulled up. Shoes are set side by side on
                the mat, a big pair and a little pair, and the little pair has been warmed.]],
            [[A chandler's shop, with the candles hung up in bunches, and everything on the shelves has rooted: the
                brushes, the baskets, the clothes pegs. The bell over the door still works. Someone says they'll be
                with you in a moment.]],
            [[A fire's laid, not lit. There's a cradle by it with a root through the rocker, and it goes back and
                forth, back and forth. It's empty. She was sleeping in with them.]] } },
        I = { id = 'nags_head', name = 'The Nag\'s Head', spawn = ABED, light = DIM, desc = [[It's a low room, with a
            long bar, and there are mugs on it. The regulars are where they always were. One of them has his money
            out. Ivy has the tap, and lets it drip just often enough to keep the floor wet.]] },
        J = { id = 'inn_back', name = 'The Back Room', spawn = kit.lair(2300, 2300, 4), light = -100, desc = [[There
            was a card game. Four men sit at the table with their cards held close, and a sycamore's looking over all
            their shoulders. There's six silver in the pot. The one on the left's been cheating, and somebody, in
            twenty-two years, has begun to notice.]] },
        K = { id = 'the_bakery', name = 'The Bakery', spawn = ABED, light = DIM, desc = [[The baker was the only one
            up. He's at the trough in his apron, to the elbows in it, and it's been rising all this time. It's come
            out of the trough and down over the floor, and it has grass on it.]] },
        S = { id = 'the_school', name = 'The Schoolroom', spawn = kit.wild(2301, 2301, 1), light = DIM, desc = [[Nobody
            was here, that night. The benches are in rows and the slates are stacked, and there's a leaf on every
            seat, just one, laid flat. On the big slate, in chalk: WHAT I WILL DO WHEN THE SOLDIERS COME HOME.]] },
        H = { id = 'reeves_door', name = 'The Reeve\'s Porch', spawn = WARDENS, light = DIM, desc = [[It's the best
            house in Hollinby, with glass, and an oak door. The door's alive. A list has been nailed on it, house by
            house, in fives, and it's nearly right. When you come up the step a voice inside says, "Eighty-one?"]] },
        R = { id = 'reeves_hall', name = 'The Reeve\'s Hall', light = -100, spawn = kit.boss(sm.id.monster('reeve')), desc = [[A
            long room with a table down it and one great oak at the head, and what was the roof is leaves. Papers are
            stacked to the height of a man on both sides, all in the same hand. The windows look along the street, and
            he can see every door there is.]] },
        x = { name = 'A House in Hollinby', like = '2' },
        Q = { id = 'the_smithy', name = 'The Smithy', spawn = ABED, light = DIM, desc = [[The forge is cold, and it's
            the one roof in the village the wood hasn't come through. It has gone all round. There's a horseshoe over
            the door, a horseshoe on every beam, and a dog under the anvil that isn't wood at all. It's a very old
            dog, and only bones.]] },
        D = { id = 'tithe_barn', name = 'The Tithe Barn', spawn = kit.elite(sm.id.monster('west_wood_monsters:churchwarden'), { sm.id.monster('west_wood_monsters:hollin_hound'), sm.id.monster('west_wood_monsters:rooted_neighbour') }, 4), light = -100, desc = [[It's
            as big as a church, and full to the doors with corn, and it's all sprouted. It stands up green in the
            dark, twenty feet high. Something has made lanes in it. A flail's going, slow and steady, somewhere in the
            middle.]] },
    },
    links = { { 'hollinby_gate', rb.E, 'rides_0_8' }, { 'hollinby_11_0', rb.NE, 'pale_break_3' }, { 'hollinby_10_13', rb.S,
    'hollows_6_0' },
        { 'the_chancel', rb.D, 'the_crypt' }, { 'village_well', rb.D, 'well_foot' }, { 'tower_foot', rb.U, 'the_belfry' }, { 'the_mill', rb.U,
        'mill_loft' },
        { 'west_end', rb.NW, 'avenue_foot' } },
}

zone:area{
    id = 'hollinby_up', at = { -41, 4 }, z = 1,
    rows = {
        '  T',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        '',
        'L',
    },
    legend = {
        T = { id = 'the_belfry', name = 'The Belfry', spawn = kit.person(sm.id.monster('sexton_orme')), light = DIM, desc = [[One big
            bell hangs in an oak frame, and the oak has sprouted, and has the sexton in it. You're over the roofs up
            here. It's all green below, in the shape of a village. The bell's rope is within your reach. It has SEELY
            MADE ME round the lip, and MIND YOUR HEAD.]] },
        L = { id = 'mill_loft', name = 'The Mill Loft', flags = kit.SAFE, spawn = kit.person(sm.id.monster('jennet_pask')), desc = [[Flour's
            in the air, and a bed is made up between the sacks. She's papered the wall with sacks, too, and has drawn
            on them: a street, with people in it, all awake. There's a shutter on the side towards the lane, and it's
            bolted.]] },
    },
    links = { { 'the_belfry', rb.D, 'tower_foot' }, { 'mill_loft', rb.D, 'the_mill' } },
}
