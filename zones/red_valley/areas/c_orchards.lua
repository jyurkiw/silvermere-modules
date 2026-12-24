-- The Wild Orchards (design/sub_zones.md): apples nearest the village, then the old vines on their terraces, then the perry pears at the top.
-- Nobody has picked any of it for 22 years, but for some who don't know that. Levels 11 to 13.
--
-- The supper walk (events/supper.lua) comes in at the_ford, by the lantern path, and goes out at the_long_walk.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local a = sm.require('packs.red_valley.areas.common')
local people = sm.require('packs.red_valley.monsters.people')
local kinds = sm.require('packs.red_valley.monsters.orchards')
local tells = sm.require('packs.red_valley.monsters.tells')
local zone, rb, D = a.zone, a.rb, a.BAND.ORCHARDS

local APPLES = {
    [[Apple trees stood here in rows, once. They've lain down since, and got up again somewhere else, and the grass between them comes to your chest.]],
    [[The ground's soft with fallen apples, brown on top and working underneath. It fizzes when you put your foot in it.]],
    [[Six trees have grown together into one, over a picker's ladder. The ladder's four feet off the ground now, and still going up.]],
    [[There's red fruit as big as your head on a branch out of reach. Every one of them has a hole in it, and something looking out.]],
    [[Lichen has turned the trees grey, and the light comes through green. A basket sits by a trunk, full of last week's apples. It isn't last week's basket.]],
    [[Something heavy has slept here. The grass is pressed flat in a ring, with an apple core at the head end, and it's warm.]],
    [[A row's still straight along here, thirty trees of it, pruned and staked. You can see the cuts. They're fresh, and very high up.]],
    [[Nettles, then brambles, then more nettles. There was a cart in the brambles. It has berries on.]],
    [[The branches come down to the ground all round, and inside is a room, brown and close and sweet, with the wasps going in and out like people at a shop.]],
    [[Bark has been rubbed off these trunks to the height of your belt, and red bristles stick to the sap. Above that is a cleaner mark, from a tusk.]],
}
local APPLE_DETAILS = {
    'An apple falls. Nothing knocked it.', 'Jackdaws are discussing something overhead. They stop.', 'There\'s a penny nailed to a tree, for a tally.',
    'Pig droppings steam in the grass.', 'A straw hat hangs on a twig, and a wren has moved into it.', 'It smells like the inside of a barrel.',
    'Someone, a good way off, is singing a picking song, and only knows the one verse.', 'A rag\'s tied to a branch. They all have rags, you notice, in this row.',
}

zone:area {
    id = 'apples', at = { 13, -7 },
    rows = {
        '  .-.-2',
        '  |X   \\',
        'G-.-.   .',
        '  |  \\  |\\',
        '  .-.-1-. .-3',
        '  |   |   |  \\',
        '  1 .-.-H .   .-.',
        '   \\| |   |   |X|',
        '    .-. Q-.-.-.-1-e',
        '    |   |   |   |',
        '    W   .-. 2   .',
        '        |  \\ \\',
        '        .-.-.-1-.',
        '       /  |     |',
        '      .   3   .-.',
        '      |   |    \\|',
        '      .-. .-.   u',
        '        |X     /|',
        '      1-.-.   l-n',
        '      |  \\   /',
        '      L-l-l-l-.',
        '       /  |X|',
        '      .   F-. .-S',
        '      |   | |/|',
        '      .-.-1 .-.',
        '      |   |X|',
        '      . 3-.-.-1',
        '      |/',
        '      .-.',
    },
    legend = {
        ['.'] = { name = 'The Apple Orchard', texts = APPLES, details = APPLE_DETAILS, spawn = a.wander(D, D + 2) },
        ['1'] = { like = '.', spawn = a.lair(D + 2, D + 2, 2) },
        ['2'] = { like = '.', spawn = a.lair(D, D + 1, 2) },
        ['3'] = { like = '.', spawn = a.lair(D + 1, D + 2, 3) },
        l = { name = 'The Lantern Path', spawn = a.wander(D, D + 1), texts = {
            [[A path of white pebbles goes between the trees, with an iron hook every ten paces for a lantern. There isn't any grass on it. Whatever else has been let go here, somebody still
              walks this.]],
            [[Lanterns hang from the hooks along the path, brown with rust. The candles in them are new. There are bare footprints in the gravel, all going the one way.]],
            [[The path crosses a ditch on a flat bridge with handrails, for people carrying dishes. A pie funnel stands on the rail: a china blackbird, with its mouth open.]],
            [[White pebbles, and a stone bench with a cushion, turned to moss. A card's stuck to the moss. It has a gilt edge, and the snails have had the writing.]],
        } },
        G = { id = 'orchard_gate', name = 'The Orchard Gate', spawn = a.NOTHING,
            desc = [[A gate with a pear tree carved on it leans on one hinge, and beyond it's all leaves. A notice on the post offers a penny a basket and dinner. The barrels of the camp are
              behind you to the west. It's very quiet, and then you hear that it isn't: it's humming.]] },
        H = { id = 'cider_house', name = 'Hanna\'s Cider House', flags = { 'Protected' }, spawn = a.home(people.QUINCE),
            desc = [[It's a long low barn with barrels down both sides, and a screw press like a gallows in the middle. The door has been mended with a pew. There are two chairs. One has a crossbow on it,
              and the other's for you. A shelf of mugs, each with a chalked name, goes all round the wall.]] },
        Q = { id = 'cider_yard', name = 'The Cider Yard', spawn = a.NOTHING,
            desc = [[Pulp lies in heaps all round the yard, and wasps lie in heaps on the pulp. There are tusk marks in the barn wall as high as a man, and there's a bucket of something by the door with
              a sign on it: NOT FOR DRINKING. NOT EVEN YOU, OSRIC.]] },
        W = { id = 'wasp_tree', name = 'The Wasp Tree', spawn = a.den(kinds.QUEEN, 20),
            desc = [[A dead apple tree has been papered over from root to crown in grey, in frills, like a wedding cake. It hums so low that you feel it in your teeth. There's a way in at the bottom, and
              a carpet of legs in front of it.]] },
        L = { id = 'orchard_ford', name = 'The Lantern Path', spawn = a.NOTHING,
            desc = [[The coping of a drowned bridge comes to land here among reeds. A path of white pebbles sets out east from it under the trees, with hooks for lanterns, as wide as four people
              arm in arm. An arch of old roses has a board on it: TO THE SUPPER.]] },
        F = { id = 'pickers_camp', name = 'The Pickers\' Camp', spawn = a.lair(D + 3, D + 3, 3),
            desc = [[Rows of straw beds lie under an awning that has gone to lace. There are thirty or so, each with a tin plate at the end. A tally board leans on a tree, and it's up to date, and it must have taken
              somebody a month to count that high.]] },
        S = { id = 'sows_wallow', name = 'The Wallow', spawn = a.den(kinds.DUCHESS, 90),
            desc = [[The trees stop, and there's a pit of red mud as wide as a market square, trampled smooth, with a low bough hanging over it. Barrel staves are trodden into it, and cartwheels, and a
              crossbow, and a satin rosette the size of a plate.]],
            on = { tick = tells.boss {
                kind = kinds.DUCHESS, every = 4, word = 'climb', damage = { 26, 46 },
                warn = 'The Duchess paws the mud, puts her head down and comes for you like a barn. There\'s that bough.',
                room = 'The Duchess puts her head down and comes for %s!',
                safe = 'You\'re up on the bough with your knees round your ears, and she goes by underneath.', others = '%s goes up into the tree.',
                hit = 'The Duchess goes over you, and it takes her some time to finish!',
            } } },
        n = { id = 'orchard_stile', name = 'A Stile', spawn = a.NOTHING,
            desc = [[Stone steps go over a wall here, with a hole in it for dogs. South and east of the wall, wires run along the hill between grey posts, sagging with leaves. Nobody has oiled the squeak in this
              gate. There isn't a gate.]] },
        u = { id = 'supper_bench', name = 'The Last of the Apples', spawn = a.NOTHING,
            desc = [[A table has been set out under the last tree, with a cloth on it and a stone on the cloth. It's a place for people to put things down while they got their breath, and there's a pie dish, a walking
              stick and a baby's shoe.]] },
        e = { id = 'orchard_east', name = 'The Hedge Gap', spawn = a.NOTHING,
            desc = [[There's a gap in a hawthorn hedge, trodden wide by pigs, with red hair along both sides. The ground goes up on the far side of it. The trees there are a good deal bigger, and
              a good deal further apart, as if they didn't care for each other.]] },
    },
    links = {
        { 'orchard_gate', rb.W, 'camp_east_gate' }, { 'orchard_ford', rb.W, 'redford_ford' }, { 'orchard_east', rb.E, 'perry_gap' },
        { 'orchard_stile', rb.SE, 'vines_stile' }, { 'supper_bench', rb.E, 'vines_walk' },
    },
}

-- ---------------------------------------------------------------- the vines

local VINES = {
    [[Vines run along wires from post to post, down the hill in steps. They've gone from one row to the next, and shut the way in between, and you go through on hands and knees.]],
    [[Black grapes hang here in bunches like fists. The birds haven't touched them. There's a bird in one, held quite gently, round the neck.]],
    [[A terrace wall has burst, and the earth has come down with the vines still in it. They've gone on growing, along the ground, and uphill.]],
    [[The posts lean in toward you, and the wires hum. A leaf turns over, then the next one to it, then the next, as though someone were looking for a page.]],
    [[There's a pruning hook here, in a post, up to the handle. The vine has gone round it nine times, and pulled it tight.]],
    [[A boot stands in the row with a vine growing up out of it. You find the other one some way further on.]],
}
local VINE_DETAILS = {
    'A tendril has found your bootlace.', 'It smells of vinegar and hot stones.', 'The wire twangs, a long way down the row.',
    'Something has been wrapped in leaves, and hung up.', 'The leaves are red already, on the side that faces you.',
}

zone:area {
    id = 'vines', at = { 22, -14 },
    rows = {
        '.-.-2   .',
        '|   |\\  |',
        'v-.-.-.-.',
        '|   |X| |',
        '.-1-.-. 1-.',
        '  |   |   |',
        's .-. .-.-3',
        '|\\|   |X  |',
        '.-.-2-.-.-P-.',
        '|   |     |',
        '.   .-.-1-.',
        '     \\ \\| |',
        '      T . w-m',
    },
    legend = {
        ['.'] = { name = 'The Terraces', texts = VINES, details = VINE_DETAILS, spawn = a.wander(D + 1, D + 4) },
        ['1'] = { like = '.', spawn = a.lair(D + 4, D + 4, 2) },
        ['2'] = { like = '.', spawn = a.lair(D + 3, D + 4, 2) },
        ['3'] = { like = '.', spawn = a.lair(D + 3, D + 4, 3) },
        s = { id = 'vines_stile', name = 'The Foot of the Terraces', spawn = a.NOTHING,
            desc = [[The first of the wires starts here at a stone post, with a number on it. There's a hut for the vineyard's watchman, no bigger than a cupboard. The vines have put an arm in at the window, and
              shaken hands.]] },
        v = { id = 'vines_walk', name = 'The Middle Terrace', spawn = a.wander(D + 1),
            desc = [[A broad walk of white pebbles goes along the terrace, between lantern hooks. The vines have been cut back from it on both sides, or have drawn back. You wouldn't like to say which. They
              tremble when you go by.]] },
        P = { id = 'wine_press', name = 'The Treading Floor', spawn = a.lair(D + 4, D + 4, 3),
            desc = [[Three stone tubs, as big as rooms, for treading grapes. One's brimming. It has gone on filling itself, bunch by bunch, and a trickle runs down a lead spout into a bucket, and the bucket's roots have cracked the
              floor.]] },
        T = { id = 'tuskers_tub', name = 'The Broken Tub', spawn = a.lair(D + 8, D + 8, 1, 10),
            desc = [[A wine tun lies on its side here with its head stove in. It'd hold a coach. The floor's a foot deep in old leaves, and there's a hollow in them, and the staves by the opening are polished with grease and red
              hair.]] },
        w = { id = 'the_long_walk', name = 'The Top of the Long Walk', spawn = a.NOTHING,
            desc = [[The vines stop at a balustrade. A long walk of white pebbles goes away downhill to the east, between dark hedges cut into shapes that you can't quite make out. At the far end's a house with a great many
              windows, and a light in one of them.]] },
        m = { id = 'balustrade', name = 'The Balustrade', spawn = a.NOTHING,
            desc = [[Stone pears stand along the rail. One has been picked up and put down again, very recently, and there's a clean ring where it was. Steps go down to a gate with a lodge by it, and a lamp in the lodge.]] },
    },
    links = {
        { 'vines_stile', rb.NW, 'orchard_stile' }, { 'vines_walk', rb.W, 'supper_bench' }, { 'balustrade', rb.E, 'manor_gate' },
        { 'vines_4_0', rb.N, 'perry_foot' },
    },
}

-- ---------------------------------------------------------------- the perry pears

local PEARS = {
    [[Pear trees as tall as steeples stand well apart, and the wind goes round in the tops of them. Little hard pears lie in the grass by the thousand. They'd take the lining off your mouth.]],
    [[There's no undergrowth here, only moss, and your feet don't make any noise. Neither do anybody else's.]],
    [[A ladder of forty rungs goes up into a pear tree, and a rope goes on from there. The hat at the bottom has pennies in it.]],
    [[Lightning has split this tree from the top to the root. It has leaves on both halves, and the halves have grown apart, like a family over a will.]],
    [[White dung spatters the moss, and there are feathers standing upright in it. Each of them's as long as your forearm.]],
    [[Buttons. The moss is full of buttons, and hooks, and bits of buckle, pecked bright. Somebody sorts through a good deal up there, and drops what isn't good enough.]],
}
local PEAR_DETAILS = {
    'A pear comes down from a great height and bounces.', 'You\'re being looked at from above, first with one eye and then the other.', 'The trunks creak in turn, like stairs.',
    'A thimble shines in the moss, and then doesn\'t.', 'Smoke stands up from the camp, small and far away.',
}

zone:area {
    id = 'perry', at = { 23, -10 },
    rows = {
        '  .',
        '  |\\',
        'p-.-.-1',
        '   \\|  \\',
        '    J   .-2',
        '    |  /|\\',
        '  .-. f .-.',
    },
    legend = {
        ['.'] = { name = 'The Perry Wood', texts = PEARS, details = PEAR_DETAILS, spawn = a.wander(D, D + 3) },
        ['1'] = { like = '.', spawn = a.lair(D, D, 3) },
        ['2'] = { like = '.', spawn = a.lair(D + 3, D + 3, 2) },
        p = { id = 'perry_gap', name = 'The Edge of the Perry Wood', spawn = a.NOTHING,
            desc = [[The hedge gives way to grey trunks, and the light goes green and tall, like a church. Something's glittering in the moss a little way in. When you get there it's half of a buckle.]] },
        f = { id = 'perry_foot', name = 'The Foot of the Perry Wood', spawn = a.wander(D + 4),
            desc = [[The last pear tree stands on the lip of the terraces with its roots hanging down the wall. The vines have come up to meet them. It's hard to see who has hold of whom.]] },
        J = { id = 'old_jacks_tree', name = 'The Tallest Pear', spawn = a.den(kinds.OLD_JACK, 10),
            desc = [[It goes up, and up, and there's a nest in the top of it like a wrecked ship. Spoons stick out, and candlesticks, and a weathercock. The branches make a stair, worn shiny. A
              good many people have climbed it. Some of their buttons are here.]] },
    },
    links = { { 'perry_gap', rb.W, 'orchard_east' }, { 'perry_foot', rb.S, 'vines_4_0' } },
}
