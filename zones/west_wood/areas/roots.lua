-- The drowned roots (design/sub_zones.md, 6): under the village and the ring, where the wood's paid for: root tunnels, the foxfire halls,
-- the old road that went down, wet caves, and the Bootlace King eating the tree from below; for 18 to 20.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local rb = kit.rb

local TUNNEL, HALL, ROAD, WET = kit.wild(2400, 2401, 1), kit.wild(2400, 2401, 2), kit.wild(2403, 2403, 1), kit.wild(2402, 2402, 1)
local DARK, GLOW = -200, -50
local ELDER = kit.elite(sm.id.monster('west_wood_monsters:cap_elder'), { sm.id.monster('west_wood_monsters:cap_man'), sm.id.monster('west_wood_monsters:bootlace') }, 2)

zone:area{
    id = 'roots', at = { -55, 5 }, z = -1,
    rows = {
        '                            C',
        '                            |',
        '          f-1       t-t     5',
        '         /  |\\     /   \\   /',
        '        f   f f-t-5     t-t',
        '        |   |   |         |',
        '    t-t-1   1   t         t',
        '   /     \\  |  /          |',
        '  5       f-G-f           W',
        '  |                       |',
        '  t                   d-2-d-L-2-d-F',
        '   \\                 /|',
        '    t         d-d-2-d c',
        '    |        /        |',
        '    6 3-d-2-d         c',
        '    |/               /|',
        '    b             4-c 4',
        '    |            /    |',
        '    3           c     c',
        '   / \\          |     |',
        'K-B   b         P     c',
        '|     |          \\   /',
        'U     3           4-c',
        '     /           /',
        '  b-6           c',
        '                |',
        '              c-c',
        '             /',
        '            4',
        '           /',
        '          c',
        '          |',
        '          c',
        '          |',
        '          E',
    },
    legend = {
        C = { id = 'the_crypt', name = 'The Crypt', spawn = kit.wild(2400, 2400, 1), light = DARK, desc = [[Stone
            shelves, and Hollinby's better families on them, in lead. A root has come in at the top corner and gone
            all along the shelves, and into each, and out. It wasn't unkind. It's tucked the lids back on.]] },
        W = { id = 'well_foot', name = 'The Foot of the Well', spawn = TUNNEL, light = -100, desc = [[You're standing
            in a brick shaft with a coin of green light a long way up. Buckets are down here, seven, and a boot. The
            water's gone. It didn't dry up. Something has made a hole in the side and drunk it.]] },
        t = { name = 'A Root Tunnel', spawn = TUNNEL, light = DARK, detail_pct = 60, texts = {
            [[Roots have made this, going the same way for a long time and taking the earth with them. The walls are
                all bark. It's round, and it's warm, and there's a slow thud in it that you feel in your knees.]],
            [[The tunnel goes between two roots as big as barrels. They've grown together overhead, and there's a face
                in the join, but there's a face in everything if you've got a lamp.]],
            [[Water drips from ten thousand white hairs along the roof. Each has a drop on the end, and they fall all
                at once. Then it's quiet, and they start to fill.]],
            [[This was somebody's cellar. There's a barrel, a rack, and a string of onions, and one wall of it has
                been gently taken away.]],
            [[The roots on the left are red inside where they've been cut, and wet. The ones on the right are grey,
                and crumble. There's a black cord going from one to the other.]] },
            details = { 'The thud misses, and catches up.', 'It smells of cellars and honey.',
            'A mole goes by, fast, in the direction you\'ve come from.',
            'There\'s a soldier\'s button in the mud, blue thread and all.',
            'Something\'s moving in the wall. It\'s in no hurry.' } },
        ['5'] = { like = 't', spawn = kit.lair(2400, 2401, 2) },
        f = { name = 'A Foxfire Hall', spawn = HALL, light = GLOW, detail_pct = 60, texts = {
            [[It's light in here, a drowned blue-green light, and it comes off the walls. Shelves of fungus go up out
                of sight, all lit, with the edges dripping. It's the finest thing you've seen in the wood. It's also
                the wood being eaten.]],
            [[Pale stalks stand in rows, higher than your head, with caps on that touch each other. You go down the
                aisle between them. They turn, a little, after you've gone by.]],
            [[The floor's soft, and gives, and puffs out something like smoke at every step, and that glows too. You
                can see where you've been. So could anybody.]],
            [[A dead root crosses the hall like a fallen tower, lit from the inside. You could put your fist through
                it. Somebody has: there's a row of holes, each a bit further along, to see how far it goes.]] },
            details = { 'One of the caps is wearing a hat.', 'The light goes round the hall in a slow wave.',
            'Nothing in here has a shadow.', 'They all lean one way. It\'s west.',
            'It smells sweet, and then it doesn\'t.' } },
        ['1'] = { like = 'f', spawn = kit.lair(2400, 2401, 2) },
        G = { id = 'congregation', name = 'The Congregation', spawn = ELDER, light = GLOW, desc = [[The hall widens
            into a sort of a church. Cap-men stand in it, in ranks, forty or fifty, all leaning together towards the
            southwest, and swaying. Most are only fungus. You'd need to touch each of them to find out which.]] },
        d = { name = 'The Drowned Road', spawn = ROAD, light = DARK, detail_pct = 60, texts = {
            [[The king's road went down when the wood came up, a whole mile of it, whole. There's the paving, there's
                the ditch, there's a milestone. Overhead, where the sky was, it's roots.]],
            [[A wagon stands on the road to its axles in black water. The oxen are bones in the yokes. A lantern on
                the tailboard has a candle in it, new, and somebody's trimmed the wick.]],
            [[Water covers the road from side to side, a foot deep, clear as air. The wheel ruts have fish in them,
                white ones, following each other along.]],
            [[There are packs all along the verge here, in a row, set down neatly by men who'd been told to fall out
                for ten minutes. They're army packs, and blue. There's one for every man of a platoon.]] },
            details = { 'Someone\'s whistling to a team, a long way along.', 'A hat floats past.',
            'You hear feet, and count them, and they\'re not yours.', 'The water\'s very cold.',
            'A hand comes up out of the ditch, feels about, and finds its stick.' } },
        ['2'] = { like = 'd', spawn = kit.lair(2403, 2403, 2) },
        F = { id = 'where_it_went', name = 'Where It Went Down', spawn = kit.lair(2403, 2403, 2), light = DARK, desc = [[The
            road comes down out of solid earth here at the slope of a roof. Hoof marks go all down it, sliding.
            Whoever was driving kept them on the road, right to the bottom, and that's as good a piece of driving as
            anybody will ever do.]] },
        L = { id = 'the_last_coach', name = 'The Last Coach', spawn = ROAD, light = DARK, desc = [[A black coach lies
            on its side in the water, with a crown on the door. It's empty. The door's been cut out from inside, with
            a penknife, and it must have taken days. On the seat is scratched: CAME BY THE WEST ROAD. HE'D FORGOTTEN
            TO TELL US.]] },
        c = { name = 'A Wet Cave', spawn = WET, light = DARK, detail_pct = 50, texts = {
            [[The rock's as smooth as a throat, and wet, and the way goes down it in steps the water made. There's a
                pool at each. Something turns over in this one.]],
            [[A low cave, with the roof at your shoulders and water to the knee. The roots come through the roof and
                stop just above it. They've all been bitten off level.]],
            [[White stone has run down the walls like candle grease. In one place it's gone over a man, sitting, with
                his chin on his hand. He might have been carved. There's a tin mug by him.]],
            [[The stream goes under a shelf here and comes out from under another. There's a dry ledge between, and a
                neat pile of fish heads.]] },
            details = { 'Drip.', 'A white shape goes over your foot, for a long time.',
            'You can hear the hum, faintly, from the south.',
            'Your light finds a ring of small round marks on the rock, like cups.' } },
        ['4'] = { like = 'c', spawn = kit.lair(2402, 2402, 2) },
        E = { id = 'silk_door', name = 'The Silk Door', spawn = WET, light = DARK, desc = [[Grey silk closes the cave
            to the south, from wall to wall, with a slit down the middle. It's hung with small bells of dew. On this
            side somebody has cut a mark in the rock, an arrow, and under it: NOT THAT WAY.]] },
        P = { id = 'the_sinkhole', name = 'The Sinkhole', spawn = kit.lair(2402, 2402, 2), light = DARK, desc = [[All
            the water comes here in the end. It goes round once, politely, and down a hole. There's a rope tied off to
            a spike, in the army way, with a proper knot. It's rotten. The rock beside it has good holds, though.]] },
        b = { name = 'A Bootlace Passage', spawn = kit.wild(2400, 2401, 2), light = DARK, texts = {
            [[Black cords cover the walls here, flat, thick, side by side like plaiting. They've left no bark at all.
                You put a hand out, and they make room for it.]],
            [[This was a root, and you're inside it. It's hollow, and as white as bone, and wet, and it comes away in
                strings. The cords go on ahead of you, into the good wood.]],
            [[The cords all run the same way, southwest, and they're all thicker at that end. Now and then a swelling
                goes along one, slowly, like a mouse down a snake.]] } },
        ['3'] = { like = 'b', spawn = kit.lair(2400, 2401, 2) },
        ['6'] = { like = 'b', spawn = ELDER },
        B = { id = 'kings_door', name = 'Before the King', spawn = kit.wild(2400, 2400, 1), light = DARK, desc = [[A
            royal soldier's sitting against the wall, dead a good while. There's a wet rag tied over his nose and
            mouth. It wasn't enough. He's scratched something on the floor with a buckle, and it's got worse as it
            goes along: WHEN IT SHAKES HOLD YOUR BREATH.]] },
        K = { id = 'kings_hall', name = 'The Honey Hall', light = GLOW, spawn = kit.boss(sm.id.monster('bootlace_king')), desc = [[Honey-coloured
            light, and a hall like the inside of a hive. The dust hangs so thick in it that it has layers. Tier over
            tier the caps go up. Behind, going up through the roof, is the biggest root in the wood, and it's been
            eaten through to a post.]] },
        U = { id = 'the_taproot', name = 'The Taproot', spawn = kit.wild(2400, 2400, 1), light = DARK, desc = [[You're
            at the bottom of something. It goes up like a tower, twisted, with steps between the twists that nobody
            made on purpose. The bark's warm. The thud's here, slow, and between one and the next you've time to think
            that it has stopped.]] },
    },
    links = { { 'the_crypt', rb.U, 'the_chancel' }, { 'well_foot', rb.U, 'village_well' }, { 'silk_door', rb.S,
    'web_0_0' }, { 'the_sinkhole', rb.D, 'sump_4_0' }, { 'the_taproot', rb.U, 'taproot_top' } },
}

zone:area{
    id = 'sump', at = { -51, -5 }, z = -2,
    rows = {
        '    1-z-z',
        '   /',
        'D-z',
    },
    legend = {
        z = { name = 'The Sump', spawn = kit.wild(2402, 2403, 2), light = DARK, texts = {
            [[It's black water to your chest, and a roof a foot above it. Hats have collected here. They go round and
                round in the scum, dozens of them, and every so often two will touch brims.]],
            [[A long low cave, half full. The current has sorted what came down: boots on this side, buckles there,
                and past that the long bones, all pointing downstream.]],
            [[There's a beach here, black sand, and drag marks on it. A dozen men got out of the water at this place,
                and sat in a circle. They're still in it.]] } },
        ['1'] = { like = 'z', spawn = kit.elite(sm.id.monster('west_wood_monsters:cap_elder'), { sm.id.monster('west_wood_monsters:drowned_drover'), sm.id.monster('west_wood_monsters:blind_lamprey') }, 2) },
        D = { id = 'the_dry_end', name = 'The Dry End', spawn = kit.lair(2403, 2403, 4), light = DARK, desc = [[The
            cave ends in a dry shelf, with a wall across it made of saddles. A courier's horse lies behind it. So does
            the courier, with his back to the rock, and one arm through the strap of a bag that isn't there. He's put
            his hat over his face.]], commands = kit.reads{ courier = { room = '%s lifts the courier\'s hat, and puts it back.', you = 'He was about nineteen. The strap\'s been cut from in front. One of the drowned drovers will have wanted something to carry.' } } },
    },
    links = { { 'sump_4_0', rb.U, 'the_sinkhole' } },
}
