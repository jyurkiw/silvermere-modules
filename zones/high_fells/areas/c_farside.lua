-- The far side (design/sub_zones.md, 2): the tollhouse, and those who were on the wrong side of the bridge when it went.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.people')
local zone, N = c.zone, c.named
local SAFE = { 'Protected' }

zone:area {
    id = 'farside', at = { -8, 8 },
    rows = {
        '    E G',
        '    | |',
        '  B-O-s',
        '  | |\\|',
        'P-M-C-T',
        '| | |/|',
        'W-y-l-S',
    },
    legend = {
        S = N('far_stump', 'The Far Stump', [[The road starts again here at a stump of white stone, as if it had only stopped to do up a boot. A brass plate says TOLL. A lamp stands on the other side of the gorge, on a shelf, and there's one on this
          side as well now, on a pole, but nobody over there could see it for the tollhouse.]], { flags = SAFE }),
        l = N('masons_door', 'The Masons\' Door', [[A low iron door stands open in the side of a bank, with the top of a ladder behind it. NO THROUGH ROAD, it says, on the inside. There's a wheelbarrow growing cabbages.]]),
        T = N('tollhouse', 'The Tollhouse', [[It's a square white house with a gate across the front, and the gate's been painted this spring. A table of tolls hangs by it. The king on it's twenty-two years younger. He has a fine moustache, which was put on
          afterwards by a child.]], { who = 'rafe_tollen', flags = SAFE, commands = c.reads('table', { 'Foot or hoof, twopence a leg. A cart, sixpence. A giant, by arrangement.', 'A dog, nothing. A goose, a halfpenny, and it must walk.' }) }),
        C = N('far_cross', 'The Turning Place', [[Carts used to turn here to wait for the bridge. Eleven of them still are. They've had roofs put on, and chimneys, and a street has happened between them, about thirty feet long. Someone's sweeping it.]]),
        M = N('stotes_cart', 'Jess Stote\'s Cart', [[The side of a cart lets down on chains to make a counter. Grey mail hangs from the hood, hundreds of small rings, and it moves when there isn't any wind. A sign says that credit's for people with a bridge to
          go home over.]], { who = 'jess_stote', shop = 'stotes_cart', flags = SAFE }),
        s = N('wennas_porch', 'Sister Wenna\'s Porch', [[She has the porch of the tollhouse, with a curtain across it. There are pots of something yellow, and a tin bath. A row of people's eyebrows has been drawn on a card, so as to be able to put them back
          where they were.]], { who = 'sister_wenna', shop = 'wennas_porch', flags = SAFE }),
        G = N('small_graves', 'The Other End of the Street', [[Nineteen graves, with white stones off the road at the head of each. They've left space. The last is only a year old. It's got a good view of the gorge, and the road on the other side of it, going home.]]),
        O = N('far_street', 'The Thirty-Foot Street', [[The carts stand close on both sides with their curtains drawn. There's a boot-scraper and a street lamp, and a small shrine to Saint Somebody with his nose gone. A bucket stands full of arrows, with their points
          up, like umbrellas.]]),
        B = N('bunk_carts', 'The Bunk Carts', [[Three carriers' carts have been knocked into one long room, with bunks in it, and a stove at the end that's never been let out. Someone's stitched HOME, SWEET over the door, and stopped, to have a think.]],
            { who = 'annis_tollen', flags = SAFE }),
        P = N('the_pens', 'The Pens', [[Hurdles, and then a wall inside of the hurdles, and then a ditch inside the wall. There are forty-one cows in the middle of it, facing outward. They've each got a name on a board, over the manger, and there are forty-nine
          other boards.]], { who = 'colm_drover' }),
        y = N('far_yard', 'The Yard', [[Muck, and hens, and a cartwheel being a table. Two gateposts have been put up on the road out west, and there's no gate. There've been six. They were taken off one at a time, neatly, by the hinges.]]),
        W = N('west_hurdle', 'The West Hurdle', [[A hurdle on two pegs is all there is between here and the hill. The heather comes down to it, purple and brown, and the wind comes down through the heather. A path goes up northwest. There are cattle tracks on it, going
          one way.]]),
        E = N('north_hurdle', 'The North Hurdle', [[They keep a brazier burning here, and a bell. Past the hurdle the hill goes up, black in some places and purple in others, with a very straight line between the two. Nobody's put a seat so as to look at it. They've
          put one so as not to.]]),
    },
    links = c.links('farside'),
}
