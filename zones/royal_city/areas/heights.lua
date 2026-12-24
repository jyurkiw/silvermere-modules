-- The Heights (design/sub_zones.md, section 9): the avenue up to the palace, the lanes behind the great houses, the topiary gardens, and
-- the house of Verrel, where the ball hasn't stopped.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.heights')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'heights', at = { 41, 62 }, z = 0,
    rows = {
        '              t-t-T-t t-t-T-t-t',
        '                    |         |',
        '              t   t-t T t-t   T',
        '              |     | |   |   |',
        '              T-t t A-t-t t-t t',
        '                | |     |   | |',
        '              t T-t-t-T-t-t T-t',
        '              |           |   |',
        '              t-t-t-T-t   t-t-t',
        '                      |       |',
        '    B     C           t       t     n-N',
        '    |     |           |       |       |',
        'e-e-e-e-f-e-e-e-e-f-e-e-e-e-f-e-e-e-e-f',
        '|             |                   |   |',
        'e   h-h-h     e                   D   e',
        '|   | | |     |                       |',
        'e   h-H-h     e     i-i-i-i   G       e',
        '|     |       |     | | | |   |       |',
        'e     h       f     i-I-i-i   J       e',
        '|     #       |       #       |       |',
        '.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.',
        '|   |   |     |   |       #       |   |   |',
        '.   K   L     e   M     p-P-p     O   e   e',
        '|             |         | | |         |   |',
        'e             f         p-p-p         f   e',
        '|             |                       |   |',
        'e-e-f-e-e-e-f-e-e-e-f-e-e-e-f-e-e-e-f-e-e-e',
        '  |   |   |   |         #       |     |',
        '  Q   R   S   e       v-V-v     U     e',
        '              |       | | |           |',
        '              f     v-v-v-v-v         e',
        '              |     | | | | |         |',
        '              e     v-v-v-v-v   W-y-y-f',
        '              |     |   |   |     |   |',
        '              e     v-v-Z-v-v     y-y-e',
        '              |                       |',
        '              f-e-e-f-e-e-e-f-e-e-e-e-f',
        '                          |',
        '                          e',
    },
    ways = { ['#'] = rb.door{ bonus = 20 } },
    legend = {
        ['.'] = { name = 'The Lion Avenue', spawn = c.FOLK, flags = SAFE, texts = {
            [[Stone lions lie along both sides of the avenue, with their paws crossed. Each one's nose has been polished by children. The lions nearest to the palace haven't been
              touched at all.]],
            [[Lime trees in tubs are set out down the avenue. They're wheeled in at night, and counted. A watchman goes along with the last one, holding its hand, so to speak.]],
            [[A coach stands at the kerb with a crest on the door, and four footmen, and nothing between the shafts. They pull it round to the front at eight. The family gets out at the
              side.]],
            [[The paving has been scrubbed white. You could follow your own boot marks back down the hill to the gate. Somebody's already come out with a mop.]],
            [[Lamps on silver posts burn the length of the avenue, in the middle of the day, two and two. It's the oil that the lower city gave up a green ticket for.]],
            [[From up here all the roofs of the city go down like steps. You can't see any people. A brass plate points out the sights. The wall isn't on it.]],
            }, details = { 'Watchmen stand at every corner here, and they\'ve had breakfast.', 'It smells of pastry.', 'A string quartet\'s playing behind a curtain, and has lost the viola.',
            'Someone\'s laughing, a beat too late.' } },
        e = { name = 'A Mews Lane', spawn = c.hunt(4700, 4702), texts = {
            [[High garden walls run along both sides of the lane, with glass on top. The glass is bottle green, and set in patterns. There's a glove on it.]],
            [[The great houses turn their backs to the lane, and their backs aren't painted. Stucco's come off in sheets. Pots have been put under the drips.]],
            [[Kitchen doors open on to the lane. There's a line of silver covers put out on a step, polished. You lift one. Under it is half a boiled turnip, with a sprig of something.]],
            [[A sedan chair's been left across the way, with the curtains drawn. Somebody lives in it. There's a letter box.]],
            [[Coach houses, with the coaches gone, and a duelling floor marked out in each. The straw has been changed, but not in the one with the brown patch.]],
            [[Portraits are stacked along a wall, for burning, with the frames gone. A line of great-grandfathers looks at your knees.]],
            [[A gate stands ajar. There's a marble basin behind it with goldfish in, and a small, neat, hand-lettered sign: THE FISH HAVE BEEN COUNTED, CAROLINE.]],
            [[The lane's been swept and sanded, as they do for a duel. Two hats hang on a railing. There's no one here to wear the left one.]],
            }, details = { 'A blade is being tried on a stone, over and over.', 'A tin face looks out of a window, and draws the curtain.', 'Something spotted goes along the top of the wall.',
            'Music comes from across the avenue. It\'s the same tune as before.', 'There\'s a smell of hair powder.', 'A collar lies in the gutter, with four emeralds, and a gap.' } },
        f = { like = 'e', spawn = c.lair(4700, 4702, 2) },
        t = { name = 'The Topiary Gardens', spawn = c.hunt(4702, 4703), texts = {
            [[Clipped yew stands twice your height on both sides, so smooth that it might be painted. There's a small brass label on each. BEAR, says one. It isn't there.]],
            [[The walk opens on to a lawn with chessmen on it, cut from box. White's been playing by itself. A bishop has moved since you came in.]],
            [[A stone nymph stands in a green alcove. Something's trimmed her. It's been done quite kindly.]],
            [[Fallen leaves have been swept up here into a pile, and the pile's been clipped to look like a gardener.]],
            [[Rose hoops go over the path. The thorns are as long as a finger, and they've all got threads on them, in good strong colours. Livery, mostly.]],
            [[A maze begins here, by the board. They've grown the last corner shut. There's a skeleton in it, holding a guidebook.]],
            [[A pair of green swans float on a green pond. The pond's box hedge as well. The ripples have been done beautifully.]],
            }, details = { 'Snip, says something, on the other side of the hedge.', 'There\'s a paw print in the gravel, full of leaves.', 'A sundial\'s been grown over. It ticks.', 'The hedge has eyes cut in it. That\'s art.',
            'A pair of shears lies open on the path.' } },
        T = { like = 't', spawn = c.lair(4702, 4703, 2) },
        h = { name = 'Harcourt House', spawn = c.hunt(4700, 4702), texts = {
            [[Dust sheets cover the furniture in this room, and then you see there isn't any. The sheets have been held up with canes.]],
            [[The wallpaper's silk. It's been taken down as far as you'd see from the street, and it's being worn.]],
            [[A table for thirty is laid with wax food. It's been well made. There's a bite out of the peach.]],
            } },
        i = { name = 'Ormsby House', spawn = c.hunt(4700, 4702), texts = {
            [[The house is all stairs and looking glasses. A family's been painted on the wall of the dining room, eating. The family sits opposite, and does as they do.]],
            [[A row of bells hangs in the passage, with a name under each. MISS CLARA is ringing. It's been ringing for some time, by the state of the spring.]],
            [[All the servants' clothes have been laid out on a bed, with a face on top of each. There's a sum pinned to the last. It's what was owing.]],
            } },
        p = { name = 'Penhallow House', spawn = c.HOUSEHOLD, flags = SAFE, texts = {
            [[Plain, clean, and cold as a well. The Penhallows sold the silver in the first winter, and the soup went down to the Warrens in the coach.]],
            [[A long gallery with one picture left. It's a goose, in a coronet. There's a story about it, and the butler will tell you, if you let him start.]],
            } },
        v = { name = 'The House of Verrel', spawn = c.hunt(4700, 4702, 3), texts = {
            [[Candles by the thousand, and gilt, and a floor like water. Couples in masks turn about it to a tune that they've stopped hearing. Look down. They're in list slippers, and the slippers
              are worn through.]],
            [[A long table runs the length of the room, and it's covered in oranges. They've been built into a pyramid. The ones at the bottom are blue.]],
            [[Looking glasses face each other across the room, and the ball goes on in them for ever. In the furthest one, very small, somebody has sat down.]],
            [[Footmen stand round the wall, a yard apart, with a dish each. When the clock strikes they all take one step to the left.]],
            [[A cloakroom, with four hundred cloaks. The tickets go back twenty years. A few of the cloaks have still got a hand in the pocket.]],
            }, details = { 'The band hasn\'t blinked.', 'Somebody curtsies to you, and can\'t get up.', 'There\'s a spot of blood on the parquet, and it\'s been danced through.', 'A jewelled cat is asleep on a sideboard, on a ham.' } },
        V = N('verrel_hall', 'The Hall of the House of Verrel', [[Two staircases come down like arms to meet you. A herald in a tin mask bangs his staff and gives out your name. It's not your name. It's somebody's who came last year, and
              he's still on the list.]], { spawn = c.lair(4700, 4704, 3, 5) }),
        Z = N('verrel_ballroom', 'Lady Verrel\'s Ballroom', [[A great round room, all glass, right up into the dome. Two masks hang in the light in the middle, a gold and a silver, on one hand. She's dancing. The floor's got a pattern of roses, and it's been kept clean but for the
              cracks.]], { spawn = c.den('maud_verrel') }),
        H = N('harcourt_stair', 'The Harcourt Stair', [[A marble stair goes up for two floors, and then stops. They've been burning it from the top. The family comes down it every evening at eight, from the step it's got to.]], { spawn = c.lair(4700, 4704, 2, 5) }),
        I = N('ormsby_salon', 'The Ormsby Salon', [[Everybody in this room is holding perfectly still. It's a tableau. It's called Plenty. The girl with the sheaf of wheat's crying, and nobody will tell her that it's over.]], { spawn = c.lair(4700, 4704, 2, 5) }),
        P = N('penhallow_parlour', 'Lady Isaura\'s Parlour', [[A small room in the front of a big house, with a real fire, and one good chair, set square to the window. Out over the roofs there's the wall, and past that a thread of road going up a hill.
              The glass has been wiped so often that it's thin.]], { who = 'isaura_penhallow', flags = SAFE }),
        A = N('hedge_heart', 'The Shears', [[A ring of yew, cut into giants with their hands joined. In the middle there's an iron table with tea on it for two, and tools laid out in a row. One of the giants has let go.]], { spawn = c.lair(4703, 4703, 3) }),
        B = N('gardeners_ladder', 'The Head Gardener\'s Shed', [[Flowerpots, twine, a kettle, and a tall ladder, that goes up through a hole in the roof. The door's been barricaded with a roller. There's a row of small trees on the sill, learning to be ducks.]], { who = 'silas_thorne', flags = SAFE }),
        C = N('orange_house', 'The Orangery', [[A house made of glass, very hot, and every tree in it's bare. Each has a tag for the fruit, and the tags have a price. A bed's been made up behind the stove, and there's a knife under the pillow.]], { spawn = c.lair(4700, 4702, 2) }),
        D = N('state_mint', 'The Treasurer\'s Office', [[A small neat house, with a brass plate and no windows on the street. Ledgers for the poor, the watch and the army lie open on the desk. They've been ruled off, all on the same page, with PAID.]], { spawn = c.lair(4701, 4704, 2, 5) }),
        G = N('statue_garden', 'The Garden of Statues', [[Marble generals stand about in the grass. There's a plinth with only feet on it, and a stump of horse. A bed of black tulips has been planted round, and nobody'll say by whom.]]),
        J = N('fountain_court', 'The Dolphin Court', [[A dolphin spouts into a shell. The water's clean, and tastes of nothing. There's a grille over it with a lock, and a chain on the lock, and the watchman has the key round his neck on the way home.]]),
        K = N('jeweller', 'The Jeweller\'s', [[Everything in the window is paste. The real ones were sold for flour. The jeweller says it's the same cut. "They only wear them for each other," he says.]], { spawn = c.HOUSEHOLD }),
        L = N('pastry_cook', 'The Pastry Cook\'s', [[Swans made of sugar, and a castle with a cream moat. A footman's boxing them up. The flour bin's got a lion on it. SEED, it says.]], { spawn = c.HOUSEHOLD }),
        M = N('dancing_master', 'The Dancing Master\'s', [[An empty room with a rail. He comes in, and bows, and gives a lesson to eight pupils who aren't there. "Better, Miss Clara," he says.]], { spawn = c.HOUSEHOLD }),
        O = N('penhallow_door', 'The Goose Door', [[A plain front door with a goose for a knocker. The step's been cleaned by somebody whose knees hurt. A butler stands on it with a tray.]], { who = 'butler_grice', flags = SAFE }),
        Q = N('mask_maker', 'The Mask Maker\'s', [[Faces hang on the wall in rows, tin, silver and gold. They've all got the same smile. She did a sad one, once. She had to give it back the money.]], { spawn = c.HOUSEHOLD }),
        R = N('wine_vault', 'A Wine Merchant\'s Vault', [[Racks run back into the dark, all numbered. The bottles are full of water, coloured with beet. There's a tasting going on. "Bold," says somebody.]], { spawn = c.lair(4700, 4702, 2) }),
        S = N('fencing_school', 'The Fencing School', [[Swords in a rack, chalk on the boards, and a dummy on a spring, with the face of the Harbourmaster. Somebody has written the scores up. It's ten-nil to the dummy.]], { spawn = c.lair(4701, 4701, 3) }),
        U = N('fernery', 'The Fernery', [[A glazed cave with a drip, and forty kinds of fern. The spotted cat's bed's in the corner, on a heap of ladies' shoes. All the shoes are for the left foot.]], { spawn = c.lair(4702, 4702, 2) }),
        W = N('watch_barracks', 'The Heights Watch', [[There are eighty watchmen in here, with stew. It's the whole of the watch that you've been wondering about, in one room, with its boots off. They look into their bowls.]], { flags = SAFE }),
        y = { name = 'The Officers\' Row', spawn = c.HOUSEHOLD, texts = {
            [[A neat small house, with a sword over the hearth. The Warden-General gave it to him, the officer says, for not going down an alley.]],
            [[There's a blue cloak on the hook, brushed, and four children on the floor doing sums with real beans.]],
            } },
        n = N('west_belvedere', 'The Belvedere', [[A little round temple on a mound, with a seat, for looking at the view. The view's been bricked up. They've painted it on the bricks, without the road.]]),
        N = N('swallow_tower', 'The Swallow Tower', [[Mud nests are packed under the eaves of the tower, hundreds of them. Somebody comes here to sweep the floor, and leaves one feather on the sill. There's straw in the nests. It's oat straw, and fresh.]]),
    },
    links = c.links('heights'),
}
