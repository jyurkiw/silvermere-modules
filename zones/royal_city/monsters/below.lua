-- What's under the city (design/monsters.md, sections 7 and 10): the sewers, and the council's own cellars beneath the palace.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

-- ---------------------------------------------------------------- the sewers

kind{ id = 'suet_ghast', index = 4900, tier = 28, name = 'suet ghast', gender = 'it', names = { 'yellow', 'quivering', 'greasy' }, undead = true,
    desc = [[Whatever the kitchens of the Heights throw out comes down here, and sets. Somebody drowned in it once. The fat has got up, and has him in the middle, like the
        string in a candle.]],
    tune = { hp = 1.12, ac = 0.93 }, poor = true,
    blows = { { 'slops over', 'slops at', 100 } },
    arrive = '%s oozes in from %s.', death = 'The ghast goes clear, and runs, and leaves some bones and a good pair of boots.' }

kind{ id = 'pale_crocodile', index = 4901, tier = 28, name = 'pale crocodile', gender = 'it', names = { 'blind', 'long', 'patient' },
    desc = [[Some duke gave his daughter a small one. This is the grand-daughter of that, white as a candle, and it hasn't any eyes. It has a pink silk ribbon grown
        into its neck.]],
    tune = { dmg = 1.06, dr = 1.3 }, poor = true, drops = { { 'waders', 3 } },
    blows = { { 'bites', 'snaps at', 80 }, { 'sweeps its tail into', 'lashes its tail at', 20, 1 } },
    arrive = '%s slides in from %s.', death = 'The crocodile rolls over, and is a different white underneath.' }

kind{ id = 'tunneller', index = 4902, tier = 28, name = 'tunneller', names = { 'squinting', 'clay-caked', 'wild-eyed' },
    desc = [[He went down eleven years ago to dig a way out, and has lost count of the turns. He thinks that he's under the hills by now. He thinks you've come to brick
        him up.]],
    blows = { { 'swings a pick into', 'swings a pick at', 100 } },
    drops = { { 'waders', 4 } },
    death = 'The tunneller puts his ear to the ground, and smiles.' }

kind{ id = 'drain_warden', index = 4903, tier = 28, rank = 'elite', name = 'drain warden', gender = 'it', names = { 'lantern-eyed', 'dripping', 'iron-booted' },
    undead = true,
    desc = [[The city's last Inspector of Drains, in iron boots, with his staff of office. He drowned at his work. He's still inspecting. He finds you to be an
        obstruction.]],
    blows = { { 'brings an iron staff down on', 'swings an iron staff at', 75 }, { 'stamps on', 'stamps at', 25, 1, 0.9 } },
    drops = { { 'waders', 8 } },
    death = 'The warden makes a mark on the wall with his staff, and is a pair of boots.' }

kind{ id = 'mother_suet', tier = 28, rank = 'boss', name = 'Mother Suet', gender = 'she',
    desc = [[A hundred years of roast dinners. She fills the drain to the roof, and has bones in her, and a chandelier, and a cow. She's warm. When a piece of her comes
        off, it gets up.]],
    poor = true, tune = { ac = 0.9, hp = 1.05 },
    blows = { { 'folds herself over', 'heaves herself at', 50, 1 }, { 'slaps a wave of hot fat on', 'throws a wave of hot fat at', 50, 3 } },
    drops = { { 'suet_boots', 25 } },
    death = 'Mother Suet cools. It takes her a moment to notice. Then she\'s a wall, with a chandelier in it.' }

-- ---------------------------------------------------------------- the council's cellars

kind{ id = 'cellar_guard', index = 4950, tier = 34, name = 'black-hand guard', names = { 'masked', 'faceless', 'mute' },
    desc = [[Black mail, a black mask, and a shut hand in silver over the heart. The masks have no mouth-hole. It was somebody's idea, about secrets.]],
    blows = { { 'hews', 'swings a black halberd at', 100 } },
    drops = { { 'council_halberd', 4 } },
    death = 'The guard\'s mask comes off as he falls. He\'s about nineteen, and looks at the ceiling as if he\'d been told that it was the sky.' }

kind{ id = 'sealed_dead', index = 4951, tier = 34, name = 'seal-bound dead', gender = 'it', names = { 'wax-lipped', 'red-ribboned', 'waiting' }, undead = true,
    desc = [[This one carried a letter to the king. They've sealed his mouth with red wax, and his eyes, and stood him against the wall. He opens one hand. It's still got
        the string in it.]],
    tune = { hp = 1.08 }, poor = true,
    blows = { { 'strikes', 'swings a dead arm at', 70 }, { 'presses a cold seal on', 'reaches a cold seal towards', 30, 1, 1.1 } },
    death = 'The wax cracks. The messenger says, "Sire," and is dust.' }

kind{ id = 'hand_clerk', index = 4952, tier = 34, rank = 'elite', name = 'clerk of the closed hand', gender = 'she',
    names = { 'ink-black', 'thin-lipped', 'spectacled' },
    desc = [[She files what the king isn't to see. There's a paper knife in her hand, a foot and a half long. She opens everything. She's read all of it, and sleeps very
        well.]],
    blows = { { 'slits', 'slashes a paper knife at', 100, 3 } },
    spells = { { spell = make.bolt('hand_strike', 'striking out', 'strk', 'Normal', 45, 95, '%s draws a line through your name for %d damage!',
        '%s draws a line through the name of %s for %d damage!'), pct = 25 } },
    drops = { { 'marshals_letters', 50 }, { 'chancellors_robe', 1 } },
    death = 'The clerk falls among her papers. The top one says NO ACTION.' }

kind{ id = 'chancellor_thane', tier = 34, rank = 'lord', tune = { dmg = 0.85 }, name = 'Chancellor Osric Thane',
    desc = [[He's very tall, all in black plate, and has a quiet voice. A chain of gold hands lies over it, each holding the next by the wrist. He was going to say so, he
        says. There was never a good moment.]],
    blows = { { 'brings the Closing Hand down on', 'swings the Closing Hand at', 70, 3 }, { 'closes a gauntlet on', 'reaches a gauntlet for', 30, 2, 0.9 } },
    drops = { { 'chancellors_chain', 100 }, { 'gate_handle', 100 }, { 'chancellors_blade', 30 }, { 'chancellors_plate', 25 }, { 'chancellors_robe', 25 } },
    greeting = '"I kept a city alive," says the Chancellor. "What have you kept?"',
    death = 'The Chancellor falls to his knees. The gold hands let go, one at a time, all the way round.' }

-- ---------------------------------------------------------------- people

person{ id = 'gil_sparrow', name = 'Gil Sparrow',
    desc = [[A nightman, in boots to the hip, and as cheerful as a robin. You notice him first with your nose. He's got used to people standing over there.]],
    greeting = '"Stand upwind," says Gil Sparrow. "There isn\'t one. Never mind. You\'ll have come about the FAT."',
    death = 'Gil Sparrow falls with a splash. He\'d have laughed.',
    answers = {
        { 'FAT', 'He looks along the drain, and drops his voice.', clause = 'royal_city_gil' },
        { 'MOTHER', '"Mother Suet. She\'s where the big drain bends. She\'s blocked it, you see. That\'s why the WELLS are bad."', clause = 'royal_city_gil_suet' },
        { 'WELLS', '"What can\'t get out by the river goes round, and comes up in the wells," says Gil. "Not the Heights\' wells. Theirs are filtered."' },
        { 'GATE', '"There was a way out, down here," says Gil. "They bricked it, from our side, and guess who had to carry the bricks. They weren\'t keeping anything from '
            .. 'getting in, I\'ll tell you that. The spikes point inwards."' },
    } }
