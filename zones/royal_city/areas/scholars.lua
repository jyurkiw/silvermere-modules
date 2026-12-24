-- The Scholars' (design/sub_zones.md, section 8): the Royal Academy round its quadrangle, the great library behind, and the streets of
-- lodgings and bookshops.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.scholars')
local N = c.named

local SAFE = { 'Protected' }

c.zone:area{
    id = 'scholars', at = { 20, 60 }, z = 0,
    rows = {
        '                  x-l-l-l l-l-l',
        '                        |     |',
        '              A-s l L-l-l-L l-l s-s-B',
        '                | |       |   | |',
        '              C-s l-l l-L l-l L s',
        '                |   |   |   | | |',
        '          o-o-t-s l L l l-l L-l s-t-s-E',
        '                | | | |   |   | |',
        '              o-s l-l-L-D-l-l-l s',
        '                |       #       |',
        '        o-s-s-s-t-s-s-s-s-s-s-t-s-s-s-s-s',
        '          | | | |   | | | | | | |   |   |',
        '          o o u s   o H G o I o s   J   s',
        '                |               |       |',
        '                s-q-q-q-q-q-q-q-s       t',
        '                | |     |     | |       |',
        '        K-s-t-s-s q g-g-g-g-g q s-s-t-s-s',
        '                | | | | | | | | | | | | |',
        '                s q g M N O g q s o Q o s',
        '                | | |       | | |       |',
        '                s q g-g-g-g-g q s       s',
        '                | |     |     | |       |',
        '            P-t-s-q-q-q-q-q-q-q-s u-o-o-s',
        '                |               |       |',
        '    R-s-s-s-t-s-s-s-s-s-t-s-s-s-s-s-t-s-s',
        '        |   | | | |   | | | | | | |   | |',
        '        s   u S s o   o T o o U s o   V s',
        '        |       |',
        '    o-s-s-s-t-s-s',
        '        |       |',
        's-s-t-s-s-s-s-s-s-s-W',
        '|     | |   | | | |',
        's     Y o   s u Z o',
    },
    ways = { ['#'] = rb.door{ bonus = 20 } },
    legend = {
        s = { name = 'A Scholars\' Street', spawn = c.hunt(4600, 4602), texts = {
            [[Bookshops lean on one another along the street, with their boxes out in the rain. Everything's a penny. An old man is eating the binding off one, with a little
              salt.]],
            [[Verses have been chalked down the whole of a wall, in five hands. They're having an argument, about whether there was ever such a thing as a nightingale.]],
            [[Black footprints cross the road. They're a cat's, and they're only on the left side.]],
            [[A bust of some great thinker stands in a niche, with a hat on. The names of those who've passed have been scratched on his chest. They stop with a very deep
              scratch.]],
            [[The lamps here burn green. It was somebody's experiment. It makes the whole street look like the bottom of a pond, and fish have been drawn on the shutters to go
              with it.]],
            [[A suit of armour stands at the corner, with its visor up. There's nothing in it. There's a suit of armour at the other corner, and there wasn't.]],
            [[Papers blow along the gutter, close written, with a red line through every one. IRRELEVANT, says the margin. THERE IS NO SUCH PLACE.]],
            [[The street goes up by a stair, with a date cut on every step. The top one's this year. There's a mason's bag on it, and he's looking thoughtful.]],
            [[A hole has been burned right through a house, from the front to the back, as round as a coin. Curtains have been hung in it.]],
            }, details = {
            'Somebody is reciting, in a high cracked voice, and gets it wrong, and starts again.',
            'It smells of glue, cats and lightning.',
            'A page goes past at head height, against the wind.',
            'Ink drips from a gutter.',
            'You can hear armour walking, one street over. It stops when you stop.',
            'A window goes blue, and there\'s a bang, and someone says "Sorry."',
            'SILENCE, says a sign. It\'s been bitten.' } },
        t = { like = 's', spawn = c.lair(4600, 4602, 2) },
        q = { name = 'The Quadrangle', spawn = c.FOLK, flags = SAFE, texts = {
            [[A lawn, as flat as a table, with a gravel walk about it. Only doctors may step on the grass. A row of students stands along the edge with their toes just
              touching.]],
            [[Stone benches are set along the walk, each worn by some particular argument. There's one going on now, about whether it's Tuesday.]],
            [[A stair in the corner has a hundred names painted by it in white. A few have been here since before the gate was shut. They'd meant to go home for the summer.]],
            [[The Academy's clock has four faces and they've each got their own opinion. Lectures begin when three of them agree.]],
            [[An apple tree grows against the wall, tied flat, like a map of itself. Every apple on it's been numbered and has a small lock.]],
            } },
        g = { name = 'The Royal Academy', spawn = c.FOLK, flags = SAFE, texts = {
            [[Oak doors go off down the passage: Rhetoric, Numbers, Swords, The Dead. A smell of chalk comes out of one, and a smell of vinegar from another. Somebody screams in
              Numbers.]],
            [[Forty portraits of former masters hang along the hall. The later ones have been done smaller, to fit. The last's on a button.]],
            [[A lecture's going on. "The world," says the lecturer, "is about two miles across." He draws it. A girl at the back has put up her hand, and he isn't looking at
              her.]],
            [[A long practice floor, sprung for fencing, with chalk marks on it for the feet. A line of people in all kinds of armour, and in robes, are taking turns to hit a sack
              that hits back.]],
            } },
        l = { name = 'The Great Library', spawn = c.hunt(4600, 4603, 3), texts = {
            [[Shelves go up out of the lamplight, four storeys, with ladders on rails. One ladder's rolling along by itself. It stops, and you can hear a book being taken
              down.]],
            [[This bay's all maps. Every drawer has been unlocked and emptied, and the drawers have been put back in the wrong order. There's a corner of blue sea in a hinge.]],
            [[The desks here have a lamp each, and a chain, and at one there's a reader with his head down on his arms. He's been there for some time. He's got a date stamp on
              him.]],
            [[Books lie open all over the floor, face down, like birds that have hit a window. The same page is gone from each.]],
            [[TRAVEL, says the brass plate. The shelves have been filled up with hymns.]],
            [[A gallery of glass cases, with a manuscript in each. The gold's all there. The little beasts in the margins have gone, every one, and left their outlines.]],
            [[This bay's walled in with card drawers. A few have been pulled right out. They're labelled ROAD, ROADS, ROADSTEAD, and they've got nothing but dust in them.]],
            [[A stuffed bear holds the shelf-marks for Natural History. He's had a page pinned over his eyes. NO SUCH ANIMAL, it says.]],
            }, details = { 'Somebody says "Sssh," right by your ear.', 'Paper rustles, and it isn\'t paper that you can see.', 'There\'s ink on the ceiling, in the shape of paws.',
            'A little pearl-handled knife has been left in a spine.', 'Brass feet are walking about on the floor above.' } },
        L = { like = 'l', spawn = c.lair(4600, 4604, 2, 5) },
        o = { name = 'A Student\'s Lodging', spawn = c.HOUSEHOLD, texts = {
            [[Seven students share the room and one pair of good trousers. There's a list on the door. Thursday's have been called off, with regret.]],
            [[Every inch of wall has been written on, and then the ceiling, and he's started on the landlady's cat.]],
            [[An astronomer lives here. She's got a brass tube pointed at the wall. It's the only bit of the north she can't see, she says, so she's drawing it from the back.]],
            [[A bookbinder's. The glue pot is on the fire and there's a spoon in it. He says that you get to like it.]],
            [[There are twelve hats on the table, and a rabbit. He's getting there, he says. Yesterday it was twelve rabbits.]],
            [[The widow who keeps the lodgings has been to so many lectures through the floor that she's a doctor. It's on a card in the window. She does teeth, too.]],
            } },
        u = { name = 'A Sealed Lecture Room', spawn = c.lair(4600, 4604, 2, 5), texts = {
            [[Benches go up in rings to the roof. Something's been drawn on the blackboard and then rubbed out, and then the board's been scraped, and then somebody has taken an
              axe to it.]],
            [[The furniture's all on the ceiling. It's been there long enough for there to be a carpet. The candles burn downwards.]],
            [[Suits of armour sit in rows for a lecture, with a pen stuck in each glove. There are some gaps at the front. The lecturer's still at his desk, and he's got a pen in
              him as well.]],
            } },
        x = N('index_hall', 'The Index', [[A round hall at the bottom of the library, walled from floor to dome with little brass drawers, thousands upon thousands of them. They're
              opening and shutting, a few at a time, like something breathing through its teeth. A bell rings. One drawer stays open.]], { spawn = c.den('the_index') }),
        D = N('library_doors', 'The Doors of the Library', [[Two doors of green bronze, with all the letters of the alphabet on them. WHAT IS WRITTEN IS KEPT, it says above. Some of the
              letters have been worn away. You couldn't write "gate" with the ones that are left.]], { spawn = c.lair(4602, 4602, 2) }),
        A = N('provosts_study', 'The Provost\'s Study', [[A fine warm room, with a fire, and the walls are papered with cuttings. There's a desk, with a very sharp little knife on a
              cushion, and a page he's been writing. "Why the Gate Is Shut: Eleventh Edition."]], { spawn = c.lair(4603, 4604, 2, 5) }),
        C = N('warrenders_room', 'Tib Warrender\'s Room', [[There's a bed, under some papers, and there's a skylight, with a cat on it. It's a black cat. It's flat. Another looks at it from
              the wall. A pot of honey stands on the sill, with a guard of forks.]], { who = 'tib_warrender', flags = SAFE }),
        B = N('observatory', 'The Foot of the Observatory', [[A round tower with a stair up it. The door says ASTRONOMY, and under that in chalk, PLEASE, WE'RE STILL LOOKING. A cage of
              brass rings hangs in the well of the stair, with all the planets on it, and one wall.]]),
        E = N('paper_mill', 'The Paper Mill', [[Vats of grey porridge, and frames to lift it out on. The rags come from the Warrens. You can see a sleeve in a sheet that's hung up to dry,
              and a button.]], { spawn = c.HOUSEHOLD }),
        G = N('scriveners', 'The Scriveners\'', [[Twenty copyists sit at sloping desks, writing the same thing. It's the ration rules. One, at the back, has been putting in a poem, a word to a
              sheet. It'll be done in the spring.]], { spawn = c.HOUSEHOLD }),
        H = N('coffee_house', 'The Three Opinions', [[It was a coffee house, when there was coffee. They roast acorns, and argue. There's a slate for the subject of the day. It says
              ACORNS.]], { spawn = c.HOUSEHOLD, flags = SAFE }),
        I = N('instrument_maker', 'The Instrument Maker\'s', [[Brass circles and glass eyes, all polished. She's got a compass on the counter that points at the gate, and she doesn't know
              why. She's turned it round. She's moved the shop.]], { spawn = c.HOUSEHOLD }),
        J = N('physic_garden', 'The Physic Garden', [[Beds of herbs, with a slate to each: GOOD FOR LIVER. GOOD FOR SLEEP. The last bed has a railing. GOOD FOR ALDERMEN, says the slate, and
              there's a skull on it, smiling.]], { spawn = c.HOUSEHOLD }),
        K = N('kings_archive', 'The King\'s Archive', [[Shelf upon shelf of blue chronicles, a volume for each year, back to the first stone. The last twenty-two are thinner than the rest.
              A feather's been laid to mark the place in one, and there's a chair drawn up to it, and a rug.]], { who = 'piers_lorimer', flags = SAFE }),
        M = N('academy_store', 'The Academy Store', [[Gowns hang in here in rows, by degree, and staffs stand in a barrel, humming. There's a tray of false beards for first-years.]],
              { who = 'bursar_quince', shop = 'academy_store', flags = SAFE }),
        N = N('training_hall', 'The Hall of the Royal Academy', [[A hall two storeys high with a gallery round it. One end's a fencing floor and the other's a scorched wall with chalk
              circles on it, and in the middle some priests are lifting a horse. ANY CALLING, it says over the door, TO THE LIMIT.]],
              { trainer = sm.id.trainer('royal_academy'), flags = SAFE, who = 'academy_master' }),
        O = N('used_scrolls', 'Used Scrolls', [[Pigeonholes, and a bucket of sand under every one. A scroll's smoking. The owner puts his hand round it, fondly, till it stops.]],
              { who = 'scroll_man', shop = 'scroll_shop', flags = SAFE }),
        P = N('print_shop', 'The Printer\'s', [[Two presses, one for the council's notices, and one, under a sheet, that's still wet. The printer sits down on the sheet. He gets up with half a
              poem on his breeches. It's about a road.]], { spawn = c.HOUSEHOLD }),
        Q = N('debating_hall', 'The Debating Hall', [[Two rows of benches face each other. THIS HOUSE BELIEVES THERE IS AN OUTSIDE, says the paper on the door. The voting's in chalk: Ayes 3,
              Noes 211. The three have been sent down.]]),
        R = N('ink_yard', 'The Ink Maker\'s Yard', [[Oak galls steep in tubs. The ink-maker's arms are black to the shoulder. He'd like it known that what goes on in the library isn't the
              fault of the ink. It's how it's been brought up.]], { spawn = c.lair(4600, 4600, 3) }),
        S = N('almanac_office', 'The Almanac Office', [[The almanac's made here, every year, with the tides in it for forty harbours. It's all worked out by sums. A boy's adding up a column.
              "High water at Silvermere," he says, "if there is one."]], { spawn = c.HOUSEHOLD }),
        T = N('wig_maker', 'The Wig Maker\'s', [[Rows of wooden heads look at you, in judges' wigs, doctors', and one on its own that's just a fringe. It's a good street for wigs. It's the
              experiments.]], { spawn = c.HOUSEHOLD }),
        U = N('duelling_court', 'The Duelling Court', [[A chalk line, a bucket and two marks to stand on. They use logic here first. There's a good deal of blood round the bucket, for
              logic.]], { spawn = c.lair(4601, 4602, 2) }),
        V = N('cat_house', 'The House of Cats', [[An old professor's house. She draws cats. She's very good. All her frames are empty, and there are nineteen saucers on the floor.]],
              { spawn = c.lair(4600, 4600, 3) }),
        W = N('boundary_stone', 'The Edge of the World', [[A short street that ends at the city wall. A line of brass has been let into the ground by some geographer, and a plate: HERE IT STOPS.
              You can hear birds on the other side.]]),
        Y = N('unfinished_college', 'The Unfinished College', [[The Marshal gave money for a college here, for soldiers' children. It's got as far as the windows. The founder's name has been
              knocked off the stone, and nettles have come up through the hall.]], { spawn = c.lair(4600, 4602, 2) }),
        Z = N('model_room', 'The Model Room', [[A model of the city takes up the whole floor, every house and chimney, made to scale. The gate's got a handle. The model maker put it on last
              night, and he's been too frightened to come out.]], { spawn = c.HOUSEHOLD }),
    },
    links = c.links('scholars'),
}
