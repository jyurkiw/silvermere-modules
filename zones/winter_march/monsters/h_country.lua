-- The Hollow King's country (design/monsters.md, 8): those he has taken in.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.winter_march.monsters.make')
local kind = make.kind

kind{ id = 'hollow_coat', index = 6070, tier = 48, name = 'hollow coat', gender = 'it', names = { 'patched', 'buttoned', 'bowing' },
    desc = [[A coat, done up to the neck, with nobody in it. It has a hat over it, at about the right height. It lifts the hat to you. It must have been a habit of whoever it was, and it's what's
        left.]],
    tune = { hp = 0.96 },
    blows = { { 'wraps a sleeve about', 'throws a sleeve at', 60, 3 }, { 'buffets', 'swings an empty cuff at', 40 } },
    drops = { { 'coat_of_nobody', 3 }, { 'name_tape', 16 } },
    death = 'The coat falls on the snow, and there\'s nothing in it but the shape.' }

kind{ id = 'frost_bailiff', index = 6071, tier = 48, name = 'frost bailiff', names = { 'courteous', 'tall', 'white-gloved' },
    desc = [[He goes from door to door with a list, and he knocks. He's very civil. He asks if anybody's coming for you. He's got all night. If you can't think of a name, he has a place for you, and there's
        a fire, he says, but there isn't.]],
    blows = { { 'strikes with a rod of ice at', 'swings a rod of ice at', 65 }, { 'lays a white glove on', 'holds out a white glove to', 35, 3 } },
    drops = { { 'bailiffs_rod', 3 }, { 'white_gloves', 3 } },
    death = 'The bailiff puts a tick on his list, against himself, and goes out like a breath on glass.' }

kind{ id = 'white_stag', index = 6072, tier = 48, name = 'white stag', gender = 'he', names = { 'tall', 'ice-tined', 'ghost-white' },
    desc = [[There's ice on his antlers, a candelabra of it, and it chimes. He'd lead you a dance. There are people who followed one of these into the snow and never minded. He turns round, to
        see if you're coming, and puts his head down.]],
    tune = { hp = 1.02 }, poor = true,
    blows = { { 'gores', 'drives a rack of ice at', 65 }, { 'strikes', 'strikes out at', 35, 3 } },
    drops = { { 'stag_circlet', 3 } },
    arrive = '%s comes stepping out of the white, from %s.',
    death = 'The stag goes down, and his antlers break, with a sound like every glass in a house.' }

kind{ id = 'snow_bride', index = 6073, tier = 48, name = 'snow bride', gender = 'she', names = { 'veiled', 'barefoot', 'singing' },
    desc = [[She waited at a church, one winter, and he never came, and somebody else did. She has forgotten his face, and it might have been yours. She puts up her veil to make sure. It's snowing in
        there.]],
    tune = { hp = 0.9, dmg = 0.8 },
    spells = { { spell = make.bolt('brides_kiss', 'white kiss', 'wmwk', 'cold', 56, 112, '%s lifts her veil and blows you a kiss, and it burns like iron, for %d damage!',
        '%s lifts her veil and blows %s a kiss, for %d damage!'), pct = 36 } },
    blows = { { 'draws ten cold fingers down', 'reaches for', 100, 3 } },
    drops = { { 'brides_veil', 3 }, { 'brides_slippers', 3 } },
    death = 'The bride\'s veil comes down over an empty place, and settles.' }

kind{ id = 'laid_guest', index = 6074, tier = 50, name = 'guest at the table', gender = 'it', names = { 'silent', 'well-bred', 'waiting' },
    desc = [[It was asked to dinner. It's sat down, and unfolded its napkin, and it's been waiting for the soup ever since, with its cuffs on the cloth. It turns to you. You're either late or you're the
        soup.]],
    tune = { hp = 1.02 },
    blows = { { 'puts a fork into', 'jabs a fork at', 50, 4 }, { 'overturns a chair on', 'swings a chair at', 50 } },
    drops = { { 'guests_ring', 3 }, { 'name_tape', 20 } },
    death = 'The guest folds its napkin.' }

kind{ id = 'hollow_knight', index = 6075, tier = 50, rank = 'elite', name = 'hollow knight', names = { 'towering', 'rusted', 'gilded' },
    desc = [[There have been people before you who went to put an end to him. They'd horses, and mottoes. This one's armour has NEVER ALONE engraved on the breast, in gold, and when it moves you can hear that
        there's nobody inside.]],
    tune = { dmg = 0.87 },
    blows = { { 'brings a greatsword round on', 'swings a greatsword at', 75 }, { 'slams a hollow helm into', 'lowers a hollow helm at', 25, 3 } },
    drops = { { 'knights_greatsword', 5 }, { 'knights_helm', 5 }, { 'name_tape', 30 } },
    death = 'The armour comes down in a heap, a piece at a time. The visor falls open. There\'s a bit of ribbon tied inside.' }

kind{ id = 'chamberlain', tier = 50, rank = 'boss', name = 'the Chamberlain', gender = 'it',
    desc = [[A suit of black livery, with silver lace, stands at the head of the table with a staff in one glove and a list in the other. There's no head. It has a very strong sense of what's done. It's
        been wanting a full table for four hundred years.]],
    tune = { dmg = 0.92 },
    blows = { { 'brings a silver-shod staff down on', 'swings a silver-shod staff at', 60 }, { 'corrects', 'reaches to correct', 40, 3 } },
    drops = { { 'chamberlains_staff', 25 }, { 'chamberlains_livery', 25 }, { 'chamberlains_chain', 25 } },
    death = 'The livery sinks down behind the chair, and the staff knocks once on the floor. "Dinner," says somebody, a long way down the table, "is over."' }

-- ---------------------------------------------------------------- his own court, at the seat (9)

kind{ id = 'crownsman', index = 6080, tier = 50, name = 'crownsman', names = { 'white-mailed', 'faceless', 'tireless' },
    desc = [[One of those who came up the hill of their own accord, and knelt. It's got ice for mail, and it made that itself. It's the nearest thing to happy that you've met since the
        hospice.]],
    tune = { hp = 1.04 },
    blows = { { 'cleaves', 'swings a sword of ice at', 70 }, { 'strikes with the pommel at', 'strikes the air by', 30, 3 } },
    drops = { { 'ice_mail', 3 }, { 'crownsmans_sword', 3 } },
    death = 'The crownsman kneels. It\'s the thing that it knows how to do.' }

kind{ id = 'rime_herald', index = 6081, tier = 50, name = 'rime herald', gender = 'it', names = { 'silver-tongued', 'pale', 'long-winded' },
    desc = [[It goes in front of the King, and says who he is. There's a great deal of it: every lord and lad and lost child he's ever had in, one after another, and every one's him. Its breath rings
        when it lands.]],
    tune = { hp = 0.9, dmg = 0.8 },
    spells = { { spell = make.bolt('calling_out', 'calling out', 'wmco', 'cold', 60, 120, '%s calls you by your whole name, and it goes in under the ribs, for %d damage!',
        '%s calls %s by their whole name, for %d damage!'), pct = 36 } },
    blows = { { 'rings a staff on', 'swings a staff at', 100, 3 } },
    drops = { { 'heralds_robe', 3 }, { 'heralds_hose', 3 } },
    death = 'The herald opens its mouth for the next name, and it\'s only wind.' }

kind{ id = 'cold_lady', index = 6082, tier = 50, name = 'lady of the cold', gender = 'she', names = { 'gracious', 'white-lipped', 'smiling' },
    desc = [[She'll give you her hand to kiss. She used to be a queen of somewhere. There was a siege, and they sent for help, and nobody came, and then a gentleman did. She's never regretted
        it. She can't.]],
    tune = { hp = 0.94 },
    blows = { { 'gives her hand to', 'holds out a hand to', 60, 3 }, { 'strikes with a fan of ice at', 'snaps a fan of ice at', 40 } },
    drops = { { 'ladys_ring', 3 }, { 'ladys_tunic', 3 } },
    death = 'The lady looks down at herself. "Oh," she says, "how long have I..." and that\'s all there is of her.' }

kind{ id = 'empty_champion', index = 6083, tier = 50, rank = 'elite', name = 'empty champion', gender = 'it', names = { 'horned', 'vast', 'slow' },
    desc = [[A giant's armour, and there's a giant's sword to go with it. In the open visor it's snowing. Every so often a face goes by in the snow, and looks out, and it's never the same one.]],
    tune = { hp = 0.98, dmg = 0.85 },
    blows = { { 'brings down a sword like a gate on', 'swings a sword like a gate at', 80 }, { 'treads on', 'treads by', 20, 3 } },
    drops = { { 'champions_belt', 5 }, { 'ice_mail', 6 }, { 'crownsmans_sword', 6 } },
    death = 'The champion falls the way a tower does. The snow blows out of the visor, and a great many people seem to go by you, in a hurry.' }

kind{ id = 'hollow_king', tier = 50, rank = 'lord', name = 'the Hollow King', gender = 'he',
    desc = [[A crown, a coat of frost and nobody inside. The coat's a watchman's coat, with a hood. The crown's only a ring of ice that has grown there, a little each winter. In the front of the
        coat, where a hand would be, there's half of a stick.]],
    blows = { { 'lays an empty sleeve on', 'holds out an empty sleeve to', 45, 3 }, { 'brings down the whole weight of the cold on', 'brings down the cold at', 55 } },
    drops = { { 'hollow_blade', 20 }, { 'hollow_hammer', 20 }, { 'hollow_plate', 20 }, { 'hollow_robe', 20 }, { 'hollow_jack', 20 }, { 'hollow_staff', 20 } }, poor = true,
    death = 'The coat falls in on itself, slowly, as snow does off a branch. The crown rolls a little way, and lies down. It\'s quite a small crown. It would have fitted anybody.' }

-- ---------------------------------------------------------------- those who only come with an event (design/events.md)

kind{ id = 'marching_man', tier = 42, script = true, name = 'marching man', names = { 'grey', 'staring', 'footsore' }, undead = true,
    desc = [[He's in step. He's got his eyes on the neck of the man in front, and his lips are moving. It's left, and right, and the name of a village.]],
    blows = { { 'thrusts a pike into', 'thrusts a pike at', 60 }, { 'marches over', 'marches at', 40, 3 } },
    death = 'The marching man falls out, at the side of the road, and sits down as if it were summer.' }
kind{ id = 'marching_serjeant', tier = 44, rank = 'elite', script = true, name = 'marching serjeant', names = { 'hoarse', 'bare-headed', 'limping' }, undead = true,
    desc = [[He's in front, with a pennon on a pike. There's a number on it, under the ice. He's promised them that it isn't far.]],
    blows = { { 'cuts at', 'swings a halberd at', 75 }, { 'shoulders', 'shoulders past', 25, 3 } },
    drops = { { 'serjeants_halberd', 6 } },
    death = 'The serjeant plants the pennon, and lets go of it. It stands.' }
kind{ id = 'storm_rider', tier = 46, rank = 'elite', script = true, name = 'white rider', gender = 'it', names = { 'howling', 'streaming', 'tall' },
    desc = [[There's a horse in the wind, and something on it. When it goes over a drift you can see the whole of it, and when it stops there's only the snow coming down.]],
    tune = { hp = 1.1 },
    blows = { { 'rides down', 'rides at', 60 }, { 'lashes', 'cracks a whip of sleet at', 40, 3 } },
    drops = { { 'riders_cloak', 10 } },
    death = 'The rider goes by you, and goes on going by you, for some time, and then the wind drops.' }
kind{ id = 'reckoner', tier = 48, rank = 'elite', script = true, name = 'reckoner', names = { 'soft-spoken', 'stooping', 'grey-gloved' },
    desc = [[He's got a slate and an abacus. He's worked it out. There's twenty-two years owing on every one of these, and nobody's come to redeem them.]],
    blows = { { 'brings an abacus down on', 'swings an abacus at', 60 }, { 'draws a line through', 'draws a line at', 40, 3 } },
    drops = { { 'bailiffs_rod', 8 }, { 'white_gloves', 8 } },
    death = 'The beads run off the wires and away over the ice, and the reckoner looks after them, and can\'t think what they came to.' }
kind{ id = 'called_bailiff', tier = 46, script = true, name = 'bailiff\'s man', names = { 'polite', 'long-armed', 'silent' },
    desc = [[He carries the ladder, and the sack. He holds the sack open for you to look in. It's a good deal bigger inside.]],
    blows = { { 'swings a sack at', 'swings a sack by', 60 }, { 'catches hold of', 'catches at', 40, 3 } },
    death = 'The bailiff\'s man falls in his own sack, and is quite some time landing.' }
kind{ id = 'taken_serjeant', tier = 48, rank = 'boss', script = true, hours = 1, name = 'the Taken Serjeant', undead = true,
    desc = [[He stood on the wall for twenty-two years, and nobody came, and then somebody did. He's still in the coat. There isn't any frost on his face now. There isn't very much face.]],
    blows = { { 'cuts down', 'swings a broadsword at', 70 }, { 'calls', 'calls out to', 30, 3 } },
    drops = { { 'guard_sword', 25 }, { 'vine_stick', 25 } },
    death = 'He says his own name, and looks as pleased as a child with it, and falls.' }
