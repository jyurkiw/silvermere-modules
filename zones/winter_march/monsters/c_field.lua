-- The frozen field's (design/monsters.md, 3): not those who stand, but those who've lost their place. Their names were on the leaves of the roll that
-- went astray, and nobody reads them out.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.winter_march.monsters.make')
local kind = make.kind

kind{ id = 'nameless_pike', index = 6010, tier = 42, name = 'nameless pikeman', names = { 'frost-bitten', 'wandering', 'badgeless' }, undead = true,
    desc = [[A soldier of the royal army, with a clean patch on his breast where the badge was. He walks up to the end of a line, and looks along it for a gap, and there isn't one.
        Then he sees you.]],
    blows = { { 'thrusts a pike into', 'thrusts a pike at', 70 }, { 'strikes', 'swings the butt of a pike at', 30, 3 } },
    drops = { { 'army_pike', 3 }, { 'boot_chit', 20 }, { 'roll_leaf', 12 }, { 'unsent_letter', 14 } },
    death = 'The pikeman lies down in the snow, with his heels together, like a man who\'s been told that he can.' }

kind{ id = 'nameless_bow', index = 6011, tier = 42, name = 'nameless archer', gender = 'she', names = { 'hollow-eyed', 'wandering', 'badgeless' }, undead = true,
    desc = [[Her fingers froze to the string, and she's been drawing it ever since. She has a sprig of something in her cap for luck. She looks at each of the standing men as she goes by, and says
        a name, with a question in it.]],
    tune = { hp = 0.9, dmg = 1.22 },
    blows = { { 'puts an arrow into', 'looses an arrow at', 100, 3 } },
    drops = { { 'archers_bracer', 3 }, { 'boot_chit', 14 }, { 'roll_leaf', 12 }, { 'unsent_letter', 18 } },
    death = 'The string goes, at last, with a small clear note. The archer looks at her hand, and falls.' }

kind{ id = 'badge_crow', index = 6012, tier = 42, name = 'badge crow', gender = 'it', names = { 'bald', 'glittering', 'fat' },
    desc = [[As big as a goose, and not afraid of anybody. It took the badges off the dead men's coats because they shone, and a man who's lost his badge begins to lose the rest. It's got a brass
        lion in its beak now.]],
    tune = { hp = 0.88, ac = 1.05, dmg = 1.35, exp = 0.9 }, poor = true,
    blows = { { 'jabs at the eyes of', 'stoops at', 60, 3 }, { 'tears at', 'flaps in the face of', 40, 4 } },
    drops = { { 'brass_badge', 6 } },
    arrive = '%s comes down out of the white, from %s.',
    death = 'The crow falls, and what\'s in its crop rings on the ice like small change.' }

kind{ id = 'lost_drummer', index = 6013, tier = 42, name = 'lost drummer', names = { 'grey', 'solemn', 'shuffling' }, undead = true,
    desc = [[He's beating the step for a company that isn't behind him. When he stops, he looks round, every time. The skin of the drum has frozen so tight that you feel it in your
        teeth.]],
    tune = { hp = 0.9, dmg = 0.8 },
    spells = { { spell = make.bolt('long_roll', 'long roll', 'wmlr', 'normal', 44, 92, '%s beats the long roll, and it goes through your chest for %d damage!',
        '%s beats the long roll at %s, for %d damage!'), pct = 34 } },
    blows = { { 'cracks a drumstick across', 'swings a drumstick at', 100, 3 } },
    drops = { { 'drum_cord', 3 }, { 'roll_leaf', 14 }, { 'unsent_letter', 14 } },
    death = 'The drummer beats three, and stops on the fourth.' }

kind{ id = 'troop_horse', index = 6014, tier = 42, name = 'dead troop horse', gender = 'it', names = { 'saddled', 'white-maned', 'riderless' }, undead = true,
    desc = [[A big bay, saddled, with one boot still in the stirrup. It goes along the lines at a walk, putting its nose to one man after another. It's had a long time to look for him, and it's lost its
        temper.]],
    tune = { hp = 1.08, dmg = 1.04 }, poor = true,
    blows = { { 'strikes out at', 'rears over', 60 }, { 'bites', 'snaps at', 40, 3 } },
    drops = { { 'cavalry_girth', 3 } },
    arrive = '%s comes up at a walk, from %s.',
    death = 'The horse goes down on its knees, as they\'re taught to, so that somebody can get off.' }

kind{ id = 'nameless_serjeant', index = 6015, tier = 42, rank = 'elite', name = 'nameless serjeant', names = { 'iron-voiced', 'one-armed', 'gaunt' }, undead = true,
    desc = [[He's collected a dozen of the lost, and he's marching them somewhere. He doesn't know where. He's never let on. He looks you up and down for a badge, and hasn't one himself, and it makes him
        shout.]],
    blows = { { 'brings a halberd down on', 'swings a halberd at', 75 }, { 'drives a shoulder into', 'barges at', 25, 3 } },
    drops = { { 'serjeants_halberd', 5 }, { 'boot_chit', 40 }, { 'roll_leaf', 30 } },
    death = 'The serjeant says, "Carry on," to nobody, and falls.' }

kind{ id = 'paymaster', tier = 42, rank = 'boss', name = 'Paymaster Ebbet Crole', undead = true,
    desc = [[He's sitting at a table in the snow with a strongbox on it, a ledger, and a pen. He has a cap with a gold band. He's twenty-two years behind with the pay of four thousand
        men, and he's determined to begin somewhere.]],
    blows = { { 'flings a fistful of frozen silver at', 'flings a fistful of frozen silver past', 55, 3 }, { 'brings the ledger down on', 'swings a ledger at', 45 } },
    drops = { { 'paymasters_ring', 25 }, { 'paymasters_mace', 25 }, { 'strongbox_plate', 25 } },
    death = 'Ebbet Crole draws a line under the last figure, very neatly, and puts down his pen. He\'s got it to come out.' }
