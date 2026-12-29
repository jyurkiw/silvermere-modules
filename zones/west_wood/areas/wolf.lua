-- The wolf country (design/sub_zones.md, 3): pines, the broken deer pale, the heath with its howe and its tarn, and the crags where the
-- Grey Dam has her den, for 16 to 18. The verderer's lodge at the near end is safe.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local rb = kit.rb

local WOLVES, CRAG = kit.wild(2100, 2100, 2), kit.wild(2101, 2102, 1)
local PACK = kit.lair(2100, 2100, 2)
local CATS = kit.lair(2101, 2102, 2)
local LEADER = kit.elite(sm.id.monster('west_wood_monsters:pack_leader'), { sm.id.monster('west_wood_monsters:grey_wolf') }, 2)

zone:area{
    id = 'wolf', at = { -50, 18 }, z = 0,
    rows = {
        '    4',
        '    |',
        '  4-e     c-3',
        ' /|  \\   /   \\',
        'D F   4-c     2-c',
        '        |       |',
        '        c     c-c',
        '         \\   /   \\',
        '          c-c   c-2-c         h-O',
        '            |  /     \\       /   \\',
        '            c 2       h-S   1     1',
        '           /  |        \\ \\  |     |',
        '        3-2   c   2-t   h h h   1-h-h',
        '       /       \\ /   \\  |  X   /   / \\',
        '      2         t     t-h 1 3-h   h   h-P-p',
        '      |         |     |  \\|      /         \\',
        '      c         t     t   h-h-1-h         1-p   V-Y',
        '                 \\   /       /           /   \\     \\',
        '                  I-t       K   d-B-d 1-p   d-p-P-p-p',
        '                            |  /     \\|    /',
        '                            d-d       d-A-d',
        '                            |',
        '                            C',
    },
    legend = {
        V = { id = 'verderers_lodge', name = 'The Verderer\'s Lodge', flags = kit.SAFE, spawn = kit.person(sm.id.monster('maud_verrill')), desc = [[A
            square stone lodge with one room, one chair and one cup, and all three have been scrubbed. Antlers go up
            the wall to the roof, each with a date. There's a pale patch over the hearth where something as big as a
            map used to hang.]] },
        Y = { id = 'lodge_yard', name = 'The Lodge Yard', flags = kit.SAFE, desc = [[A swept yard, with a pump, a wood
            stack, and a row of eleven little graves with collars hung on them. The last dog's still about. He's
            fifteen if he's a day, and he has decided that you're all right.]] },
        p = { name = 'The Pine Wood', spawn = WOLVES, detail_pct = 50, texts = {
            [[Pines stand well apart here, straight and red, and there's nothing between them but needles. You can see
                for a quarter of a mile. So can anything else.]],
            [[The ground goes up through the pines in low steps. Your feet don't make a sound on it, and it takes a
                moment to notice that neither does anybody's.]],
            [[A pine has come down and brought five more with it. Under the roots there's a dry place, floored with
                hair, grey and white. It's still warm.]],
            [[Resin has run down the trunks and set, and there are things in it: a wasp, a feather, a wedding ring. It
                would be the work of a minute to get that out. The bark round it is scored by people who thought so.]],
            [[The wind's in the tops, and it sounds like the sea. Every so often it drops, and then you can hear what
                it was covering.]] },
            details = { 'A line of paw prints runs beside your own.', 'A cone falls.',
            'There\'s wolf hair on the bark, at the height of your hip.',
            'One of the white stakes has been pulled up, and chewed.', 'It smells of resin and rain.' } },
        d = { name = 'The Deer Pale', spawn = WOLVES, detail_pct = 50, texts = {
            [[The king's deer fence ran along here, cleft oak, nine feet high and close enough to keep out a cat. It's
                mostly lying down. The bank it stood on goes on, and there's a path along the top.]],
            [[A stretch of the pale's still up, silver with age. Somebody has tied the pales together with whatever
                there was: wire, withy, a bootlace, and what looks like her own plaited hair.]],
            [[Tufts of red-brown hair are caught along the top of the pale, where they went over, and grey ones lower
                down, where they were followed.]],
            [[Every tenth post has a crown carved on it. There's a bracket fungus growing on this one, just where a
                hat would go.]] },
            details = { 'A roe deer looks at you through a gap, and isn\'t there.',
            'The nails have wept rust down the wood.', 'You can see heather, beyond.',
            'There are new pegs in the old holes.' } },
        A = { id = 'pale_break_1', name = 'A Break in the Pale', spawn = PACK, desc = [[Forty feet of the fence have
            been laid flat, inward. It wasn't wind, for the posts have been dug round first, neatly, by a great many
            feet. Ladies' Ride goes off south between the trees.]] },
        B = { id = 'pale_break_2', name = 'The Second Break', spawn = LEADER, desc = [[The bank's been worn down to a
            saddle by feet going over it. On the far side the heather has a road trodden in it as good as any in the
            kingdom. There's a tally of bones to one side, sorted by size.]] },
        C = { id = 'pale_break_3', name = 'The Pale\'s End', spawn = WOLVES, desc = [[The fence comes down off the
            heath and stops against a hedge that wasn't on any map: holly, thirty feet high, clipped flat. There's a
            stile. Through the hedge you can see part of a roof, and a weathercock turned to face the wall.]] },
        h = { name = 'The Heath', spawn = WOLVES, detail_pct = 60, texts = {
            [[Heather to the knee, and big sky, the first you've seen since the road. The trees stand all round the
                edge with their heads together.]],
            [[The path's a sheep track, and there haven't been sheep. Bog cotton nods on both sides. It's firm enough
                so long as you keep to where the wolves walk.]],
            [[Gorse, in flower, on a rise. It smells of coconut and hot dust. On top there's a flat place, with a view
                of everything that's coming to get you.]],
            [[Someone's cut peat here, a long time back, and left the spade in the last cut. The trench is full of
                brown water, with a sheep's skull looking up out of it.]],
            [[A lone thorn tree leans hard over to the east. It's hung with the jawbones of small animals. They click.]],
            [[The heather has been burned here in strips, the way a keeper does for grouse. It's green and new in the
                black. She must be seventy. She must have done it by herself.]],
            [[Grey boulders lie about in the ling. You count them, and go on a little way, and then you go back and
                count them again.]] },
            details = { 'A lark goes up as if everything were all right.',
            'Something howls, and it\'s answered from in front of you.',
            'There\'s a storm on the other side of the wood, and no sound from it.',
                'Red wool has been tied to a sprig of heather.', 'A crow walks along beside you for a bit.',
                'The wind lays the grass over, and there\'s a shape in it that doesn\'t lie down.' } },
        O = { id = 'the_howe', name = 'The Howe', spawn = LEADER, desc = [[A green mound stands by itself on the
            heath, round as a loaf, with a stone doorway in the side. The door's a slab. It's been pushed out, not
            pulled. Wolves have dug in under it a little way, at different times, and have all stopped at the same
            place.]] },
        S = { id = 'howling_stone', name = 'The Howling Stone', spawn = PACK, desc = [[A long flat rock sticks up out
            of the heath like the prow of a ship. The top's been worn hollow by paws. From up there it's all wood, as
            far as you can see, dark, with one thread of smoke east, and one great bare crown standing up in the
            middle, west, over everything.]] },
        K = { id = 'bone_field', name = 'The Bone Field', spawn = PACK, desc = [[The grass is very green here, and
            full of ribs. Deer, for the most part. There's a harness among them, with bells, and a small brown shoe,
            and somebody has made a cross of two sticks, and has come back to put it straight.]] },
        t = { name = 'The Black Tarn', spawn = kit.wild(2100, 2101, 1), texts = {
            [[The path goes round the edge of a tarn as black as a pupil. It doesn't show you the sky. It shows you
                the trees on the other side, and a light among them, and there isn't one.]],
            [[Reeds, and black water, and a flat stone with the scales of a big fish on it. Whoever eats here sits
                down to it, and is careful about the bones.]],
            [[There's a little beach of white sand. Prints come down to it from every side, wolf and deer and cat, all
                jumbled up together, as if there were an arrangement.]] } },
        I = { id = 'tarn_boat', name = 'The Tarn\'s Landing', spawn = kit.wild(2100, 2101, 2), desc = [[A punt's been
            drawn up under an alder, with the royal arms on the stern. It's half full of leaves. Somebody has cut in
            the seat, small and very neat: A.R., I DID NOT SHOOT IT. HE DOES NOT KNOW.]] },
        c = { name = 'The Crags', spawn = CRAG, detail_pct = 50, texts = {
            [[Grey rock breaks out of the hill in ledges, one over the other, like shelves. There are bones on the
                shelves. They've been put there.]],
            [[The way goes up a gully, hand over hand in places. Rowans grow out of the cracks. In one, at head
                height, a tawny shape has just finished being there.]],
            [[A scree has come down over the path, and the stones clink. It'd be impossible to come up here quietly.
                That's why somebody lives at the top.]],
            [[You come out on a ledge with the wood spread out below you. It moves. You could take it for wind, if it
                weren't going two ways at once.]],
            [[Water runs down the face of the rock and has left it red. Three hands have been printed on it in
                something darker, a big one, and two small.]] },
            details = { 'A cat has been sharpening its claws on the rock.', 'It\'s cold up here.',
            'A stone falls, well behind you.', 'You find a wolfskin hung up to air.', 'Ravens go over, talking.' } },
        ['1'] = { like = 'h', spawn = PACK },
        P = { like = 'p', spawn = PACK },
        ['2'] = { like = 'c', spawn = CATS },
        ['3'] = { like = 'c', spawn = LEADER },
        e = { name = 'The Dam\'s Earth', spawn = kit.wild(2100, 2102, 2), light = -100, texts = {
            [[It's a cleft between two leaning rocks, roofed with thorn, and floored with a hundred years of fur. The
                walls shine where they've been brushed past.]],
            [[A dry cave, and low. Bones line the back of it, stacked, and there's a drift of puppy teeth in one
                corner. It smells of milk and blood, about equally.]],
            [[The passage bends here, and there's a grey light at the end. Something in there is breathing, and it
                takes much too long over it.]] } },
        ['4'] = { like = 'e', spawn = kit.elite(sm.id.monster('west_wood_monsters:pack_leader'), { sm.id.monster('west_wood_monsters:grey_wolf'), sm.id.monster('west_wood_monsters:wolf_wife') }, 3) },
        F = { id = 'wolf_wifes_fire', name = 'The Wolf-wives\' Fire', spawn = kit.lair(2102, 2102, 3), light = -100, desc = [[There's
            a fire here, and a pot, and a row of wolfskins on pegs. There's one peg empty. A mirror hangs by it, so
            that you can see whether you've got it on straight.]] },
        D = { id = 'dams_den', name = 'The Den', spawn = kit.boss(sm.id.monster('grey_dam')), light = -100, desc = [[A round
            chamber under the hill, with one shaft of daylight in it. Everything here is worn soft. Along the wall are
            things that somebody has kept: a rattle, a wooden horse, a child's cup, and a small bed of clean straw
            with nobody in it.]] },
    },
    links = { { 'wolf_26_9', rb.S, 'rides_10_0' }, { 'pale_break_1', rb.S, 'rides_4_1' }, { 'pale_break_3', rb.SW,
    'hollinby_11_0' }, { 'wolf_3_8', rb.W, 'heath_gate' } },
}
