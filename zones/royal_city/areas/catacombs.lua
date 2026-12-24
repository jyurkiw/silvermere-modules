-- The catacombs under the temple (design/sub_zones.md, section 6). The old dead were turned out of their graves for the marshal's
-- men, and brought down here without their names.

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.temple')
local N = c.named

c.zone:area{
    id = 'catacombs', at = { 47, 41 }, z = -1,
    rows = {
        '    c-C-c         C-c-C-c',
        '        |               |',
        '    C   c-C-c     A     c',
        '    |       |     |     |',
        'O-c-c       c-C-c-c   c-C-c-B',
        '    |             |   |   |',
        'o   C       C     c   c   c',
        '|   |       |     |   |   |',
        'O-o-c-c-C-c-c-c-c-C-c-c   C-o-O',
        '|       |             |       |',
        'o       c       D     c   o   o',
        '|       |       |     |   |   |',
        'o-O     c       g-g-G c   O-o-O',
        '  |     |           | |',
        '  o     c-C-c-C-g-g g-c-E-c-c-C-c',
        '  |         |     |             |',
        '  o-O-o     C   g-G-g   C       F',
        '  |   |     |       |   |',
        '  O   O     c   G-g-g   c',
        '  |   |     |           |',
        'O-o   o-O-o c-C-c-c-C-c-c-C-c',
        '        |   |               |',
        '        o   c       C       C',
        '        |   |       |       |',
        '    H-o-o-O C-c-C-c-c-J     c-c-K',
    },
    legend = {
        c = { name = 'The Catacombs', light = -150, spawn = c.hunt(4510, 4512), texts = {
            [[Shelves are cut in the rock on both sides, four high. There's a sleeper in every one, wrapped in brown linen. The linen on some has been folded back, as you'd do on getting up.]],
            [[The passage has been dug by people in no hurry. There are niches in it for lamps, black with soot, and in one of them a lamp that's still warm.]],
            [[Slabs lie along the floor where they were thrown down. The front of every one has been chiselled flat. Dust from the chisel has drifted into the corners.]],
            [[Names were written on this wall in chalk by somebody who'd known them. A hand has gone over them after that, and wiped. They go on for sixty feet.]],
            [[The roof's low here, and black with the smoke of processions. Something has scraped a line along it, lately, at about the height of a helmet.]],
            [[A lead coffin's been stood on its end to save room. There are scratches down the inside of it, and they're old. There are more on the outside.]],
            [[Water drops into a stone bowl. The bowl has been full for a long time. There's a ring of knee prints in the mud about it.]],
            [[Six doors in a row, each with a crest, and each has been pushed open from within.]],
            }, details = {
            'Dry feet shuffle, and stop when you do.',
            'The air tastes of coins.',
            'Your light doesn\'t reach as far as it should.',
            'Far up, a bell hums. It hasn\'t been struck.',
            'A voice is saying a list of names, and getting them wrong.',
            'A shoe lies in the passage, with a buckle, and with a foot.' } },
        C = { like = 'c', spawn = c.lair(4510, 4512, 2) },
        o = { name = 'The Ossuary', light = -150, spawn = c.hunt(4510, 4512), texts = {
            [[The walls are bones, laid like bricks, with the ends out. A band of skulls runs round at eye height. It's all been done with great care, and there are gaps in it.]],
            [[Thigh bones are stacked on the left, and arms on the right. A barrow stands between them, half loaded. Something's been unloading it.]],
            [[An arch of ribs goes over the way. The keystone's a child's skull with a crown of brown leaves. The leaves have been changed this autumn.]],
            [[Hands were kept in this bay. The shelves are all bare. The dust has been marked by a very great number of fingers, all going the same way.]],
            [[A chandelier hangs here made from one of every bone there is. It turns a little. A candle's burning in the middle of it.]],
            }, details = { 'Something rattles, like dice in a cup.', 'A jaw lies on the ground, and it\'s shut on a bit of cloth.', 'One of the skulls is wet.' } },
        O = { like = 'o', spawn = c.lair(4510, 4512, 2) },
        g = { name = 'The Vaults of the Great', light = -150, spawn = c.hunt(4511, 4512), texts = {
            [[Dukes lie here behind iron grilles. They've been let keep their slabs and not their names. A hand has come out through one of the grilles, to feel for the plate.]],
            [[Black hangings cover the walls, with silver crowns on them. There's no wind down here. One of the hangings breathes in.]],
            [[Stone knights lie in two rows, with their swords on their chests. There are five on one side and four on the other. There's a clean place on the fifth slab, the shape of a
              man.]],
            }, details = { 'It smells of lilies.', 'Stone grinds on stone, slowly.', 'A small stone dog is lying in the passage, facing the wrong way.' } },
        G = { like = 'g', spawn = c.lair(4511, 4514, 2, 5) },
        A = N('nameless_vault', 'The Vault Without Names', [[A round chamber, very high. All the chiselled dust of four thousand stones has been swept in here, and it lies in a white drift. It moves, as if someone was turning over in their sleep. The
              echo gives you back your voice, but with one word gone.]], { light = -150, spawn = c.den('the_unnamed') }),
        B = N('queens_grave', 'The Founder\'s Grave', [[A plain grave under a plain arch. Nobody dared to touch this one. HELD THE DOOR, it says. The flagstones before it have been worn hollow, and there's a fresh dandelion.]]),
        D = N('plague_pit', 'The Clerk\'s Alcove', [[A desk, down here in the dark, with a stool. The register's open on it. Four thousand and eleven burials, it says. In the margin someone has written: four thousand of these are turnips.
              Who are the eleven?]], { spawn = c.lair(4510, 4512, 2) }),
        E = N('bone_scales', 'The Weighing Place', [[Great wooden scales hang from the roof, where the dead were weighed against a feather for show. Somebody has put a coin in the one pan, and it's gone down with a bump, and stayed.]], { spawn = c.lair(4510, 4514, 2, 5) }),
        F = N('drummers_row', 'Drummers\' Row', [[Very small graves, in a line. These were drummer boys, from some war that people have forgotten. Each has a pair of sticks. They're all crossed the same way, but for one, that's still
              rocking.]], { spawn = c.lair(4510, 4511, 3) }),
        H = N('charnel_stair', 'The Blocked Stair', [[A stair goes up here into a fall of earth and roots. Coffin boards have been wedged across to hold it. You can hear a spade up there, and somebody whistling to himself.]]),
        J = N('embalmers', 'The Embalmers\' Room', [[Stone tables with a runnel round the edge. Jars stand along the wall, with neat labels, and one of the labels says LUNCH. It isn't a joke. It's a surname.]], { spawn = c.lair(4510, 4512, 2) }),
        K = N('crypt_foot', 'The Foot of the Crypt Stair', [[The stair from the temple comes down between pillars as fat as barrels. Coffins have been left here in a queue, waiting to be told where to go. Somebody's chalked numbers on
              them.]]),
    },
    links = c.links('catacombs'),
}
