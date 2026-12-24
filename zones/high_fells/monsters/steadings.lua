-- The steadings' (section 3): hill giants at work, their beasts, and what they keep in the pens.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'byreman', index = 5200, tier = 35, name = 'giant byreman', names = { 'slow', 'mud-booted', 'bull-necked' },
    desc = [[Fourteen feet of farm hand in a smock made out of a sail. He's got a muck fork, and somebody's front door for a clog. He's sorry about this, but you're on the clover.]],
    tune = { hp = 1.08, ac = 0.96 },
    blows = { { 'forks', 'jabs a muck fork at', 70 }, { 'kicks', 'swings a clog at', 30, 1, 0.9 } },
    drops = { { 'giants_buckle', 25 }, { 'muck_fork', 3 } },
    arrive = '%s climbs over the wall from %s.', death = 'The byreman falls across a wall. That\'ll want mending, before the bull finds it.' }

kind{ id = 'byre_hound', index = 5201, tier = 35, name = 'byre hound', gender = 'it', names = { 'brindled', 'drooling', 'chained' },
    desc = [[It's bred for turning bulls. The collar's a cartwheel tyre. It wants you to go into the corner of the field and stay there, and it won't ask twice.]],
    tune = { hp = 0.92, dmg = 1.04 }, poor = true, follow = 75,
    blows = { { 'bites', 'snaps at', 80, 3 }, { 'bowls over', 'charges at', 20, 1, 0.9 } },
    drops = { { 'tyre_collar', 3 } },
    arrive = '%s comes round you from %s.', death = 'The hound rolls over. A bell stops ringing, up at the house.' }

kind{ id = 'fell_bull', index = 5202, tier = 35, name = 'fell bull', gender = 'it', names = { 'red', 'shaggy', 'one-horned' },
    desc = [[A bull that a giant can look in the eye. It has hair down to its knees, and a crow asleep on it. The crow has just got up.]],
    tune = { hp = 1.15, ac = 0.92, dmg = 1.02 }, poor = true,
    blows = { { 'gores', 'hooks a horn at', 65 }, { 'tramples', 'thunders past', 35, 1, 1.05 } },
    drops = { { 'bull_horn', 30 }, { 'bullhide_shield', 3 } },
    arrive = '%s comes in from %s, and so does some of the wall.', death = 'The bull goes down on its knees, and then over, and the ground jumps.' }

kind{ id = 'dairymaid', index = 5203, tier = 35, name = 'giant dairymaid', gender = 'she', names = { 'pink', 'humming', 'cross' },
    desc = [[She has two churns on a yoke, forearms like mill beams and a clean apron. She sings at her work. She'll sing at you too, and you'll feel it in your teeth.]],
    tune = { hp = 0.95, dmg = 0.86 },
    spells = { { spell = make.bolt('churning_song', 'churning song', 'hfcs', 'Normal', 26, 60, '%s sings a %s at you, and it shakes %d out of you!', '%s sings a %s at %s, and it shakes %s out of them!'), pct = 30 } },
    blows = { { 'swings a churn into', 'swings a churn at', 100 } },
    drops = { { 'giants_buckle', 20 }, { 'dairy_apron', 3 } },
    arrive = '%s comes in from %s, humming.', death = 'The dairymaid sits down in the milk.' }

kind{ id = 'penned_thing', index = 5205, tier = 35, name = 'penned thing', gender = 'it', names = { 'bleating', 'scaly', 'many-toed' },
    desc = [[It's goat as far as the shoulders. After that whoever bred it was trying things. There's a number painted on its side, and it's been milked this morning, by somebody brave.]],
    tune = { hp = 1.02, dmg = 1.04 }, poor = true,
    blows = { { 'butts', 'puts its horns down at', 50 }, { 'stings', 'whips a tail at', 30, 2, 1.1 }, { 'chews', 'takes a bite at', 20, 3 } },
    drops = { { 'thing_wool', 25 } },
    arrive = '%s gets out of its pen, and in from %s.', death = 'The thing lies down in two or three directions.' }

kind{ id = 'drove_master', index = 5209, tier = 35, rank = 'elite', name = 'drove master', names = { 'whiskered', 'iron-shod' },
    desc = [[He has taken cattle over every pass there is, some of them his. There's a goad in his fist with a ploughshare on the end of it, and nineteen notches for bulls. Two are for drovers.]],
    blows = { { 'goads', 'thrusts a goad at', 75 }, { 'lashes', 'cracks a wagon trace at', 25, 3 } },
    drops = { { 'giants_buckle', 100 }, { 'drovers_goad', 7 }, { 'drove_boots', 6 } },
    arrive = '%s strides in from %s.', death = 'The drove master counts something on his fingers, gets as far as you, and stops.' }

kind{ id = 'mother_thrum', tier = 35, rank = 'boss', name = 'Mother Thrum', gender = 'she',
    desc = [[She's sixteen feet tall and eleven round, in a cap you could camp under. She makes one cheese a year and it takes a cart to move it. The press behind her has a numbered stone on top.]],
    blows = { { 'ladles', 'swings a ladle at', 65 }, { 'fetches a slap', 'swings a wet cloth at', 35, 1, 1 } },
    drops = { { 'giants_buckle', 100 }, { 'thrums_ladle', 20 }, { 'cheesecloth_robe', 18 }, { 'rind_breastplate', 18 } },
    greeting = '"WIPE YOUR FEET," says Mother Thrum.',
    death = 'Mother Thrum leans on the press, and slides down it. "Turn it on Thursday," she says, "or it\'ll spoil."' }
