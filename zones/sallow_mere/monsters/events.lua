-- What only the mere's events bring (events/*.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local kind = sm.require('packs.sallow_mere.monsters.make').kind
local spells = sm.require('packs.sallow_mere.spells')
local gear = sm.require('packs.sallow_mere.items.gear')
local things = sm.require('packs.sallow_mere.items.things')

local M = {}

M.RIVER_EEL = kind{ id = 'river_eel', name = 'river eel', tier = 20, tune = { hp = 0.8, exp = 0.8 }, poor = true, follow = 0,
    desc = [[It's come over the bank with the river behind it, as long as a cart and horse. It isn't after you, particularly. It lives here now.]],
    blows = { { 'bites', 'snaps at' } }, drops = { { things.EEL_SKIN, 25 }, { gear.EEL_BELT, 5 } },
    death = 'The river eel goes slack, and the water moves it along.' }

M.PASSENGER = kind{ id = 'drowned_passenger', name = 'drowned passenger', tier = 22, gender = 'she', undead = true, alignment = 'lawful good',
    tune = { exp = 0.05, hp = 1.8, dmg = 0.6 }, poor = true, follow = 0,
    desc = [[An old woman with a bundle, or a man with a clock under his arm, or somebody with a child by the hand. It's hard to keep hold of which. They've each got a
        penny, held out in front of them. They're looking at the white stones, and going very carefully.]],
    blows = { { 'pushes away', 'pushes at' } },
    death = 'The drowned passenger looks round at the light, and smiles, and goes after it. The penny rolls a little way.' }

M.PALE_LANTERN = kind{ id = 'pale_lantern', name = 'pale lantern', tier = 22, tune = { hp = 0.75, exp = 0.9, dmg = 0.8 }, poor = true, follow = 0,
    desc = [[It's a white light, held up high, the way you'd hold it for somebody who was getting down off a cart. "This way," it says. "Mind the step."]],
    blows = { { 'burns', 'swings at' } }, spells = { { spell = spells.FALSE_DAWN, pct = 25 } }, drops = { { gear.WICK_CHARM, 5 } },
    death = 'The pale lantern goes out, and there\'s a white stone, just where you need one.' }

M.RUNNER = kind{ id = 'cargo_runner', name = 'cargo runner', tier = 24, gender = 'he', alignment = 'evil', tune = { hp = 1.05, gold = 3 }, follow = 0,
    desc = [[He's got a keg on either end of a pole, and he's going at a sort of trot, with his mouth shut. He knows exactly how far it is, and how long he's got.]],
    blows = { { 'swings a keg into', 'swings a keg at' } },
    drops = { { things.DRY_TEA, 100 }, { things.DRY_TEA, 40 }, { gear.OILSKIN_BREECHES, 6 }, { gear.TRADER_SEABOOTS, 6 } },
    death = 'The cargo runner goes down between his kegs, and they roll off without him.' }

M.COXSWAIN = kind{ id = 'dravitts_coxswain', name = 'Dravitt\'s coxswain', tier = 24, rank = 'elite', gender = 'she', alignment = 'evil', tune = { gold = 1.5 }, follow = 0,
    desc = [[She goes in front with a shuttered lantern and a boat-axe. She counts the runners over every ditch, under her breath, and she's never yet come home one short.]],
    blows = { { 'chops', 'swings a boat-axe at' } },
    drops = { { gear.TRADER_CUTLASS, 20 }, { gear.BOATSWAINS_CALL, 15 }, { gear.HOLM_CROSSBOW, 15 }, { things.DRY_TEA, 100 } },
    death = 'The coxswain says a number, and it\'s one short.' }

return M
