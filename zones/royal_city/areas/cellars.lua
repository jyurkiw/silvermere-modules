-- The council's cellars (design/sub_zones.md, section 10): under the palace, by a stair behind the Chancellor's chair. Everything the king wasn't told
-- is down here, in boxes.

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.below')
local N = c.named

local DARK = -100

c.zone:area{
    id = 'cellars', at = { 66, 57 }, z = -1,
    rows = {
        'r-R-r',
        '    |',
        'r   r',
        '|   |',
        'A-r-R-r-r         w-W-S',
        '        |         |',
        '        r         w',
        '        |         |',
        '        R-r-B-w-W-w-w',
        '        |     |     |',
        '        r     w     w-W-C',
        '        |     |     |',
        '        r     w-D   w',
        '        |       |   |',
        'E-r-R-r-r       w   w-w',
        '|               |     |',
        'r               W-w-w W-G',
        '|               |',
        'R-r-r           w',
        '    |           |',
        '    r-R-r-r-F-w-w-H',
    },
    legend = {
        w = { name = 'The Closed Hand\'s Passages', light = DARK, spawn = c.hunt(4950, 4951, 3), texts = {
            [[New brick, laid tight, with a black carpet down the middle. Each door has a word on it: DELAYED. MISLAID. REGRETTED.]],
            [[Men in rags stand along the wall here, as still as coats. Their mouths have been sealed. Each has a leather satchel, and the satchels are empty.]],
            [[A mason's hammer has been left on a half-built wall. Behind it is a very small room, with a stool. The mortar's wet. There's a list of names on a hook, and it's the guilds'.]],
            [[A lamp in a red glass hangs from the vault. Below it there's a tray of seals, copies, every one: the harbour's, the guilds', the king's own.]],
            [[The stone sweats. Water has run down the lists pasted to the wall, and the names have come off, and gone along the floor in a thin grey line.]],
            }, details = { 'Mail clinks, and is held still.', 'It smells of sealing wax.', 'Someone\'s knocking, a long way in, on brick. It\'s a mason\'s knock.', 'A drop of red wax falls from somewhere.' } },
        W = { like = 'w', spawn = c.lair(4950, 4952, 2, 5) },
        r = { name = 'The Unanswered Letters', light = DARK, spawn = c.hunt(4950, 4951, 3), texts = {
            [[Shelves of deal boxes, floor to roof. FROM THE PORTER, says one, New Year, and there are twenty-two letters in it. They've never been opened. It's on the lid: "Harmless."]],
            [[The boxes here are from the wards. HUNGER, they say, by year. The boxes get bigger, and then there's one that's the size of a room.]],
            [[A child's drawings, pinned in a row, all sent to the king. There's a cow in one of them. It's got a red ring round it, and "Who told her?"]],
            [[A long table, with a kettle for steam and a rack of thin knives. Twenty chairs. A rule's painted on the wall: READ IT. SEAL IT. FORGET IT.]],
            [[A bin of torn paper stands as high as your chest. A mouse has been putting some of it back together. It's got as far as "Dear Sir, I am still"]],
            }, details = { 'A satchel hangs on a nail, with a hand still through the strap.', 'Something sealed is trying to speak.', 'A pen scratches, behind the boxes, and is put down.' } },
        R = { like = 'r', spawn = c.lair(4950, 4952, 2, 5) },
        S = N('council_stair', 'The Council\'s Stair', [[The stair comes down behind the Chancellor's chair. Black cloaks hang at the bottom, five of them, and five pairs of soft shoes. Three have dust on them.]]),
        A = N('marshals_box', 'The Marshal\'s Shelf', [[A shelf by itself, with a lamp left burning on it. It's got a square mark in the dust, the size of a box. Nineteen little pieces of black wax have been swept up on a card. There's a chair. Somebody comes and
              sits here.]], { light = DARK, spawn = c.den('hand_clerk', 5, c.HUNTED) }),
        B = N('five_chairs', 'The Second Council Chamber', [[It's the same room as the one upstairs, with the same black table, and five chairs. There isn't a low one. The minutes are on the table. They're quite honest.]], { light = DARK, spawn = c.lair(4950, 4952, 3, 5) }),
        C = N('forgers', 'The Forgers\' Bench', [[Good lamps, good pens, and the king's handwriting, in an alphabet, up on the wall. "I find that I agree with the Council," somebody's been practising. It's perfect but for the K.]], { light = DARK, spawn = c.lair(4950, 4952, 2, 5) }),
        D = N('the_works', 'The Works Under the Hill', [[Here's what they took the guilds' people for. It's a vault, half dug, with a door on it that has seven locks. The way in's inside. Thirty-eight people have scratched their trades on the stone. There are thirty-eight blankets,
              too, folded. The far wall's been dug through, from this side, and it's a good job. Craftsmen did it.]], { light = DARK }),
        E = N('messengers_rest', 'The Messengers\' Rest', [[A bench runs round the room, with a messenger in every place, sitting up. Their boots are still muddy. The nearest one's got a hand out. It'd be about how you'd hold a letter.]], { light = DARK, spawn = c.lair(4951, 4951, 3) }),
        F = N('confessional', 'The Fifth Box', [[A small black closet with a grille. The council used it to tell each other things. There's a cushion on both sides, and they're both worn, and there's a carving on the ledge where somebody's fingers went: SORRY, very small.]], { light = DARK }),
        G = N('founders_cell', 'The Old Cell', [[It's much older than the rest, with a ring in the wall. HE KEPT SILENCE AND IT KEPT HIM, says the stone. It was a warning, by the first king, to his own council. A wine rack has been put across it.]], { light = DARK, spawn = c.lair(4950, 4952, 2, 5) }),
        H = N('chancellors_hall', 'The Room Without a Door', [[A black hall, with a black throne at the end of it, of just the same height as the king's. In front, on a velvet cushion, under a glass dome, there's an iron ring on a plate, with chisel marks round it. It's the only thing in the room with any
              dust on. Nobody has dared to touch it.]], { light = DARK, spawn = c.den('chancellor_thane') }),
    },
    links = c.links('cellars'),
}
