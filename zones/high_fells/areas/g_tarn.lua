-- The warm tarn (design/sub_zones.md, 6). Nobody in the zone will say what's here. What there is to see says it.
--
-- She's the hardest thing in the fells, she's meant for a party, and no quest sends anybody to her.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.high_fells.fells')
sm.require('packs.high_fells.monsters.comers')
local zone, N = c.zone, c.named

zone:area {
    id = 'tarn', at = { -16, 31 },
    rows = {
        '  s-s  ',
        ' /|/|  ',
        's-T-s  ',
        '  |/   ',
        '  s    ',
        '  |    ',
        '  w-v  ',
        '     \\ ',
        '      a',
    },
    legend = {
        s = { name = 'The Shore of the Tarn', texts = {
            [[The sand's turned to glass, in ripples, and it cracks as you go. It's red-hot colour, but it's cold. A bit further off it's red-hot colour and it isn't. The water steams, all over, quite gently, like soup.]],
            [[Along here there are things laid out in the sun: a plough, a bell, a suit of armour, a cow. They've each been licked. They're all the same smooth shape now, more or less, as soap is.]],
            [[Something has turned round and round here before it lay down, as dogs do. The hollow's a hundred feet across. There are cracks in the rock under it. In the middle's one grey pebble, with a polish on it.]],
            [[The far bank. There aren't any reeds or moss, or midges. There's a stone here with letters in it, older than the dwarves', and somebody's gone to the trouble of putting them in every language there is. It's melted at the part where it says what.]],
            [[Fish lie in the shallows, white, and done to a turn. Nothing's eaten them. There's nothing about that would come down here for a fish.]] },
            details = { 'It\'s warm. It\'s been cold for days, and it\'s warm.', 'The steam moves aside, and comes back.', 'You can hear your own boots. You\'d rather that you couldn\'t.', 'Red light comes and goes on the underside of the cloud, slow, like breath.' },
            spawn = c.lair(5790, 5790, 1) },
        a = N('warm_beck', 'The Warm Beck', [[A stream comes down here, and there's no frost along it. There are primroses, in this wind. You put a hand in, and it's as warm as a bath. A little higher up there's a line of old bones, laid across the path, like a doorstep.]]),
        v = { like = 'w' },
        w = { name = 'Beside the Warm Beck', texts = {
            [[The path climbs next to the beck, over smooth rock. There've been trees. You can tell by the shapes on the ground, white on black, every twig, like frost on a window.]],
            [[There are giants here, four of them, in a row behind a boulder, with their arms over their heads. They're charcoal. The boulder has a hole in it. One of them had brought a very long spear.]] },
            details = { 'The water\'s warmer here.', 'No wind blows in this place. It goes round.' }, spawn = c.lair(5790, 5790, 1) },
        T = N('the_warm_tarn', 'The Warm Tarn', [[Steam goes up off the water, and there's an island in the middle, long, and red, and lying in a curve. It's got a ridge down it like the roof of a church. The steam goes up beside one end of it, and stops, and goes up again.]],
            { spawn = c.den('scathe', 20) }),
    },
    links = c.links('tarn'),
}
