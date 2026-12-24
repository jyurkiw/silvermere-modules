-- The hill king's hall (design/sub_zones.md, 10): the court under the snow, the sheds, the long hall, the king. For 41 and 42.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.hall')
local zone, N = c.zone, c.named

local NOISE = { 'A cheer goes up, indoors, and some of the roof comes down.', 'Somebody\'s dropped a plate. It goes round and round for a good long time.', 'You can smell ox, whole, and onions, sacks.', 'A drum starts. It\'s only a man coming downstairs.',
    'Snow slides off a gable, the size of a street.', 'There\'s singing, and a pause, and one voice, saying that it wasn\'t like that at all.' }
local COURT = {
    [[Snow, trodden to ice, with frozen boot-marks in it that you climb in and out of. There are walls on both sides, a hundred feet high, with the shutters all open, and orange light, and shadows going over it.]],
    [[There's a row of barrels here for catching the rain, and each of them's a tower off somebody's castle. One's still got a weathercock. One's still got a window, and there's a face at it, painted, but it gave you a turn.]],
    [[They've been throwing things for sport. There's a line scratched in the ice, and some boulders, a long way off, and an ox, further. A peg marks the best of them, with a name on it: ORM. They've crossed it out.]],
    [[Icicles hang off the eaves to the ground like a row of organ pipes. A small giant has been licking one. You can see how high up he gets, and how much further he's meant to go.]],
    [[An alley goes behind the kitchens, all bones. There's a cat-flap in the door, with a bar across it on the inside. It's for keeping the cat in, by the scratches.]],
    [[A stack of doors is leaning here, for firewood, from every farm for thirty miles. They've numbers on, and knockers. One of them has a bit of holly still nailed up, twenty years brown.]],
}
local FIELD = {
    [[There's nothing here but snow, going up, with a wind on it that takes your breath and doesn't give it back. Below, very small, all lit up in the evening, are the farms, the moor, the black lines on the heather.]],
    [[A track goes round the hall in the snow, as deep as a ditch. It's where the king takes his walk. He's gone round, and round, and round, and in the one place he's stopped each time to look down at the circles.]],
    [[There's something under the snow here, tall, sitting. They've put a tarpaulin over it. It's one who went up to have a think and only got this far. There's a sign, NOT TO BE SPOKEN TO. K. SKARN.]],
}
local SHED = {
    [[The mammoth shed's as long as a church, and as cold. They stand in a row, swinging, all in time, and the chains go up and down. There's a bucket for each. The bucket could hold a wedding.]],
    [[Harness, on hooks, made out of anchor cable. A white stone's been dragged through here, by the groove in the floor. Something's been and trodden very carefully on the foot of everybody who was pulling.]],
    [[There's straw here, a haystack's worth, and in the middle of it there's a young one, not much bigger than a house, with its trunk round a rag doll. It's asleep. You go on by the wall.]],
}
local INNER = {
    [[The long hall goes up into smoke. The beams are whole trees, with the bark on. There's a table to either side that you could sail a ship under, and giants along it with their elbows out, and the noise is like a landslide being told a joke.]],
    [[You go along under the bench, between the boots. A dog's down here, asleep, as big as an inn. There's gravy coming down, a slow drop at a time, and each drop is a bath.]],
    [[Shields hang all along the wall, and they're doors, and tables, and the sides of carts. FOURWAYS CARRYING CO., says one. There's a good fire under them, burning a church.]],
}

zone:area {
    id = 'kings_hall', at = { -58, 44 }, z = 1,
    rows = {
        '    n   K   v          ',
        '    |   |   |          ',
        'x-X-o-o-H-O-o-o        ',
        '|   |  /|\\    |        ',
        'S   o H-h-H   o-q-q    ',
        '|   |  \\|/    |   |    ',
        'x-x-o-O-H-o-o-O-q Q    ',
        '    |   |     |        ',
        '    m-m h   j-j        ',
        '    |   |              ',
        '    m-M C-O            ',
        '        |  \\           ',
        '        o   o-O-o      ',
        '        |   |    \\     ',
        '        o-O-o     o    ',
        '                  |\\   ',
        '                  e-o  ',
        '                     \\ ',
        '                      g',
    },
    legend = {
        o = { name = 'The King\'s Yard', texts = COURT, details = NOISE, spawn = c.hunt(5700, 5703) },
        O = { like = 'o', spawn = c.lair(5700, 5703, 2) },
        x = { name = 'Above the Hall', texts = FIELD, details = { 'It\'s so cold that it\'s stopped being weather, and it\'s more of a place.', 'Snow blows off the top of the hill, like a flag.', 'There\'s a red light on the cloud, over to the east, slow, like breathing.' },
            spawn = c.lair(5701, 5703, 2) },
        X = { like = 'x', spawn = c.lair(5701, 5701, 3) },
        S = N('skarns_seat', 'Where the King Stops', [[There's a rock here with the snow brushed off. You can see straight down on the circles. There's a gaming board been set out, on a stump, one side of it, and nobody's playing the other. A grey stone king's on it by himself. He's had his crown bitten.]],
            { spawn = c.lair(5703, 5703, 2) }),
        m = { name = 'The Mammoth Shed', texts = SHED, details = NOISE, light = -40, spawn = c.lair(5701, 5701, 2) },
        M = { like = 'm', spawn = c.lair(5701, 5709, 2) },
        q = { name = 'The Meat Sheds', light = -40, texts = {
            [[Carcasses hang here from hooks, in rows, cold blue and quite clean. Oxen, and deer, and things with too many feet. There's a clerk's desk, and a list, and at the bottom it says SHORT, 1 CALF, ASK ODD.]],
            [[The cheeses are kept in here. There's twenty-two years of them. They've bought them, and taken them, and had them sent. He's tried every one, and he's written up under each, NOT THE SAME.]] }, details = NOISE, spawn = c.lair(5700, 5702, 2) },
        Q = N('the_larder', 'The Lock-Up', [[There's an iron grille across this one. They keep the ale here, and people. The straw's old, and there's nobody in it now. They'd cut the days on the wall, and then a cow, very well, and then they'd written, for somebody to find, TELL ANNIS THE HORSE WAS FROM BOTH OF US.]],
            { light = -40, spawn = c.lair(5700, 5709, 2) }),
        j = { name = 'The Skalds\' Room', light = -20, texts = {
            [[The skalds sleep here, in a heap, in their cloaks. There's a slate with today's song on it. The king's been through it with a wet thumb. MORE ABOUT MY LEGS, he's written.]],
            [[A harp stands by the wall, with the strings off. It's a bed. Somebody's kept the pillow. Behind it on a nail there's a thing out of another age, a little wooden whistle, and a song pinned to it, only one line. MIDWINTER, it says. THE DWARVES'.]] },
            details = NOISE, spawn = c.lair(5702, 5702, 2) },
        C = N('the_wicket', 'The Kitchen Wicket', [[The great doors are shut, for the warmth. This is where the scraps go out, and the cats go in. Some child has chalked a line up the doorpost each year with a date, eleven feet, twelve, thirteen. SKARN, it says. Against the last there's a big thumb-mark, and GOOD LAD.]],
            { spawn = c.lair(5700, 5703, 2) }),
        n = N('west_tower', 'The West Tower', [[A tower with no stair in it. They just reach. There's a rope for you, with knots in, that somebody's prisoner made out of his shirt. At the bottom there's the rest of him. On the sill there are three wild geese's eggs, being kept warm in a helmet.]],
            { spawn = c.lair(5703, 5709, 2) }),
        v = N('east_tower', 'The East Tower', [[It's full of white stones, or it was meant to be. It says so on a plan on the wall: a chair, a bed, a bath, all to be cut out of bridge. They got one up here. It took eleven men, and four mammoths, and he put his feet on it, and lost interest.]],
            { spawn = c.lair(5700, 5709, 2) }),
        H = { name = 'The Long Hall', texts = INNER, details = NOISE, spawn = c.lair(5700, 5709, 3) },
        h = { like = 'H', spawn = c.lair(5700, 5703, 3) },
        K = N('skarns_throne', 'The King\'s End', [[There's a chair here made of doors, forty of them, with all the knockers polished. Before it's one white block, with a 21 on it, and it has taken a shine, from heels. There's a second chair, next to it, a good deal older, turned to the wall. No one's allowed to dust it. Somebody has.]],
            { spawn = c.den('king_skarn', 10) }),
        e = N('coat_room', 'The Coats', [[Cloaks hang here on antlers, each one a small dark wood to walk in. One has a mouse's nest in the pocket. One has a little yellow scarf pushed down behind it where nobody'd see, with the name-tape cut out.]], { spawn = c.hunt(5700) }),
        g = N('stair_head', 'The Top of the Two Stairs', [[The two stairs come up side by side into the snow, through one door. It's got a big handle, and under it a small one. There's a bench by it, with a step up. They'd have sat there, those that brought the rent, and those that came down to meet them, and changed their boots.]]),
    },
    links = c.links('kings_hall'),
}
