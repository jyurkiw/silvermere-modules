-- The hollows (design/sub_zones.md, 4): sunken lanes, the silk wood, Tib Reel's cottage, which is safe, and the web under the ground where
-- the Thrum sits, for 17 to 19.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local rb = kit.rb

local WILD, SPUN = kit.wild(2200, 2202, 1), kit.wild(2200, 2202, 2)
local SPINNERS, CAUGHT = kit.lair(2200, 2200, 2), kit.lair(2201, 2202, 2)
local WEAVER = kit.elite(sm.id.monster('west_wood_monsters:thrums_daughter'), { sm.id.monster('west_wood_monsters:hollow_spinner'), sm.id.monster('west_wood_monsters:silk_bound') }, 2)
local DIM, DARK = -100, -200

zone:area{
    id = 'hollows', at = { -44, -8 }, z = 0,
    rows = {
        '            o               o',
        '            |              /',
        '            o-4-o-E     o-5           o-A',
        '            |     |     |            /',
        '  2-s       o     o-o   C         4-o',
        ' /   \\      |    /   \\ /         /',
        's     s-2   s-2-s     4-o-o     o',
        '|    /   \\ /     \\   /  |  \\   /',
        '2   1   s-B       o-5   s   o-o',
        ' \\  |  /         /  |  /',
        '  M s-2   1-s-o-o   1 1',
        '   / \\   /   \\     / /',
        '  3   s-s     1-F-s-s',
        ' /    | |',
        's     1 G',
        '|    /  |',
        'D-s-3   T',
    },
    legend = {
        A = { id = 'hollow_lip', name = 'The Lip of the Hollows', spawn = WILD, light = DIM, desc = [[The ride tips
            over the edge here and goes down. It's a lane, worn into the ground by a thousand years of carts, until
            the banks are twice your height. The air coming up out of it is cool, and has no smell at all.]] },
        o = { name = 'The Hollow Way', spawn = WILD, light = DIM, detail_pct = 60, texts = {
            [[The lane runs deep between its banks, roofed over with hazel. Roots hang down the sides like ropes in a
                belfry. A good many of them are ropes, and they're grey.]],
            [[It's green dusk down here in the middle of the day. Hart's-tongue fern licks out of the banks. There's a
                cart ahead, all bundled up in something, like furniture in a shut house.]],
            [[The banks have fallen in and left a gap, and somebody's darned it. The stitches are as long as your arm,
                and very even.]],
            [[A thread's been stretched across the lane at the height of your ankle, another at the knee, another at
                the throat. Past those they're too fine to see. You can feel them go.]],
            [[There's a horse trough in the bank, fed by a spring. The surface has a skin of silk on it, and a robin
                has been walking about on that, for quite some time, and can't now.]],
            [[The lane splits round a big stone, and joins up. The stone's worn hollow on one side by hands. People
                used to touch it for luck, on the way to market. It's been wrapped.]] },
            details = { 'You can hear the hum in your teeth.', 'Something the size of a cat goes up the bank, all legs.',
            'Dry leaves hang in the air, spinning.', 'A hand sticks out of the bank. It\'s a glove.',
                'It\'s very tidy.', 'When you look back, one of the threads you broke has been mended.' } },
        C = { id = 'toll_stone', name = 'The Bundled Cart', spawn = WILD, light = DIM, desc = [[A carrier's cart
            stands in the lane with the horse still in the shafts, and it's all been done up, cart and horse and
            carrier, like a parcel. It's beautiful work. There's a label tied on the front, and the label's real, and
            says HOLLINBY, TUESDAY.]] },
        E = { id = 'lantern_tree', name = 'The Lantern Tree', spawn = SPUN, light = 0, desc = [[Lights hang in this
            tree, dozens, a soft grey-white, swinging a little. They're cocoons. There's something alive in each, and
            it's what's inside that glows. Moths as big as plates go round and round it, and now and then one of them
            settles.]] },
        s = { name = 'The Silk Wood', spawn = SPUN, light = DIM, detail_pct = 60, texts = {
            [[Every tree in here has been wound from the root to the lowest bough, tight and smooth, like a bandaged
                leg. The leaves went years ago. There are other leaves, stitched on.]],
            [[The silk hangs from branch to branch in sheets, one behind the other, grey, and the light comes through
                it as it comes through a shut eyelid. Things have gone through it. The holes are all about your size.]],
            [[You're walking on it now. It gives, and it comes back up. Down underneath, some way below your boots,
                there's a dark that hasn't got a floor.]],
            [[Skeins have been hung here to dry, sorted by thickness, along a rope. A few of the thick ones are
                plaited. You find that you're looking for the mistakes, and there aren't any.]],
            [[A stag stands with one foot raised, and he's grey silk, every hair of him. He sounds hollow if you
                knock. There's a neat seam underneath.]],
            [[There's a clearing with a ring of toadstools in it, and each has a cover on, drawn in round the stalk,
                like a jar of jam.]],
            [[Dew has settled on the webs, and for a moment you see them all at once, right up to the sky, thousands,
                every one of them running the same way. They're all going west, and down.]] },
            details = { 'A thread has stuck to your sleeve, and is paying out behind you.',
            'Something drops a yard, and stops, and goes back up.', 'It hums. You can feel it through your boots.',
                'There\'s a face in the silk, and then you move, and there isn\'t.',
                'A moth is beating on the inside of one of the bundles.', 'Your voice doesn\'t carry at all.',
                'Small bones have been swept into a corner.' } },
        F = { id = 'hung_orchard', name = 'The Hung Orchard', spawn = CAUGHT, light = DIM, desc = [[Apple trees, in
            rows, and from every bough something long hangs down, turning. They've been here for different lengths of
            time. The smallest are along the front, where the light is best. One of them's wearing spurs.]] },
        M = { id = 'moth_glade', name = 'The Moth Glade', spawn = kit.lair(2202, 2202, 3), light = DIM, desc = [[The
            ground's ash-grey and as soft as flour, and it goes up in puffs. Moths have come here to die. They've been
            coming for years. In the middle a lantern's burning in a dead man's hand, and nobody can have filled it.]] },
        B = { id = 'thread_bridge', name = 'The Thread Bridge', spawn = SPUN, light = DIM, desc = [[The lane's fallen
            in, and there's a gulf across it, and a bridge over that, of cords, with a handrail. It's been made by
            something that has never needed one, for something that does.]] },
        ['1'] = { like = 's', spawn = SPINNERS },
        ['4'] = { like = 'o', spawn = kit.lair(2200, 2200, 2) },
        ['2'] = { like = 's', spawn = CAUGHT },
        ['5'] = { like = 'o', spawn = kit.lair(2201, 2202, 2) },
        ['3'] = { like = 's', name = 'A Weaver\'s Floor', spawn = WEAVER },
        G = { id = 'reels_garden', name = 'Tib Reel\'s Garden', light = 0, flags = kit.SAFE, desc = [[Cabbages, in a
            row, with a net over them. It's an exceptionally fine net. A path of broken plates goes down to a cottage
            door. All the webs stop at the hedge, as if they'd been asked to.]] },
        T = { id = 'reels_cottage', name = 'Tib Reel\'s Cottage', light = 0, flags = kit.SAFE, spawn = kit.person(sm.id.monster('tib_reel')), desc = [[A
            loom fills the room from wall to wall, and there's a bed under it. The cloth on it is plain and grey. The
            warp threads go up over the beam, and along the ceiling, and out through a hole in the wall, and they're
            pulled quite tight from the other end.]] },
        D = { id = 'the_drop', name = 'The Drop', spawn = SPUN, light = DIM, desc = [[Every thread in the wood runs in
            here and goes over the edge. It's a pit, with silk down the sides in folds like a curtain. The hum's so
            loud that you can see it, in the dew. There's a way to climb. It's soft, and it's sticky, and it has been
            left.]] },
    },
    links = { { 'hollow_lip', rb.N, 'rides_10_16' }, { 'hollows_14_0', rb.NE, 'sows_wallow' }, { 'hollows_6_0', rb.N,
    'hollinby_10_13' }, { 'the_drop', rb.D, 'web_top' } },
}

zone:area{
    id = 'web', at = { -50, -13 }, z = -1,
    rows = {
        'u',
        '|',
        'u',
        '|',
        'C     1-u',
        ' \\   /  |\\',
        '  u-u   L u-A',
        '    |   |  /',
        '    2   B 1',
        '     \\  |/',
        '      u-1',
    },
    legend = {
        A = { id = 'web_top', name = 'The Throat', spawn = kit.wild(2200, 2200, 1), light = DARK, desc = [[You're
            standing in the neck of something like a funnel, grey all round, with a disc of daylight above no bigger
            than a shilling. The floor's a slope. There's a rope along it, at a good height for a hand, and it's
            quivering.]] },
        u = { name = 'The Web', spawn = kit.wild(2200, 2201, 2), light = DARK, detail_pct = 50, texts = {
            [[A tunnel of silk, round as a drain, and just high enough. The walls move in and out. It isn't breathing,
                it's only draughty, and you'd rather it were some other word.]],
            [[The silk's thick here, and old, and yellow. Shapes have been worked into it, one above the other: a
                woman with a pail, a boy, a horse. You know the boots on that one. There's a pair just like it at the
                Weighing Place.]],
            [[Threads cross the tunnel from wall to wall, in hundreds, each with a little bell of dew on it. They all
                ring when you go through. The note's quite pretty. It goes a long way.]],
            [[There's a floor here of old cloth: flags, sheets, a green coat with brass buttons, trodden flat, layer
                on layer. Somebody's been running short.]] },
            details = { 'Something runs along the other side of the wall, keeping up.',
            'The hum changes, as if it had heard you.', 'It\'s warm.',
            'You put your hand on the wall, and it takes some getting back.' } },
        ['1'] = { like = 'u', spawn = kit.lair(2200, 2201, 2) },
        ['2'] = { like = 'u', name = 'A Weaver\'s Cell', spawn = WEAVER },
        C = { id = 'the_larder', name = 'The Larder', spawn = kit.lair(2201, 2201, 3), light = DARK, desc = [[They've
            been stood along the walls in order, oldest at the back. The nearest are in blue army coats, twenty or so,
            wound to the chin, with their eyes shut. Somebody's been brushing the dust off their faces. The draught's
            from the north, and it smells of cellars.]] },
        L = { id = 'before_the_loom', name = 'Before the Loom', spawn = kit.wild(2200, 2201, 2), light = DARK, desc = [[The
            tunnel opens on a hall. You can't see across it, for the threads: they come in from everywhere, up, down
            and sideways, and draw together to one place in the middle, a little way south. The hum stops while
            something thinks about you.]] },
        B = { id = 'the_loom', name = 'The Loom', spawn = kit.boss(sm.id.monster('thrum')), light = DARK, desc = [[It's a web
            like a wheel, sixty feet from side to side, and hung on it, finished but for one corner, is a cloth. It's
            got the whole wood in it. There's the camp, with its smoke, and the seven rides, and a tree in the middle
            with a face. The pattern's still moving.]] },
    },
    links = { { 'web_top', rb.U, 'the_drop' }, { 'web_0_0', rb.N, 'silk_door' } },
}
