-- The Reeds (design/sub_zones.md, 2), for 20 to 23: a track with white stones on it, and lights where there are no stones. Then the low road east to the
-- town, and the causeway and the punt way southeast to the Holms, one for each state of the water.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local zone = sm.require('packs.sallow_mere.zone')
local kit = sm.require('packs.sallow_mere.kit')
local tide = sm.require('packs.sallow_mere.tide')
local rb = kit.rb

local DIM = -50
local REED, LIGHT, POOL = kit.wild(3100, 3102, 1), kit.wild(3100, 3100, 2), kit.wild(3101, 3103, 2)

zone:area{
    id = 'reeds', at = { 17, 7 }, z = 0,
    rows = {
        '  r-1   S',
        ' /   \\ /',
        'r     p-3',
        '|     |  \\',
        'r-1   p   3-p',
        '   \\ /   /  |',
        '    p   p   3-D',
        '    |   |  /',
        'r-r-1   1-p       s',
        '|    \\ /   \\      |',
        '1     r     1-r   t',
        '|     |     |     |',
        's-s   t-s-t-s-s   s-s',
        '|  \\ /  |      \\ /  |\\',
        's   s   l-2-l   t   J s-t-t-s-t-s-t-E',
        '|      /  |      \\   /      |   |',
        'r-1   2   l-l     r-1     r-r   r',
        '   \\ /       \\   /  |     |  \\ /',
        '    r         2-p   3-p   1   1',
        '   / \\       /  |      \\  |   |',
        '  r   l-l-l-l   3       p-p   1',
        '   \\    |        \\     /   \\  |',
        '    1   2-2       p-G-p     r-r',
        '     \\ /   \\      |   |     |',
        '      r     l-2   3   p-3   1-r',
        '      |        \\ /       \\     \\',
        '      r-1       l         p     r-K',
        '         \\     / \\       /     /',
        '          r   2   2     3     1',
        '          |    \\ /       \\   /',
        '          1-r   l         C-p',
        '             \\ /|',
        '              r 2-l-Z',
    },
    legend = {
        s = { name = 'The White-Stone Track', spawn = kit.wild(3100, 3102, 1), light = DIM, detail_pct = 55, texts = {
            [[The track's two feet wide, of laid reed, and it gives. White stones go along one side of it, each as big as a loaf, ten steps apart. You can
                always see one from the last one. You can't ever see two.]],
            [[Reed stands on both sides like a crowd at a hanging, leaning in to look. When the wind drops, it goes on whispering for a moment, and then
                notices.]],
            [[A stone's been moved here. There's the dent where it was, and there it is, six feet off, by some water, looking as if it had always been
                there. Somebody has scratched NO on it.]],
            [[The track goes over a black channel on two hurdles and a door. There's a letter slot in the door, and you can see fish go by.]],
            [[A gap has been cut in the reed and the bundles stacked, tied, and left. A hat's on top of one of them. The rest of it's been gone a
                fortnight.]],
            [[It opens out for a few yards, and there's sky. You can make out a line of posts and roofs, up to the north, standing on nothing, and smoke.]] },
            details = { 'It booms, somewhere, like a man blowing over a jar.', 'Water has come up through the track, and gone down again.',
                'There\'s a light, off to the side. There\'s no stone by it.', 'Midges have found you.', 'Something is counting, quite softly.' } },
        t = { like = 's', name = 'Where the Stones Have Been Moved', spawn = kit.lair(3100, 3102, 2) },
        E = { id = 'low_road_head', name = 'The End of the Reeds', spawn = REED, desc = [[The reeds stop. There's the mere: miles of it, flat, brown and shining, with roofs standing up out of the middle, and past those a rock with a tower on. The
            old road goes straight down into it between two rows of dead limes. Weed hangs in the limes. A board says SALLOW WELCOMES.]] },
        J = { id = 'jorys_hide', name = 'Jory\'s Hide', flags = kit.SAFE, spawn = kit.person(sm.id.monster('jory_sedge')), desc = [[Five bundles of reed, leaned together, make a room for one, and
            here's the one. He has blocked up the east side with mud. There's a tin of white paint, a brush, and a heap of stones that he's not got
            round to. He doesn't light a fire. He isn't going to be mistaken for anything.]] },
        r = { name = 'The Reeds', spawn = REED, light = DIM, detail_pct = 62, texts = {
            [[You push through it sideways. It's reed in front and reed behind, and it closes up after you without a mark, so that you might have been
                put down here by a hand.]],
            [[The old reed has fallen and the new's come up through it, year on year, till there's a floor. It rocks. What it's floating on is anybody's guess, and
                a heron's.]],
            [[Something has been through here on its belly, and flattened a road as wide as a cart. All the stalks lie the same way: towards the water.]],
            [[There's a nest at the height of your face, woven round four stalks. The egg in it's as big as your fist, brown, and warm.]],
            [[A row of eel-hives stands rotting in the wet. Every one has a white stone put in it, for luck, or to know it by. In the last there's a
                finger bone, and a ring on that.]],
            [[The reed's been burned here, in a round black patch. New green spears have come up all over it. In the very middle, there's an iron lantern
                hook, on a pole, twelve feet high. Who would you light, out here?]],
            [[It's so thick that it's dark, and the ground's gone. You go from root to root. Between them it's black, and there's a sort of breath
                off it.]],
            [[You find a boot, and a bit on another boot, and then a neat small camp: a kettle, a blanket, a book open on its face. The track to it's quite
                clear. There isn't one away.]] },
            details = { 'A reed bunting says its one thing.', 'One of the reeds has an eye.', 'You can hear somebody breathing. It\'s you.',
                'There are webbed prints, in sixes.', 'It smells of old pennies.', 'A stalk snaps, over to your left. Then nothing does.',
                'A dragonfly settles on your sleeve, and thinks better of it.' } },
        ['1'] = { like = 'r', name = 'A Butterbump\'s Stand', spawn = kit.lair(3101, 3102, 2) },
        l = { name = 'Among the Lights', spawn = LIGHT, light = DIM, detail_pct = 58, texts = {
            [[There's a lantern ahead. It's a good, yellow, sensible light, about the height of a man's hand, and it bobs as he walks. You can almost hear his
                boots. When you get there it's further on.]],
            [[This was a track. It's stopped being one, a while back, without saying so. The water's over your ankles and perfectly warm.]],
            [[Lights go by on both sides, in twos and threes, in no hurry, like people coming home from church. One of them stops. It would seem to be
                waiting for you.]],
            [[There's a row of hats on the water, brim up. They're all different sorts. They turn round slowly, all together, and stop, pointing at you.]],
            [[A signpost has been put here. THE STILTS, it says, that way, and a hand, pointing. It's very well done. The paint comes off on your
                thumb, wet.]],
            [[It's a street of lamps. They go away from you in two rows, dwindling, over black water, as even as teeth. There's a street's worth of
                quiet, too.]],
            [[A man's standing in the pool with his back to you and his arm out. He's got hold of something. There's nothing there now. He's been
                there for years, and moss has grown on the arm.]] },
            details = { 'It\'s warm, the way a stable\'s warm.', 'Somebody says your name, or somebody\'s.', 'There aren\'t any stones.', 'Your shadow goes the wrong way.',
                'It\'s further than it looks.', 'The nearest light dips, as if it had taken off a hat.' } },
        ['2'] = { like = 'l', name = 'A Ring of Lights', spawn = kit.lair(3100, 3100, 3) },
        Z = { id = 'last_lamp', name = 'The Last Lamp in Sallow', spawn = kit.boss(sm.id.monster('the_lamplighter')), light = 0, desc = [[It's a lamp-post, a real one, black iron, with BY ORDER OF THE MOOT on the
            base. It's a mile from any street. It must have come here by itself. All round it hang lights with nothing to hang on, and every one of them's
            been trimmed and wiped. There's room for a few more. A ladder leans on the air.]] },
        p = { name = 'The Eft Pools', spawn = POOL, detail_pct = 58, texts = {
            [[Clear water, brown as tea, over a bed that's been swept. Six stones have been put in a ring on the bottom. Six more, a bit further on. It's
                somebody's front room.]],
            [[Walls of plaited reed stand in the pool, just as high as your knee, with gaps left for doors. There are pike's jaws over the doors, with
                snail shells set in them for eyes.]],
            [[A rack of fish hangs drying between two poles. They're sorted by size and there are thirty-six. Somebody's eaten one, and put a carved fish in the
                gap.]],
            [[Weed's been trained up strings here, in rows, as you'd do beans. It moves about, though the water doesn't. There are small faces in it, all
                hands and gills, and then there aren't.]],
            [[A drowned gate's the middle of this place. They've hung it with clam shells and orange crests, and put down flowers. PLEASE SHUT, it says.
                They have, very carefully.]],
            [[The pool goes down in steps. On the top step there are six small spears, and six small lids with straps on. You'd say that it was a school.]] },
            details = { 'Something plops.', 'Six ripples go out, one inside another.', 'The bottom\'s further down than it was.', 'Somebody has tied a ribbon of weed round a post.',
                'You\'re being counted.', 'A tail goes round a corner, not fast.' } },
        ['3'] = { like = 'p', name = 'An Eft Hall', spawn = kit.lair(3102, 3103, 2) },
        D = { id = 'singing_pool', name = 'The Singing Pool', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:eft_caller'), { sm.id.monster('sallow_mere_monsters:eft_spearman'), sm.id.monster('sallow_mere_monsters:eft_netter') }, 2), desc = [[It's quite round, and you can't see
            the bottom. Shells have been hung over it on strings. When something moves down there, a long way down, they knock together, one after another, from the
            middle out. There's a flat stone at the edge with two worn places for knees.]] },
        C = { like = 'p', name = 'The Callers\' Steps', spawn = kit.elite(sm.id.monster('sallow_mere_monsters:eft_caller'), { sm.id.monster('sallow_mere_monsters:eft_spearman'), sm.id.monster('sallow_mere_monsters:eft_netter') }, 3) },
        S = { id = 'old_eft_pool', name = 'An Old Eft\'s Pool', flags = kit.SAFE, spawn = kit.person(sm.id.monster('old_six_spot')), desc = [[A warm, shallow pool with a south wall. An armchair stands in it, up to the
            seat. There's a shelf with a straw hat's box, a clay pipe that he can't have worked out, and a row of six cups. He's polished the handles. He
            doesn't seem to drink from them.]] },
        G = { id = 'leech_pool', name = 'The Leech Pool', spawn = POOL, desc = [[It's green, still, and about as deep as your thighs. The edge is trodden, by bare feet, one size, going in
            and coming out. A clean jar's been left on a post with a bit of muslin over it. Nothing's moving in the pool at all, and then you put your shadow on it.]] },
        K = { id = 'holm_hard', name = 'The Hard', spawn = REED, desc = [[A tongue of shingle runs out of the reeds and down into the mere. Low islands lie off to the southeast, one behind the other, each with a tuft of thorn on. A
            line of stones goes out to them. There's also a punt, on a post, with a pole in it. Which of those is any use depends on the time of day.]] },
    },
    links = { { 'reeds_0_7', rb.W, 'reed_gate' }, { 'reeds_9_4', rb.N, 'stilt_stair' }, { 'low_road_head', rb.E, 'low_road_0_0' },
        { 'holm_hard', rb.SE, 'causeway_0_0' }, { 'holm_hard', rb.E, 'holm_water_0_0' } },
}

-- ---------------------------------------------------------------- the causeway, and the water beside it

zone:area{
    id = 'causeway', at = { 35, -7 }, z = 0,
    rows = { 'c', ' \\', '  w', '   \\', '    c' },
    legend = {
        c = { name = 'The Holm Causeway', spawn = kit.wild(3200, 3202, 1), texts = {
            [[Flat stones lie on the mud in a line, weedy, a stride apart. They were laid by somebody with longer legs. Out on either side it shines, all
                the way to the sky, and small things run about on it.]],
            [[You're halfway, and it's a good way back. The stones are wet on top. A cork float hangs in the air on a stick, a yard higher than your head, to show
                where the water comes to.]] } },
        w = { id = 'causeway_wreck', name = 'A Wreck on the Causeway', spawn = kit.wild(3200, 3202, 2), desc = [[A lugger lies right across the stones with her ribs open, and you go through her, in at one side and out at the
            other. She was carrying tea. There's a black sort of peat in the bottom of her that still smells of it. The name's been taken off with an axe.]] },
    },
    links = { { 'causeway_0_0', rb.NW, 'holm_hard' }, { 'causeway_2_2', rb.SE, 'near_holm' } },
}

local OPEN = { name = 'On the Open Mere', spawn = kit.wild(3200, 3202, 1), detail_pct = 50, texts = {
    [[The pole goes down, and down, and finds something, and you lean on it. Brown water goes by with a skin of sky on it. There's nothing out here to say
        how fast you're going, or whether you are.]],
    [[You come over a hedge. It's quite plain, ten feet under, with a gate in it, and beyond that there's a field. Small fish are going about in it
        in flocks.]],
    [[There's a channel marked with withies. A bottle's tied on each, and the wind blows over the necks, and it's a tune, nearly.]],
    [[The water has gone smooth, in a wide round patch, just here. It bulges a little. You take the pole out, and sit still, and it goes away, at its own
        pace, towards the Stilts.]] },
    details = { 'The bottom of the punt has a hoofmark in it.', 'A long way off, a bell.', 'If it were low now, you\'d be standing on somebody\'s barley.',
        'Something bumps along underneath, from end to end.' } }

zone:area{
    id = 'holm_water', at = { 35, -6 }, z = 0,
    rows = { 'o-o', '   \\', '    o', '     \\', '      o' },
    legend = { o = OPEN },
    links = { { 'holm_water_0_0', rb.W, 'holm_hard' }, { 'holm_water_3_2', rb.SE, 'holm_beach' } },
}

zone:area{
    id = 'north_water', at = { 34, 5 }, z = 0,
    rows = { 'o-o-o', '     \\', '      o-o-o', '           \\', '            o' },
    legend = { o = OPEN },
    links = { { 'north_water_0_0', rb.NW, 'east_mooring' }, { 'north_water_6_2', rb.E, 'school_stage' } },
}

zone:area{
    id = 'low_road', at = { 36, 0 }, z = 0,
    rows = { 'a-a-L-a-g' },
    legend = {
        a = { name = 'The Low Road', spawn = kit.wild(3200, 3202, 1), texts = {
            [[It's a good road still, under an inch of silt. Dead limes stand along it, hung with green weed as if for a wedding. There's a milestone, and an
                oyster on it.]],
            [[The road goes down, and the mud on either side goes up, and stands over you, wet and ribbed. You can see the line on the lime trunks where the
                water has its other edge. It's above the first fork.]],
            [[Cartwheels have gone along here, and hooves, and a great many feet, all going the same way, out. They're forty yards, and then they're running,
                and then there aren't any.]] } },
        L = { id = 'last_lime', name = 'The Last Lime', spawn = kit.lair(3200, 3202, 2), desc = [[The biggest of the limes has a rope ladder in it, and a platform, high up, with a rail. A
            cage hangs from the lowest bough with a loaf in it, gone to stone. Bread for the road, it says, on a card. It's a very steady hand. A.H.]] },
        g = { id = 'west_gate', name = 'The West Gate of Sallow', spawn = kit.wild(3200, 3201, 1), desc = [[Two stone posts, with a stone eel on one of them and a stone ferryman on the other. The road drops
            between them, by a hill that people used to complain about, and there, below you and running with water, is the end of a street. Somebody left a lamp
            in a window, and it isn't lit, but it's been polished.]] },
    },
    links = { { 'low_road_0_0', rb.W, 'low_road_head' }, { 'west_gate', rb.D, 'streets_0_8' } },
}

local COVERED = 'It\'s under two fathoms of brown water, going by quite fast. There\'s a gull sitting on it.'
local AGROUND = 'The punt\'s sitting on the mud, with a crab in it. There\'s nothing here to float her.'
tide.only('low', 'low_road_head', 'east', COVERED)
tide.only('low', 'holm_hard', 'southeast', 'The stones go down into the water, one, two, and then it\'s only water. The islands are a good deal smaller than they were.')
tide.only('high', 'holm_hard', 'east', AGROUND)

return { COVERED = COVERED, AGROUND = AGROUND, OPEN = OPEN }
