-- The streets of Sallow (design/sub_zones.md, 6), under the roofs, for 24 to 27, and the strongroom under the moot hall. They're only streets while the
-- mere's out: tide.streets gives each the chimney that people come up by.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local roofs = sm.require('packs.sallow_mere.areas.e_roofs')
local rb = kit.rb

local DROWNED, ANY, EELS = kit.wild(3500, 3501, 1), kit.wild(3500, 3503, 1), kit.wild(3500, 3502, 2)

local streets = zone:area{
    id = 'streets', at = { 40, 8 }, z = -1,
    rows = {
        '                            B',
        '                            |',
        '                        a   a-2',
        '                        |   |',
        '    l-1-l-1         l-1-3-a-a-a-3',
        '    |     |         |       |    \\',
        '  1-l     l-1       l       2     1',
        '    |     |         |       |     |',
        '    l O   l-D     4-q-4-q   a-V   l-A',
        '    |/    |       |   |     |     |',
        '    l-1-l-l-l     4-J-q-q-l-3     1',
        '        |    \\   /|   |     |    /',
        '        l     l-l q   M     3   l',
        '        |     |   |         |   |',
        '        1   3-l   5         a   1',
        '        |     |   |         |   |',
        'g-h-5-h-h-5-E-h-h-h-5-h-5-h-5-h-h-h-5-Z',
        '    |         |     |       |   |',
        '    t-t-6     l     1-l-l   l   k-7',
        '       \\      |         |   |    \\',
        '        t-t-6-l         1   l     k',
        '        |     |         |   |    /',
        '        6-t   t-6-6-t-t-t-6-t-R-7',
    },
    legend = {
        B = { id = 'abbey_gate', name = 'The Abbey Gate', spawn = kit.lair(3500, 3503, 3), desc = [[The street ends at a gate, and past that the causeway goes up, out of the mud, towards the rock. The iron's bent outward. People pushed at it. There are four hundred
            pairs of shoes here, near enough, stuck in the silt, and every one's pointing the same way.]] },
        a = { name = 'Abbey Street', spawn = DROWNED, light = -30, detail_pct = 65, texts = {
            [[A broad street, climbing. The shops had awnings, and there are ribs of them left, with weed for cloth. A hand-cart stands in the middle of the road
                with a clock, a mattress and a birdcage roped on.]],
            [[All the doors along here are open. In every hall there's a lamp on the table by the door, and a coat gone from the hook. They'd got as far as that.]],
            [[A row of almshouses, each with a bench. The old people were brought out first and sat down in a line to wait for the carts. Their blankets are still
                here, folded.]],
            [[The candle-maker's window is full of saints. They've gone soft and run together, and look out at you with one long face.]],
            [[A lamp-post, with a ladder against it. He'd lit that side. He never got to the other. It's odd to see how neatly you can tell the
                minute.]] },
            details = { 'Water runs down the middle, very clear, as if it had only been raining.', 'A door shuts, up the hill.', 'Someone\'s counting children, in a whisper, and gets a different number.',
                'There\'s a trail of candle grease, going up.', 'You tread on a hymn book.', 'A window has a hand print on the inside of it, high up.' } },
        ['2'] = { like = 'a', name = 'The Almshouse Yard', spawn = kit.lair(3500, 3501, 3) },
        ['3'] = { like = 'a', name = 'A Crowd in Abbey Street', spawn = kit.lair(3500, 3503, 3) },
        l = { name = 'The Lanes', spawn = ANY, light = -60, detail_pct = 65, texts = {
            [[A lane no wider than your shoulders, between back walls. The gate of every yard has a name chalked on, and a number of people. HASP, 6. PYLE, 4. The tide hasn't
                shifted it.]],
            [[It's cobbled, and it goes down in the middle to a drain, and the drain's running. Over your head there are planks from roof to roof, and a strip of white
                sky.]],
            [[There's a pump, with a bucket under it, full. That's funny, if you think about it. Somebody's thought about it. HA HA, says a finger-mark in the
                green on the wall.]],
            [[Somebody's front parlour, and it hasn't got a front. The table's laid. A roast's on it that used to be a roast. Four chairs are pushed back, all to
                the same distance.]],
            [[A cat sat here, on this wall, in the sun, every day, till there was a dip in the coping. There's a small stone, with a fish on. No one's
                forgotten that, then.]],
            [[A chapel, with room in it for thirty. The hymn's still up on the board. It's the one about the harbour. All the hassocks have floated up and got caught in
                the rafters.]],
            [[A wall has a crack down it as wide as your hand, and through it goes a kitchen garden, a mill-wheel, a green field, like a drawer of things that
                got tipped out.]] },
            details = { 'The shutters over there have just been closed.', 'Something long goes down a grating.', 'It\'s wet to above your head, and drying from the top.', 'Someone calls a name. It isn\'t yours. You nearly answer.',
                'A chimney breathes out.', 'There\'s a child\'s hoop, and it\'s rolling.', 'Mussels have grown over the keyholes.', 'A knocker knocks.' } },
        ['1'] = { like = 'l', name = 'A Yard Full of People', spawn = kit.lair(3500, 3502, 3) },
        O = { id = 'the_school', name = 'The School', flags = kit.SAFE, spawn = kit.person(sm.id.monster('mistress_crane')), desc = [[Eighteen desks, in rows, and eighteen small coats on pegs, buttoned. It's dry in here, somehow, for as long as she's looking. The board says THURSDAY, and then a sum, and then a drawing of
            a cart, with everybody in it, waving. A stair goes up at the back.]] },
        D = { id = 'hasps_bakery', name = 'Hasp\'s Bakery', spawn = kit.lair(3500, 3501, 2), desc = [[The shutters are down, and the ovens are open. She'd baked for four hundred. The racks go up to the ceiling, and on every one is a row of loaves, turned to stone, and perfectly
            good loaves they were. There's a pencil and a list. Every name on it has a tick.]] },
        V = { id = 'the_blue_door', name = 'The House with the Blue Door', spawn = kit.wild(3501, 3501, 1), desc = [[One room down and one up, with a door that somebody painted in a hurry, for a surprise, on the wrong day. It's still got a drip in it. There's a cradle by the stove, new, never slept in, and a ribbon's
            tied on the hood. A chair's on the table, under the skylight, and the skylight's broken, outwards.]] },
        A = { id = 'munts_garden', name = 'Alderman Munt\'s Garden', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:drowned_alderman'), { sm.id.monster('sallow_mere_monsters:drowned_townsman'), sm.id.monster('sallow_mere_monsters:drowned_watchman') }, 3), desc = [[Box hedges, a sundial, and a good carriage with the horses in it. It's loaded with trunks. It was going to go at eleven. It says so on the
            label: M. MUNT, HIGHCROWN, NOT WANTED ON THE CAUSEWAY. The wheels are up to the axles, in what had been roses.]] },
        q = { name = 'The Moot Square', spawn = kit.wild(3500, 3503, 2), light = -20, detail_pct = 60, texts = {
            [[It's the biggest open place in Sallow, and people have stood in it. They're standing in it now, till you look at them properly. Then it's bollards, and a pump, and
                stalls.]],
            [[Market stalls, in lines, with their canvas gone. There's a pair of scales, dead level, with a stone in one pan and nothing at all in the other.]],
            [[Up there is the moot hall clock. It's a white face, as big as a cartwheel, and both the hands are together, straight up. There's an eel looking out where
                you'd wind it.]],
            [[The notice-board's got a sheet of lead on it, nailed. BY ORDER, it begins, ALL PERSONS TO BE, and there he put down his chisel. The nails are only knocked
                halfway in.]] },
            details = { 'A bell, somewhere very near. All\'s well, somebody says.', 'You can hear feet. They keep step with you.', 'There are sixty stands painted on the ground, for sixty carts.', 'The pump handle moves up.' } },
        ['4'] = { like = 'q', name = 'The Watch-House Steps', spawn = kit.lair(3503, 3503, 2) },
        J = { id = 'the_bellmans_round', name = 'Under the Clock', spawn = kit.boss(sm.id.monster('the_bellman')), light = 0, desc = [[In front of the moot hall there's a round stone, for crying the news from, with two footprints worn in it. The stone's been walked round, and round, and round, till there's
            a trench. Lanterns full of water hang on all four sides. The clock looks down at it, and says what it says.]] },
        M = { id = 'moot_door', name = 'The Moot Hall', spawn = kit.wild(3503, 3503, 2), light = -60, desc = [[Pillars, a gallery, and a ceiling with the king on it, coming to open a bridge. The benches have all been stacked against the main doors. It was on the inside, so it's nobody's business but theirs. There's an
            iron door in the floor behind the mayor's chair, and it's locked.]] },
        g = { name = 'The Foot of Ferry Hill', spawn = kit.wild(3502, 3502, 1), desc = [[The road comes down between the gateposts, and it's the High Street. Silt has come down with it and lies in a fan. Lots of people have walked through it, in, and there's a sign swinging, with no wind: THE THREE EELS,
            GOOD BEDS, DRY.]] },
        h = { name = 'The High Street', spawn = EELS, light = -30, detail_pct = 65, texts = {
            [[Two rows of shops look at each other over running water. Everything in the windows has a price on. Weed grows out of the hats at the milliner's, and they're the better
                for it.]],
            [[The street's silted up to the sills, with a path trodden down the middle. It's fresh. A lot of people come this way at low water, and they've stopped, every
                few yards, to try a door.]],
            [[Here's a draper's, with the bolts of cloth all pulled out and streaming, red and blue and yellow, the whole length of the pavement, like something for a
                king.]],
            [[A bank, with pillars, and its door blown in. It was the first place that anyone looked. They'd left a card: GONE TO HIGHCROWN.]],
            [[A brown, cold, clean smell. All the lamps have a waterline halfway up the glass. In a few there's still oil on top, and on top of the oil, there's a flame, about as
                big as a grain of corn.]],
            [[A toymaker's. A row of soldiers in the window, at the salute, with little beards of weed. One's fallen over. You'd like to stand it up.]],
            [[There's a boat, in the middle of the street, on her keel. TWO FRIENDS. She'll have come down through the roof of the water like a leaf, one night, and nobody here so much as
                looked up.]] },
            details = { 'A grating lifts, a bit, and goes down.', 'They\'ve left their teeth on a sill.', 'It\'s cold about the ankles.', 'The gutter\'s running uphill.', 'There\'s a face at that window. It draws the curtain.',
                'It would be easy to forget what time it is.', 'A sign says NO HAWKERS.', 'One street over, someone\'s crying the hour.' } },
        ['5'] = { like = 'h', name = 'The High Street, by a Grating', spawn = kit.lair(3500, 3502, 3) },
        E = { id = 'the_three_eels', name = 'The Three Eels', spawn = kit.lair(3500, 3500, 3), light = -30, desc = [[Forty feet of bar, in one piece, with a brass rail. Somebody's polished it. The pots are out, and there's something in them, and it isn't water. A slate has the score of a game of skittles that they
            never finished. A wide stair goes up at the end, with a line of wet on every step but the last three.]] },
        Z = { id = 'east_gate', name = 'The East Gate', spawn = kit.wild(3502, 3503, 2), desc = [[It's shut. It's got a bar across it, and a padlock, and orders, in a frame: NOT TO BE OPENED TILL THE BELL. A bit further along the wall has fallen down, and you just walk through. Beyond it's a
            road between two ditches, going up to a bank.]] },
        t = { name = 'Tanner\'s Row', spawn = ANY, light = -60, detail_pct = 65, texts = {
            [[The pits are still full, twelve in a line, brown and shiny. They've got skins in them. Some would be cows. It's better to walk on the boards, and to look at the
                other side.]],
            [[Low houses, back to back, with the washing out. It's Thursday's wash. It's all been wrung, and hung up by the corners, and somebody's taken in just the baby's
                things.]],
            [[Here's a rope-walk, open at both ends, a hundred yards of it. They've left a cable half laid. It twists a turn when you go past, and then a turn
                back.]],
            [[The smell's gone. It took twenty-two years and a river. The old women who used to sit here wouldn't have known the place. One of them's sitting there, not knowing
                it.]],
            [[A forge, with a horse at the door, tied by a good knot. The smith had three shoes on her. You'd think that it would have been the fourth that was
                unlucky.]] },
            details = { 'Someone\'s beating a carpet, slowly.', 'There\'s a ladder down there, painted white.', 'A yard door bangs, and is held.', 'It smells of oak bark, and pennies.',
                'Wet feet have gone up that wall.', 'A hand comes up out of a pit, and feels about for the edge.' } },
        ['6'] = { like = 't', name = 'A Tan-Yard', spawn = kit.lair(3500, 3502, 3) },
        R = { id = 'tanners_shop', name = 'The Tanner\'s Shop', spawn = kit.wild(3500, 3501, 1), light = -30, desc = [[A counter, a last, and boots all round the walls, from very small to enormous, each with a ticket. TO CALL THURSDAY. There's a ladder by the wall, up through a hatch, with its rungs painted white. Down one side of it
            goes a long scratch, like something that was being dragged up, and was let go.]] },
        k = { name = 'The Old Quay', spawn = kit.wild(3502, 3503, 1), light = -30, texts = {
            [[There used to be a harbour here, inside the walls, for the eel boats. They're all at their moorings, in a row, on the bottom, with their sails furled.]],
            [[Barrels, lobster pots, and a crane with a bell-shaped thing hanging from the hook, wrapped up in sacks. TO BE CALLED FOR. It's a diving bell. They were so nearly
                all right.]],
            [[There's a slip, with green steps. The customs house at the top of it has a lamp in the porch, and a ledger, and a wet thumb mark on today's
                date.]] } },
        ['7'] = { like = 'k', name = 'Among the Eel Boats', spawn = kit.lair(3502, 3502, 2) },
    },
    links = { { 'streets_0_8', rb.U, 'west_gate' }, { 'the_school', rb.U, 'school_loft' }, { 'the_three_eels', rb.U, 'eels_attic' },
        { 'tanners_shop', rb.U, 'tanners_loft' }, { 'abbey_gate', rb.U, 'causeway_foot' }, { 'east_gate', rb.E, 'race_road_0_0' }, { 'moot_door', rb.D, 'moot_stair' } },
}

local under = zone:area{
    id = 'moot', at = { 50, 3 }, z = -2,
    rows = { 'm-v', '| |', 'v-s', '|', 'P' },
    legend = {
        s = { id = 'moot_stair', name = 'Under the Moot Hall', spawn = kit.wild(3503, 3503, 1), light = -80, desc = [[Forty steps down, and it's dry. Whoever built this knew about rivers. There's a rack for lanterns, and a brush, for boots. Someone's come down here with
            wet feet, a long while ago, and gone in, and there aren't any prints that come out.]] },
        v = { name = 'The Vaults', spawn = kit.lair(3500, 3503, 2), light = -80, texts = {
            [[Shelves of boxes. DRAINS. FERRY. FERRY, COMPLAINTS. PIGS. It's the whole of a town, on shelves, and any of it would be somebody's great secret, and none of it's worth a
                penny now.]],
            [[A chest stands here with its lid up. It's big enough to have held twelve hundred crowns, and the shape of them's still there, in the lining. There's a crown on the lid. There's one on the
                floor, as well, that rolled.]] } },
        m = { id = 'moot_cells', name = 'The Lock-Up', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:drowned_alderman'), { sm.id.monster('sallow_mere_monsters:drowned_watchman') }, 2), light = -80, desc = [[Two cells, for drunks. A bed in each, with a clean blanket. Alderman Hathersage has got into the left-hand one and shut the door after him, and he'd the only key. He's got a good solid door between
            him and everybody. He's looking at you through it, and then the lock clicks.]] },
        P = { id = 'the_strongroom', name = 'The Strongroom', flags = kit.SAFE, desc = [[A small stone room, with a desk and a high stool, and Clerk Pyle on the stool. He's been here since it got in under the door. You can see the ink through him. He's got one finger on the last line of a big sealskin book, holding his
            place, and he's looking up at the ceiling, to where the bell would be.]] },
    },
    links = { { 'moot_stair', rb.U, 'moot_door' } },
}

local race = zone:area{
    id = 'race_road', at = { 60, 0 }, z = -1,
    rows = { 'd-d-e-u' },
    legend = {
        d = { name = 'The Race Road', spawn = kit.wild(3502, 3503, 2), texts = {
            [[The road goes along between two ditches, up to its ankles. It's the way that Wat went home to his dinner. There's a good beaver hat on a post, and somebody has rowed out here, more than once, to brush
                it.]],
            [[The noise begins here. You don't hear it so much as walk on it: a thud, and a drag, and a thud. All the little pools have rings in them, and all the rings
                are going the same way.]] } },
        e = { id = 'race_eels', name = 'A Bend in the Race Road', spawn = kit.lair(3502, 3502, 3), desc = [[The ditch has been scoured out into a hole here, and it's twenty feet deep, green, and lined with bones as neat as a nest. Something's come out of it often enough to polish the
            stones. There's a wheelbarrow.]] },
        u = { id = 'race_foot', name = 'Below the Bank', spawn = kit.wild(3502, 3503, 1), desc = [[A great green bank goes up in front of you like the side of a ship, with a stair cut in it. Three iron mouths are at the bottom, each as big as a house door, and water comes out of
            the middle one in one smooth brown piece.]] },
    },
    links = { { 'race_road_0_0', rb.W, 'east_gate' }, { 'race_foot', rb.U, 'sluice_bank' } },
}

-- the iron door in the moot hall's floor
sm.exit.on('before_pass', { map = zone.map, room = zone:room('moot_door'), dir = 'down' }, function(_, who)
    if who.number then return end
    for _, i in ipairs(who:carries()) do if i == sm.id.item('moot_key') then return end end
    return 'It\'s iron, and it\'s locked. There\'s a keyhole as long as your thumb, with a rust mark round it the shape of a belt buckle.'
end)

local all = {}
for _, a in ipairs{ streets, under, race } do for _, id in ipairs(a.ids) do all[#all + 1] = id end end
tide.streets(all, roofs.chimneys)

return { all = all }
