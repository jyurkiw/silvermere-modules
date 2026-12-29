-- The heart of the wood (design/sub_zones.md, 8): the alder carr, the black lake, and the tree in the middle of it, with Mother Alder in
-- the wall, for 20 to 22 and a party.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.west_wood.zone')
local kit = sm.require('packs.west_wood.kit')
local rb = kit.rb

local CARR, SHORE, WAY = kit.wild(2600, 2601, 1), kit.wild(2601, 2602, 1), kit.wild(2600, 2602, 2)
local STAND = kit.lair(2600, 2601, 2)
local ELDEST = kit.elite(sm.id.monster('west_wood_monsters:eldest_asker'), { sm.id.monster('west_wood_monsters:alder_ward'), sm.id.monster('west_wood_monsters:carr_wife') }, 2)
local DIM = -50

zone:area{
    id = 'heart', at = { -69, 1 }, z = 0,
    rows = {
        '                    A',
        '                   /',
        '    2-l-3       1-c',
        '   /  |  \\     /',
        '  l   4   l   c',
        ' /    |    \\  |',
        'l     i     l-c',
        '|     |     |  \\',
        'l     B-4-i-F   c-c-c',
        '|     |     |   |    \\',
        '2     i     2   1     3',
        ' \\    |    /   /|     |',
        '  l   4   l   c-c     c-1',
        '   \\  |  /       \\   /   \\',
        '    l-2-l         1-c     c-D',
    },
    legend = {
        A = { id = 'carr_gate', name = 'The Edge of the Carr', spawn = CARR, light = DIM, desc = [[Alders stand in
            black water as far as you can see, with their roots up out of it like people holding up their skirts. It's
            utterly still. You can hear the ring behind you, muttering. From in front there's one voice, by itself, a
            good way off.]] },
        c = { name = 'The Alder Carr', spawn = CARR, light = DIM, detail_pct = 60, texts = {
            [[You go from root to root. The water between them's the colour of strong tea, and there are leaves on the
                bottom, every one in one piece. They must be a hundred years deep.]],
            [[A tussock of sedge gives under you, holds, and thinks about it. All round, the alders have been bleeding
                a little, red, where the bark has split. They've grown too fast for their own skins.]],
            [[A bridge of one trunk crosses here. It's a live one. It has bent over and put its head down on the far
                side for people to walk on, and it's been there long enough to root.]],
            [[White mist lies on the water, as high as your belt. There's a wake in it. It comes towards you, goes
                round, and goes away again, and you never see what makes it.]],
            [[An old boat has been swallowed by a tree. The stern sticks out at the height of your chest. SALLOW is
                painted on it, and a number. The tree had it first, one might say.]] },
            details = { 'Someone\'s singing a cradle song, and gets to the end, and starts it again.',
            'Catkins fall, and float.', 'A fish jumps. The ring goes out, and out.', 'The voice has a crack in it.',
            'There\'s a red thumbprint on a trunk, and then you see that it\'s the tree.' } },
        ['1'] = { like = 'c', spawn = STAND },
        ['3'] = { like = 'c', spawn = ELDEST },
        D = { id = 'taproot_top', name = 'The Hollow Stump', spawn = CARR, light = DIM, desc = [[One of the great
            roots came up here, and was cut, a very long time ago. You could turn a cart in the stump. It's hollow,
            and it goes down and down, with a honey smell coming up it, and something black on the inside that has
            nearly got to the top.]] },
        l = { name = 'The Black Lake', spawn = SHORE, light = 0, texts = {
            [[A shore of black sand goes round a lake, and in the middle of the lake there's the tree. You've seen the
                top of it from the heath. It's bare on one side, and green on the other, and it's as big as a hill.]],
            [[Reeds stand in the shallows. One of them has legs. When you count the reeds again there's one fewer, and
                it's nearer.]],
            [[The lake's as flat as a plate. The tree's in it, upside down, and in the reflection it's all in leaf, on
                both sides. You look up to see, and it isn't.]],
            [[Dead leaves have washed up here in a bank, higher than your knee, oak, ash, thorn, elm, one of
                everything. It's the wrong side of the lake for the wind.]] } },
        ['2'] = { like = 'l', spawn = kit.lair(2601, 2602, 2) },
        F = { id = 'root_causeway', name = 'The East Causeway', spawn = STAND, light = 0, desc = [[A root as wide as a
            road comes in across the water and up the beach. There are nail heads in it, hundreds, each with a scrap
            of paper under it. They're all the same: PLEASE. They were written by different people. The ink's all run.]] },
        i = { name = 'A Causeway of Roots', spawn = WAY, light = 0, texts = {
            [[You're walking out to the tree on one of its own roots. Black water's on both sides. It's got a pulse,
                slow, and it's hard not to walk in time.]],
            [[The root narrows here and dips just under. You wade. There are stepping stones, on a line, that turn out
                to be the heads of alders. They've sunk standing up.]] } },
        ['4'] = { like = 'i', spawn = ELDEST },
        B = { id = 'foot_of_the_tree', name = 'The Foot of the Tree', spawn = ELDEST, light = 0, desc = [[The trunk
            goes up like the side of a castle. There's a crack in it that you could ride a horse through, and the
            edges have healed smooth. The voice comes out of there. You can hear the words now. "Stay shut," she's
            saying. "Please. Stay shut. Please. Stay shut."]] },
    },
    links = { { 'carr_gate', rb.N, 'waters_edge' }, { 'taproot_top', rb.D, 'the_taproot' }, { 'foot_of_the_tree', rb.U,
    'inside_the_tree' } },
}

zone:area{
    id = 'tree1', at = { -67, -2 }, z = 1,
    rows = {
        '  N',
        '  |',
        'L-A-R',
        '  |',
        '  S',
    },
    legend = {
        A = { id = 'inside_the_tree', name = 'Inside the Tree', spawn = STAND, light = DIM, desc = [[The tree's hollow
            from top to bottom, and there's a floor of roots, and daylight a long way up, in shreds. One wall's living
            wood, red and wet. The other's grey, and black cords have come up it as high as your head. A stair winds
            up between the two.]] },
        L = { id = 'the_red_side', name = 'The Red Side', spawn = STAND, light = DIM, desc = [[The wall here's alive,
            and it's as warm as a horse. It has let in everything that was ever pushed into it: horseshoes, coins,
            nails, a crown, and teeth. If you lay your palm on it you hear her, not with your ears.]] },
        R = { id = 'the_grey_side', name = 'The Grey Side', spawn = ELDEST, light = DIM, desc = [[This side's dead. It
            comes away in your hand, white and stringy, and there are caps on it, small, the colour of honey,
            thousands. One of the oldest of the askers has been trying to pick them off. She's done about a yard.
            They've grown up again behind her.]] },
        N = { id = 'her_things', name = 'What She Brought', spawn = kit.wild(2601, 2601, 1), light = DIM, desc = [[There's
            a niche, with an old woman's things in it: a bag, a stick, a shawl, a cup and saucer, half a seed cake as
            hard as slate. She'd packed for one night. A letter's folded under the saucer, and it has a crown on it.]],
            commands = kit.reads{ letter = { room = '%s reads the letter under the saucer.', you = {
                '"Mother Alder: Close the west road and keep it closed until I send word. Do it by the last night of the',
                ' month. I can\'t tell you why, and I\'m sorry to ask it. Ask the wood to forgive me. - Aldric R."',
                'Someone\'s written underneath, small and firm: "What WORD? A.A."' } } } },
        S = { id = 'the_empty_places', name = 'The Empty Places', spawn = ELDEST, light = DIM, desc = [[Seven hollows
            go along the wall, the height of a person, each with two worn places for the feet. The others stood here,
            to take turns with her. One's got a pair of slippers in it, and one a book. The turns got longer. There's
            nobody left to take the next.]] },
    },
    links = { { 'inside_the_tree', rb.D, 'foot_of_the_tree' }, { 'inside_the_tree', rb.U, 'mother_alder' } },
}

zone:area{
    id = 'tree2', at = { -66, -3 }, z = 2,
    rows = {
        'B',
        '|',
        'T',
    },
    legend = {
        T = { id = 'before_her', name = 'The Landing', spawn = ELDEST, light = DIM, desc = [[A shelf of wood, with a
            rail that has grown there for somebody to lean on. You can get your breath here. She's in the next
            chamber, north. You can hear that she's got no voice left, that it's only the shape of the words, and that
            everything's listening to it.]] },
        B = { id = 'mother_alder', name = 'Mother Alder', light = 0, spawn = kit.boss(sm.id.monster('mother_alder')), desc = [[A round
            room in the heart of the tree, open to the sky. The wood of the wall has come forward here in the shape of
            a woman, and there's a good deal of woman left in it. Every root there is comes to this place, and goes
            out from it. The whole wood bends in to hear her.]] },
    },
    links = { { 'mother_alder', rb.D, 'inside_the_tree' }, { 'mother_alder', rb.U, 'the_crown' } },
}

zone:area{
    id = 'tree3', at = { -66, -3 }, z = 3,
    rows = {
        'C',
    },
    legend = {
        C = { id = 'the_crown', name = 'The Crown of the Wood', light = 0, desc = [[You come out at the top of
            everything. It's twelve miles of leaves, and the wind going over it. East there's one thread of smoke, and
            past that the towers of Fourways. West, a long way off, where the trees end, there's a line of plain, bare
            hills, and a road going over them. There's nobody on it.]] },
    },
    links = { { 'the_crown', rb.D, 'mother_alder' } },
}
