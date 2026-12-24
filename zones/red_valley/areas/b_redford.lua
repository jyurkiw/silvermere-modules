-- Redford (design/sub_zones.md): a village up to its eaves in clay. Its people live in the attics and go about on planks. Under them are the
-- streets, and the others. Levels 10 to 12.
--
-- Three ways down: the belfry stair, a chimney with a rope in it, and the mill's trap. The puzzle in the chancel is story/stars.lua's.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local a = sm.require('packs.red_valley.areas.common')
local people = sm.require('packs.red_valley.monsters.people')
local kinds = sm.require('packs.red_valley.monsters.redford')
local shops = sm.require('packs.red_valley.items.shops')
local tells = sm.require('packs.red_valley.monsters.tells')
local zone, rb, D = a.zone, a.rb, a.BAND.REDFORD

-- ---------------------------------------------------------------- on top

local PLANKS = {
    [[Planks go from roof to roof over the clay, and they bounce. Smoke comes up out of the ground on either side, from chimneys no higher than your
      knee.]],
    [[This was the street. You can tell by the inn sign, which is at the level of your boots: a pear tree, with a good many swallows' nests on it.]],
    [[The clay has set like a red sea with the wind on it. Rooftops ride on it at all angles. Somebody has planted beans along a gutter.]],
    [[Washing hangs between two chimneys, and a goat's asleep on a dormer. You have to go round it. It's the goat's dormer.]],
    [[A handrail of old bed-ends runs beside the planks. The knobs have been polished by twenty-two years of mittens.]],
    [[There's a garden in here, between two gables, with a scarecrow in a good hat. It was somebody's best hat, and nobody says whose.]],
}
local PLANK_DETAILS = {
    'A weathercock stands on the ground, and hens walk round it.', 'Under the planks, something knocks, and waits, and knocks.',
    'A child\'s drawing of a street is pinned to a chimney. It has doors in it.', 'It smells of peat and drying clay, and of bread.',
    'Two women are talking from one skylight to another.', 'A saucer of milk has been set down beside a crack.',
}
local CHIMNEYS = {
    [[The planks stop here. The roofs go on without them, stove in and sagging, with the thatch gone black. Things rustle in it, and they aren't small
      enough to be mice.]],
    [[A row of chimneys sticks up out of the mud like the fingers of a glove. Two of them have ropes round them, new ones, and nobody in Redford can
      afford rope.]],
    [[A roof has fallen in, and you can see down into a bedroom, with the bed made. The quilt has been folded back at the corner. It wasn't like that the
      last time somebody looked, they say.]],
    [[Thatch slopes up on both sides and meets overhead, and you go between, bent double. There are holes in it, edged with silk, and each of the holes has
      a pair of feelers in it.]],
    [[The clay has cracked wide open along the line of a wall. A cold breath comes up out of the crack, regular as sleeping.]],
    [[Somebody has laid flowers on a ridge tile. They've been laid there every week by the look of it, and every week something has eaten them.]],
}
local CHIMNEY_DETAILS = {
    'There are soot handprints going down the inside of a flue.', 'A sack lies in the gutter, clinking when you nudge it.',
    'Bits of shell crunch, brown and shiny, as if someone had broken a bench.', 'A name\'s painted on the slates, and a date.',
    'The ridge has a groove along it where things drag themselves.',
}

zone:area {
    id = 'redford', at = { 8, -11 },
    rows = {
        '    A',
        '    |',
        '  w-b',
        '    |\\',
        '    p-p-S',
        '   /  |',
        '  p   p-c-1',
        '  |   |  \\|',
        'H-p-p-B-p-p-N',
        '  |   |   |',
        '  c 2-p-p c-3',
        '  |   | |  \\|',
        '  R-c p F-p-p-G',
        '    |   |   |',
        '    1   p-p c-c',
        '    |\\  |  \\|',
        '    c-c-M   p',
        '           /',
        '          t',
        '          |',
        '        o-t',
        '           \\',
        '            P',
    },
    legend = {
        p = { name = 'Redford, on the Planks', texts = PLANKS, details = PLANK_DETAILS, spawn = a.NOTHING },
        c = { name = 'Redford, Among the Chimneys', texts = CHIMNEYS, details = CHIMNEY_DETAILS, spawn = a.wander(D + 1, D + 3) },
        ['1'] = { like = 'c', spawn = a.lair(D + 1, D + 1, 2) },
        ['2'] = { like = 'c', spawn = a.lair(D + 3, D + 3, 2) },
        ['3'] = { like = 'c', spawn = a.lair(D + 1, D + 1, 3) },
        A = { id = 'redford_track', name = 'The Track to Redford', spawn = a.NOTHING,
            desc = [[Posts mark the way down over the folds of red clay. Each has a boot nailed to it, for a joke, or so that you'll know what's under you if you step off to
              the side.]] },
        b = { id = 'redford_sign', name = 'The Edge of Redford', spawn = a.home(people.REDFORDER),
            desc = [[A finger of black oak sticks up out of the ground. It's the top of the signpost. REDFORD, it says, PLEASE WALK YOUR HORSES. Beyond it are planks, laid from
              one rooftop to the next.]] },
        w = { id = 'redford_wash', name = 'The Wash House Roof', spawn = a.NOTHING,
            desc = [[There's a spring in the wash house, and the clay didn't stop it: it comes up through the ventilator, warm, and the whole of Redford does its shirts here. A
              tin duck goes round in it.]] },
        S = { id = 'redford_forge', name = 'The Hayloft Forge', room_type = 'Shop', shopnum = shops.SMITHY, spawn = a.keeper(people.SMITH),
            desc = [[It was the loft over the stables, and you come in by the door they pitched the hay through. The anvil had to be dug up. There are blades along the beam, and
              mail on pegs, and a horse's halter with nothing in it that nobody has liked to take down.]] },
        H = { id = 'hale_attic', name = 'Goody Hale\'s Attic', spawn = a.home(people.HALE),
            desc = [[A rag rug, a kettle, a stuffed owl, and a rocking chair with a view of a chimney. It's as neat as a ship. A trapdoor in the floor has a chest of drawers
              standing on it, and an anvil standing on that.]] },
        B = { id = 'belfry', name = 'Redford Belfry', spawn = a.home(people.MARL),
            desc = [[You climb in through the louvres. Three bells hang in here with socks on their clappers. Between them there's a bed, a desk, and a great many hymns with writing
              on the back. A stair goes down into the dark, with a chain across it and a card on the chain: SERVICES AS USUAL.]] },
        N = { id = 'wrens_roof', name = 'Wren\'s Roof', spawn = a.home(people.WREN),
            desc = [[New yellow thatch, laid by somebody who takes pride in it. A drawer full of tools stands open on the ridge: a real drawer, from a chest, with a blanket still
              tacked in the bottom and a bit of ribbon.]] },
        R = { id = 'chimney_rope', name = 'A Chimney with a Rope', spawn = a.lair(D + 3, D + 3, 2),
            desc = [[This chimney's a wide one, from a kitchen, and a rope goes down it, hooked over the rim with a stolen church candlestick. The soot has been rubbed off one side. Whoever
              comes and goes by it is about your size.]] },
        F = { id = 'redford_maypole', name = 'The Green', spawn = a.home(people.REDFORDER),
            desc = [[The top of the maypole stands up out of the clay, as high as your chest, with ribbons on it. They're new. They dance round it every spring, on planks, and they go
              quietly, on account of the downstairs.]] },
        M = { id = 'redford_mill', name = 'The Mill Loft', spawn = a.NOTHING,
            desc = [[The upper half of a wheel stands at the wall outside, and it creaks a hand's breadth round and back again, as if there were still water down there trying. There's a trap in
              the floor for sacks, with a hoist, and the chain goes down a long way.]] },
        G = { id = 'redford_ford', name = 'Where the Ford Was', spawn = a.NOTHING,
            desc = [[The river Red ran here. It goes underground now, at the edge of the clay, with a gulp, and comes up again when it's past the village. You cross by the coping stones of a
              bridge. East is long grass and the first of the apple trees.]] },
        t = { name = 'The Pitmen\'s Path', details = PLANK_DETAILS, detail_pct = 0, spawn = a.wander(D + 1, D + 3), texts = {
            [[The path goes down out of the village between banks of nettles. There are broken pots trodden into it all the way, to keep your feet dry, and some of the pots
              have faces.]],
            [[Clay carts went this way for a hundred years, and wore it down till the banks are over your head. Roots hang out of them. Somebody has been along lately in very large flat
              boots.]],
            [[The path crosses the river by a slab. The water's as red as wine and leaves a red line on the stone, and today it's a hand's breadth higher than yesterday's.]],
        } },
        o = { id = 'redford_graves', name = 'The New Graves', spawn = a.lair(D, D, 2),
            desc = [[Sixty-three wooden crosses stand in rows on a bank, facing the village. There's nobody under them. The names are very well cut. Some of the crosses have been pulled up, and laid
              down neatly, by somebody who'd come to see if it was theirs.]],
            commands = a.reads('Read what? There are the crosses.', { crosses = 'Hale, Thatcher, Pym, Pym, Pym. A cross at the end is smaller than the rest, and says only DABNEY\'S CHILD, and '
                .. 'somebody has carved a rude face on it, lately.' }) },
        P = { id = 'pits_gate', name = 'The Head of the Pits', spawn = a.NOTHING,
            desc = [[The ground stops. There's a hole in front of you that you could put Redford into, with steps cut round the sides as if for a giant, and smoke going up from three places. It's
              full of a slow, wet, slapping noise.]] },
    },
    ways = {},
    links = {
        { 'redford_track', rb.N, 'camp_south_gate' }, { 'belfry', rb.D, 'nave' }, { 'chimney_rope', rb.D, 'thieves_kitchen' },
        { 'redford_mill', rb.D, 'mill_cellar' }, { 'redford_ford', rb.E, 'orchard_ford' }, { 'pits_gate', rb.S, 'pits_rim' },
    },
}

-- ---------------------------------------------------------------- underneath

local STREET = {
    [[The clay never filled the street right up. There's a crawl along under the eaves, roofed with mud, and then it opens, and you're standing between two rows of
      front doors.]],
    [[Cobbles, a gutter, a horse trough with ice on it. The sky's a yard over your head, and it's red, and it has a plough stuck in it.]],
    [[Lamps are lit in the windows, very small, and very blue. The curtain moves in one of them. It's only somebody seeing who it is.]],
    [[A baker's tray lies here with its loaves on, turned to stone or something like it. One has had a bite taken out. There's a tooth in it.]],
    [[The mud has run down the housefronts like candle wax, and people have walked through it, a good many times, to and fro. All the prints have toes.]],
    [[Somebody has swept the step, and the path, and the street in front of the path. There's a broom against the wall. It's still swaying.]],
}
local STREET_DETAILS = {
    'A door closes softly behind you.', 'You can hear somebody humming, with a mouthful of something.', 'A dog\'s lead hangs over a gatepost. The other end goes into the wall.',
    'Water ticks. It might be a clock.', 'A card with a gilt edge has been put through a letterbox, and not taken in.', 'There\'s a smell of cold cabbage.',
}
local HOUSES = {
    [[The table's laid for one, and the chair has been pulled out. Clay fills the hearth and comes halfway across the rug. There's a dent in it, of somebody lying on their
      side.]],
    [[There's a cradle, a clothes-horse and a kettle on the hob. Red water has been poured into four cups. Three have been drunk.]],
    [[A bedroom, with the ceiling down as far as the bedposts. The bed's full of clay, and it has been tucked in.]],
    [[This was a cobbler's. Boots stand in pairs along the shelves, mended and labelled, and all the pairs have been tried on by something with wet feet.]],
    [[Someone's been at the drawers. There's a trail of forks to the window, and at the end of it a chimney thief's glove, and what was in the glove.]],
    [[Every chair in the house has been piled against the door, on the inside. It's a stout door. They came through the wall.]],
}
local UNDER = -150

zone:area {
    id = 'under', at = { 9, -14 }, z = -1,
    rows = {
        '  V-C',
        '    |',
        '    N-f',
        '    |',
        '  h K-.-h',
        '  |/|  \\',
        'T-.-.-. .-2',
        '  | |\\|  \\|',
        '  1 h .-.-.',
        '  |   |   |\\',
        '  .-.-m h-. h',
        '  |   |   |',
        '  I-. s-.-1-.',
        '  |     | |',
        '  h   h-.-.-2',
        '        |',
        '      L-J',
        '        |',
        '        Q',
    },
    legend = {
        ['.'] = { name = 'The Street Under Redford', texts = STREET, details = STREET_DETAILS, light = UNDER, spawn = a.wander(D, D + 2) },
        h = { name = 'Somebody\'s House', texts = HOUSES, light = UNDER, spawn = a.lair(D, D, 2) },
        ['1'] = { like = '.', spawn = a.lair(D, D + 2, 2) },
        ['2'] = { like = 'h', spawn = a.lair(D, D + 2, 3) },
        N = { id = 'nave', name = 'The Nave', light = UNDER, spawn = a.wander(D),
            desc = [[The stair comes down among the pews, or among their backs, since the clay has filled them as evenly as a cake tin. You could walk on it. It has been walked on. They come in
              on Sundays, by the marks, and kneel, and then they can't get up.]] },
        f = { id = 'font', name = 'The Font', light = UNDER, spawn = a.lair(D, D, 2),
            desc = [[A stone font stands clear in a pit that somebody has kept dug round it. The water in it's clean. There's a hat lying beside it, a curate's, which has been used
              for something and dried in the shape.]] },
        C = { id = 'chancel', name = 'Under the Painted Sky', light = UNDER, spawn = a.wander(D),
            desc = [[The clay stopped at the hymn board, and the vault's so near that you could touch it. It's painted dark blue, with the winter sky in silver: the PLOUGH, the GOOSE, the
              LANTERN and the CUP. Children have scratched marks on the wall, in fives. They used to COUNT them.]] },
        V = { id = 'vestry', name = 'The Vestry', light = UNDER, spawn = a.lair(D, D, 1),
            desc = [[Surplices hang along the wall like a queue. The desk's dry, and there's a tall REGISTER on it under a candlestick, and next to that the PARISH BOOK, which is chained, and open at
              a page about paint.]] },
        K = { id = 'church_door', name = 'The Church Porch', light = UNDER, spawn = a.wander(D, D + 2),
            desc = [[The door has been pushed open against the clay, a little at a time, over a long while. There are notices in the porch. The flower rota goes up to the week that it
              happened, and then on, in another writing, for twenty-two years.]] },
        T = { id = 'thieves_kitchen', name = 'The Kitchen Under the Chimney', light = UNDER, spawn = a.lair(D + 3, D + 3, 2),
            desc = [[The rope comes down into a wide brick hearth. Spoons are laid out along the dresser in order of size, ready for the sack, and there's a list. They had a system. A bench has
              been wedged under the door handle.]] },
        I = { id = 'pear_tree_inn', name = 'The Pear Tree', light = UNDER, spawn = a.lair(D, D, 3),
            desc = [[It's a low taproom with a red floor. Five of them sit round a table in their nightshirts with their mugs in front of them, not drinking and not talking. It looks a good deal
              like any other night at the Pear Tree. Then they all look round.]] },
        m = { id = 'mill_cellar', name = 'The Mill Floor', light = UNDER, spawn = a.wander(D + 2),
            desc = [[A chain hangs down through a trap in the roof. The millstones are here, and they've ground whatever got between them. The flour has been rained on, and it has set in the shape of
              the sacks after the sacks went.]] },
        s = { id = 'mill_race', name = 'The Mill Race', light = UNDER, spawn = a.lair(D + 2, D + 2, 2),
            desc = [[The river comes in at one wall and goes out by another, red and quick. It has been carrying the village off, a spoonful at a time. Things have heaped themselves up along the
              edge, the shape of cupboards, and wait their turn.]] },
        L = { id = 'sextons_shed', name = 'The Sexton\'s Shed', light = UNDER, spawn = a.lair(D + 8, D + 8, 1, 10),
            desc = [[Spades hang on the wall, each with its outline drawn round it. One outline's empty. A plan of the churchyard has been drawn on the door in chalk, with all of the
              spaces numbered, and there are more numbers than there are people in Redford.]] },
        J = { id = 'moot_steps', name = 'The Steps of the Moot Hall', light = UNDER, spawn = a.lair(D, D, 2),
            desc = [[There's a queue on the steps, or there was: the clay has kept the places. Each of the hollows has a pair of footprints in it and a small round one beside, where somebody stood
              a money bag down. A bell on a desk goes *ting*, inside.]] },
        Q = { id = 'moot_hall', name = 'The Moot Hall', light = UNDER, spawn = a.den(kinds.REEVE, 80),
            desc = [[A long room with the king's arms on the wall and a table under them. There's a candle, a slate and a strong box with a slot in the lid. The slate has every house in Redford
              on it, and what each owes, with twenty-two years of interest. It's all been added up correctly.]],
            on = { tick = tells.boss {
                kind = kinds.REEVE, every = 5, word = 'pay', damage = { 15, 28 },
                warn = 'The Reeve runs a finger down the slate, stops at your name, and holds out his hand. "Outstanding," he says.',
                room = 'The Reeve runs a finger down the slate, and holds his hand out to %s.',
                safe = 'You put five gold crowns in the hand. The Reeve looks about for his pen.', others = '%s pays up.',
                hit = 'The Reeve distrains upon your goods, and you happen to be wearing them!',
                answer = function(p)
                    if p:take{ gold = 5 } then return true end
                    p:tell('You turn your purse out. "Coin," says the Reeve. "Five crowns."', 'yellow')
                    return false
                end,
            } } },
    },
    links = {
        { 'nave', rb.U, 'belfry' }, { 'thieves_kitchen', rb.U, 'chimney_rope' }, { 'mill_cellar', rb.U, 'redford_mill' },
    },
}
