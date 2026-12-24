-- The Rookery (design/sub_zones.md, section 5): the Crows' road, along the roofs of the Warrens.

local sm = sm or require('tools.mock_sm.mock_sm')
local c = sm.require('packs.royal_city.city')
sm.require('packs.royal_city.monsters.warrens')
local N = c.named

c.zone:area{
    id = 'rookery', at = { 37, 42 }, z = 1,
    rows = {
        '  g-r-r',
        '    | |',
        '    r g-r-B',
        '    |',
        '    g',
        '    |',
        'g-r-r-g-g-r-g',
        '|   |       |',
        'r   r-r-r   r',
        '|       |   |',
        'r-g-r   g   g-r',
        '|             |',
        'r             A',
        '|',
        'K',
    },
    legend = {
        r = { name = 'The Rookery', spawn = c.hunt(4400, 4401, 3), texts = {
            [[Planks run from roof to roof up here, with a rope for a rail. The Warrens are a brown smoke underneath. There's more sky than you'd thought.]],
            [[Chimneys stand about like people at a fair. Each has a number on it, and most have a lookout behind it, and a stool.]],
            [[The slates have been worn into a path along the ridge. A lifetime's haul of weathercocks has been stuck up along it, and they all point
              different ways.]],
            [[Skylights are propped open along the roof. Through one there's a feast, and through the next a family's asleep. Somebody has been
              comparing.]],
            [[A garden's been made here in gutters, the whole length of a street, and it's all lettuces. A boy with a crossbow is guarding it from pigeons. He's
              hoping for one.]],
            }, details = { 'A whistle goes from roof to roof.', 'The plank gives, and thinks about it.', 'You can see the gate from here, and a line of road past it.', 'Real rooks sit along the ridge. They\'re not in charge.' } },
        g = { like = 'r', spawn = c.lair(4400, 4404, 3) },
        A = N('rookery_ladder', 'A Ladder Down', [[A ladder's been let through a hole in the tiles. Its rungs are wrapped in felt. Below, somebody is coughing, and somebody's telling them to do it more quietly.]]),
        B = N('rookery_washing', 'The Drying Loft', [[A flat roof with washing lines on it, and a trapdoor. All the washing's black. Cloaks hang in a row, and turn round to look when the wind blows.]]),
        K = N('rookery_foot', 'The Top of the Stair', [[The stair ends in a gap you'd have to step across, three floors up. They call it the Toll. There's a cap on the far side, with some pennies in.]]),
    },
    links = c.links('rookery'),
}
