-- The Market (design/sub_zones.md, section 2): the great square with the Bread Hall and the Weigh House over it, the
-- granary to the north, and the lanes behind the stalls.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.market')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'market', at = { 10, 30 }, z = 0,
    rows = {
        '      o-.   g-g-G-g-g-Y-g   ,-o-o',
        '        |   |         | |   |',
        '        .-o g-g-g-g-g-g g u-;-o   ,',
        '        |   | |   |   | |   |     |',
        '      u .-A g-g g-g-g g-g B-,-C o-,',
        '      | |         #         |     |',
        '    ,-;-.-,-,-;-,-,-,-;-,-,-,-,-;-,',
        '    |   |   | |   | |   | | | |   |',
        '    o   .   D o   E o   u F ; o   ,',
        '        |                   |     |',
        '  o-u-o-.-o-o I J K L M   o-,-H o-,',
        '        |     | | | | |     |     |',
        ',-,-;-,-.-o N-m-m-m-m-m-O o-,-o u-;',
        '|       |     | | | | |     |     |',
        ';-o   o-.   P-m-m-m-m-m-Q u-;   o-,',
        '|       |     | | | | |     |     |',
        ',-,-;-,-.-.-.-m-m-R-m-m-.-.-.-.-.-.',
        '  |   | | |   | | | | | | | | |   |',
        '  o   u . S   m-m-m-m-m-T o , U   ,',
        '        |     | | | | |     |     |',
        'V-o-o-o-.   W-m-m-m-m-m-Z   ,   o-;',
        '        |     | | | | |     |     |',
        'o-o-o-o-.-u   a-a-a-a-a   o-;-o o-,',
        '|       |     |       |     |     |',
        'u   o   .   b a f d e a o   , o   ,',
        '|   |   |   | | | | | | |   | |   |',
        ';-,-,-,-.-,-;-,-,-,-;-,-,-,-,-,-;-,',
        '| | |   |   | | |   |   | | |   | |',
        'o u o   .   u h o   ,   u o ,   o o',
        '| | |   |           |       |     |',
        'c-c-c-c-.-o   o-o-;-,-;-o   ,-u   o',
    },
    ways = { ['#'] = rb.door{ bonus = 20 } },
    legend = {
        ['.'] = { name = 'Market Street', spawn = c.FOLK, flags = SAFE, texts = {
            [[Market Street is swept twice a day. The sweeper has a glove on one hand, and picks things up with it, and looks at them, and puts
              some in his pocket.]],
            [[The shop fronts are painted green and gold, and the windows are full of wax fruit. A child has its nose against the glass. So has a
              grown man.]],
            [[A line of people stands along the wall, two and two, with baskets. It goes round the corner. None of them seems to know what's at the
              front.]],
            [[Two watchmen lean on their pikes under a lamp, where everybody can see them. They're looking at the lamp.]],
            [[The street has a gutter of cut stone down each side, fit for a palace. Somebody has set rows of leeks in it, and put a wire
              round them.]],
            [[A cart goes by with a tarpaulin roped down over it. Everyone in the street watches it all the way to the corner. Nobody says a
              word.]],
            [[There's a crier's stone at the edge of the pavement, worn into two footprints. The crier's standing in them. He opens his mouth,
              looks at his paper, and shuts it again.]],
            }, details = {
            'BREAD: THURSDAY, a board says. It doesn\'t say which.',
            'There\'s a smell of baking, and it makes people walk faster.',
            'Somebody has drawn a loaf on the wall, with rays coming out of it.',
            'A dog on a very short string is being taken home.',
            'The cobbles are clean enough to eat from, and somebody has.',
            'A ration ticket blows by, and three people put a foot on it.' } },
        [','] = { name = 'A Lane Behind the Market', spawn = c.hunt(4100, 4103), texts = {
            [[The lane runs along the backs of the shops, between doors with no handles. Chalk marks have been put by some of them: a cross, a
              ring, a ring with a cross in it.]],
            [[Handcarts are drawn up nose to tail, covered in sacking. One has a leg hanging out of it. The leg moves up a little, out of
              sight.]],
            [[There was a fish stall here. The slab's still wet. The man leaning on it has never sold a fish in his life, and he isn't
              trying to look as though he had.]],
            [[White dust lies along the lane in a thin line, as if a sack had had a hole in it. It goes under a gate. The gate's nailed
              up.]],
            [[Empty crates have been piled into a wall, with a place to look through, and a stool behind it. A plate with half a pie on it has been left
              on the stool. It's a pork pie.]],
            [[The lane is roofed with canvas from the old stalls, all patched together, red and white and blue. It makes everybody's face the
              wrong colour.]],
            [[Hooks hang on chains from a beam across the lane, where the butchers used to be. They've been polished by something, at about the
              height of a neck.]],
            [[A scale has been drawn on the wall in charcoal, one pan up and one down, and a man hanging from the higher end. Under it: SHORT WEIGHT
              TULLY SAYS.]],
            [[Barrels are stacked against the back of the granary. The bungs have been drawn, and rats go in and out of them on business.]],
            }, details = {
            'Somebody whistles, two notes, and it\'s answered from a roof.',
            'A rat goes past with a crust, and is followed by a boy.',
            'The mud is full of small, neat, running feet.',
            'You can hear counting, behind a wall.',
            'A knife has been stuck in a doorpost, with a list on it.',
            'There\'s a purse in the gutter, inside out.',
            'A shutter has been propped open the width of an eye.' } },
        [';'] = { like = ',', spawn = c.lair(4100, 4103, 3) },
        m = { name = 'The Great Market', spawn = c.FOLK, flags = SAFE, texts = {
            [[The square's as big as a field, and laid out with brass studs for four hundred stalls. There are nineteen. They've been spread out, to look
              like more.]],
            [[A woman is selling one egg. It's on a velvet cushion. There's a crowd round it, and she's telling them about the hen.]],
            [[This is where the cattle were sold. The iron rings are still in the ground. A man has tied his chair to one, so that he can go and
              look at the egg.]],
            [[The stall here sells string. It's good string. It's been a good many other things.]],
            [[Pigeons used to be the trouble with the Great Market. There's one, high up on the Weigh House roof, and people keep looking at
              it.]],
            [[A preacher has got up on a barrel to tell the crowd that hunger is good for them. He's fatter than they are. They've begun to
              notice.]],
            [[A stall has jars of earth on it, with labels: from Silvermere, from the Mere, from the Red Valley. A penny to smell. An old woman has her eyes shut
              over the last one.]],
            [[The paving's worn into a hollow, where the queue for the Bread Hall has stood. You could follow it across the square in the dark.]],
            }, details = {
            'Voices are kept low here, and it sounds like the sea.',
            'Four soldiers in black gloves are standing by the granary doors.',
            'A fiddler\'s playing something quick, very slowly.',
            'Somebody is asking the price of a turnip, and is told it, and laughs.',
            'The clock on the Weigh House is right.' } },
        a = { name = 'The Buttermarket Arcade', spawn = c.FOLK, flags = SAFE, texts = {
            [[Stone arches run along the south side of the square, with a bench in every one. The butter women sat here. One still comes. She has a pat of
              something yellow, and says it's been in the family.]],
            [[The arcade's floor is black marble, and as slippery as its name. The pillars are carved with cows. Children have never known what
              they were, and have given them names.]],
            [[A row of old men sit under the arches playing at chess for potatoes. The potatoes are the same three that they had last
              winter.]],
            } },
        g = { name = 'The Royal Granary', spawn = c.hunt(4101, 4103, 3), texts = {
            [[The bins go up into the dark on both sides, each as big as a house, and EMPTY has been painted across every one. Your boots crunch. It's
              wheat.]],
            [[A gallery of ladders and trapdoors hangs over the floor. Somebody has greased the hinges. Grain has sifted down through the boards, and lies in
              little cones.]],
            [[Sacks are piled here to the beams, stencilled SEED and SAND and PLAGUE - DO NOT OPEN. One has split. It's the best white
              flour.]],
            [[A hoist hangs over an open bin. The rope's new. There's a boot in the bin, with the toe up, in what looks like oats.]],
            [[The air's thick and gold, and tickles. A notice says that a naked light in here will be hanged. A lantern stands next to it, lit, with a
              pack of cards.]],
            }, details = {
            'Something heavy runs along a beam.',
            'There are carts drawn up inside, with muffled wheels.',
            'You could feed the ward on what\'s been swept into the corner.',
            'A tally has been cut on the post. It goes up, and not down.' } },
        o = { name = 'A House off the Market', spawn = c.HOUSEHOLD, texts = {
            [[A shopkeeper's parlour, with the shop's whole stock on one shelf: a comb, two buttons and a very good hat.]],
            [[Six chairs stand round a table laid with six plates, and on each there's a printed picture of a dinner. The family has just sat
              down.]],
            [[The walls are papered with ration tickets, all of them used. From a little way off it makes rather a pretty pattern.]],
            [[There's a window box in here instead of outside, with a lock on it. One tomato is coming along.]],
            [[This was the corn merchant's house. You can see the marks of pictures on the walls. The present people have chalked in what they think was
              in them.]],
            [[A row of weights sits along the mantelpiece. The biggest is being used to hold down the lid of a saucepan. The lid's moving.]],
            [[Someone has kept bees, in here, in the grate. There's a smell of smoke and clover. It's the only house in the street with a guard on the
              door.]],
            [[An old couple sit on either side of a cradle with a cheese in it. They stop rocking when you come in.]],
            } },
        u = { name = 'A Shut-Up Warehouse', spawn = c.lair(4101, 4104, 3, 5), texts = {
            [[It says TO LET outside. Inside there are sacks to the ceiling, a lamp, and a table with a set of false weights and a set of files.]],
            [[The windows have been boarded from within. Hams hang in the dark, a hundred or more, like bats. The floor's been swept, so that a footprint
              would show.]],
            [[Barrels have been rolled across the back door. A man's name and street are chalked on each, and a sum, and most of the sums have been
              doubled.]],
            [[A millstone turns by itself in the middle of the floor. Then you see the mule, and the sacking on its feet. What it's grinding is
              chalk.]],
            } },
        c = { name = 'Tally Court', spawn = c.HOUSEHOLD, texts = {
            [[Ladders go up all round the court to little doors, where the market porters live. A pulley has been rigged across it for sending round
              the pan.]],
            [[The court's wall is one great tally of debts, in chalk. When it rains everybody comes out and holds up oilcloth.]],
            [[A pump, a bench and a goat. The goat has a watchman of its own, and he's got a cushion.]],
            } },
        G = N('granary_floor', 'The Threshing Floor', [[This is the middle of the granary, where the sheaves came in. EMPTY says a banner, from one side to the other. Under the
              banner is a hill of wheat, twice your height, with a plank path up it and a shovel at the top.]],
              { spawn = c.lair(4101, 4104, 4, 5) }),
        Y = N('counting_room', 'The Counting Room', [[One side of the room is all ledgers. The other's open to a bin, and wheat has slid through it over the floor, the stove and
              the legs of the desk. A quill stands in the wheat. On the desk lies a page with a single line: "Stock in hand,
              nil."]], { spawn = c.den('factor_mould') }),
        A = N('empty_measure', 'The Empty Measure', [[An alehouse with a good fire and no ale. People come anyway, and order it, and the landlord brings them a mug and takes their
              money. They sit and look into it.]], { spawn = c.HOUSEHOLD }),
        B = N('no_meat', 'The Butcher\'s', [[The rails are bare, and the blocks are scrubbed white. A single sausage hangs in the window under a glass dome. The butcher says that
              it's not for sale. It's for morale.]], { spawn = c.HOUSEHOLD }),
        C = N('candle_seller', 'The Candle Seller\'s', [[Candle ends are sorted here by length, in pigeonholes. The longest is as long as your thumb. A card says, FROM THE PALACE.
              It's been bitten.]], { spawn = c.HOUSEHOLD }),
        D = N('seedsman', 'The Seedsman\'s', [[A wall of two hundred little drawers, with the names on them in brown ink: marrowfat, scarlet runner, long red. They're empty, but for
              one. The seedsman stands with his back to it.]], { spawn = c.HOUSEHOLD }),
        E = N('corn_exchange', 'The Corn Exchange', [[Under a dome with painted sheaves, forty dealers in black coats are shouting prices at each other. There isn't any corn. They've
              been buying and selling the same sack since the spring, and two of them are ruined.]], { flags = SAFE }),
        F = N('market_potter', 'A Potter\'s Shop', [[Shelves of bowls, each a little smaller than the last. The potter says that a small bowl looks fuller. She's working on one the
              size of an acorn.]], { spawn = c.HOUSEHOLD }),
        H = N('ration_office', 'The Ration Office', [[A rail, a grille, and nine windows. Eight of them say CLOSED. The queue for the ninth has got blankets with it, and a man selling
              places. A sampler hangs on the wall: BE CONTENT.]], { flags = SAFE }),
        I = N('bread_hall', 'The Bread Hall', [[A hall like a church, with a counter where the altar would be. The loaves come out on Thursdays, four hundred of them, under guard. The
              stone in front of the counter is worn as smooth as a step.]], { flags = SAFE }),
        J = N('oddies_bakery', 'Oddie\'s Bakery', [[Four ovens, and three of them are cold. The fourth is just warm enough to lean on, and there's a line of neighbours leaning on
              it. The troughs have been scrubbed so often that the wood's gone furry.]], { who = 'wat_oddie', flags = SAFE }),
        K = N('weigh_house', 'The Weigh House', [[A beam as long as a ship's yard hangs from the roof, with a pan on either end that would take an ox. The pans are level. A motto
              runs round the wall: A POUND IS A POUND.]], { who = 'joan_tully', flags = SAFE }),
        L = N('kings_counters', 'The King\'s Counters', [[Green marble, brass rails, and a door behind them as thick as a mattress. The ceiling's painted with a lion lying down on a heap
              of money. He looks as if he can't get up.]], { who = 'market_banker', shop = 'highcrown_bank', flags = SAFE }),
        M = N('clerk_market', 'The Clerk of the Market', [[A small office with an enormous chair in it. Rules hang on every wall, in frames: no ox to be sold after noon, no eel to be sold as
              two eels. A line has been drawn through "ox".]], { who = 'percival_rudge', flags = SAFE }),
        N = N('wheatsheaf', 'The Wheatsheaf', [[The Wheatsheaf had eighty beds, and a dinner that people wrote home about. The menu's still up. A crowd stands in front of it, reading it
              aloud, with their hands folded.]], { flags = SAFE, spawn = c.HOUSEHOLD }),
        O = N('apothecary', 'The Apothecary\'s', [[Bunches of something grey hang from the ceiling, and drop bits in your hair. A stuffed crocodile has been taken down and boiled. The
              hook's still there, and a label.]], { who = 'apothecary_moss', shop = 'apothecary', flags = SAFE }),
        P = N('cutlers', 'Harl the Cutler\'s', [[Swords lie on dark blue cloth, edge up, not touching. There's one lamp, and it's been set so that it runs along all of them like a finger. It's
              very quiet in here.]], { who = 'cutler_harl', shop = 'cutler', flags = SAFE }),
        Q = N('armourers', 'Vane and Daughter', [[Mail hangs on wooden men along the wall, all with their arms up, as if they'd been caught at something. AND DAUGHTER has been added to the
              sign in brighter paint.]], { who = 'armourer_vane', shop = 'armourer', flags = SAFE }),
        R = N('market_cross', 'The Monument', [[A bronze horseman stands on a block of granite in the middle of the square. His name has been filed off the plate, and his badge. They
              couldn't reach the horse. It's a black horse, and it's looking at the gate.]], { flags = SAFE }),
        S = N('cookshop', 'Bet\'s Cookshop', [[A long table, a longer bench, and a pot. People eat with one arm round the bowl. Nobody has left anything on a plate in here for so long that the dog has
              moved out.]], { who = 'cook_bet', shop = 'cookshop', flags = SAFE }),
        T = N('news_stand', 'The Newsmonger\'s Corner', [[Broadsheets are pegged along a string, six to a row. Each has the gate on it, in a woodcut, and something different on the far side:
              graves, whales, a flag, a man with a very large bill.]], { who = 'kit_larkin', flags = SAFE }),
        U = N('puppet_theatre', 'The Puppet Theatre', [[A little stage with a painted wall across the back. There's a door in the wall, and every play that they do in here ends when somebody's
              about to open it.]]),
        V = N('dry_fountain', 'The Dry Fountain', [[Four stone fishes stand on their tails round a dry basin. The water was turned off to save it. Someone has had the grating off the middle, and a
              cold smell comes up, with a rope going down into it.]], { spawn = c.lair(4100, 4103, 3) }),
        W = N('stocks', 'The Stocks', [[There are places for six. The sign has the offences on it: Hoarding, Muttering, Climbing. A cushion's been left in the end one by a
              regular.]], { flags = SAFE }),
        Z = N('auction_rooms', 'The Auction Rooms', [[Dead people's things are sold here. It's a big room, and it's full. A man with a hammer is saying, "Going, going," with a pair of child's
              boots on the block, and nobody will look at him.]], { flags = SAFE }),
        b = N('button_shop', 'The Button Shop', [[Buttons, in jars, by the thousand. The owner sorts them all day. When the jars are full he tips them out, and begins with the
              blue.]], { spawn = c.HOUSEHOLD }),
        f = N('mercers', 'The Mercer\'s', [[Bolts of cloth are shelved to the ceiling, and nearly all are black. Below them is one shelf of blue, for scholars, who wear out at the
              elbow and never at the knee.]], { who = 'mercer_pim', shop = 'mercer', flags = SAFE }),
        d = N('hatter', 'The Hatter\'s', [[There are travelling hats in the window, wide in the brim, for sun and rain. A card says, FOR WEAR INDOORS.]], { spawn = c.HOUSEHOLD }),
        e = N('ribbon_shop', 'Ribbons and Mourning', [[Half the shop's ribbons, in every colour, and half is crape. The crape's half is worn down to the boards, and the ribbon half has still got its
              varnish.]], { spawn = c.HOUSEHOLD }),
        h = N('pie_house', 'The Pie House', [[The pies are very good here, and very cheap, and nobody will say what's in them. The cook has a great many cat's collars on a nail. She says that she's
              fond of cats.]], { spawn = c.lair(4100, 4102, 2) }),
    },
    links = c.links('market'),
}
