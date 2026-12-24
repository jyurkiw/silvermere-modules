-- Those who come only with the city's events (design/events.md): the bread riot's, and the ones the bells call.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind = make.kind

kind{ id = 'hired_rioter', tier = 26, name = 'hired rioter', names = { 'well-fed', 'hoarse', 'clean-shaven' }, script = true,
    desc = [[He's shouting for bread, and he's had some. There's butter on his chin. He has half a brick in either hand, and there's a neat number painted on
        each of them.]],
    blows = { { 'brings half a brick down on', 'swings half a brick at', 70 }, { 'kicks', 'kicks at', 30, 2, 0.85 } },
    death = 'The rioter sits down, and says that he was only paid until four.' }

kind{ id = 'agitator', tier = 28, rank = 'elite', name = 'agitator', names = { 'red-faced', 'bright-eyed', 'loud' }, script = true,
    desc = [[He's got up on a barrel, in a baker's apron that still has the creases from the shop. He knows all the words. Under the apron there's a black
        sash.]],
    blows = { { 'cracks a stave across', 'swings a stave at', 75 }, { 'punches', 'throws a punch at', 25, 2, 0.8 } },
    death = 'The agitator comes down off his barrel. A little card falls out of his hat, with the words on it, and where to breathe.' }

kind{ id = 'called_dead', tier = 28, name = 'called soldier', names = { 'patient', 'rain-washed', 'silent' }, undead = true, script = true, poor = true,
    desc = [[He's been dead a good while, and he's done up all his buttons. He isn't angry. Somebody called him home, and he's going, and you're standing in
        the road.]],
    blows = { { 'walks a pike into', 'pushes a pike at', 100 } },
    arrive = '%s marches in from %s.', death = 'The soldier stops, and listens, and lies down.' }

kind{ id = 'called_serjeant', tier = 30, rank = 'elite', name = 'called serjeant', names = { 'grey', 'upright', 'one-eyed' }, undead = true, script = true, poor = true,
    desc = [[He walks backwards in front of his men, as serjeants do, looking to see that they're in step. They are. There's a hole in him that you could put
        a lantern through.]],
    blows = { { 'brings a halberd down on', 'swings a halberd at', 80 }, { 'cracks a pace-stick across', 'swings a pace-stick at', 20, 2, 0.8 } },
    arrive = '%s marches in from %s, backwards.', death = 'The serjeant says one word, without any voice, and his men look at one another. It was "Dismissed".' }
