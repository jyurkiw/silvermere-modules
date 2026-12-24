-- The moor and its circles (design/sub_zones.md, 5): two rings of standing stones, and somebody who hasn't finished turning into one. For 36 and 37.
--
-- The big ring's t, twelve and a middle; the small one's n, eight and a middle. Three ways lead on from here: down to the heather, west to the
-- screes, and north to the tarn that nobody mentions.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.circles')
local zone, N = c.zone, c.named

local MOOR = {
    [[Brown moor, and white grass combed all one way. A stone stands by itself in it, a bit taller than you'd like, with the grass worn off round its foot. It has its back to you.]],
    [[There's a pool here, black, with the sky in it. When you bend over it you see yourself, and a stone behind you. You look round. It's a good way off. It was a good way off.]],
    [[The peat's been walked into steps. They go up and over the rise. They're a yard and a half apart, and quite fresh, and square.]],
    [[Two stones lean together with a third laid over them. It's shelter. There's a bed of dry grass in it, and a peg to hang things on. Whoever it was hung up his boots, and went out in the rain without them.]],
    [[Cotton grass, white, acres of it. It all nods. It leaves off nodding in one place, over there, and then that place moves along.]],
    [[There's a row of nine small stones here, in a line, going from knee high to nothing. It looks like a family. The littlest has been given a daisy chain. It's still fresh.]],
    [[Wind, and more wind. You can see the whole of the fells from here: the farms like a cloth, the cliffs like a torn edge, and up under the snow somebody's chimneys.]],
    [[A track goes along between the bogs, on bundles of heather. It was laid by somebody who knew. The bundles are new for the first part. Then they're old. Then there's a hand, brown, holding up the last of them.]],
    [[The hollow here's full of mist, right up to the brim, as flat as milk. The stones stand in it to their necks. They look like people at the baths, who've all just stopped talking.]],
    [[Something's been counting. There are scratches along this stone in twelves, over and over, and each twelve's been crossed out. Lower down it just says WHICH.]],
}
local MOOR_D = { 'You\'ve a feeling of being waited for, politely.', 'A curlew goes over, and says the only thing it knows.', 'There\'s a hum, so low that you thought it was you.', 'The mist comes up to look, and goes back.',
    'You counted those stones. You\'re nearly sure that you did.', 'Water moves about under the moss, looking for your boots.', 'Nothing here casts quite enough shadow.' }
local RING = {
    [[One of the twelve. It's twice as high as you, broad at the shoulder, and if you stand close there's a place where it goes in for a neck. There's a ring on it, of gold, grown half under.]],
    [[This one leans on its hand. You can't see it from the front. You have to come round by the side, and there it is, the elbow, and the knee, and the weight of the head.]],
    [[A stone with a crown. It's only a course of white quartz, going round the top. It might be chance. The next one has it too.]],
    [[The grass is short here inside of the ring, and there are flowers left at the foot of the stone, a jar of beer, a cheese rind. The beer's flat. It's twenty-two years flat.]],
    [[There's lichen all down this one, grey and gold, in the shape of a beard. Under it, if you scrape, there's the corner of a smile. He'd thought of something.]],
    [[Someone has slept against this stone, not long ago, and small. They've left a crust and a button, and a drawing of a bridge done with a finger in the mud.]],
}
local SMALL = {
    [[A lesser ring, of eight, all of them slender, and turned a little to each other, as if someone had just said something. There's wool wound round this one's shoulder. It's been darned.]],
    [[This stone's got a bird's nest in the crook of it, lined with white hair. It's warm. The stone's warm, too, on the one side.]],
    [[There's a loom weight at the foot of this one, and a comb you could rake a garden with. The grass is flat in front, where people sit to ask it things.]],
    [[Someone's planted snowdrops round this one, in a circle, and then forgotten where to stop. They've gone all the way down the hill.]],
}

zone:area {
    id = 'circles', at = { -18, 26 },
    rows = {
        '    m-m-M-G-m m  ',
        '    |    \\|   |  ',
        'm-M m-m-t-t-t m  ',
        '  |   | |\\|/| |  ',
        'E-m-m-m t-T-t-m  ',
        '|   |   |/|\\|    ',
        'm L-m-M t-u-t-M  ',
        '|/  |  \\  |   |  ',
        'm   m-m-m-m-W-m  ',
        '|   |   |  \\  |  ',
        'm-n-n-n-m m-m-m  ',
        '| |\\|/|   |   |  ',
        'M-n-S-n m-M-P m  ',
        '  |/|\\|  \\|  \\|  ',
        'm-n-n-n-m-m-m-m  ',
        '|   |    \\|   |  ',
        'm-m-M   m-m-m-A  ',
    },
    legend = {
        m = { name = 'The Moor', texts = MOOR, details = MOOR_D, spawn = c.hunt(5300, 5301) },
        M = { like = 'm', spawn = c.lair(5300, 5309, 2) },
        t = { name = 'The Ring of Twelve', texts = RING, details = MOOR_D, spawn = c.lair(5300, 5302, 2) },
        n = { name = 'The Ring of Eight', texts = SMALL, details = MOOR_D, spawn = c.lair(5301, 5302, 2) },
        T = N('thirteenth_ring', 'Inside the Twelve', [[You're standing in the middle of the ring, and it's very quiet. Twelve stones, all round, looking in. No, that's thirteen. Twelve. In the turf there's a white block with a 23 on it, that doesn't belong here, and some
          of the grass near it has been trodden flat. In a square.]], { spawn = c.den('the_thirteenth') }),
        u = N('orms_stone', 'The Newest Stone', [[This is the last of the twelve, and there's hardly any lichen on it. It's sitting with its chin in its fist. There's a cartwheel's mark on the brow, where something used to be worn. On its knee, in a jar, there are twenty-two hazelnuts,
          one for every winter.]]),
        S = N('singers_stone', 'The Hollow Stone', [[In the middle of the eight there's a stone with a hole through it. The wind goes in at one side and a note comes out at the other. If you put your ear there you can hear that it's words, or it was, before it got slow.]],
            { spawn = c.lair(5302, 5302, 2) }),
        L = N('old_beras_seat', 'Old Bera\'s Seat', [[There's a hump out here by itself in the wind, all grown over, with a shawl on. You take it for a stone, and then for a shed. It's a lap. Somebody has left a pie on it, with a cloth over the top.]], { who = 'old_bera' }),
        W = N('the_wives', 'The Three Wives', [[Three stones stand close together, with their heads in. It's the only talk going on in the whole moor. If you walk between them they don't stop, exactly, but it's plain that they were speaking of you.]],
            { spawn = c.hunt(5302) }),
        P = N('the_liar', 'The Liar', [[A low flat stone, with an arrow cut in it, and THIS WAY. There's a bog where it points. There are eleven hats in the bog. The arrow's been cut very deep, and the edges are worn, as if someone had leaned on it to laugh.]],
            { spawn = c.lair(5301, 5301, 3) }),
        A = N('moor_foot', 'The Edge of the Moor', [[Heather behind, moor in front. The nearest stone's got a hand-print on it, giant's size, worn smooth. They touch it as they go by. It's at the level of their hips, and so it's just about where you'd take your hat off.]]),
        E = N('moor_edge', 'Where the Moor Breaks Off', [[The moor ends here all at once, in a brown lip of peat, and the hill goes on without it in grey stones. There's a cairn with a feather in it as long as your arm. Below, something shouts, and something bigger shouts back.]],
            { spawn = c.hunt(5300) }),
        G = N('moor_north', 'A Way That Isn\'t Worn', [[There's a path north from here, and nobody uses it. The grass has closed over. The stones on both sides of it have been turned about, some time or other, with a good deal of work, so as to be facing the other way.]]),
    },
    links = c.links('circles'),
}
