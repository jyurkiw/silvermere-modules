-- The Temple Quarter (design/sub_zones.md, section 6): the great temple, its cloister and gardens, the pilgrims' streets to the north,
-- and the field with four thousand graves in it.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.temple')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'temple', at = { 46, 42 }, z = 0,
    rows = {
        '      A     u     s     u   o C o',
        '      |     |     |     |   | | |',
        '  s-s-t-s-s-s-t-s-s-s-t-s-s-s-s-t-s-s',
        '  |     | |         | |     |     | |',
        '  s     s D         s E     t     o s',
        '  |     |           |       |       |',
        '  t   o s     u F   s     G s   o   s',
        '  |   | |     | |   |     | |   |   |',
        '  s-s-s-t-s-s-s-t-s-s-s-t-s-s-s-t-s-s',
        '  | |   |   |     |     |     |     |',
        '  s H   s   I     s     J     s     s',
        '  |     |         |           |     |',
        '  y-y-y-y-y-y-y-y-y   k k L k M     s',
        '  |     |         |   | | | | |     |',
        '  z-z-z-N-z-z-z-z-z n-n-n-n-n-n-n p s',
        '  | | | | | | | | | | | | | | | | | |',
        '  .-.-.-.-.-.-.-.-.-O-n-n-P-n-n-n-Q s',
        '  | | | | | | | | | | | | | | | | | |',
        '  z-z-z-z-z-z-z-z-z n-n-n-n-n-n-n R s',
        '      |       |     |     |     |   |',
        '  v-V-v-v v-V-v-v   c-c-c-c-c-c-c   s',
        '  |     |       |   |     |     |   |',
        '  V v-v v-V v-v T   c     U     c   s',
        '  |   |   |   | |   |     |     |   |',
        '  v-v-V-v-v-V-v-v   c-W   h   a-c a-s',
        '    |           |   |           |   |',
        '  V v-v Y v-v V-v   c         a-c a-s',
        '  |     |   |   |   |           |   |',
        '  v-v-V-v-v-v-v-V   c-c-c-c-c-c-c   s',
        '  |                 | | | | | | |   |',
        'v-v                 a a a Z a a a S-s',
    },
    legend = {
        s = { name = 'Pilgrims\' Way', spawn = c.hunt(4500, 4503), texts = {
            [[The street's lined with shops that sold candles, medals and small tin legs. A tin leg creaks on its hook. The shutters are down, and there are knee marks
              worn in the kerb.]],
            [[A shrine stands at the corner, with a saint in it who's lost both hands. People have tied gloves on to him. One pair's a lady's, and quite new.]],
            [[The paving here was laid for people on their knees. It's smooth and shallow, and gives under your boots like the bottom of a bath.]],
            [[Lodging houses run along one side, each with a text over the door. KNOCK, says one. It's been bricked up.]],
            [[A stone channel runs down the middle, with holy water in it, by the smell. A toad sits at the bottom, looking blessed.]],
            [[Black ribbons were put on every door in one week, and never taken off. They've gone green. When the wind blows, the whole street ticks.]],
            [[The wall of the temple field goes along the way for a hundred yards. Someone has rested a ladder on it, on the inside. The rungs are clayey.]],
            [[Alms boxes stand at every other door. All have been levered open, and mended, and levered open again.]],
            }, details = {
            'There\'s chanting, and it breaks off to argue.',
            'A spout is missing from the gutter above, and there are claw marks where it sat.',
            'Someone\'s sobbing, on one note, without stopping for breath.',
            'Candle grease has run down the wall in long fingers.',
            'A black veil goes round the corner ahead.',
            'It smells of incense, and of the thing incense is for.',
            'Fresh earth has been trodden along the way.' } },
        t = { like = 's', spawn = c.lair(4500, 4503, 2) },
        ['.'] = { name = 'The Cypress Walk', spawn = c.FOLK, flags = SAFE, texts = {
            [[Two lines of black cypress lead up to the temple's west front. It's the quietest road in the city. Even the watch take their helmets off, and use them to
              sit on.]],
            [[White gravel's raked into lines down the walk every morning. There's one set of footprints. They go up to the temple, and stop, and they're a child's.]],
            [[Benches have been let into the hedge, each given in memory of somebody. The same name's on six of them. She must've liked sitting.]],
            } },
        z = { name = 'The Garden of Names', spawn = c.HOUSEHOLD, texts = {
            [[Low hedges run round beds of white stones. There's a name painted on each. The gardener turns them over, a bed a day, so that they all get the
              sun.]],
            [[A row of rose trees has been pruned down to the knuckle. Paper's tied to them, instead of flowers. They're all requests.]],
            [[The grass is cut so short that you can see the earth. A tortoise is going across it. It's older than the wall, and it's been let go where it likes.]],
            [[A sundial stands in the middle of the bed. I COUNT ONLY THE BRIGHT ONES, it says. It's clouding over.]],
            [[A widow is planting an onion on a very small grave. She looks round to see that nobody's watching, and pats it down.]],
            } },
        y = { name = 'A Pilgrims\' Lodging', spawn = c.HOUSEHOLD, texts = {
            [[A long whitewashed room, forty beds in it, and a text at the head of each. The present tenants have hung blankets between. It's a street, now, with
              corners.]],
            [[This lodging was for pilgrims from the Mere. There's a painted heron over the door, and a pair of punt poles. The old man in bed says his mother came here for a
              week.]],
            [[Crutches hang from the beams by the hundred, left by people who'd been cured. Now and then somebody comes in and asks for theirs back.]],
            } },
        n = { name = 'The Great Temple', spawn = c.FOLK, flags = SAFE, texts = {
            [[Pillars go up like a wood in winter, and lose themselves. Coloured light has been let down on the floor in lozenges. A cat's moving along from one to the next, to keep
              warm.]],
            [[The pews have been polished by four hundred years of the same families. Each has its own hollow. One hollow in this row's been empty so long that it's
              dusty.]],
            [[A candle rack stands by the pillar, tier on tier. There's a coin box by it, and a notice in a very round hand that says the Almoner can hear the difference between a penny and a
              button.]],
            [[Flags hang from the vault, all from battles against people outside. The last hook in the row is new, and has nothing on it.]],
            [[Kings lie along the wall in marble, on their backs, with their noses rubbed off for luck. There's an empty slab at the end with the measurements chalked on
              it.]],
            [[A painted wall shows the good going up a stair and the bad going down one. They've all got faces. The bad are aldermen.]],
            }, details = { 'Footsteps come back to you a moment late.', 'Somebody\'s praying for bread, and is getting very exact about it.', 'Dust falls, from high up, where something has shifted.', 'A bell rope moves in its hole.' } },
        c = { name = 'The Cloister', spawn = c.hunt(4502, 4503), texts = {
            [[The cloister's cool and grey, with a square of sky. The monks walked here in pairs. The flags have been worn into two ruts by them, and something with three toes has worn a
              third.]],
            [[A row of basins runs along the wall. They're for washing hands. There's gold dust in the bottom of one, and somebody's dropped a sponge.]],
            [[All the saints along the arcade have had their faces turned to the wall. It's been done lately. There's white grit on the floor, and it goes round behind them.]],
            [[The cloister desks have books chained to them. The one that's open has a list of names, four thousand long, and every one's got the same signature
              beside it.]],
            [[A stone drain runs under the walk. You can hear coins, going down it, a long way.]],
            }, details = { 'A roof tile slides, and drops.', 'The carved beasts at the head of the pillar were six. There are four.', 'Someone\'s laughing, behind a door marked SILENCE.' } },
        a = { name = 'A Monk\'s Cell', spawn = c.lair(4502, 4504, 2), texts = {
            [[A bed, a stool, and a hair shirt on a hook. The hair shirt's been lined. There's a cold partridge under the pillow.]],
            [[The cell is six feet by eight, and full of cash boxes. A small space has been left for kneeling, and there are more boxes in it.]],
            [[Whoever has this cell has scratched a gate on the wall over the bed, and a road, and a monk on it, running.]],
            } },
        k = { name = 'The Temple Offices', spawn = c.HOUSEHOLD, texts = {
            [[Surplices hang on a rail in order of size, down to one for a doll. A choirboy's asleep under them, with a candle end in his fist.]],
            [[The clerk of works has a model of the temple here, made of sugar. It's lost its spire. There are tooth marks.]],
            [[Hymn books are stacked to the window. Somebody has been through them all with a pen, changing "beyond the hills" to "beyond the skies".]],
            } },
        o = { name = 'A House on Pilgrims\' Way', spawn = c.HOUSEHOLD, texts = {
            [[A maker of holy pictures lives here. He's done the same saint four hundred times, and they've started to look worried.]],
            [[There are candles in this house made of real wax. Everyone in the room has a finger to their lips.]],
            [[An undertaker's parlour, with a very cheerful undertaker. It was a good year, that year, he says. He never saw so many go out so light.]],
            } },
        u = { name = 'A Shut Shrine', spawn = c.lair(4500, 4504, 2, 5), texts = {
            [[The altar's been used as a carving table. Spades stand in the umbrella rack, all clean, and there's a list on the wall with rows and numbers. Each has got "STONES" against it.]],
            [[It was the shrine of somebody who helped with lost things. Lost things are heaped up to his knees: rings, plates, teeth, a small silver trumpet.]],
            [[Somebody has built a nest in here out of prayer books and lead. A row of stone eggs is standing on the sill. One has a crack in it.]],
            } },
        v = { name = 'The Marshal\'s Field', spawn = c.hunt(4500, 4503), texts = {
            [[Graves run off in rows as straight as a drill square, each the length of a man, each with a number. The grass over them is flat. Graves sink, in twenty years. These
              haven't.]],
            [[A grave's been opened here, and there's a box in the bottom with the lid off. It's full of stones, neatly packed, with straw between, so that they wouldn't rattle.]],
            [[Every stone in the row says PLAGUE, and the same day. The lettering gets worse as it goes along. By the end he'd stopped putting names.]],
            [[A woman comes here with flowers, says a card. It's propped on a grave, and it's asking people not to tell her.]],
            [[An older graveyard was here before. Bits of it have been stacked against the wall: angels, urns, a stone lamb. The names are off all of them.]],
            [[Clay's been thrown up in heaps along the row. A lantern burns down in a hole. Somebody swears, in it, in a tired way, and a turnip flies out.]],
            }, details = { 'A dark lantern shuts.', 'The ground sounds hollow.', 'Something\'s sitting on a tomb, that wasn\'t carved for it.', 'The mist lies here to the height of your knee, and there\'s a shape walking in it.', 'A row of flowers has been laid out along the path, all with their heads off.' } },
        V = { like = 'v', spawn = c.lair(4500, 4503, 2) },
        O = N('west_doors', 'The West Doors', [[Bronze doors, four times as high as anybody. They show the city, and the hills, and a road with people on it, all coming in. The gate on them has a handle. It's bright from being
              touched.]], { flags = SAFE }),
        P = N('high_altar', 'The High Altar', [[Seven steps go up to a slab of white stone. A lamp hangs over it. It's never been let out, though it's been let get low. Each step has a name on it, and the last is Patience.]], { flags = SAFE }),
        Q = N('sanctuary', 'The Sanctuary', [[A heavy iron ring hangs on the door here, and whoever has hold of it can't be taken. There's a man holding it. He's got a cushion, and a book, and somebody brings him his dinner.]], { flags = SAFE }),
        R = N('sacristy', 'The Sacristy', [[Cupboards for cups, and cupboards for crosses, and all of them have been left open to show that they're empty. The Almoner has given a receipt for each. The receipts are kept in a gold box.]]),
        S = N('crypt_stair', 'The Crypt Stair', [[A stair goes down between two stone hounds. Cold comes up it in slow breaths. A rope's been put across, with a sign on it: THE DEAD ARE NOT RECEIVING.]], { spawn = c.lair(4500, 4503, 2) }),
        N = N('stone_fountain', 'The Fountain of the Four Winds', [[Four bronze faces blow into a basin. There's been no water since the wells got low. Each wind is looking the way that it came from, and pigeons used to stand on the North.]], { flags = SAFE }),
        L = N('hospice', 'The Hospice', [[Twenty beds, white as teeth. It smells of vinegar. A nun's holding up a baby to the window to show it the sun, and telling it what that is.]], { who = 'mother_alys', shop = 'hospice', flags = SAFE }),
        M = N('bell_tower', 'The Foot of the Bell Tower', [[Six ropes come down through the ceiling, each with a woollen grip, red, white and blue. They've been tied up out of reach. A stair goes round and round the wall. The ringers' beer jug is still on the
              step, and holds a pint each.]], { who = 'luke_amory', flags = SAFE }),
        p = N('founders_chapel', 'The Founder\'s Chapel', [[The queen who built the city stands here in brass, with a trowel. LET THERE BE SIX ROADS, it says round her feet. A curtain has been hung across the words. It's been put back crooked.]], { flags = SAFE }),
        h = N('cloister_garth', 'The Garth', [[The grass in the middle of the cloister has a bee skep on it, and a mulberry tree as old as the stones. A plank hatch has been let into the turf, with a new padlock. It's been smeared with mud.]]),
        U = N('chapter_house', 'The Chapter House', [[An eight-sided room, with a seat for every monk. There's a sack of money in each seat, sitting up. A table in the middle has got a pair of scales on it, a snack, and a list of men who are all still
              drawing their pay.]], { spawn = c.den('almoner_crewe') }),
        W = N('warming_room', 'The Warming Room', [[The only fire that the monks were let have. There's an ox roasting on it. A rota on the wall says whose turn it is to look thin.]], { spawn = c.lair(4502, 4504, 2, 5) }),
        Z = N('ringing_cell', 'The Last Cell', [[This cell's door has been nailed up from outside, and forced from inside. The walls are covered with one sentence, in charcoal, over and over: THEY WERE NOT ILL. I SAW THEM GO. THEY WERE SINGING.]]),
        T = N('dukes_tomb', 'The Duke\'s Mausoleum', [[A small marble house for one, with a door like a bank's. The Duke's been put outside, on the step, with his face to the wall. There's a camp bed inside.]], { spawn = c.lair(4500, 4504, 2, 5) }),
        Y = N('open_grave', 'An Open Grave', [[This one's been dug a good deal deeper than the rest, by somebody who didn't believe it. He was right. The bottom's fallen in, and there's a vaulted roof underneath, with a hole in it.]], { spawn = c.lair(4500, 4503, 2) }),
        A = N('candlewright', 'The Candlewright\'s', [[The biggest candle in the city stands here, the height of a man. It's to be lit when the gate opens. The candlewright dusts it. He won't sell you the end off it.]], { spawn = c.HOUSEHOLD }),
        C = N('sextons_hut', 'The Sexton\'s Hut', [[Spades, ropes and a lantern, all in their places, and a stove with a kettle. A box stands on the table with its lid off. It's a coffin, child's size, and holds a turnip with a face drawn on it.]], { who = 'sister_ebba', flags = SAFE }),
        D = N('relic_shop', 'Relics', [[Fingers of saints, by the dozen. Business was so good at one time that some of them had thirty. They're chicken, mostly. The chicken would fetch more now.]], { spawn = c.HOUSEHOLD }),
        E = N('monumental_mason', 'The Monumental Mason', [[Half-cut headstones stand about the yard. He's an honest man, he says. He put PLAGUE because he was paid for six letters.]], { spawn = c.HOUSEHOLD }),
        F = N('blind_chapel', 'The Chapel of the Blind', [[It's got no windows, and everything in it is meant to be touched. The walls are carved with a long procession. Halfway along, somebody's been at it with a file.]], { spawn = c.lair(4500, 4504, 2, 5) }),
        G = N('incense_shop', 'The Incense Shop', [[Blue smoke lies in here in shelves. The owner floats up out of it from the waist, and asks if you'd like it holy or just strong.]], { spawn = c.HOUSEHOLD }),
        H = N('almshouse', 'The Almshouse', [[Six old soldiers live here, on a pension that comes to one between them. They take it in turns. All of them were ill, the night that the army marched. They don't like to be asked about it.]], { spawn = c.HOUSEHOLD }),
        I = N('choir_school', 'The Choir School', [[Twenty boys are singing a psalm about green hills. The master stops them. He says, with more feeling. One of them puts up his hand, and asks what one is.]], { spawn = c.HOUSEHOLD }),
        J = N('vestment_maker', 'The Vestment Maker\'s', [[Copes and altar cloths hang here, stiff with thread. She's on her last reel of gold. She's been unpicking the Almoner's, at night, and sewing in brass.]], { spawn = c.HOUSEHOLD }),
    },
    links = c.links('temple'),
}
