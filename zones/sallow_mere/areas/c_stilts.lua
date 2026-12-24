-- The Stilts (design/sub_zones.md, 3): the eel fishers' village, safe in the middle, and the waters round and under it, for 21 to 24.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local people = sm.require('packs.sallow_mere.monsters.people')
local kinds = sm.require('packs.sallow_mere.monsters.west')
local shops = sm.require('packs.sallow_mere.items.shops')
local reeds = sm.require('packs.sallow_mere.areas.b_reeds')
local rb = kit.rb

local WATER = kit.wild(3200, 3202, 1)
local TRAP = [[A post stands up out of the water here with a red rag on it, and a wet line goes down from the rag. ]]

zone:area{
    id = 'stilts', at = { 25, 12 }, z = 0,
    rows = {
        '                1-2',
        '               /   \\',
        '          2-2-w     w',
        '         /  |       |',
        '        U   w   w-2-w',
        '        |   |  /     \\',
        '    w-2-w   2-w   V   Y',
        '   /     \\  |     |  /',
        '  W       2-w     w-2',
        '  |       |      /',
        '  b-b   h-b-H   2',
        '  |  \\    |     |',
        '  k   b-b-O-b-b-N',
        '  |  /    |   |',
        '  b-b     P   g',
        '  |',
        '  A',
    },
    legend = {
        A = { id = 'stilt_stair', name = 'The Stair up to the Stilts', flags = kit.SAFE, desc = [[A stair of split logs goes up out of the reeds, and the bottom six steps can be pulled up. They're down. There's a
            line of eel skins on the rail, turned inside out, clapping in the wind. A notice says MIND THE GAPS, and there's a gap in it.]] },
        b = { name = 'The Boards', flags = kit.SAFE, detail_pct = 60, texts = {
            [[It's a street, eight feet over the water, and made of everything: decks, doors, half a stage, a pew. It dips when anybody walks. People here don't look down when
                they step over the holes, and they don't raise their voices.]],
            [[Houses stand along the boards on legs of their own, tarred black, each with a ladder, a line and a cat. Smoke goes up from the chimneys and
                straight out sideways.]],
            [[A net's been hung right across, for mending, and you duck under. An old man's working along it with a wooden needle. He nods. He points to
                the floor, and puts a finger on his lips.]],
            [[There's a gap here you could lose a cow in, with a rail round three sides. The water below is green and clear, and quite empty. You find that you've been
                watching it for some while.]],
            [[Pots of thyme and onions stand all along the rail. It's real earth, brought from the bank a pocketful at a time. A child's been told that she can put her feet in it, on
                Sundays.]] },
            details = { 'The boards lift, very slightly, and go down.', 'It smells of tar and frying.', 'Somebody\'s singing an eel to sleep.', 'All the doors open inwards.',
                'A cat sits by a hole with one paw out.' } },
        k = { id = 'smoke_racks', name = 'The Smoke Racks', flags = kit.SAFE, desc = [[Eels hang by the hundred, head down, gold and black, over trays of smouldering oak. The smoke makes your eyes run. It keeps off the midges, and one other thing: nobody's
            ever been taken off this end. A boy with a paddle turns the chips, and doesn't turn his back.]] },
        O = { id = 'the_hearthstone', name = 'The Hearthstone', flags = kit.SAFE, desc = [[In the middle of the village there's a real stone, as big as a table. They floated it here on nine boats. A fire's always burning
            on it, and it's the only thing on the Stilts that never moves. People touch it with a foot as they go by. An oak post goes down past it, with nicks cut in it.]] },
        P = { id = 'withys_yard', name = 'Withy\'s Yard', flags = kit.SAFE, room_type = 'Shop', shopnum = shops.BOATYARD, spawn = kit.person(people.PERRIN), desc = [[Shavings, pitch, and a boat on trestles
            with a bite out of it. Tools and weapons hang all together on one wall, because out here there isn't a lot of difference. A row of
            half-models goes along a beam, nine of them. Seven have a black thread round.]] },
        g = { id = 'gammers_house', name = 'Gammer Hasp\'s House', flags = kit.SAFE, spawn = kit.person(people.GAMMER), desc = [[The room's lined with bread tins, bright as mirrors. They're from her sister's shop, they
            floated. Thirty-one stools stand round the walls. A string comes up through the floor beside the chair, with a bell on it, and the
            other end's a long way down, tied on to nobody's quite sure what.]] },
        h = { id = 'net_loft', name = 'The Net Loft', flags = kit.SAFE, spawn = kit.person(people.MINNOW), desc = [[Dry nets are heaped to the rafters, and it's the softest place for miles. Travellers sleep here. A small person
            has a corner of it, with a pot of ink, a lot of oiled paper, and a chart of the whole mere drawn from guesses. There's a
            question mark over almost everything.]] },
        H = { id = 'eel_house', name = 'The Eel House', flags = kit.SAFE, desc = [[A long tank with a lid runs down the middle, and it's full, and all of it's moving. Two women in leather sleeves are sorting, big, small, and "Oh, put that BACK." Supper's laid at
            the far end on a plank. It's eel.]] },
        N = { id = 'east_mooring', name = 'The East Mooring', flags = kit.SAFE, desc = [[The boards end at a ladder, and the ladder ends at a punt. The mere goes on. From here you can see the roofs of Sallow in a row, like something
            put away for the winter. Someone's nailed up a card: THE OLD SCHOOL, SOUTH OF EAST, IF THERE'S WATER. DON'T LOITER IN THE MIDDLE.]] },
        w = { name = 'Among the Posts', spawn = WATER, detail_pct = 60, texts = {
            [[You're down off the boards, wading, with the village standing over you on its thin legs. It's cold, and the bottom's all ropes. Light comes through the
                cracks in bars.]],
            [[The last of the old posts are out here. The houses went, one spring, and the posts didn't. They've been gnawed, about halfway down, all the way
                round.]],
            [[A bank of mussel shells comes up nearly to the top. It crunches. You can see where a boat's been dragged over it in a hurry, and where the
                boat stopped, and the hurry didn't.]],
            [[The channel's marked with corks here, cut to look like ducks. A real duck has joined them. It keeps extremely still.]],
            [[Weed, as long as horses' tails, all streaming one way. Then, while you watch it, it streams the other. There's no wind, and it isn't the time for
                the water to turn.]],
            [[There's a drowned orchard here. The boughs come up like hands, and somebody's hung nets in them. In one there's an apple, quite red, out of
                reach.]] },
            details = { 'It goes over your boots.', 'Something yawns.', 'A line goes past, quickly, with nobody on the end.', 'The boards creak overhead. Someone says "Shh."',
                'There are six wet footprints up a post, and no seventh.', 'It\'s suddenly a good deal colder about the knees.' } },
        ['2'] = { like = 'w', name = 'A Wels Hole', spawn = kit.lair(3200, 3202, 2) },
        W = { id = 'trap_west', name = 'Perrin\'s First Trap', spawn = WATER, desc = TRAP .. [[It's close in, under the end of the smoke racks. Bits of burnt oak float about, hissing.]] },
        U = { id = 'trap_north', name = 'Perrin\'s Second Trap', spawn = WATER, desc = TRAP .. [[The mud's all dimpled round it, like dough that's had a thumb in it, only the thumb would have been about a yard across.]] },
        ['1'] = { id = 'trap_far', name = 'Perrin\'s Third Trap', spawn = kit.lair(3200, 3202, 2), desc = TRAP .. [[It's the furthest out. There's nothing past here but water, and a wind with the smell of a great deal more of it.]] },
        V = { id = 'trap_deep', name = 'Perrin\'s Fourth Trap', spawn = WATER, desc = TRAP .. [[It goes down a long way. PLEASE DON'T, says a small board, and it's hard to tell to whom.]] },
        Y = { id = 'trap_east', name = 'Perrin\'s Fifth Trap', spawn = WATER, desc = TRAP .. [[There's a skull on the post, a pike's. You could put your head in it, and somebody has, to see, and has carved his initials.]] },
    },
    links = { { 'stilt_stair', rb.S, 'reeds_9_4' }, { 'east_mooring', rb.SE, 'north_water_0_0' }, { 'stilts_6_4', rb.D, 'under_2_0' } },
}

zone:area{
    id = 'under', at = { 29, 8 }, z = -1,
    rows = {
        'u-1-u',
        '|    \\',
        '1     u',
        ' \\   /',
        '  B-1',
    },
    legend = {
        u = { name = 'Under the Boards', spawn = kit.wild(3200, 3201, 2), light = -100, detail_pct = 50, texts = {
            [[There's just your head's height of air between the water and the underside of the village. Posts go off in rows into the green dark. You can hear a kettle, and
                feet, and somebody laughing, straight above you.]],
            [[Everything they've ever dropped is down here. It shines up at you: knives, thimbles, a set of bagpipes. Nobody has come down for any of it. That tells you
                something.]],
            [[The posts are scarred, all at one height. Scales are stuck in the grooves, each as big as a saucer, gold at the edge. They're quite fresh.]] },
            details = { 'A drip falls. The rings go out, and meet some others.', 'The whole village shifts its weight.', 'A plate comes down past you, turning, very white, and goes on down.' } },
        ['1'] = { like = 'u', name = 'A Hole Under the Boards', spawn = kit.lair(3200, 3201, 2) },
        B = { id = 'dowagers_hall', name = 'The Dowager\'s Hall', spawn = kit.boss(kinds.DOWAGER), light = -100, desc = [[The floor drops away. It's the deep place in the middle, with the four great posts of the Hearthstone standing in it. Each of those has a rope round it at the
            waterline, with loops, for holding on to. They're new ropes. The old ones have been bitten through. A string goes down past you into the dark, and it's quite taut.]] },
    },
    links = { { 'under_2_0', rb.U, 'stilts_6_4' } },
}

tide.only('high', 'east_mooring', 'southeast', reeds.AGROUND)

local HERE = zone:room('the_hearthstone')
for _, word in ipairs{ 'read', 'look' } do
    sm.command{ word = word, min = word == 'look' and 1 or 4, run = function(p, words)
        if p.map ~= zone.map or p.room ~= HERE then return false end
        local what = (words[#words] or ''):lower()
        if what ~= 'post' and what ~= 'nicks' then return false end
        tide.post(p)
    end }
end

return true
