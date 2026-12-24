-- The Crafts' (design/monsters.md, section 4): the council's press-gangs, and what the guilds have made to do the work of the people
-- they took.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'press_ganger', index = 4200, tier = 28, name = 'press-ganger', names = { 'broken-nosed', 'cheerful', 'bald' },
    desc = [[He has a cosh, a sack and a list. He looks at your hands before your face, to see what you do for a living.]],
    blows = { { 'coshes', 'swings a cosh at', 75 }, { 'throws a sack over', 'throws a sack at', 25, 1, 0.8 } },
    drops = { { 'press_list', 25 }, { 'press_gang_maul', 4 } },
    death = 'The press-ganger falls on his own sack.' }

kind{ id = 'clay_journeyman', index = 4201, tier = 28, name = 'clay journeyman', gender = 'it', names = { 'cracked', 'thumb-marked', 'heavy' },
    desc = [[A man of baked clay in a real leather apron. It was made to carry hods. Whoever wrote the word on its tongue was in a hurry, and it says
        something else now.]],
    tune = { hp = 1.15, dmg = 0.95, ac = 0.96, dr = 1.4 }, poor = true,
    blows = { { 'pounds', 'swings a clay fist at', 100 } },
    drops = { { 'clay_tongue', 45 } },
    arrive = '%s grinds in from %s.', death = 'The journeyman cracks from top to bottom, and stands there, and is two halves of a pot.' }

kind{ id = 'slag_hound', index = 4202, tier = 28, name = 'slag hound', gender = 'it', names = { 'smoking', 'red-eyed', 'clinkered' },
    desc = [[Something dog-shaped was poured out with the slag, and got up. Its coat is clinker. When it breathes in, you can see the fire between its
        ribs.]],
    tune = { hp = 0.95, dmg = 1.05 }, poor = true, follow = 60,
    blows = { { 'bites', 'snaps at', 75 }, { 'breathes sparks over', 'breathes sparks at', 25, 1 } },
    drops = { { 'slag_mail', 3 } },
    arrive = '%s lopes in from %s, trailing smoke.', death = 'The hound goes dull, and then grey, and is a heap of clinker.' }

kind{ id = 'furnace_imp', index = 4203, tier = 28, name = 'furnace imp', gender = 'it', names = { 'cackling', 'soot-black', 'white-hot' },
    desc = [[It's about knee high, and lives in the draught of a furnace, and it's bored. It has a pair of tongs. It wants to see what you look like
        when you're soft.]],
    tune = { hp = 0.85, ac = 1.05, dmg = 0.95 }, poor = true,
    spells = { { spell = make.bolt('imp_sparks', 'handful of sparks', 'spks', 'Hot', 24, 52, '%s flings a handful of white sparks at you for %d damage!',
        '%s flings a handful of white sparks at %s for %d damage!'), pct = 30, level = 28 } },
    blows = { { 'nips', 'snaps red-hot tongs at', 100, 3 } },
    arrive = '%s hops in from %s.', death = 'The imp goes out with a small, rude noise.' }

kind{ id = 'press_master', index = 4204, tier = 28, rank = 'elite', name = 'press-master', names = { 'one-eared', 'neat', 'soft-spoken' },
    desc = [[He used to be bosun of a warship. He keeps his men in line with a rope's end, and keeps his list in a waterproof case. He's ticking you
        off already.]],
    blows = { { 'lays a loaded rope\'s end across', 'swings a loaded rope\'s end at', 70, 3 }, { 'brings a maul down on', 'swings a maul at', 30, 1 } },
    drops = { { 'press_list', 80 }, { 'press_gang_maul', 6 } },
    death = 'The press-master folds up, and his pencil rolls away.' }

kind{ id = 'masters_piece', tier = 28, rank = 'boss', name = 'the Master\'s Piece', gender = 'it',
    desc = [[Eleven guilds made one iron man between them, to show what they could do: twelve feet of plate and rivets with a furnace for a heart. When the
        guildmaster was taken, nobody was left to tell it to stop.]],
    poor = true, blows = { { 'hammers', 'brings a fist down at', 70 }, { 'sweeps an iron arm through', 'sweeps an iron arm at', 30, 1, 0.9 } },
    drops = { { 'masterwork_gauntlets', 20 }, { 'furnace_hammer', 18 } },
    death = 'The Master\'s Piece goes down on one knee, very slowly, as it was made to at the end, and doesn\'t get up.' }

person{ id = 'hild_arkwright', name = 'Hild Arkwright', gender = 'she',
    desc = [[The Guildmistress is a locksmith, small and grey, with a loupe on her forehead like a third eye. Her chain of office has a picklock on
        the end.]],
    greeting = '"If you\'ve come for somebody," says Hild Arkwright, "there\'s nobody left but me, and I bite. If you\'ve come about the SEAL, sit '
        .. 'down."',
    death = 'Hild Arkwright falls, and forty locks click.',
    answers = {
        { 'SEAL', 'She pushes the loupe up, and looks at you with all three eyes.', clause = 'royal_city_hild' },
        { 'PRESS', '"They come for whoever\'s good. Forty-one, since midsummer. It\'s for the Works under the HILL, they say. Nobody\'s come back to say what the '
            .. 'works are."' },
        { 'HILL', '"The palace. There\'s a second city under it, near enough. They\'ll be wanting locks for something."' },
        { 'HANDLE', '"My father made it. A ring of plain iron, on a plate. I was there when they came to have it off. He said, what\'ll I do with it? And '
            .. 'they took it with them, wrapped in a cloth, like a baby."' },
        { 'GATE', '"I\'m a locksmith," says Hild Arkwright. "I know a thing that\'s been shut to keep folk out. That one isn\'t."' },
    } }

person{ id = 'ned_fettle', name = 'Ned Fettle',
    desc = [[The toymaker has a wooden bird in his hand and a real one on his shoulder, and he's looking from the one to the other, and altering
        the wooden one.]],
    greeting = '"Mind the CLAY men," says Ned Fettle. "They\'re my fault. Well, a seventh part."',
    death = 'Ned Fettle falls, and the wooden bird flies off.',
    answers = {
        { 'CLAY', 'The toymaker sits down among his toys.', clause = 'royal_city_ned' },
        { 'PIECE', '"The Master\'s Piece? It\'s in the casting pit. It\'s the best thing we ever did." He thinks. "Its seams go white before it lets the '
            .. 'steam out. We were so proud of those valves."', clause = 'royal_city_ned_piece' },
        { 'GATE', '"I made a toy gate, with a handle on both sides," says Ned. "Children couldn\'t think what the other one was for."' },
    } }

person{ id = 'smith_ingram', name = 'Ingram Vole',
    desc = [[An armourer in white, in a white forge. He used to make plate for the King's Lions, and he goes on making it, because nobody has said to
        stop.]],
    greeting = '"Court plate," says Ingram Vole. "Stand up straight, and I\'ll tell you if you deserve it."', death = 'Ingram Vole falls, and it echoes in forty empty suits.' }
person{ id = 'smith_dora', name = 'Dora Hammer', gender = 'she',
    desc = [[She's testing a hammer on an anvil by dropping it, and listening. She does it again, and nods.]],
    greeting = '"That\'s the old gate, that iron," says Dora. "The old old one. It\'s used to being hit."', death = 'Dora falls, and the hammer rings, a true note.' }
