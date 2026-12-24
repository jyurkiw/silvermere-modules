-- The king's hall (section 8), and what's in the Warm Tarn, which has no section, and isn't talked about.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.high_fells.monsters.make')
local kind = make.kind

kind{ id = 'kings_man', index = 5700, tier = 41, name = 'king\'s man', names = { 'mailed', 'frost-bearded', 'scowling' },
    desc = [[He's fifteen feet tall in a coat of cart chains. King Skarn picks them for size, and then for not asking. There's a dwarf's door knocker on his belt with somebody's hand still on it.]],
    blows = { { 'hacks', 'swings a felling axe at', 70 }, { 'shoves a shield into', 'shoves a shield at', 30, 1, 0.9 } },
    drops = { { 'giants_buckle', 40 }, { 'felling_axe', 3 }, { 'chain_hauberk_giant', 3 } },
    arrive = '%s tramps in from %s.', death = 'The king\'s man falls the way a tree does, with a good deal of notice.' }

kind{ id = 'hall_mammoth', index = 5701, tier = 41, name = 'mammoth', gender = 'it', names = { 'russet', 'low-tusked', 'bad-tempered' },
    desc = [[Hair like a haystack in the rain, and tusks shod with iron, and a small wet eye that remembers everybody. It was meant to pull a stone up here, and it did, and nobody said thank you.]],
    tune = { hp = 1.15, ac = 0.93, dmg = 1.02 }, poor = true,
    blows = { { 'gores', 'swings a tusk at', 60 }, { 'treads on', 'puts a foot down by', 40, 1, 1 } },
    drops = { { 'mammoth_wool', 30 }, { 'tusk_spear', 3 } },
    arrive = '%s pushes in from %s.', death = 'The mammoth kneels, as it was taught to, for somebody to get down.' }

kind{ id = 'giant_skald', index = 5702, tier = 41, name = 'giant skald', names = { 'hoarse', 'drunken', 'gold-toothed' },
    desc = [[He sings the king's praises at every meal, and the king has them by heart, and corrects him. The harp's a dwarf's bed frame. He can do frost on it, and he can do heartburn.]],
    tune = { hp = 0.88, dmg = 0.7, ac = 0.96 },
    spells = { { spell = make.bolt('winter_verse', 'winter verse', 'hfwv', 'Cold', 42, 94, '%s sings a %s at you, and it takes %d off you!', '%s sings a %s at %s, and it takes %s off them!'), pct = 45 } },
    blows = { { 'brains with a harp', 'swings a harp at', 100 } },
    drops = { { 'giants_buckle', 30 }, { 'skalds_harpstring', 3 }, { 'skald_breeches', 3 } },
    arrive = '%s wanders in from %s, clearing his throat.', death = 'The skald holds the last note as long as he can.' }

kind{ id = 'spear_wife', index = 5703, tier = 41, name = 'spear-wife', gender = 'she', names = { 'tall', 'white-plaited', 'laughing' },
    desc = [[Her spear was a ship's mast, up to the first yard. She stands with the wind behind her and lets you come to her. She's put a small bet on you, with her sister, and it isn't to win.]],
    tune = { hp = 0.95, ac = 1.04, dmg = 1.04 },
    blows = { { 'spears', 'thrusts a mast at', 80 }, { 'trips', 'sweeps a mast at the knees of', 20, 1, 0.8 } },
    drops = { { 'giants_buckle', 30 }, { 'spear_wifes_gloves', 3 }, { 'white_plait', 3 } },
    arrive = '%s strides in from %s.', death = 'The spear-wife leans on her spear, and it holds her up for a while after.' }

kind{ id = 'kings_champion', index = 5709, tier = 41, rank = 'elite', name = 'king\'s champion', names = { 'scarred', 'silent' },
    desc = [[There used to be six of these, one for each finger of the old king's right hand. Skarn had them fight it out. This is one of the two that he says won.]],
    blows = { { 'cleaves', 'swings a ship\'s rudder at', 75 }, { 'stamps on', 'brings a boot down by', 25, 1, 1 } },
    drops = { { 'giants_buckle', 100 }, { 'rudder_blade', 7 }, { 'champions_belt', 7 } },
    arrive = '%s ducks in from %s.', death = 'The champion looks surprised. Then he looks relieved.' }

kind{ id = 'king_skarn', tier = 41, rank = 'lord', name = 'King Skarn',
    desc = [[Twenty feet of him, on a seat made out of doors. He took this hill off his own father while the old man was thinking. His crown's a cartwheel, gilded. His feet are up on a white stone.]],
    blows = { { 'smites', 'swings a gate at', 60, 3 }, { 'stamps on', 'brings his heel down by', 40, 2, 1 } },
    drops = { { 'giants_buckle', 100 }, { 'rent_book', 100 }, { 'fell_steel', 100 }, { 'skarns_gate', 25 }, { 'cartwheel_crown', 25 }, { 'kingsmail', 30 }, { 'hill_kings_maul', 25 },
        { 'ermine_mantle', 25 }, { 'old_kings_ring', 25 } },
    greeting = '"Rent," says King Skarn. "Twenty-two years of it. Did you bring it, or are you it?"',
    death = 'King Skarn sits down on the seat of doors, and one after another they come open under him. The hill\'s quiet. It hasn\'t been quiet for twenty-two years.' }

kind{ id = 'scalded_thing', index = 5790, tier = 41, name = 'scalded thing', gender = 'it', names = { 'boiled', 'blind' },
    desc = [[It was an otter, or a man, or a pike. The water's too hot for it to be sure any more. It's pink all over, and very soft, and it comes at you to be let out.]],
    tune = { hp = 0.95, dmg = 1.15 }, poor = true,
    blows = { { 'scalds', 'flops at', 100, 3 } },
    drops = { { 'tarn_glass', 25 } },
    arrive = '%s comes up out of the steam, from %s.', death = 'The thing lies still, and steams, and gets cold at last.' }

-- fifteen of its own levels, and nobody's quest
kind{ id = 'scathe', tier = 41, rank = 'lord', name = 'Scathe', gender = 'she',
    tune = { exp = 1.45, hp = 1.2, dmg = 1.1, ac = 1.1, dr = 1.5, acc = 1.05 }, poor = true,
    desc = [[What you took for the far bank opens an eye. She's the red of the inside of a kiln. There's no end to her that you can see from here. She doesn't get up. She's deciding if it's worth it.]],
    blows = { { 'bites', 'closes her jaws on the place that isn\'t', 45 }, { 'rakes', 'draws a claw through the water at', 40, 3 }, { 'lashes', 'brings her tail round over', 15, 1, 1 } },
    drops = { { 'tarn_glass', 100 }, { 'scathes_tooth', 40 }, { 'scathes_scale', 40 }, { 'scathehide_robe', 40 }, { 'warm_stone', 40 }, { 'fell_steel', 100 } },
    death = 'Scathe puts her head down on the shingle, and shuts the eye. The tarn goes on steaming for as long as you watch. Behind you, a long way down the hill, a bird tries a note.' }
