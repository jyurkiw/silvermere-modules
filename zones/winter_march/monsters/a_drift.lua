-- What lives in Ysolde's drift, and on the road under it (design/monsters.md, 1).

local sm = sm or require('tools.mock_sm.mock_sm')
local kind = sm.require('packs.winter_march.monsters.make').kind

kind{ id = 'snow_tick', index = 6000, tier = 38, name = 'snow tick', gender = 'it', names = { 'pale', 'flat', 'patient' },
    desc = [[It's white, and as big as a cat, and so flat that you took it for a bit of the wall. It has waited up there since
        something warm last came by. There's a carter's button in its mouth.]],
    tune = { hp = 0.95, dmg = 1.4, exp = 0.92 }, poor = true,
    blows = { { 'bores into', 'drops off the roof at', 100, 3 } },
    drops = { { 'tick_ring', 3 } },
    death = 'The snow tick lets go. It had more blood in it than you\'d have thought. Some of it was yours.' }

kind{ id = 'pass_lynx', index = 6001, tier = 38, name = 'pass lynx', gender = 'she', names = { 'snow-blind', 'gaunt', 'silent' },
    desc = [[Her eyes are two white stones. She hunts by the breathing. When you hold yours she stops, with one foot up, and turns her
        ears about like somebody trying keys.]],
    tune = { hp = 0.92, dmg = 1.18, exp = 0.95 }, poor = true,
    blows = { { 'rakes', 'strikes just over the head of', 70, 3 }, { 'gets her teeth into', 'snaps at the breath of', 30 } },
    drops = { { 'lynx_boots', 3 } },
    death = 'The lynx lies down in the snow, and it\'s hard to see where she ends.' }

kind{ id = 'harness_mule', index = 6002, tier = 40, name = 'mule in harness', gender = 'it', names = { 'frozen', 'straining', 'grey' }, undead = true,
    desc = [[It died in the traces and it's still leaning on them. There's a plume on its head in the royal colours. Behind it the chain
        goes back into the snow, and is tight.]],
    tune = { hp = 1.08, acc = 0.97 }, poor = true,
    blows = { { 'kicks', 'lashes out at', 60 }, { 'leans its whole weight on', 'leans at', 40, 2, 1.1 } },
    drops = { { 'harness_belt', 3 } },
    arrive = 'From %s, a chain drags, and %s comes in at the end of it.',
    death = 'The mule stops pulling. The chain goes slack for the first time in twenty-two years.' }

kind{ id = 'snowed_carter', index = 6003, tier = 40, name = 'snowed-in carter', names = { 'stiff', 'blue', 'muttering' }, undead = true,
    desc = [[He has a whip in one hand and the other's been knocking on something. The knuckles have gone. He looks at your lantern the way
        you'd look at a door opening.]],
    blows = { { 'knocks on', 'swings a raw fist at', 60 }, { 'lays a whip across', 'cracks a whip at', 40, 3 } },
    drops = { { 'carters_whip', 4 }, { 'army_loaf', 12 } },
    death = 'The carter says, "Is that it open?" and falls.' }

kind{ id = 'hospice_hound', index = 6004, tier = 40, rank = 'elite', name = 'hospice hound', names = { 'enormous', 'matted', 'anxious' },
    desc = [[The monks bred them to dig for travellers. The monks went away. She's the great-granddaughter of the last ones, and she's still
        got the barrel on her collar, and it's empty. She means to dig you out. She thinks that you're in there somewhere.]],
    gender = 'she', poor = true,
    blows = { { 'digs at', 'paws at', 60, 3 }, { 'takes hold of', 'snaps at the collar of', 40 } },
    drops = { { 'hospice_barrel', 5 } },
    death = 'The hound puts her head on your boot, as she was bred to, and dies.' }

kind{ id = 'wagon_master', tier = 40, rank = 'boss', name = 'Wagon-Master Hugh Dray', undead = true,
    desc = [[A square man in a frozen oilskin, with a shovel. He has forty wagons behind him, and orders to be through by morning. He's dug
        eleven feet since the snow came down, and it comes down again. He takes you for some more of it.]],
    blows = { { 'brings a shovel down on', 'swings a shovel at', 70 }, { 'shoulders', 'puts his shoulder to', 30, 3 } },
    drops = { { 'drays_shovel', 25 }, { 'drays_oilskin', 25 }, { 'tally_gloves', 25 } },
    death = 'Hugh Dray puts his hand flat on the snow in front of him. "They\'ll be wanting their breakfasts," he says. Then he sits down on the step of his wagon.' }
