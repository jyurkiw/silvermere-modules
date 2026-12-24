-- The burned heather (design/sub_zones.md, 3): a hillside with two very straight lines across it. For 33 to 35.
--
-- b's the burnt ground, and it makes a cross. The lines are where she's flown (events/flight.lua burns them again).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.heather')
local zone, N = c.zone, c.named

local HEATHER = {
    [[Heather to the knee, purple on top and brown underneath, and the wind going over it in long strokes, like a hand on a cat. You can see for thirty miles from here. So can anything else.]],
    [[A sheep track goes along the slope, one foot wide, and in no hurry. There's wool on the sprigs. It isn't this year's.]],
    [[A shooting butt, or a shepherd's windbreak: four courses of stone in a half circle, with the open side downhill. Someone's turned it round. The open side used to face up.]],
    [[Bilberries grow here, and somebody's been eating them, by the bush. There's blue on the grass. There's a blue pawmark, too, going along beside the track that you came by.]],
    [[The hill makes a step here, and there's a spring coming out from under it, very cold, with a tin cup on a chain. The cup says PLEASE. It's been left tidy.]],
    [[Larks go up. You can't see them, only hear them, all over the sky, one above another. Every few minutes they leave off, all of them, for about as long as you'd hold your breath.]],
    [[Beehives stand in a row, out of the wind, eight of them, and there's a gap for one more. There's a big bootprint in front of the gap, and the grass is trodden, as if somebody had stood and dithered.]],
    [[From here you can make out the road, away over the gorge, and a cart on it. It's stopped. A little man's got down, and he's looking at where the bridge isn't.]],
    [[The heather's been cropped as short as a carpet, in a round, and there's a flat stone in the middle of it with a wolf's hairs along the top. It's a good place to watch a road from.]],
    [[There are poles here, set upright, forty paces apart, to mark the way in snow. Each has a rag on it. After the fifth they're charcoal.]],
}
local HEATHER_D = { 'A grouse goes up from under your boot, swearing.', 'The wind drops, and you find that you\'ve been leaning on it.', 'A cloud\'s shadow comes up the hill towards you, takes a look, and goes by.',
    'There\'s smoke, far off, in a straight line along the ground.', 'Someone\'s whistling for a dog, a long way away.', 'You can smell honey, and under it, burning.', 'Two grey ears go down behind a rise.' }
local BURNT = {
    [[Nothing's left but black stalks and grey ash, in a strip fifty paces wide. The edges are as straight as if they'd been ruled. On both sides there are flowers right up to the line.]],
    [[The rock's run here, like wax, and set. There's a grouse in it, walking, every feather. It's very fine work. It took about a second.]],
    [[You're going along in the middle of the burn, in ash to the ankle. It keeps footprints. There are yours, and a wolf's, and the shepherd's, and his don't come from anywhere.]],
    [[Here was a sheepfold. The walls are standing, and they're glass on the one side. The sheep are along the bottom of the wall, in a row, like loaves.]],
    [[The burn goes over a wall without stopping, and there's a bite out of the top of it. A new green shoot has come up in the ash, just one. Somebody's put a ring of pebbles round it.]],
    [[Small fires are still going under the ground here, in the roots. It's warm to stand on. In the evening, if you go up the hill and look, it must be like a town.]],
}
local BURNT_D = { 'Ash blows along the line, all in the same direction.', 'A black stalk goes tink, and falls.', 'It\'s quiet. No bird sings over it.', 'The ash is warm.', 'You find that you\'re walking with your shoulders up.' }
local ROCKS = {
    [[Grey rocks stand up out of the hill in a heap, like something that's been put down to be sorted out later. There are dens under them, and bones outside of the dens.]],
    [[A slab leans on another slab, with room to sit out the rain. Somebody has done so, for years: there's a shelf, and a candle end, and tally marks, in sevens. They stop on a Thursday.]],
    [[The top of the tor's been worn in a seat, a big one. From here you look straight down on the tollhouse and its thirty feet of street. Whoever sits here has left cherry stones, as large as eggs.]],
    [[Two rocks make a gate, and the path squeezes through. There's grey hair on both sides of it, at the height of your belt. On the left it's as high as your chin.]],
}

return zone:area {
    id = 'heather', at = { -17, 17 },
    rows = {
        '        h-h-A-h-b    ',
        '       /  |  \\  |    ',
        '    h-h-H h k b-h    ',
        '    |    \\| |/| |    ',
        '  p-h-h-h-h-b-H h-H  ',
        '  |   |    /|   |    ',
        '  p-P h-H b h-h-h-k  ',
        '  | | |  /|   |   |  ',
        'b-b-b-b-B-W-b-b-B-b-b',
        '|   |  /| |   |   |  ',
        'h-h h b h K-k-h-h h-h',
        '|   |/| |   |   |   |',
        'D-H-b h-h-h h-H-h-h-h',
        '| |/|     |     |   |',
        'h-b h-k-K-h-h-h-h H-h',
        '|/|   |   |   |     |',
        'b h-h-h h-H-h-h-s-h-g',
        '  |     | |   |      ',
        '  H-h-h-h h-k-h      ',
        '    | |   |          ',
        '    h h-h-h-h        ',
        '      |   | |        ',
        '      h-H h-h-h-l    ',
    },
    legend = {
        h = { name = 'High Heather', texts = HEATHER, details = HEATHER_D, spawn = c.hunt(5100, 5101) },
        H = { like = 'h', spawn = c.lair(5100, 5101, 2) },
        b = { name = 'The Burned Line', texts = BURNT, details = BURNT_D, spawn = c.hunt(5101, 5102) },
        B = { like = 'b', spawn = c.lair(5102, 5102, 2) },
        k = { name = 'Among the Grey Rocks', texts = ROCKS, details = HEATHER_D, spawn = c.hunt(5100) },
        K = { like = 'k', spawn = c.lair(5100, 5109, 2) },
        p = { name = 'The Peat Cuttings', texts = {
            [[Somebody cut peat here, in neat black steps, and stacked it to dry. It's drier than they wanted now. It's a wall of ash, still with the spade marks in it, and it'll keep that shape until you breathe.]],
            [[The cuttings are full of brown water. A row of spades has been left standing in the bank, all at the same slant, and there's a dinner in a cloth beside each.]] },
            details = BURNT_D, spawn = c.hunt(5101, 5102) },
        P = { like = 'p', spawn = c.lair(5101, 5101, 2) },
        g = N('heather_gate', 'Above the Hurdle', [[The hill starts in earnest. On the left hand it's purple, on the right hand it's purple, and in front, a long way up, there's a black line right across it that no one has mentioned. The wind has an edge.]]),
        l = N('heather_low_gate', 'The Cattle Track', [[The mud's all feet: cows', going up, and boots', going up, and a drover's, running. There's nothing coming down. A child's painted a sign, on a slate, BUTTERCUP CAME BACK, and she's drawn the ribbon.]]),
        s = N('scare_giant', 'The Scarecrow', [[A scarecrow stands in the heather, thirty feet high, in a real coat. The people from the carts put it up, to look like a bigger giant. It's got a pumpkin for a head. The giants have given it a hat.]],
            { spawn = c.hunt(5100) }),
        A = N('heather_top', 'The Last of the Heather', [[The heather stops, and a brown moor starts, and there are people standing about on it. You wait for one of them to move. It's some time before you're sure that they're stones. It's some time after that before you're not.]]),
        D = N('drove_gate', 'The Drove Road', [[A walled road as wide as a field goes west along the hill. The walls come up to your hat, which is to stop the cattle. Someone has gone along the top of them leaving the marks of an elbow.]]),
        W = N('ashmanes_ring', 'Where the Lines Cross', [[Two burned lines meet here, and all the ground's gone to a red-brown brick for a stone's throw round. In the centre there's a wolf's bed, a hollow, and it's glowing, faintly, like a forge that somebody's banked.]],
            { spawn = c.den('ashmane') }),
    },
    links = c.links('heather'),
}
