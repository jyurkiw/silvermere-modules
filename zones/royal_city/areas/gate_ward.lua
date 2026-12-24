-- The Gate Ward (design/sub_zones.md, section 1): a triangle of streets between the two arms of the wall, with King's
-- Road up the middle. It lived off travellers.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.gate')
sm.require('packs.royal_city.monsters.folk')
sm.require('packs.royal_city.story.way_in')   -- the road leads on before the first room leads back
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'gate_ward', at = { 1, 14 }, z = 0,
    rows = {
        '          w   o A o   u o . B o u o   w',
        '          |   | | |   | |/  | | | |   |',
        '          W-,-,-;-,-,-,-.-,-;-,-;-,-,-w',
        '         /|   | | | |  /  | | |   | | |',
        '        w o   u o C o .   o D ,   u o w',
        '        |            /        |       |',
        '        W   u o E o .   F   u ; o o u W',
        '        |   | | | |/    |   | | | | | |',
        '        w-,-,-;-,-.-,-;-,-,-,-,-;-,-,-w',
        '       /  | | |  /  | | | |   |   | | |',
        '      w   o K o .   o H o u   ,   J o W',
        '      |        /              |      /',
        '      W c-c-c-.-,-,-;-,-,-,-;-,-w-w-W',
        '     /       /  | | | | | |    /',
        '    w o   L .   u M o o u o w-W',
        '    | |   |/               /',
        '    w-,-,-.-,-;-,-,-,-;-,-w',
        '    | |  /  |   |      /',
        '    W N .-P o   Q w-W-w',
        '   /   /         /',
        '  w S-.-R-T   w-W',
        '  |  /       /',
        '  w-.-U w-w-w',
        '   /   /',
        'Z-.-V-w',
        ' /|',
        'G Y',
    },
    legend = {
        ['.'] = { name = 'King\'s Road', spawn = c.FOLK, flags = SAFE, texts = {
            [[The King's Road is wide enough here for three wagons side by side, and has a row of posts down the middle to keep
              them apart. Grass grows round the posts. It has been cut with scissors.]],
            [[Iron lamps stand along both sides of the road, all of them lit, in broad day. A man with a ladder is going from
              one to the next to see that they're still lit.]],
            [[The paving is worn into two deep grooves, and both of them run to the gate. Children sail boats in them when it rains.]],
            [[A long blue banner hangs across the road from one roof to the other. WELCOME, it says, on the side towards the gate. The
              side you read when you're leaving has been painted out.]],
            [[The houses on the road are tall and narrow, with a hook over every door for an inn sign. There are signs on four
              of the hooks. The rest have washing.]],
            [[Notices are pasted along a wall here, one on top of another, as thick as a mattress. The top one is about lamp oil. All of them
              are signed by the same five names.]],
            }, details = {
            'Somebody has chalked a tally of days on the kerb, and given up at the corner.',
            'It smells of coal smoke, and of cabbage, and a little of drains.',
            'Two watchmen go by in step. They don\'t look down the side lanes.',
            'A shutter closes overhead.',
            'A bell strikes, up in the city, and everybody in the road stops to count it.' } },
        [','] = { name = 'Gate Ward Lane', spawn = c.hunt(4000, 4002), texts = {
            [[The lane runs between the backs of two inns that have gone out of business at the same time. A bar has been put across it at
              the height of your chest, with a slot in the post for pennies.]],
            [[Coach houses stand along the lane with their doors off. Somebody has been burning the coaches, a wheel at a time, and has left
              the gilt ones till last.]],
            [[Every ground-floor window in the lane is bricked up, and not by a bricklayer. An eye looks out through a gap, and then a
              rag is pushed in it.]],
            [[A line of saddles hangs from a beam, stiff and green. There's a card on them with a price, and another underneath that
              says ANY PRICE.]],
            [[The gutter down the middle of the lane is choked with straw and old labels: Silvermere, With Care, This Side Up. The names have
              all run.]],
            [[It's darker here than it ought to be. Somebody has laid planks from roof to roof, two floors up, and there's a chair on them,
              with a view of both ends.]],
            [[A door has been laid flat on two barrels for a counter, and money has been counted on it. There are little rings in the
              grease where the piles stood.]],
            [[The lane bends for no reason, round a mounting block that nobody has got on from for years. A dog has been tied to
              it. The rope has been chewed through.]],
            }, details = {
            'TOLL, says a board, in new paint.',
            'There\'s blood on the cobbles, and somebody has thrown sand on it, for manners.',
            'You can hear a dog breathing, and can\'t see it.',
            'Something has been dragged along here with its heels down.',
            'A lamp bracket has been pulled off the wall for the iron.',
            'A child\'s voice starts a song upstairs, and is hushed.' } },
        [';'] = { like = ',', spawn = c.lair(4000, 4002, 3) },
        w = { name = 'Under the Wall', spawn = c.hunt(4001, 4002), texts = {
            [[The wall goes up on one side like the end of the world, in blocks as long as a cart. No sun gets down here. The
              ground is soft, and things have been buried in it, not deep.]],
            [[Lean-tos stand against the foot of the wall, made of doors. There are eleven doors in this one. None of them opens.]],
            [[Pigs were kept here, until people stopped having anything to give a pig. The sties have been swept out, and there's bedding
              in them.]],
            [[Somebody has tried to dig under the wall. The hole is as deep as a man, and there's more wall at the bottom of it.
              A spade has been left standing in the clay.]],
            [[Initials have been cut in the wall as high as an arm can reach, and dates beside them. A few have ladders drawn under
              them. One has wings.]],
            [[A gutter comes out of the wall and drips into a row of pots. Each pot has a different name on it. One has been
              kicked over, and there are teeth on the ground.]],
            }, details = {
            'Boots go past, very slowly, a long way up.',
            'Rags have been stuffed in the arrow slits, from this side.',
            'It smells of wet dog.',
            'A spear has been driven into the ground with a helmet on it. The helmet has a bird in it.',
            'Moss has grown over everything to the height of your knee.' } },
        W = { like = 'w', spawn = c.lair(4001, 4002, 3) },
        o = { name = 'A House in the Gate Ward', spawn = c.HOUSEHOLD, texts = {
            [[One room, and everything in it is folded. The beds are folded, the table is folded, and a screen has been drawn over the
              stairs, where the lodgers were.]],
            [[This was a saddler's front shop. The bench is a bed now, and the horse's head from over the door has been brought in and
              given a hat.]],
            [[A family lives in what was an inn's coffee room. There are still bells on the wall for the bedrooms, each on its spring. One of
              them is trembling.]],
            [[A big clean kitchen with nothing on the shelves but paper, cut to look like lace. A row of ration tickets has been
              pinned along it, in order of colour.]],
            [[The room has been divided with chalk lines on the floor. Each part has its own stool and its own candle. In the middle there's a
              pan that everybody can reach.]],
            [[A loom takes up all the room there is. The cloth on it has been unpicked and woven again so often that it's no colour
              at all.]],
            [[Trunks are piled to the ceiling, with foreign labels on them. They were left by guests who went out for the day. The people here have
              never opened one. They've dusted them.]],
            } },
        u = { name = 'A Tollmen\'s Den', spawn = c.lair(4000, 4003, 3, 5), texts = {
            [[The family has gone, and quickly. There's a cradle with cudgels in it. The table has been set for cards, and
              everybody has cheated.]],
            [[Sashes hang drying on a line across the room. A slate on the wall has the names of the streets on it, and next to each what
              it's good for.]],
            [[Furniture is stacked against the window to be burned, and half of it has been. A strongbox stands open in the grate, with its
              lid bent back. It didn't belong to whoever opened it.]],
            [[The floor is deep in chewed bones and orange peel. Orange peel. Nobody in this ward has seen an orange for years.]],
            } },
        c = { name = 'Candle Court', spawn = c.HOUSEHOLD, texts = {
            [[A small court with a tree in it. The tree has been numbered, and there's a notice with the names of those who may sit
              under it, and when.]],
            [[Washing hangs across the court on five floors. All of it's grey, but for one red stocking, which has been given a line to
              itself.]],
            [[A stub of candle burns in every window of the court, though it isn't dark. It's for those who were outside, a woman says,
              when the gate was shut. She says it before you ask.]],
            } },
        G = N('gate_passage', 'Inside the Gate', [[The passage runs under the wall, forty feet of it, and ends in a gate of black oak. On this side it has four
              bolts, two bars, and a small wicket with a perfectly ordinary latch. Dust lies along everything but the latch. A road leads
              up into the city.]], { flags = SAFE }),
        Y = N('bar_room', 'The Bar Room', [[The great bar of the gate lies here on its trestles, a whole tree, squared and tarred. Forty men lifted
              it. Their names are on a brass plate, and somebody has been going along after them, one by one, with a small neat
              cross.]], { flags = SAFE }),
        Z = N('gatehouse', 'The Gatehouse', [[Pigeonholes go up to the ceiling on three walls, each with its street in gilt. All of them are empty, and all have been
              dusted. There's a counter with a brass bell, a stove, and a leather flap low in the wall with a basket under
              it.]], { who = 'quill', flags = SAFE }),
        V = N('wicket_yard', 'The Search Yard', [[Everything that came into the city was unpacked here and looked at. The long tables are still up. A last
              crate stands on one with its lid off: sea fish, once, for the palace. Nobody has had the authority to throw it
              out.]]),
        U = N('sorting_house', 'The Sorting House', [[Long racks fill the hall, with a bay for every town in the realm. The tollmen have been sleeping in them. A
              mattress lies across Silvermere, and somebody has been sick in the Fells. The royal horn still hangs over the
              door, too high to reach.]], { spawn = c.lair(4000, 4003, 4, 5) }),
        S = N('guard_room', 'The Watch House', [[Eight pegs, a rack for forty pikes with two pikes in it, and a cell with the door off. A map of the ward hangs over
              the fire. The lanes on it have been inked out, one at a time, till only the King's Road is left.]],
              { who = 'bram_colley', flags = SAFE }),
        R = N('post_stables', 'The Post Stables', [[Stalls for sixty horses, and it still smells of them, faintly, like a room where somebody used to smoke. A post
              coach stands in the middle with its lamps trimmed and its pole on the ground.]]),
        T = N('grey_stall', 'The Last Stall', [[The name over this stall is BUTTON. The straw is fresh. The saddle on the rail has been soaped this week, by somebody
              who couldn't think what else to do. There are oats in the manger, in a city where people are killed for
              oats.]]),
        N = N('travellers_rest', 'The Traveller\'s Rest', [[A long, low, shining room. The tables are laid for forty, with a sprig of something at each place, and there's
              a fire. A book lies open by the door for guests to sign. The last name in it is twenty-two years old.]],
              { who = 'nan_pottle', flags = SAFE }),
        P = N('toll_house', 'The Toll House', [[This was the king's toll house, and it has the lion over the hearth, with a hat hung on it. Sacks of pennies
              prop up the shelves. A counter runs across the room. On it lie a till, a ham bone and a strongbox with a dent in
              one corner.]], { spawn = c.den('hob_strake') }),
        Q = N('dog_house', 'The Widow\'s Kitchen', [[There are nine dog baskets round the walls, and a tenth in front of the fire with the widow's own cushion in it. The door is
              scored with claws to the height of a man's chest. On the outside.]], { who = 'hepsy_marl' }),
        L = N('wax_shop', 'The Wax Chandler\'s', [[Moulds hang here in rows, for candles as tall as a child. The vat's cold. There's a smell of honey, all the
              same, which has got into the beams and will be there when everything else has gone.]], { spawn = c.HOUSEHOLD }),
        M = N('barbers', 'Tuttle\'s Chair', [[A striped pole, a big chair with straps, and a shelf of jars with things moving in them. A sign says that wounds
              are dressed here at any hour, and that the barber has washed.]], { who = 'gate_healer', shop = 'gate_healer', flags = SAFE }),
        K = N('weavers_loft', 'A Weaver\'s Loft', [[The loft is hung with one enormous cloth, twenty feet of it. It has roads on it, hills, a sea with a ship. The weaver
              started on it to remember what the road looked like. The far end is all wall.]], { spawn = c.HOUSEHOLD }),
        J = N('bird_room', 'The Bird Room', [[Cages hang from every beam, and all the doors have been wired open. The finches go round and round the room, and come
              back, and sleep in the cages.]], { spawn = c.HOUSEHOLD }),
        H = N('schoolroom', 'The Ward School', [[Benches for thirty, and a globe with a sheet over it. The copybooks on the desks say, in thirty different hands,
              "There is nothing outside. There is nothing outside. There is nothing outsid."]]),
        E = N('map_shop', 'The Map Seller\'s', [[Coasts, passes and forests are pegged up to dry on strings. She has drawn a tree on the forest for each one that
              was ever there. The biggest map of all is on the back wall, with a curtain, and it's of the ward.]], { who = 'map_seller' }),
        F = N('boot_mender', 'The Boot Mender\'s', [[There's a row of travelling boots on the shelf, soled and waxed, with the tickets still on. None of them has
              been called for. The mender works on clogs now, at the back, and looks at the boots between one nail and the
              next.]], { spawn = c.HOUSEHOLD }),
        C = N('door_chapel', 'The Chapel of the Door', [[A small bare chapel built on to the side of the road, for those about to set out. People stopped here to ask for a safe
              journey. The candles are all lit. They've changed what they ask for.]], { flags = SAFE }),
        D = N('pawnshop', 'Ezra Coin\'s', [[Three brass balls, a grille, and a counter worn hollow by elbows. Wedding rings hang on a rail like fish. There's a wooden
              leg in the window, and a card on it that says it's been redeemed twice.]], { who = 'pawnbroker', shop = 'pawnshop' }),
        A = N('wall_stair', 'The Stair to the Wall', [[Stone steps go up inside the thickness of the wall, hollowed by soldiers' feet. The door at the bottom has been
              broken down from above. A sentry's supper stands on the first step, on a tin plate, and flies have the most of
              it.]]),
        B = N('ward_pump', 'The Ward Pump', [[A pump stands in the middle of the yard with a chain on its handle, and a padlock on the chain. A cup hangs beside it.
              The cup's chained too.]], { spawn = c.lair(4000, 4003, 4) }),
    },
    links = c.links('gate_ward'),
}
