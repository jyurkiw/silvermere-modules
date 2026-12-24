-- The middle of the mere's monsters, for 23 to 27: the Holms, the roofs of Sallow and the streets under them.
--
-- genindex 3300 wet trader, 3301 holm archer, 3302 holm crab; 3400 slate thief, 3401 mob of gulls, 3402 drowned slater; 3500 drowned townsman, 3501
-- drowned goodwife, 3502 street conger, 3503 drowned watchman.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local kind = sm.require('packs.sallow_mere.monsters.make').kind
local spells = sm.require('packs.sallow_mere.spells')
local gear = sm.require('packs.sallow_mere.items.gear')
local things = sm.require('packs.sallow_mere.items.things')

local M = {}

-- ---------------------------------------------------------------- the Holms, 23 to 25

M.TRADER = kind{ id = 'wet_trader', name = 'wet trader', index = 3300, tier = 24, gender = 'he', alignment = 'evil', tune = { gold = 1.3 },
    desc = [[A man in a jersey with his face blacked, and a keg under one arm. He puts down the keg, quite gently. He'd tell you that nobody gets hurt by it, and then he'd
        see that you had seen the keg.]],
    blows = { { 'slashes', 'swings a cutlass at' } },
    drops = { { things.DRY_TEA, 18 }, { gear.TRADER_CUTLASS, 3 }, { gear.TRADER_SEABOOTS, 3 }, { gear.OILSKIN_BREECHES, 2 } },
    names = { 'tattooed', 'quiet', 'red-haired' }, death = 'The wet trader falls over the keg, and it isn\'t tea.' }

M.ARCHER = kind{ id = 'holm_archer', name = 'holm archer', index = 3301, tier = 24, gender = 'she', alignment = 'evil', tune = { hp = 0.85, dmg = 1.1, ac = 0.95 }, follow = 20,
    desc = [[She keeps the lookout, with a tarred bow and a pocketful of sunflower seeds. She spits out a husk, and holds up a thumb to see how far off you are. It isn't far.]],
    blows = { { 'shoots', 'shoots at' } },
    drops = { { gear.HOLM_CROSSBOW, 4 }, { gear.TRADER_SEABOOTS, 3 }, { things.DRY_TEA, 10 } }, names = { 'freckled', 'one-eared', 'bored' },
    death = 'The holm archer looks at her thumb again. It\'s a good deal closer.' }

M.CRAB = kind{ id = 'holm_crab', name = 'holm crab', index = 3302, tier = 24, tune = { hp = 1.05, ac = 1.05, dr = 1.6, mr = 0.9, dmg = 0.95 }, poor = true, follow = 25,
    desc = [[A crab with a back the size of a cartwheel, and grass growing on it. That's why you took it for part of the island. It has mittens of brown fur on its claws,
        and somebody's hat.]],
    blows = { { 'nips', 'clacks at', 60, 1 }, { 'gets a claw round', 'clacks at', 40, 1 } },
    drops = { { things.CRAB_MEAT, 20 }, { gear.CRAB_PLATE, 2 }, { gear.CRAB_GAUNTLETS, 3 } }, names = { 'mossy', 'enormous', 'sideways' },
    death = 'The holm crab lets itself down, folds everything in, and is an island again.' }

M.BOATSWAIN = kind{ id = 'dravitts_boatswain', name = 'Dravitt\'s boatswain', tier = 24, rank = 'elite', gender = 'he', alignment = 'evil',
    desc = [[He's as wide as he's high, with a silver whistle, and a rope's end that he hits things with while he thinks. He does the counting for Dravitt. He does it in knots,
        and he never forgets who owes.]],
    blows = { { 'lashes', 'swings a rope\'s end at', 50, 2 }, { 'slashes', 'swings a cutlass at', 50, 2 } },
    drops = { { things.KEGS_LEDGER, 100 }, { gear.BOATSWAINS_CALL, 9 }, { gear.TRADER_CUTLASS, 10 }, { gear.OILSKIN_BREECHES, 8 } },
    death = 'The boatswain reaches for his whistle, and gets one note out of it.' }

M.MOLL = kind{ id = 'moll_dravitt', name = 'Moll Dravitt', tier = 24, rank = 'boss', gender = 'she', alignment = 'evil', tune = { ac = 1.05 },
    desc = [[A handsome woman of forty in an admiral's coat, sitting on a barrel of lamp oil, peeling an apple. The knife's in her right hand, and you're watching it.
        "You'll have come over the causeway," she says. "It's not there now, love."]],
    blows = { { 'cuts', 'feints at', 60, 3 }, { 'stabs, with the other knife,', 'feints at', 40, 3 } },
    drops = { { things.BELL_CLAPPER, 100 }, { gear.MOLLS_KNIFE, 35 }, { gear.MOLLS_COAT, 30 }, { gear.MOLLS_HAT, 35 } },
    death = 'Moll Dravitt looks down at herself, and laughs, and says "Well, that\'s the coat gone."' }

-- ---------------------------------------------------------------- the roofs, 23 to 26

M.THIEF = kind{ id = 'slate_thief', name = 'slate thief', index = 3400, tier = 24, gender = 'he', alignment = 'evil', tune = { gold = 1.4 },
    desc = [[He has a crowbar down his back, and a roll of somebody's roof on his shoulder. He runs along a ridge as another man would a pavement. He doesn't like being
        looked at while he's working.]],
    blows = { { 'brings a crowbar down on', 'swings a crowbar at' } },
    drops = { { things.ROOF_LEAD, 16 }, { gear.THIEF_LINE, 3 }, { things.WET_SPOONS, 8 } }, names = { 'wiry', 'sooty', 'bald' },
    death = 'The slate thief goes down the roof on his back, quite slowly, and off the end of it.' }

M.GULLS = kind{ id = 'mob_of_gulls', name = 'mob of gulls', index = 3401, tier = 24, tune = { exp = 0.9, hp = 0.8, ac = 1.1 }, poor = true,
    desc = [[Black-backed gulls, forty or so, each as big as a goose. They nest in the chimneys. They've had men off these roofs before now, by going for the eyes, and then it's
        only a matter of waiting.]],
    blows = { { 'peck at', 'swoop at' } }, arrive = 'From %s, a %s comes in, screaming.',
    drops = { { gear.GULL_CLOAK, 3 } },
    death = 'The mob of gulls goes up like a burst pillow, and comes down as nine gulls and a lot of feathers.' }

M.SLATER = kind{ id = 'drowned_slater', name = 'drowned slater', index = 3402, tier = 24, gender = 'he', undead = true, tune = { exp = 1.05, hp = 1.1, ac = 0.95 },
    desc = [[He was up here, mending the chapel roof, and he saw it come. Then he went down to fetch his wife. He's come up again without her. There's a hammer in his belt, and
        four nails in his mouth.]],
    blows = { { 'hammers', 'swings a hammer at' } },
    drops = { { gear.SLATERS_HAMMER, 4 }, { gear.LEAD_BOOTS, 3 }, { things.GRAVE_PENNY, 15 } }, names = { 'dripping', 'grey', 'silent' },
    death = 'The drowned slater spits out the nails, one, two, three, four, and lies down in the gutter.' }

M.FOREMAN = kind{ id = 'lead_foreman', name = 'lead-gang foreman', tier = 24, rank = 'elite', gender = 'he', alignment = 'evil',
    desc = [[A thief with a gang, and a set of plans. He has the town's roofs drawn out and priced. He's got as far as the moot hall. He has an adze, and lead on his knuckles.]],
    blows = { { 'chops', 'swings an adze at' } },
    drops = { { things.ROOF_LEAD, 100 }, { gear.THIEF_LINE, 9 }, { gear.GUTTER_COIF, 6 }, { gear.SLATERS_HAMMER, 9 } },
    death = 'The lead-gang foreman goes through a roof that he took the lead off himself.' }

M.BLACKBACK = kind{ id = 'the_black_back', name = 'the Black-Back', tier = 24, rank = 'boss', gender = 'she', tune = { ac = 1.05, hp = 0.95 }, poor = true,
    desc = [[She's a gull. She's the size of a hay cart, with a yellow bill and a red spot on it, and an eye like a dinner plate. The roof's hers. So is the town, and the sky, and whatever you've
        got in your bag. She puts her head on one side.]],
    blows = { { 'stabs', 'stabs at' } },
    drops = { { gear.BLACKBACK_BILL, 35 }, { gear.BLACKBACK_HOOD, 35 }, { gear.BLACKBACK_EGG, 30 } },
    death = 'The Black-Back sits down on the ridge, and folds up, wing by wing. Every gull in Sallow gets up at once, and nobody says anything.' }

-- ---------------------------------------------------------------- the streets, 24 to 27

M.TOWNSMAN = kind{ id = 'drowned_townsman', name = 'drowned townsman', index = 3500, tier = 26, gender = 'he', undead = true,
    desc = [[He's in his shirt, with one boot on and the other in his hand. He goes from door to door, trying the latches. When he sees you his whole face opens, because he thinks that
        you've come with the cart.]],
    blows = { { 'clings to', 'reaches for', 70, 1 }, { 'strikes, with his boot,', 'swings a boot at', 30, 1 } },
    drops = { { things.SLATE, 7 }, { things.GRAVE_PENNY, 18 }, { gear.NIGHT_SLIPPERS, 3 } }, names = { 'barefoot', 'grey', 'weeping' },
    death = 'The drowned townsman sits down on a step, and puts on the other boot.' }

M.GOODWIFE = kind{ id = 'drowned_goodwife', name = 'drowned goodwife', index = 3501, tier = 26, gender = 'she', undead = true, tune = { hp = 0.88, dmg = 0.7 },
    desc = [[She's put her best shawl on over her nightgown. Her hair's moving, though there isn't any water. She's calling somebody in, by his whole name, the way you do when it's
        serious.]],
    blows = { { 'claws', 'snatches at' } }, spells = { { spell = spells.KEENING, pct = 40 } },
    drops = { { things.SLATE, 9 }, { things.GRAVE_PENNY, 18 }, { gear.SUNDAY_SHAWL, 3 } }, names = { 'pale', 'tall', 'dripping' },
    death = 'The drowned goodwife stops in the middle of the name.' }

M.CONGER = kind{ id = 'street_conger', name = 'street conger', index = 3502, tier = 26, tune = { exp = 1.02, hp = 1.05, dmg = 1.05 }, poor = true, follow = 20,
    desc = [[It's a conger, as grey as the cobbles, coming out of a cellar grating a yard at a time. When the water goes down it lies along the gutter and waits. The end
        that bites isn't always the one that you're looking at.]],
    blows = { { 'bites', 'strikes at' } },
    drops = { { gear.CONGER_GREAVES, 3 }, { things.EEL_SKIN, 25 } }, names = { 'huge', 'pale-eyed', 'grey' },
    death = 'The street conger slides back down the grating, and gets stuck halfway.' }

M.WATCHMAN = kind{ id = 'drowned_watchman', name = 'drowned watchman', index = 3503, tier = 26, gender = 'he', undead = true, tune = { exp = 1.08, hp = 1.08, ac = 1.05 },
    desc = [[A big man in a caped coat, with a bill and a lantern full of water. There's a small fish in it. He was told at six o'clock to keep the streets clear and tell
        nobody why, and he did as he was told.]],
    blows = { { 'cuts down', 'swings his bill at' } },
    drops = { { gear.WATCH_BILL, 3 }, { gear.WATCH_LANTERN_SHIELD, 3 }, { things.GRAVE_PENNY, 15 } }, names = { 'silent', 'heavy', 'bearded' },
    death = 'The drowned watchman stands his bill in the corner, and turns in.' }

M.ALDERMAN = kind{ id = 'drowned_alderman', name = 'drowned alderman', tier = 26, rank = 'elite', gender = 'he', undead = true,
    desc = [[He's fat, and well shod, and he has a chain round his neck, and twenty crowns sewn into his hem. It took him straight to the bottom. He'd like it understood that
        he was told there was time.]],
    blows = { { 'beats, with his staff,', 'swings a staff at', 60, 2 }, { 'throttles', 'grabs at', 40, 2 } },
    drops = { { gear.ALDERMANS_CHAIN, 10 }, { gear.ALDERMANS_RING, 9 }, { things.GRAVE_PENNY, 100 }, { things.SLATE, 15 } },
    death = 'The alderman comes apart at the hem, and twenty crowns run away down the gutter.' }

M.BELLMAN = kind{ id = 'the_bellman', name = 'the Bellman', tier = 26, rank = 'boss', gender = 'he', undead = true,
    desc = [[Jabez Gadd, bellman of Sallow, seven feet high in his hat. He was paid to wake them, and he was paid more to wait. He walks up and down the square with a bell as big as
        a bucket, and cries the hour, and that all's well.]],
    blows = { { 'brings his bell down on', 'swings his bell at' } },
    drops = { { things.MOOT_KEY, 100 }, { gear.BELLMANS_BELL, 35 }, { gear.BELLMANS_COAT, 30 }, { gear.BELLMANS_LANTERN, 35 } },
    death = '"All\'s," says the Bellman, and stops, and thinks about it, and takes off his hat.' }

return M
