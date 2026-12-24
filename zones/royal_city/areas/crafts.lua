-- The Crafts (design/sub_zones.md, section 4): eleven guilds, their houses and yards, and the great foundry in the middle.

local sm = sm or require('tools.mock_sm.mock_sm')
local rb = sm.require('packs.commons.commons').at_least(2).rooms
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.crafts')
sm.require('packs.royal_city.monsters.gate')
local N = c.named

local SAFE = { 'Protected' }
local DOOR = rb.door{ bonus = 20 }

c.zone:area{
    id = 'crafts', at = { 13, 43 }, z = 0,
    rows = {
        '          o   ,   A u   o ,   o B o',
        '          |   |   | |   | |   | | |',
        '          o o , o o u C o , o D o u',
        '          | | | | | | | | | | | | |',
        '        w-,-;-,-,-;-,-,-,-,-;-,-,-,',
        '        |     |     |   | | | | | |',
        '        w   o-;   g-g-g o ; o o E ,',
        '        |     |   | | |   |       |',
        '        w o-u-,-o g-H-g   ,-o   o-;',
        '       /      |           |       |',
        '      w o F   , o   G   u , I o o ,',
        '      | | |   | |   |   | | | | | |',
        '      w-,-;-,-,-,-;-,-,-,-;-,-,-;-,',
        '     /  | | | |     #     | | | | |',
        '    W o-o J o , f-f-f-f-f , o K o u',
        '    |         | | | | | | |       |',
        '    w   o-o-o-;=f-f-M-f-f ;   o-o-,',
        '    |         | | | | | | |       |',
        '    w o L   u , f-f-f-f-f , o N o ;',
        '   /  | |   | |     #     | | | | |',
        '  .-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.-.',
        '  | | | | |   | | | | | | | | | | |',
        '  . o-u O o   , P o o Q o ; o R u ,',
        '  |           |           |       |',
        'c-.     o-o-o-,-c-c   ,-,-,-c-;-c-,',
    },
    ways = { ['#'] = DOOR, ['='] = DOOR },
    legend = {
        ['.'] = { name = 'Guild Street', spawn = c.FOLK, flags = SAFE, texts = {
            [[Every house in Guild Street hangs out its trade on an iron arm: a boot, a key, a pair of shears, a loaf. The loaf has been taken in, in case
              of accidents.]],
            [[Guild Street rings like a clock shop. It takes you a moment to notice that it's only a few hammers, and that they're being passed along from door to
              door.]],
            [[The guilds' banners hang down the front of a hall, all eleven. Seven have a strip of black sewn across them.]],
            [[A window's full of keys, each with a story on a card. One is for the gate of a town that you've been through. The card says it's a fairy
              tale.]],
            [[An apprentice of about sixty sits on a step, eating his lunch. He can't be made master, because there's no master left to do
              it.]],
            }, details = {
            'Somebody behind a door asks who it is, and doesn\'t open it.',
            'It smells of glue, hot iron and sawdust.',
            'A list has been nailed to a door, and torn off again.',
            'Two watchmen go by on the sunny side.',
            'There\'s a chalk tick on the doorpost.' } },
        [','] = { name = 'A Workshop Row', spawn = c.hunt(4200, 4203), texts = {
            [[Workshops stand open down one side of the row, with tools laid out on the benches, and half a chair, and a cold cup. The people have been
              gone about a day.]],
            [[Cinders have been tipped here for years, and trodden down into a black glass that crunches. It's warm to stand on. In places it's
              soft.]],
            [[A line of clay hods leans on the wall. Then one of them has fingers.]],
            [[Handbills are pasted all along the row: SKILLED HANDS WANTED FOR THE KING'S WORKS. Somebody has gone over them with a brush. DON'T GO, it
              says.]],
            [[A lathe stands out in the road with its belt cut. Curls of wood lie about it, and among them there's a boot, still laced.]],
            [[Sparks come out of a grating in the ground, in puffs. Someone's laughing down there, and it isn't a big someone.]],
            [[The row's hung with half-made things: bells without clappers, clocks without hands, a rocking horse without its head. They all swing a little as you go
              by.]],
            [[A cart with a cage on it stands across the way, with straw in the bottom. The names scratched into the bars are all trades. MASON. BAKER. LOCKSMITH, 2.]],
            }, details = {
            'Heavy feet go past the end of the row, exactly in time.',
            'There\'s a hand print on the wall in dried clay, as big as a shovel.',
            'Something hot has walked along here, and left black toes.',
            'A sack has been dropped. It\'s been bitten through from inside.',
            'You can hear a saw. It stops.',
            'Broken pot crunches underfoot, with a bit of a face on it.' } },
        [';'] = { like = ',', spawn = c.lair(4200, 4203, 2) },
        o = { name = 'A Craftsman\'s House', spawn = c.HOUSEHOLD, texts = {
            [[There's a workbench where the table should be, and a table where the bed should be, and somebody asleep in the wood basket.]],
            [[Clocks cover the walls, and they've all been stopped at different times. It's so as not to be told, says the clockmaker's wife.]],
            [[A leather worker's kitchen. He's boiling a saddle. "It's a good saddle," he says.]],
            [[The family are all at the window, making gloves. They've had to do only left ones, since the cutter was taken, and there's a cupboard full.]],
            [[Four children are asleep in four drawers of a tool chest, in order of size. It's labelled.]],
            [[A master mason's room, with everything in it built of stone, down to the pillows. He's been taken. It'll all still be here.]],
            [[An old woman's carving a spoon, with a pile of spoons on either side of her. You ask who they're for. "Spoons," she says.]],
            } },
        u = { name = 'A Press House', spawn = c.lair(4200, 4204, 2, 5), texts = {
            [[Chains have been let into the wall at the height of a wrist, a pair every yard. There's a mug for each. A ledger on a stand says who's gone, and
              what for.]],
            [[It was a drawing office. Big plans have been pinned up on the wall: a stair, a vault, and a door with seven locks. The bottom corner's been cut
              off.]],
            [[A stove, a card table and a rack of coshes, from small to large. A child's drawing of a man with a sack has been stuck up, and they've all signed
              it.]],
            } },
        f = { name = 'The Great Foundry', spawn = c.hunt(4201, 4203, 3), texts = {
            [[The foundry's roof is lost in smoke. A river of dead slag has set across the floor in ripples, and there are paw prints walking up out of
              it.]],
            [[Moulds for cannon stand in a row, as tall as trees. Something has nested in the third. It's made its nest out of nails.]],
            [[Four furnaces glare along the wall. Nobody has stoked them this year. They're roaring, all the same, and now and then a small hand comes out and pulls in a
              chair.]],
            [[A gantry runs overhead with a ladle on it the size of a boat. It's half full. The skin on it is red, and wrinkles when you walk.]],
            [[Clay men stand in ranks along the wall with their eyes shut, each with a number. There are gaps in the ranks. The dust in the gaps has been stood
              on.]],
            }, details = {
            'The heat leans on you.',
            'Iron ticks as it cools, or as it doesn\'t.',
            'A pair of tongs goes by, along the top of a wall.',
            'Something very big puts down its foot, not far off.' } },
        g = { name = 'The Guildhall', spawn = c.FOLK, flags = SAFE, texts = {
            [[Oak panels, a long table and eleven tall chairs, each carved by the guild that sits in it. The bakers' one is a great deal more comfortable.]],
            [[Cases line the wall with the guilds' best work in them: a lock no bigger than a ladybird, a glass rose, a boot you could wear to a
              coronation.]],
            [[A painted ceiling shows Industry handing a small model of the city to a king. Somebody has got up there with a brush and given him a key.]],
            } },
        w = { name = 'The Cinder Bank', spawn = c.hunt(4200, 4203), texts = {
            [[Ash and clinker are heaped against the foot of the city wall, up to the height of a house. The path along it has been trodden by something that
              smokes.]],
            [[Broken pots lie in drifts here. There are thousands. A face looks up out of them, and then you see that it's only a jug.]],
            [[A brook ran by the wall. It runs orange now, and doesn't freeze, and the stones have a skin like a boiled egg.]],
            [[Iron offcuts have been stacked along the wall, and rust has welded them. A cat goes in at one end. Nothing comes out at the other.]],
            }, details = { 'Smoke comes up between the clinkers.', 'The wall is warm.', 'There\'s a bucket, with a handle in the shape of a hand. It\'s a hand.' } },
        c = { name = 'Fetter Court', spawn = c.HOUSEHOLD, texts = {
            [[Journeymen's lodgings, four floors, round a yard with an anvil in it. There's a bell on a string from every window. If one's pulled, they all come down
              with hammers.]],
            [[Children are playing in the court at Press. One's the ganger and has a pillowcase. When they're caught they have to say what they can make.]],
            [[A great oak door has been taken off a workshop and set up in the yard as a table. There's a place kept at it, laid and dusted, for each of the
              seven who were taken from here.]],
            } },
        A = N('glassblower', 'The Glassblower\'s', [[Floats and flasks hang from the ceiling, green and blue, and move together. She's blown the whole street in glass on the counter. There's nobody in the
              windows.]], { spawn = c.HOUSEHOLD }),
        B = N('tile_works', 'The Tile Works', [[The floor's tiled, the walls are tiled, and the tiler is up a ladder at the ceiling. It's one picture. It's a road, and a green hill, and he's got as far as the
              gate.]], { spawn = c.HOUSEHOLD }),
        C = N('master_weaver', 'The Master Weaver\'s', [[Eight looms, and one going. The weaver runs from one to the next and gives them each a throw, so that the street will hear them all.]], { spawn = c.HOUSEHOLD }),
        D = N('tallow_moulds', 'The Tallow House', [[Rows of candle moulds, all licked. There's a rat in a cage on the counter, very fat, with a ribbon round its neck and a date for next
              month.]], { spawn = c.HOUSEHOLD }),
        E = N('lock_shop', 'Arkwright\'s Locks', [[There are four hundred locks on the shop door, and it's standing open. A card says: IF YOU CAN SHUT IT, YOU MAY KEEP IT.]], { spawn = c.HOUSEHOLD }),
        F = N('bell_foundry', 'The Bellfounder\'s', [[A bell stands mouth down in the pit, with a crack in it as wide as your hand. It was for the new gate. I CALL WHEN IT OPENS, it says round the
              rim.]], { spawn = c.lair(4200, 4203, 2) }),
        G = N('crafts_cooper', 'A Cooper\'s Yard', [[Hoops hang all up the wall in rings, from a thimble to a brewer's vat. A cat's going through them, one after another, for practice.]], { spawn = c.HOUSEHOLD }),
        H = N('guildmistress', 'The Guildmistress\'s Room', [[A plain room, with a vice on the desk. Forty-one leather aprons hang along the wall, on forty-one nails. Each has a name burned into the bib.]],
              { who = 'hild_arkwright', flags = SAFE }),
        I = N('toymakers', 'Fettle\'s Toys', [[Everything in the shop turns to look at you. It's done with a wire. Bears, soldiers and a row of small wooden kings sit along the shelves, and in the corner, under a cloth, there's
              something with a big clay foot.]], { who = 'ned_fettle', flags = SAFE }),
        J = N('white_forge', 'The White Forge', [[White walls, white sand and white steel. Suits of plate stand down both sides of the forge like guests at a wedding. You can see yourself in all of them, a little
              better looking.]], { who = 'smith_ingram', shop = 'white_forge', flags = SAFE }),
        K = N('hammer_shop', 'The Hammer Shop', [[Hammers, from one for watch springs to one for driving piles. They hang by their heads in rows. If you hum, they join in.]], { who = 'smith_dora', shop = 'hammer_shop', flags = SAFE }),
        L = N('cobblers', 'A Cobbler\'s', [[The cobbler's got a shoe on his hand, and talks through it, to a small girl who won't eat. The shoe says that it wouldn't mind a bit of that turnip.]], { spawn = c.HOUSEHOLD }),
        M = N('casting_pit', 'The Casting Pit', [[A round pit of black sand, thirty feet across, with a gallery about it for the guilds to stand and be proud. The sand's all footprints. Each is a yard long, and has the maker's name in
              the heel.]], { spawn = c.den('masters_piece') }),
        N = N('hourglass_maker', 'The Hourglass Maker\'s', [[He's making one that'll run for twenty-two years, to see if it feels as long. The sand's piled up in the street. Children are helping him to count
              it.]], { spawn = c.HOUSEHOLD }),
        O = N('drawing_school', 'The Drawing School', [[Easels stand in a ring about an empty chair. The model was taken. All the pictures are of the chair, and some of them are very sad.]]),
        P = N('tannery', 'The Tannery', [[Pits of brown water, with things in them. The smell has kept the press-gang out for years, and the tanners have eleven lodgers. You can't see
              them.]], { spawn = c.HOUSEHOLD }),
        Q = N('crafts_potter', 'A Master Potter\'s', [[Shelves of clay tongues have been set out here to dry, each with a word cut in it: CARRY. LIFT. MIND THE STEP. A whole tray of them has been smashed with a
              mallet.]], { spawn = c.lair(4201, 4201, 2) }),
        R = N('tinsmith', 'The Tinsmith\'s', [[Pots, pans, a tin moon, and a tin hat for a baby. The tinsmith taps all day. Three taps and two means that somebody's coming.]], { spawn = c.HOUSEHOLD }),
        W = N('wall_hollow', 'A Hollow in the Wall', [[Slag has melted its way into the bottom of the wall, and left a cave as smooth as the inside of a bottle. It's hot. The floor is heaped with chewed
              iron.]], { spawn = c.lair(4202, 4203, 3) }),
    },
    links = c.links('crafts'),
}
