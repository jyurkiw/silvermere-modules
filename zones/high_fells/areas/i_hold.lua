-- Underfell, the dwarves' hold (design/sub_zones.md, 8): the upper halls, which the giants have been into, and the lower, where there's a light
-- on. For 38 and 39.
--
-- The first room's drawn like a man with his arms out: three galleries crossing at a pillar, with the doors at his feet.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.hold')
local zone, N = c.zone, c.named
local SAFE = { 'Protected' }

local DARK = { 'Your steps come back to you from a long way ahead.', 'There\'s a crash, a good way off, and somebody large says a short word.', 'Dust hangs in the light, and doesn\'t come down.',
    'The air\'s dry and cold, and it smells of old bread, faintly. It might only be that you\'re hungry.', 'A grain of plaster falls. Something\'s walking about upstairs, stooping.',
    'All the doors are at the height of your chin.' }
local HALL = {
    [[The hall goes on past the end of your light. The pillars are cut like trees, fir trees, and on every one there's a different bird, low down, where a child could get at it. The noses are all worn off.]],
    [[There's a tide-mark along the wall at giant's elbow height, where they've been leaning. Under it, it's all still as the dwarves had it: a rail for coats, a rack for boots, 311 pegs.]],
    [[A fountain stands here, dry. There's a brass frog at every corner. Somebody's prised off three, and got a hammer to the fourth, and bent the hammer.]],
    [[The floor's a map of the fells in coloured stone. You walk over the gorge in two steps. A child's drawn in a little ship in chalk, where there isn't any sea.]],
    [[Here the roof is so high that there's weather. A fine cold mist's coming down, and somewhere up in it there's a bell, being just touched by a draught, not often.]],
    [[The giants have had a fire here, on the paving, of doors. All round it there are saucepans, in a ring, for seats. Someone's lost at cards, by the look of the cards.]],
    [[Benches, row after row, all facing the one way, to a platform with a stool on it, and on the stool there's a fiddle, with its strings let down. They'd let them down properly. They'd meant to be back.]],
    [[There's a notice board, and all the notices are still up. LOST, ONE GLOVE. FOUND, ONE GLOVE. DEEPDELVE WILL TALK ON ARCHES, FRIDAY. BRING A CUSHION.]],
}
local SIDE = {
    [[A side passage, neat as a drawer. You've to duck for the lamp hooks. There's a scrape all along the roof, made by the top of a very big head, and at each beam there's a small dent.]],
    [[Alcoves go along here on the left, and in each there's a lamp, filled, trimmed, and out. They were put out with a snuffer. There's a stool for reaching up to them.]],
    [[This passage has been walled up in the middle, and then the wall was pulled down, by hands as wide as doors. Beyond it there was only a broom cupboard. All the brooms are broken.]],
    [[There's a handrail here at two heights, dwarf and small dwarf, and a slide next to the stair. The slide's polished. A cushion's been put at the foot of it.]],
    [[Long slates line the wall with names on them, and ticks: who'd be washing up, for the whole of that year. They got as far as the second week of March.]],
}
local ROOMS = {
    [[It was somebody's room. The bed's made. There's a row of boots under it, small, smaller, smallest, and there's a coat on the door with a list in the pocket. String, it says. Candles. Say sorry to Hob.]],
    [[Four beds, a stove and a rocking horse. They've left it all straight. On the pillow there's a paper: GONE TO SIT. BACK SOON. LOVE, M.]],
    [[This one's been turned out by something with large fingers. There's a drawer on the floor, and it's lying all in among a great number of buttons. He'd stopped to sort them by colour.]],
    [[There's a table here laid for two, and a jug with a dead flower. Between the plates there's half of a small loaf. It's been cut very exactly. They've each left theirs for the other.]],
}

zone:area {
    id = 'upper_hold', at = { -46, 33 },
    rows = {
        '    c-c-K-c-c              ',
        '    |   |   |              ',
        'r-r-c   h   c-a-e          ',
        '|      /|\\  |   |          ',
        'r-r   h-h-H c-c a          ',
        '  |    \\|/    |            ',
        's-r-c-c-u-c-c-v-b-b        ',
        '|      /|\\      |          ',
        's-S   H-h-h     b-B        ',
        '       \\|/                 ',
        '    t-c-h-c-g-G            ',
        '        |\\                 ',
        '        h-h                ',
        '          |\\               ',
        '          h-H-p            ',
        '            |\\             ',
        '            h-D-f-f-f      ',
        '                |   |\\     ',
        '                x-X-f-f-f-A',
    },
    legend = {
        h = { name = 'The Great Hall', texts = HALL, details = DARK, light = -120, spawn = c.hunt(5500, 5501) },
        H = { like = 'h', spawn = c.lair(5500, 5502, 2) },
        c = { name = 'A Side Passage', texts = SIDE, details = DARK, light = -150, spawn = c.hunt(5501, 5503) },
        v = { like = 'c', spawn = c.lair(5503, 5503, 2) },
        r = { name = 'The Rooms', texts = ROOMS, details = DARK, light = -150, spawn = c.lair(5500, 5503, 2) },
        a = { name = 'The Armoury', light = -150, texts = {
            [[Racks go from floor to roof, and they're all empty. They've been dusted, though, right to the back. There's a card on the last of them that says GIVEN TO THE LADS AT THE DOOR, and a list. It's a long list. It's mostly blankets.]],
            [[Breastplates used to hang here, in order, and there are 200 nails to say so. The nails go down by sizes. Under the last, very low, somebody has hung up a saucepan lid with a strap on it.]] },
            details = DARK, spawn = c.lair(5502, 5503, 2) },
        e = N('armoury_end', 'The End of the Armoury', [[One case has been left locked, and then unlocked, with a foot. The velvet has places cut in it for thirty-two very small things. A hammer the size of a pin's still there, and off in a corner under the glass, where a big finger couldn't
          reach, a steel dwarf's holding up his fist.]], { light = -150, spawn = c.lair(5500, 5509, 2) }),
        b = { name = 'The Brewhouse', light = -120, texts = {
            [[There are vats here, copper, the size of chapels, and a giant's drunk every one of them dry, and left his chin-marks. The pipes go off over your head like the inside of a goose.]],
            [[Barrels are stacked to the ceiling, stove in. They'd carry them under one arm, and pull the end off with their teeth. There are teeth, too, two or three, where it went wrong.]],
            [[A copper pan lies on its side, and there's a hearth ghast curled up asleep in it, or the place is only warm. The label says STRONG. DO NOT GIVE TO GOATS.]] },
            details = DARK, spawn = c.lair(5500, 5503, 2) },
        B = N('rent_cellar', 'The Rent Cellar', [[A little cellar, with an iron grille, and the grille has a ribbon on it. THE HILL'S, says the slate. MIDWINTERS ONLY. There's a rack for four hundred casks. They've all gone up but one, right at the back, that somebody's put a blanket over.]],
            { light = -150, spawn = c.lair(5501, 5509, 2) }),
        s = { name = 'The School', light = -120, texts = {
            [[Desks, up to your knee, in rows. The lids have been carved on: H LOVES T, TEN TENS IS TOO MANY, and a whole siege, with ladders. On the board in a clear round hand it says, WHAT DOES A STONE WANT?]],
            [[Paper chains hang from corner to corner. Some have come down. There's a sum on the board. IF THERE ARE 60 LOAVES AND 260 PEOPLE. No one has done it. There's a smear, where someone was going to, and leaned on it.]] },
            details = DARK, spawn = c.lair(5501, 5501, 2) },
        S = N('school_corner', 'The Quiet Corner', [[There's a mat here, and a shelf of wooden bricks. Someone's built an arch with them, and it's stood for twenty-two years. In front of it there's a little grey giantess with her arms folded, off some game or other, watching to see if it'll fall.]],
            { light = -120, spawn = c.lair(5501, 5501, 3) }),
        u = N('great_pillar', 'The Great Pillar', [[The whole hold hangs on this one pillar, and they've cut it like an oak. It's got every name on it, on a leaf, from the root up. If somebody died they coloured it in. The bottom rows are all red and gold. The top's green. There's a lot of green.]],
            { light = -100, spawn = c.lair(5500, 5509, 2) }),
        g = N('guardroom', 'The Guardroom', [[Pikes, buckets, a dartboard. The watch bill hangs beside the door, all in Kettil's hand, with a slate under it for the day's word, as strangers are to be asked. He's rubbed it out and written it in again. He's done that every day. You can see where it's worn.]],
            { light = -80, spawn = c.lair(5502, 5502, 2), commands = c.reads('slate', { 'TODAY\'S WORD, says the slate, and then, in chalk, gone over and over: TREACLE.', '"If they can\'t say it," it says below, "they can\'t come in. That goes for you too, Brunna."' }) }),
        G = N('guard_bunks', 'The Guards\' Bunks', [[Six bunks, and somebody's asleep in every one. You hold up the light. They're bolsters, with helmets on. The whole watch slipped off to sit with their families, and nobody told Kettil. There's a note pinned to a bolster, to say they're sorry.]],
            { light = -120, spawn = c.lair(5502, 5503, 2) }),
        p = N('porters_lodge', 'The Porter\'s Lodge', [[A desk with a bell on it, and a book for you to sign. The last name in it is SKARN, and it's gone through eleven pages and the desk. For "purpose of visit" he's put YES.]],
            { light = -60, spawn = c.hunt(5502) }),
        D = N('hold_doors', 'The Doors of Underfell', [[These were the doors: fell steel, thirty feet high, on pins you could turn with a finger. One's off, and lying on its back. The other has a wicket missing out of it. Over the arch there's a line cut deep. COME IN, it says, WIPE YOUR FEET.]],
            { light = -20, spawn = c.lair(5500, 5502, 2) }),
        f = { name = 'The Forecourt', texts = {
            [[A wide white court in front of the hill, with grass coming up along the joints in straight lines. On each side sits a stone dog. You look for the dog that should be on the third plinth. There's only a row of claw marks, going off.]],
            [[This was the market. There are stalls cut in the rock, with a counter each, and prices, in pennies. In the end one there's a stone cat asleep on a stone cushion. You go by quietly. It's just a cat. It's somebody's cat.]],
            [[Cart tracks have been worn in the white paving, a hand deep, coming in heavy. Next to them there's another pair, coming out light. After that there's nothing but moss.]],
            [[A row of lamps goes up to the doors, on posts the height of your chest. Each of the glasses has a dead moth in it, and in the last a live one, looking for the way out.]] },
            details = { 'Smoke\'s going up from somewhere in the hill, thin and blue, and it smells of mushrooms.', 'A loose shutter knocks, high in the rock.', 'The wind goes round the court once, and leaves.',
                'You\'ve the feeling that the paving has just been rung like a bell.' }, spawn = c.hunt(5500, 5502) },
        X = { like = 'x', spawn = c.lair(5500, 5500, 3) },
        x = { name = 'The Looters\' Camp', texts = {
            [[Giants are camping here, on the flower beds. They've got a tent up that's two mainsails, and a heap of what they've got out so far: candlesticks, and bath taps, and a great many spoons.]],
            [[A cart stands by, half full, with a mammoth's harness lying ready. There's a bill tacked on the tail: FOR THE KING'S HALL. ONE STONE, WHITE, FOOTSTOOL SIZE. It's been signed for.]] },
            details = { 'Somebody\'s snoring, and a tent goes in and out with it.', 'There\'s a stewpot, with a chandelier in it.' }, spawn = c.lair(5500, 5500, 3) },
        A = N('forecourt_east', 'The Turn of the Road', [[The road comes round the hill, and there it is. Nobody told you that it'd have windows. There are hundreds, in rows, up the whole of a grey mountain, with shutters, and window boxes, and in all of them there's not one light. No, there's one. It's very low down.]]),
        t = N('low_stair', 'The Head of the Low Stair', [[Steps go down here, shallow, for short legs and long days. The giants have tried them. There's a jammed place at the first bend, where one's left his coat. The dust's been swept off every step, and into a pan, and the pan's hanging on a nail.]],
            { light = -100 }),
        K = N('kettils_watch', 'The Warden\'s Post', [[A round room with four doors, a stool in the middle, and a line painted on the floor all round that. There's somebody lying on the line, and he's been cut in two. He was fifteen feet tall. He'd got most of the way through saying something.]],
            { light = -100, spawn = c.den('warden_kettil') }),
    },
    links = c.links('upper_hold'),
}

local LOW = {
    [[It's warmer down here, and the floors have been swept. Not well, in the corners. It's as if somebody's been doing it all alone, and it's a big place.]],
    [[Store after store, and all of them empty, and every shelf's been washed. FLOUR, says a door. FLOUR. FLOUR. FLOUR. SOAP.]],
    [[A row of small carts is standing here against the wall, on rubbed wheels. There are baskets in them, lined with clean cloths. A cloth's got a crumb in it. It's twenty-two years old and there's a bootlace round it, to keep it from getting lost.]],
    [[There's a bath-house here, with steps down in it, blue tiles and a duck. The water's fresh. There's one towel. It's been folded in the shape of a swan, for whoever's first.]],
    [[The walls along here have been drawn on by the children, at the height of children, and somebody has gone on with it. It gets better. Towards the end it's of everybody, three hundred and ten of them, by name, laughing.]],
    [[Small brass lamps would hang here, one to a hook, one hook to a miner. There are four hundred hooks. They're polished. There aren't any lamps.]],
}
local MUSH = {
    [[Racks of horse muck, and mushrooms coming up in them, white and brown, tier on tier. There's a stool and a small knife. A slate says MONDAY SOUP, TUESDAY SOUP, WEDNESDAY SOUP. For Sunday he's put SOUP!]],
    [[There's a cistern here with pale fish going round in it. They've all got names on a board, and three have been crossed out, with a little drawing of a fish with wings.]],
}

zone:area {
    id = 'lower_hold', at = { -46, 32 }, z = -1,
    rows = {
        'q-q-q-Q-q   o-o            ',
        '|   |   |   |  \\           ',
        'q   W   q-q-o   o-X        ',
        '|   |     |     |          ',
        'q-q-q-q-q-q   O-o          ',
        '  |     |     |            ',
        '  Q     k-k-l-l-l          ',
        '        |/|     |          ',
        '    t-l-N-P     m-m        ',
        '    |     |     |  \\       ',
        '  l-l   l-l-l-m-m-U m      ',
        '  |         |       |      ',
        '  M         l-l-B-l-l      ',
    },
    legend = {
        l = { name = 'The Lower Hold', texts = LOW, details = { 'Somebody\'s humming, a couple of rooms off. It stops.', 'There\'s a smell of soup.', 'A door\'s being closed, very gently, somewhere ahead of you.', 'The floor\'s still damp from the mop.',
            'A lamp has been lit here lately. The glass is warm.' }, light = -100, spawn = c.hunt(5501, 5502) },
        L = { like = 'l', spawn = c.lair(5501, 5502, 2) },
        q = { name = 'The Sleeping Quarters', light = -150, texts = {
            [[Doors go along on both sides, each with a brass knocker in the shape of what they did: a hammer, a loaf, a fiddle, an arch. You find that you're walking on your toes.]],
            [[A corridor with a good carpet. There's a line of galoshes outside of one door, thirty of them. It must have been some party. You can see it through the crack: cups, and hats, and a cake with one slice out.]],
            [[One wall's all windows here, tall ones, and there's a painted sky behind the glass, with a lever to make it evening. Somebody's left it at about four o'clock, in June.]],
            [[The giants got as far as this by crawling. There's a tunnel broken through the wall, and a cap, and a deal of sick. It isn't good for them, being down here. You could almost be sorry.]],
            [[There's a chair by each door, for whoever would sit up with the sick. In one there's somebody sitting. It's stone, and the head's gone. There's a clean handkerchief laid over the place.]] },
            details = DARK, spawn = c.lair(5501, 5503, 2) },
        Q = { like = 'q', spawn = c.lair(5501, 5509, 2) },
        W = N('the_well', 'The Well', [[It goes down three hundred feet, with a rail round and a bucket on a chain. There's a bell by it, to ring for luck. A stone dwarf sits on the kerb with his feet over. He'd only come for water. He's got a wreath of paper round his neck, a new one, for his birthday.]],
            { light = -120, spawn = c.lair(5501, 5501, 2) }),
        o = { name = 'The Forges', light = -80, texts = {
            [[Anvils stand in a double row, like a very quiet choir. Each has its hammer across it. On the wall there's a line in chalk, to be read from any of them: IT HUMS WHEN IT'S RIGHT.]],
            [[There's a trough here for quenching, with an inch of black water. You can see marks on the kerb of it, dozens, small and smooth, where they'd all put a thumb, for luck.]],
            [[Moulds are stacked up along the wall, for ploughs, hinges, a horseshoe for something with toes. The last one that they used is for soup spoons, and there's a tally, 200.]],
            [[Coal, to the roof, and all of it's been put in order of size. He must've had an evening.]] },
            details = DARK, spawn = c.lair(5502, 5503, 2) },
        O = { like = 'o', spawn = c.lair(5503, 5509, 2) },
        X = N('great_forge', 'The Great Forge', [[The furnace has a face, a big placid one, with its mouth open, and it's cold. There's a bar in the tongs before it, as they'd left it. In front is the bench where they poured the last of the steel. A sign hangs by the bellows: BRING ORE.]],
            { light = -60, spawn = c.lair(5503, 5503, 3) }),
        m = { name = 'The Mushroom Cellars', texts = MUSH, details = { 'It drips.', 'It\'s warm, and it smells like the bottom of a wood.', 'There\'s a small pair of clogs by the door, and a bigger pair, and a bigger.' }, light = -100, spawn = c.hunt(5501) },
        k = { name = 'The Bakehouse', light = -60, texts = {
            [[Nine ovens in a row, with iron doors. Eight of them are cold. There's a peel leaning on the wall for each, with a name burned in the handle, and a paper hat on the nail.]],
            [[This table's sixty feet long, and it's been scrubbed till the grain stands up. There's a hollow at every place, both sides, where a pair of hands went, kneading. One hollow's quite new. It's smaller.]],
            [[A scale hangs from the beam. On the one side there's an iron weight, stamped ONE LOAF. On the other there's half of that, and a pencil line, and half of that.]] },
            details = { 'One oven ticks, cooling.', 'There\'s flour in the cracks, still. It\'s been swept, and swept, and it\'s still there.' }, spawn = c.NOTHING },
        N = N('nibs_kitchen', 'The Kitchen', [[It's light! There's a fire, and a lamp, and a table with a cloth. Three hundred and eleven bowls are set out in stacks, and they're clean. A pot of soup's on, that'd do for all of them. By the door there's a board with a row of empty lamp hooks, and a broom.]],
            { light = 100, who = 'nib', flags = SAFE }),
        P = N('the_pantry', 'The Pantry', [[Shelves go up to the roof, and there's one jar. It's strawberry jam. A label says FOR WHEN THEY WAKE UP. He's written it again every year, because it fades, and pasted each on over the last, and now it's as thick as a book.]], { light = -40 }),
        B = N('bread_store', 'The Bread Store', [[This is where the loaves would cool, on slats, thousands of them. It has two doors, and over the one there's painted HOLD, and over the other, NORTH. A ledger's chained to the desk between them. There's a barrow at the north door, very worn, with a child's glove tied on the
          handle.]], { light = -100, spawn = c.lair(5501, 5509, 2) }),
        U = N('fish_stair', 'The Bent Door', [[There's an iron door here to keep the cellars shut at night, and it's been bent in, from below. He's put it back as well as he could. There's a chair against it, a mop through the handles, and a paper that says NO THANK YOU.]],
            { light = -120, spawn = c.lair(5502, 5503, 2) }),
        t = N('low_stair_foot', 'The Foot of the Low Stair', [[The stairs come down into a passage with a lamp in it, burning. It's the first you've seen in here. There's a doormat, and it's been beaten. From somewhere to the east there comes a clatter, like one plate being washed.]], { light = 20 }),
        M = N('mine_head', 'The Mine Head', [[An iron cage hangs over a hole, and by it are ladders, in case. All the hooks on the wall are empty. A board gives the shifts, ONE to FOUR, and who's down. It says that nobody's down. Under that, small, with a shake in it, it says SOMETHING IS.]], { light = -120 }),
    },
    links = c.links('lower_hold'),
}
