-- The Warrens (design/sub_zones.md, section 5): the poor quarter, all alleys, with one lamp-lit court in the middle of it.
-- Everybody in it who's under twenty-two was born with the gate shut.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.warrens')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'warrens', at = { 31, 46 }, z = 0,
    rows = {
        'o-a-a   o l-a-a-A   o-a-l     l',
        '    |   |     |         |     |',
        '  o a-l-a     a-a-l u-o a-a-B a',
        '  | |         | | |   | |     |',
        'a-l-a o-l   o-a-o a-a-l-o l o-l',
        '    |   |       | |       |   |',
        'o o-a-l-a-a-l-a-c-c   a-u-a-a-a',
        '|   |   | | |   | |   |       |',
        'a-C a   o D o c-E-c-c a-a-o l a',
        '|   |       | | | | | |     | |',
        'l-a-a-l-a-a-a-c-c-c-c-l o   a-F',
        '  |     | |     |   |   |   |',
        '  o u   o l   o a   a-a-a-a-l-o',
        '  | |   | |   | |   |       |',
        'a-a-l-a-a-a-a-l-a-a-a   o G a',
        '|     |             |   | | |',
        'o H   o l u-o I l   l-a-a-l-a-l',
        '  |   | |   | | |             |',
        'a-l-a-a-a   l-a-a-a-o   J     a',
        '        |         |     |     |',
        '  o-o-l-a-a     o-l-a-a-a-a-l-a',
        '      | | |       |     |     |',
        'u-a-a-a-o-a-K-a-l-a-a   o     o',
        '    |     |         |   |     |',
        'o-o l o-o-a-a   o-o l-a-a-a-a-a',
        '| | |       |     |           |',
        'l-a-a-a L-o-l-a-a-a-a-u   o M a',
        '      |           |   |   | | |',
        'o   o-l-a-a-a   u-a o-a-l-a-a-a',
        '|           |     |       |   |',
        'a-a-l-a-o-o-a-a-a-l-a-l-o-a-o-l',
    },
    legend = {
        a = { name = 'An Alley in the Warrens', spawn = c.hunt(4400, 4403), texts = {
            [[You could touch both walls here with your elbows. The houses have grown out over your head until they meet, and somebody's put a bed in the join.]],
            [[The alley's paved with doors. They've been laid flat over the mud, with the numbers up: 9, 14, 32. Something knocks on 14, from below.]],
            [[Washing's strung across, layer over layer, so that you walk bent double through wet grey shirts. One of them has somebody in it.]],
            [[A black feather has been nailed over each door along here. One door hasn't got one, and hasn't got any glass in its windows either, or a roof.]],
            [[The alley goes up nine steps, along a yard, and down nine steps. A plank's been laid across, for people in a hurry.]],
            [[A gutter runs down the middle, and the bridges over it are single bricks. Boats made of walnut shell go down it with a candle end in each. It's somebody's
              birthday.]],
            [[A blind wall, with a rope up it, knotted for climbing. All round the foot of it are the marks of people who have practised.]],
            [[Old bedsteads have been wired together to shut off half of the alley. There's a boy behind them, with a bell. He looks you over, and rings it
              twice.]],
            [[Somebody has dug up the cobbles in a neat square, planted cabbages, and sat up with them all night with a cudgel. The cudgel's here. The cabbages
              aren't.]],
            [[The walls sweat. Moss has been let grow on one in the shape of a tree, and there's a bench in front of it.]],
            [[A chimney has come down across the way, a long time ago, and people live in it.]],
            [[Every window's stuffed with rags, and every rag's a different colour. When the sun gets down here, at noon, for as long as it takes to say so, it's like a
              church.]],
            }, details = {
            'A caw comes from the roofs. It isn\'t a crow\'s.',
            'There\'s a smell of gin and wet plaster.',
            'You hear running feet, over your head.',
            'Somebody\'s baby laughs, and somebody\'s doesn\'t.',
            'A rope end hangs from a beam, tied in a careful knot.',
            'WE SEE, says the wall. The eye\'s well drawn.',
            'A penny lies in the middle of the alley. It\'s on a thread.',
            'Drops fall from somewhere, and they\'re red. Someone\'s dyeing a skirt.',
            'A shape on the corner bows, and isn\'t there.' } },
        l = { like = 'a', spawn = c.lair(4400, 4403, 2) },
        o = { name = 'A Room in the Warrens', spawn = c.HOUSEHOLD, texts = {
            [[Eleven people live in one room, and they've got it down to an art. Six are asleep. When you come in two get up to make space, and two get into the
              bed.]],
            [[There's nothing in here but a stove and a chair. The chair's got the date on it. They'll burn it on the last day of the year, and make
              another.]],
            [[A family's making matches at a table, with yellow fingers. They glow, a little, when the door's shut. The children think that everybody does.]],
            [[Someone has built a whole street in this room from bits of box, with lamps in, and a shop. It's for the old man in the bed, who used to live in it.]],
            [[This one has a carpet. It has a clock. It has a black feather on the mantelpiece, under glass, and nobody in the room will look at you.]],
            [[The floor above has been taken out, so that the room's twice as high as it's wide. They keep a kite in it.]],
            [[A schoolmistress has nineteen pupils, and one slate. It goes round. The one who has it is writing WHAT IS A HORSE.]],
            [[The corner of the room's curtained off, with a bucket under a drip. The drip's got a ticket. It's let to the people next door.]],
            } },
        u = { name = 'A Crows\' Roost', spawn = c.lair(4400, 4404, 2, 5), texts = {
            [[A long table with twelve cloaks on twelve chairs, a goose on a dish, and a chandelier. It was the Bishop's chandelier. The rest of the alley's having
              nettles.]],
            [[Ropes, grapples and soft boots are laid out in order on a rug. A plan of the Heights hangs over them. The houses that have paid are marked with a
              feather.]],
            [[This is where they keep whatever they haven't sold. A stuffed bear, two harps, somebody's leg, and a barred box with a boy in it. He says that he's fine.
              He's on a wage.]],
            } },
        c = { name = 'Lamp Court', spawn = c.FOLK, flags = SAFE, texts = {
            [[Forty windows look down on the court. People bring their chairs out here in the evening. Nobody pulls a knife in Lamp Court. There isn't a rule about it. It's
              only that Mother Rook lives here.]],
            [[Iron brackets stand out from the walls for lamps that went for scrap. There's the one lamp, up at a window on the third floor, and it's
              enough.]],
            [[Children have chalked a map of the realm on the flags, from what they've been told. The sea's in the middle. There's a dragon in Silvermere, and a very big
              pie.]],
            } },
        A = N('gin_house', 'The Drunk and Sleeping', [[A gin house, with straw. You pay a penny for the gin and a penny for the straw. Those who can't stand have been leaned up in rows, by height, with their hats
              on.]], { spawn = c.lair(4400, 4403, 3) }),
        B = N('rag_shop', 'The Rag Shop', [[It's rags to the ceiling, sorted by how many times they've been sorted. An old man lies at the bottom, somewhere, and calls out prices.]], { spawn = c.HOUSEHOLD }),
        C = N('tansys_room', 'Tansy Rook\'s Room', [[One room, whitewashed, with a window that looks down on a wash-house and the mouth of a drain. A lamp stands on the sill. Beside it are twenty-two wicks, in a row, trimmed down to
              nothing.]], { who = 'tansy_rook', flags = SAFE }),
        D = N('lamp_well', 'The Dry Well', [[A stone well with an iron lid. The lid's been shoved off. There are rungs going down, and a rag tied to the first. The air that comes up is warm, and you'd rather it
              wasn't.]], { spawn = c.lair(4400, 4403, 2) }),
        E = N('halters_yard', 'Halter\'s Yard', [[A scaffold fills the yard, clean and well kept, with a new rope on it and thirteen steps. Chairs have been set out in front. They're good chairs, all different. Somebody has been
              watering the geraniums.]], { spawn = c.den('jack_halter') }),
        F = N('fight_cellar', 'The Fight Cellar', [[A pit with a sand floor and rails round it. Names are chalked on the wall with odds against them, and the names are all animals but for one. It's "The Baker's Boy", and he's
              favourite.]], { spawn = c.lair(4400, 4404, 3, 5) }),
        G = N('doctor_fens', 'Doctor Fen\'s', [[A scrubbed table under a skylight. A chart of the Warrens hangs on the wall with a pin in it for each cough. The pins are all along the line of the wells.]], { who = 'herbalist_fen', flags = SAFE }),
        H = N('warrens_soup', 'The Soup Kitchen', [[A shed with two tables. One's for soup and one is for stitches, and there's a queue at each. They keep them apart since the mistake.]], { who = 'soup_sister', shop = 'soup_kitchen', flags = SAFE }),
        I = N('under_stair', 'Under the Stair', [[The stair goes up to nothing. Under it is a curtain, and behind the curtain are a lot of things that belong to other people, very neatly put away.]], { who = 'fence_nib', shop = 'fence', flags = SAFE }),
        J = N('rooks_kitchen', 'Mother Rook\'s Kitchen', [[A stove as big as a cart, with a line of small socks over it, forty at least. There are children under the table and in the cupboards. The kettle's been on the boil since before the gate was
              shut.]], { who = 'mother_rook', flags = SAFE }),
        K = N('rookery_stair', 'The Rookery Stair', [[An outside stair goes up the end of a house, and past the top of it, on props. Feathers lie on every tread. Somebody has sawn halfway through the ninth, and chalked a small cross on it, for
              friends.]], { spawn = c.lair(4400, 4404, 2, 5) }),
        L = N('pocket_school', 'The School of Pockets', [[A coat hangs from the ceiling, sewn all over with little bells. A line of children wait their turn at it. The silence is remarkable.]], { spawn = c.HOUSEHOLD }),
        M = N('wall_born_house', 'The Wall-Born', [[Everyone in the house is under twenty-two. They have a picture of a cow, and are arguing about how big it would be. One of them's got his hand flat, a foot off the
              floor.]], { spawn = c.HOUSEHOLD }),
    },
    links = c.links('warrens'),
}
