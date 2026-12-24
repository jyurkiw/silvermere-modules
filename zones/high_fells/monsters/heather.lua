-- The heather's (section 2): wolves, the small sort of drake, and those who were out with the sheep when it burned.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'fell_wolf', index = 5100, tier = 33, name = 'fell wolf', gender = 'it', names = { 'singed', 'rangy', 'yellow-eyed' },
    desc = [[It's up to your chest, and grey, with one side burned bald and shiny. It runs with its head turned, so as to keep an eye on the sky.]],
    tune = { hp = 0.95, dmg = 1.13 }, poor = true, follow = 75,
    blows = { { 'tears at', 'snaps at', 75, 3 }, { 'drags down', 'springs at', 25, 1, 0.9 } },
    drops = { { 'wolf_pelt', 25 } },
    arrive = '%s lopes in from %s.', death = 'The wolf lies down in the heather, still looking up.' }

kind{ id = 'heath_drake', index = 5101, tier = 33, name = 'heath drake', gender = 'it', names = { 'spitting', 'copper', 'sooty' },
    desc = [[A lizard as big as a calf, the colour of old pennies, with two stubs on its shoulders that never came to anything. It's sensitive about them.]],
    tune = { hp = 0.95, dmg = 0.88 }, poor = true,
    spells = { { spell = make.bolt('drake_spit', 'gob of fire', 'hfsp', 'Hot', 24, 56, '%s spits a %s at you, for %d damage!', '%s spits a %s at %s, for %s damage!'), pct = 30 } },
    blows = { { 'bites', 'snaps at', 100 } },
    drops = { { 'drake_gland', 45 }, { 'drakehide_leggings', 3 } },
    arrive = '%s scuttles in from %s, smoking.', death = 'The drake goes out.' }

kind{ id = 'ash_herd', index = 5102, tier = 35, name = 'ash shepherd', names = { 'black', 'whistling', 'crumbling' }, undead = true,
    desc = [[He was out with the flock on the wrong evening, and he's kept his shape, crook and all, in cinders. He whistles. The dog that comes is cinders too, and only the front half.]],
    tune = { hp = 0.97, ac = 0.98, dmg = 1.12 },
    blows = { { 'hooks', 'reaches a crook for', 60 }, { 'sets a burning hand on', 'puts out a burning hand to', 40, 2, 1.1 } },
    drops = { { 'shepherds_crook', 3 }, { 'sheep_bell', 25 } },
    arrive = '%s walks in from %s, and the heather smokes behind him.', death = 'The shepherd falls into a heap, and the wind takes it. The whistle goes on a bit longer.' }

kind{ id = 'wolf_dam', index = 5109, tier = 35, rank = 'elite', name = 'grey dam', gender = 'she', names = { 'scarred' },
    desc = [[She's the size of a pony. The others eat when she's done and sleep where she isn't. There's a giant's thumb-ring grown into the fur at her neck.]],
    follow = 75, poor = true,
    blows = { { 'savages', 'goes for', 70, 3 }, { 'throws down', 'throws her weight at', 30, 1, 0.9 } },
    drops = { { 'wolf_pelt', 100 }, { 'thumb_ring', 7 } },
    arrive = '%s walks in from %s, in no hurry at all.', death = 'The dam puts her head down on her paws. Somewhere up the hill, nine voices stop.' }

kind{ id = 'ashmane', tier = 35, rank = 'boss', name = 'Ashmane', gender = 'it',
    desc = [[Something lit this wolf once, and it hasn't gone out. The mane burns low and red, like a peat fire, and all the ground about it is bare. It looks tired of being on fire, and cross.]],
    blows = { { 'mauls', 'lunges at', 60, 3 }, { 'sears', 'shakes sparks over', 40, 2 } },
    drops = { { 'wolf_pelt', 100 }, { 'ashmane_cloak', 22 }, { 'emberfang', 18 }, { 'cinder_ring', 16 } },
    death = 'The fire runs down Ashmane\'s back to the tail, and out. What\'s left is a big old grey wolf, and it sighs.' }
