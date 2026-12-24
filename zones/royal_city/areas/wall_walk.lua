-- The walk on top of the wall, round the Gate Ward (design/sub_zones.md, section 1). The sentries face in.

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.gate')
local N = c.named

c.zone:area{
    id = 'wall_walk', at = { 1, 14 }, z = 1,
    rows = {
        '          n-p-n-A',
        '          |',
        '          p',
        '         /',
        '        n                             B',
        '        |                             |',
        '        p                             n',
        '        |                             |',
        '        n                             p',
        '       /                              |',
        '      C                               n',
        '      |                              /',
        '      n                         p-n-D',
        '     /                         /',
        '    p                       n-n',
        '    |                      /',
        '    n                   p-n',
        '    |                  /',
        '    p             n-p-n',
        '   /             /',
        '  n           n-p',
        '  |          /',
        '  p     n-p-n',
        ' /     /',
        'n   p-n',
        '|  /',
        'G-n',
    },
    legend = {
        n = { name = 'The Wall Walk', spawn = c.hunt(4010, 4011), texts = {
            [[The walk is six feet wide, with teeth of stone on one side of it and nothing on the other. The whole ward lies below, all roofs and
              no smoke. The wind never stops.]],
            [[Outside, the northeast road comes over the hills as straight as a rule, and nothing is on it. Grass has closed over the
              last half mile. It looks very wide out there.]],
            [[A brazier stands in the angle, warm. Bread, half a chicken and a pack of cards lie by it. There's more to eat here than in the
              whole of the lane underneath.]],
            [[Arrows have been laid out along the top of the wall in bundles of twelve. All the bundles are on the city's side.]],
            [[A row of iron cages hangs out from the wall on chains. They've been cleaned out by the kites. In the last there's a boot, and
              in the boot a ladder made of sheets.]],
            [[The stone is scratched with sentries' names, regiment under regiment. The marshal's own are all in one place. A chisel has
              been along them, and got tired.]],
            }, details = {
            'Feathers blow along the walk.',
            'Somebody below is singing, and you can hear every word.',
            'A small silver hand has been scratched on the merlon, shut.',
            'The mortar\'s loose, and you can see daylight between your feet.',
            'A rope end has been cut here, on the inside.' } },
        p = { like = 'n', spawn = c.lair(4010, 4012, 2) },
        A = N('wall_stairhead', 'The Head of the Stair', [[The stair comes up through the walk under a small slate roof. A duty roster is nailed to the post. It has the
              same nine names on it for every watch, and they've been signed for by one hand.]]),
        B = N('wall_ladder', 'A Ladder on the Wall', [[The walk stops at a gap, where a tower was going to be. Somebody has roped a ladder to the edge. It has been let
              down from up here, and could be pulled up again.]]),
        C = N('kite_tower', 'The Kite Tower', [[The roof has fallen in, and the kites have done what they liked with the rest. The nest goes round the whole of the
              tower. It's made of sashes, washing, somebody's hair, and a great many letters.]], { spawn = c.lair(4011, 4011, 3) }),
        D = N('silver_tower', 'The Paymaster\'s Tower', [[A warm round room with a carpet. There's a chest under the window, and a ledger on a chain. Each sentry has a line,
              and every month he has two payments: a small one from the king, and a large one from a drawing of a hand.]],
              { spawn = c.lair(4010, 4012, 3) }),
        G = N('over_the_gate', 'Over the Gate', [[You're standing on top of the gate. The slots for boiling oil have been filled with earth, and planted with onions. A
              crank as tall as you are has rusted solid. Beyond the wall is the road, and all that sky.]]),
    },
    links = c.links('wall_walk'),
}
