-- The Relief (design/sub_zones.md, 2): the hospice at the top of the pass, half under the snow, and the nine people who live in it.

local sm = sm or require('tools.mock_sm.mock_sm')
local kit = sm.require('packs.winter_march.kit')
sm.require('packs.winter_march.monsters.b_people')
sm.require('packs.winter_march.items.shops')
local rb, N, reads = kit.rb, kit.named, kit.reads
local SAFE = kit.SAFE

--- Any class, from 40 to 50 (design/realm/README.md, "Training to 50").
sm.define.trainer{ id = 'relief_drill', name = 'Brannock Tew', minlevel = 40, maxlevel = 50, markup = 9000 }

kit.area{
    id = 'relief', at = { -7, 22 }, z = 0, spawn = kit.NOBODY,
    rows = {
        '              G',
        '              |',
        '    K   p-p-H-p-W',
        '    |   |     |',
        '    D-d-q     O',
        '      |       |',
        '  A-c-c-c-c-c-c-c-B',
        '    |     |     |',
        '  S-c     R-k   c-T',
        '    |     |     |',
        '  V-c     g     c-I',
        '  | |     |     |',
        '  C c-c-c-c-c-c-c-J',
        '          |   |',
        '      E-y-y-y-y-L',
        '              |',
        '              Y',
    },
    legend = {
        c = { name = 'The Cloister', flags = SAFE, texts = {
            [[A stone walk with arches along one side, and the arches are full of snow, like loaves in an oven. The brothers wore a groove down the middle in six hundred years. The Relief have carried on
              with it.]],
            [[A row of pegs runs along the wall at the height of a man's shoulder, with a name burned over every one. BROTHER COLM. BROTHER ANSGAR. There's a scarf left on the last.]],
            [[The painted wall shows a line of travellers on a rope, and a dog in front. The dog's been painted by somebody who loved it. The travellers have just been put in.]],
            [[Buckets stand under the vault here in a crooked line, catching drips, each on its own note. Somebody has moved them about until it's nearly a tune.]],
            [[A stove made of a church bell stands in the corner of the walk, upside down, on bricks. It's the warmest place in the house. There are nine stools round it, and no two match.]],
            [[Words have been cut over the arch, deep, a letter to a stone: KEEP MOVING. It's over every arch in the building. You begin to feel that they'd had some trouble getting it across.]],
            [[The flags here are gravestones, laid face up. FOUND IN THE SPRING, they say, one after another, and a year. A few have a name. One says HE HAD A GOOD COAT.]],
            [[A long shelf of boots, put out to dry, with paper in the toes. There are far more boots than nine people have feet. They've all been mended lately. Nobody has come for them.]],
            }, details = { 'Somewhere a voice is reading out names, one after another, and doesn\'t stop for breath.', 'It smells of wet wool and onions.', 'The wind tries the latch of the north door, and goes away.',
            'A goat goes by. It seems to know where it\'s going.', '"Harrow, James," says the voice. "Harrow, John."', 'Someone\'s chalked the days on a pillar, in fives, and it goes all the way round.' } },
        p = { name = 'The Swept Path', cold = true, flags = SAFE, texts = {
            [[A path the width of a shovel has been cut from the hospice to the gate, with walls of snow above your head. It's as straight as a rule, and the sides have been patted smooth. He takes a pride in it.]],
            [[Shovelled snow is stacked beside the path in blocks, like masonry. You can see how it was done, one block a stroke, hay and straw, hay and straw. It'll have filled again by the morning.]],
            } },
        y = { name = 'The Lower Yard', cold = true, flags = SAFE, texts = {
            [[The yard's a white pit with the hospice's gables looking down into it. A cart stands in the middle with snow up to its hubs and a hen on it. The hen seems to have come to terms with things.]],
            [[A woodpile takes up all of this side of the yard, and it's pews, mostly. There's a saint in it. They've left her till last.]],
            [[Sheets, shirts and bandages hang across the yard in ranks, frozen flat. When the wind gets up they knock together with a noise like a small army sitting down.]],
            } },
        q = { name = 'The Long Dormitory', flags = SAFE, texts = {
            [[Forty beds stand down the two sides, with a chest at the foot of each, and they're all made up. Nine have been slept in. The rest have been turned down at the corner, every one, as you'd do for
              somebody who was on his way.]] } },
        Y = N('hospice_yard', 'The Hospice in the Pass', [[The top of the pass. Out of the snow stands half a house: a steep roof, a row of attic windows with smoke going by them, and a door that used to be a window. A board hangs over it. The country falls away to the north
              behind the roofs, very white, and nobody in the yard is looking at it.]], { cold = true, flags = SAFE, commands = reads{ board = { 'HOSPICE OF THE PASS, it says. ALL WHO KNOCK. And under that, in new paint, not very straight:', '"THE RELIEF. 4,000 WANTED. 9 HERE. ENQUIRE WITHIN."' } } }),
        G = N('north_gate', 'The North Gate', [[A gate of tarred beams stands across the head of the path, with a wicket in it. It isn't locked. There's a nail beside it at eye height, with nine tin tags on it, and a hook with none. You take one when you go out. If it's still off
              the nail at supper, they come and look.]], { cold = true, flags = SAFE }),
        H = N('path_bend', 'The Bend in the Path', [[Every morning the path is cleared as far as this by lantern light, and he stops here for his breakfast. There's a shelf cut in the snow for it, with a shape on it, exactly, of a bowl.]], { cold = true, flags = SAFE,
              who = 'ham_oster' }),
        W = N('wash_house', 'The Wash-House', [[A copper boils in a cloud of steam. Shirts lie in heaps, and a long pole with a coat of arms on the end is stirring them. The coat of arms was on a carriage door.]], { flags = SAFE, who = 'ambry' }),
        O = N('north_porch', 'The North Porch', [[A stone porch with benches, full of the things that you'd want on the way out: sticks, ropes, a sledge, a lantern lit. A bedroll's been laid down across the inner step. She doesn't sleep in the dormitory. She says that she can't hear
              the gate from there.]], { flags = SAFE, who = 'orla' }),
        K = N('north_window', 'The North Window', [[A monk's cell with one round window in it, and that's been rubbed clear with a sleeve. You can see all of it from here. A white floor goes back to the mountains, and it's been ruled across with lines, very dark, very straight. They're a mile off. Then
              you see what they're made of.]], { flags = SAFE, who = 'kit_ludd' }),
        D = N('dormitory_end', 'The Quiet End', [[The last bed in the dormitory has got a name on a card: MARSHAL'S OWN, ANY. The sheets are changed on Mondays.]], { flags = SAFE }),
        d = N('dormitory_door', 'The Dormitory Door', [[A big book lies open on a stand by the door, for the hospice's guests to sign. The last six hundred years have come out at eleven volumes. This one has nine names in it, and under WHERE FROM they've each put somewhere different, and under WHERE TO they've
              put the same.]], { flags = SAFE }),
        A = N('book_of_the_lost', 'The Book of the Lost', [[A cell lined with thin black books, a year to a book. The brothers wrote down everybody whom they'd dug for and not found: a height, a hat, a colour of hair, who had asked. A new one's lying on the table, about as thick as a church door. There's only one name in
              it so far.]], { flags = SAFE, commands = reads{ book = { 'It\'s in a clerk\'s hand, very small and exact. "Merrin, Ysolde. Small. Grey eyes. No hat. Asked for by A. Pell, by letter, eleven times."' } } }),
        B = N('kennels', 'The Kennels', [[Twelve stone kennels stand open, with a name over each. The straw's fresh. A dish of meat has been put down in the doorway that looks towards the drift, and it's there every night, and it's gone every morning. Nobody's seen by what.]], { flags = SAFE }),
        S = N('scriptorium', 'The Warming Room', [[The brothers were let sit here for a quarter of an hour in the day, by the glass. There's still a glass. Somebody has laid it on its side.]], { flags = SAFE }),
        R = N('refectory', 'The Refectory', [[One long table, laid at one end. The kettle takes up the whole of the fireplace, and there's always something in it, and it's always the same thing. Tin cans stand on the shelf in rows. There are four thousand of those. They were in the cellar, she says,
              waiting.]], { flags = SAFE, who = 'marget' }),
        k = N('hospice_larder', 'The Larder', [[Turnips in sand, a side of something, and a shelf that says BREAD over it and has no bread. A crock of plum jam has been pushed to the back, with a label: FOR WHEN.]], { flags = SAFE }),
        g = N('brothers_garth', 'The Garth', [[A square of open sky with a well in it. It's the only place in the pass where the snow has never lain. Nobody knows why. There's one green thing growing, in the crack by the well, and it has got its own little fence.]], { flags = SAFE }),
        T = N('tower_foot', 'The Foot of the Tower', [[A stair goes up inside the hospice's one tower. The rope in the corner's for the great horn that they blew in fog. It takes two people to blow it. They tried it once, last winter, all nine of them together. Something on the field turned round.]], { flags = SAFE }),
        V = N('vestry', 'The Vestry', [[Vestments hang on one side of the room, and snow boots on the other. A counter has been made of the altar rail. Everything's got a price on it in very neat figures, and you can see that he winces when he writes them.]], { flags = SAFE, shop = 'breck_shop',
              who = 'jonas' }),
        C = N('hospice_chapel', 'The Chapel', [[A plain white chapel with a lamp in it. There's no priest and there isn't any service. A woman stands at the lectern, where the good book would be, and reads names out of another. She's got a chair. It hasn't been sat on. The names go up into the
              roof, one by one.]], { flags = SAFE, who = 'philippa' }),
        I = N('infirmary', 'The Infirmary', [[Whitewash, hot water, and a row of cots. A diagram of a foot has been drawn on the wall in charcoal, life size, by somebody who knows feet. There's a bucket with a lid on. You aren't going to ask.]], { flags = SAFE, shop = 'avice_healer',
              who = 'avice' }),
        J = N('sick_beds', 'The Sick Beds', [[Six cots and a stove. It's quiet, and it's warm, and there's a patched quilt on each with a hospice bell in the corner. People who come in from the field to get warm generally sit here on the floor, for the first hour, with their backs against the bricks.]], { flags = SAFE }),
        E = N('goat_stable', 'The Stable', [[A stable for thirty mules, with a goat in it. She came over the top by herself, in the third winter, with a scrap of red banner in her mouth and a black horse on it. She's never said how.]], { flags = SAFE }),
        L = N('drill_barn', 'The Drill Barn', [[A long barn with a beaten floor. Two lines of footprints have been painted down the middle, left and right, and HAY is written in the left ones, STRAW in the right. A mirror's been hung at the end, so that you can see what he sees.]], { flags = SAFE,
              trainer = sm.id.trainer('relief_drill'), who = 'brannock' }),
    },
    links = { { 'hospice_yard', rb.S, 'drift_head' }, { 'north_gate', rb.N, 'field_edge' }, { 'tower_foot', rb.U, 'tower_top' } },
}

kit.area{
    id = 'relief_tower', at = { 2, 18 }, z = 1, spawn = kit.NOBODY, rows = { 'T' },
    legend = { T = N('tower_top', 'The Horn Tower', [[The great horn lies along the parapet, as long as a boat, with its mouth to the north. From here you can count them. The lines go back and back, a pennon to each company, and beyond them there's a dark place that was a hill with halls on it, and a glitter
          that's a lake. Then there's a wall. Then a roof with a banner. And then it's white. A very long way off in the white there's a chair.]], { cold = true, flags = SAFE }) },
    links = { { 'tower_top', rb.D, 'tower_foot' } },
}
