-- The griffon cliffs' (section 5): griffons that nobody has sworn to, the giants who come for the eggs, and the weather.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'wild_griffon', index = 5400, tier = 37, name = 'wild griffon', gender = 'it', names = { 'tawny', 'screaming', 'ragged' },
    desc = [[An eagle's head on a lion's temper. There's no ring on its leg, so it's nobody's, and it has looked you over, and picked the part it wants to start with.]],
    tune = { hp = 0.96, dmg = 1.04 }, poor = true, follow = 60,
    blows = { { 'rips', 'stoops at', 65, 3 }, { 'beaks', 'stabs a beak at', 35, 2, 1.1 } },
    drops = { { 'griffon_feather', 35 }, { 'pinion_bow', 2 } },
    arrive = '%s stoops in from %s.', death = 'The griffon spreads its wings over the ledge, as if to keep it warm.' }

kind{ id = 'egg_thief', index = 5401, tier = 37, name = 'giant egg-thief', names = { 'roped', 'scratched', 'whispering' },
    desc = [[A cliff giant in rope slippers with a basket on his back, going up a wall by his fingers. He's been pecked all over. There's a frying pan down his belt, and he can hit with it.]],
    tune = { hp = 1.04 },
    blows = { { 'pans', 'swings a frying pan at', 65 }, { 'throws a rock at', 'throws a rock past', 35, 1, 0.9 } },
    drops = { { 'giants_buckle', 30 }, { 'rope_slippers', 3 }, { 'climbing_iron', 3 } },
    arrive = '%s swings in from %s on a rope.', death = 'The egg-thief goes over the edge, quite quietly, still holding the basket level.' }

kind{ id = 'storm_crows', index = 5402, tier = 37, name = 'pack of storm crows', gender = 'it', names = { 'whirling', 'wet' },
    desc = [[Sixty or so, going round and round one another like leaves in a yard. Every so often a spark jumps from beak to beak. They like the ledge. They like it with nobody on it.]],
    tune = { hp = 0.88, ac = 1.06, dmg = 0.86 }, poor = true,
    spells = { { spell = make.bolt('crow_spark', 'spark', 'hfcr', 'Lightning', 28, 66, '%s passes you a %s, for %d damage!', '%s passes a %s to %s, for %s damage!'), pct = 40 } },
    blows = { { 'peck at', 'whirl round', 100, 4 } },
    arrive = '%s blows in from %s.', death = 'The crows go off in sixty directions, and it rains, but only here.' }

kind{ id = 'griffon_cock', index = 5409, tier = 37, rank = 'elite', name = 'griffon cock', gender = 'it', names = { 'black-crested' },
    desc = [[He's got a crest like a coal shovel, and spurs. Four hens nest on this wall and he's proud of each of them. He's killed a horse, by the shoe in his nest, and the farrier.]],
    follow = 60, poor = true,
    blows = { { 'spurs', 'strikes out at', 70, 3 }, { 'buffets', 'beats his wings at', 30, 1, 0.9 } },
    drops = { { 'griffon_feather', 100 }, { 'spur_blade', 7 } },
    arrive = '%s lands, from %s, and the ledge shakes.', death = 'The cock gives one scream, and every ledge on the wall answers it.' }

kind{ id = 'hask', tier = 37, rank = 'boss', name = 'Hask Eggbreaker',
    desc = [[He's the biggest of the cliff giants, and he ought to have been too big for cliffs. He has an omelette pan in place of a shield. He wears the shells on a string, and there are a good many.]],
    blows = { { 'batters', 'swings an iron pan at', 60 }, { 'kicks', 'aims a kick at', 40, 1, 1 } },
    drops = { { 'giants_buckle', 100 }, { 'griffon_egg', 100 }, { 'omelette_pan', 20 }, { 'eggshell_collar', 18 }, { 'hasks_rope', 18 } },
    greeting = '"They don\'t FEEL it," says Hask. "They\'re only eggs."',
    death = 'Hask steps back to get a proper swing at you, and there isn\'t any back. It\'s a long time before you hear him land.' }
