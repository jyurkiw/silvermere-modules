-- The observatory's upper floor (design/sub_zones.md, section 8): the one place in the city that has always known there's something outside.

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.scholars')
local N = c.named

c.zone:area{
    id = 'observatory', at = { 38, 60 }, z = 1,
    rows = {
        'R  ',
        '|  ',
        'S-D',
    },
    legend = {
        S = N('observatory_stair', 'The Observatory Stair', [[The stair winds up past slits of window. On each landing there's a chart of the night sky, and on each there's one more star than
              on the last. Somebody's been keeping count of something.]]),
        D = N('observatory_dome', 'The Dome', [[A copper dome with a slot in it, and a long brass tube that looks up through the slot. It's been taken off its stand, and turned. It points low,
              now, a long way off. Put your eye to it, and there's a pass, and snow, and a very small light. A night log lies on the stool.]], { commands = c.reads('log', {
                  'The night log, in a small round hand. It says very little about stars.',
                  '"Clear. Light at the pass, as before. Clear. Light at the pass. Cloud. Clear. Light at the pass."',
                  'It goes back for twenty-two years. On the first page is a note: "Told the Provost. He said it was a planet."' }) }),
        R = N('observatory_roof', 'The Observatory Roof', [[Copper leads, gone green, and a rail. The hills go away outside the wall, one behind another, with a road laid over them like a
              ribbon. You're so high that the people who say there's nothing out there look very small.]]),
    },
    links = c.links('observatory'),
}
