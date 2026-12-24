-- The people of Fourways (design/trade_town.md, section 3), made like the army's camp's: lawful good, so they leave
-- everyone alone who leaves them alone, but for the guards on the gates, who attack an outlaw on sight. Every one
-- has been under siege for a good while, and has got used to it.
--
-- Returns { GUARD, CAPTAIN, TOWNSMAN, TOWNSWOMAN, OSTLER, CHANDLER, WIZARD, INNKEEPER, BANKER, HEALER, TANNER, SMITH,
-- STOREKEEPER, GUILDMASTER, YARDMASTER }.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local camp = sm.require('packs.old_trade_road.monsters.camp_people')

local M = {}

local function person(t)
    t.id = 'fourways_' .. t.id
    return camp.person(t)
end

local function blow(name, verb, miss, min, max)
    return { { name = name, verb = verb, miss_verb = miss, pct = 100, accuracy = 65, min = min, max = max,
        energy = 750 } }
end

M.GUARD = person {
    id = 'guard', name = 'gate guard', montype = 'Guard',
    desc = [[A royal army soldier in mail that has been mended with wire, with a pike and a hard, tired face. The
        lion on the blue coat has been darned.]],
    exp = 950, maxhp = 220, hpregen = 10, ac = 45, dr = 4,
    attacks = {
        { name = 'pike', verb = 'runs a pike into', miss_verb = 'thrusts a pike at',
          pct = 100, accuracy = 85, min = 10, max = 32, energy = 750 },
    },
    death = 'The gate guard slides down the wall, still holding the pike.',
    names = { before = { 'tired', 'scarred', 'tall' }, keep = true },
    greeting = '"In or out," says the guard, "but don\'t stand in the gate. They\'ve a good archer this week."',
}

M.CAPTAIN = person {
    id = 'captain', name = 'gate captain',
    desc = [[A lean woman with one sleeve pinned up. She's reading a list of names, and it's quite a long list.]],
    gender = 'she', level = 20, exp = 2000, maxhp = 450, hpregen = 20, ac = 55, dr = 7, magicres = 90, bsdefense = 60,
    attacks = {
        { name = 'longsword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 95, min = 12, max = 36, energy = 500 },
    },
    death = 'The gate captain folds her list, puts it in her coat, and falls.',
    greeting = '"If you\'ve come to help, there\'s a wall," says the captain. "If you\'ve come to ask, it\'s the '
        .. 'SIEGE or it\'s the BRIDGE. It\'s always one of them."',
    answers = {
        { 'SIEGE', '"Orcs, and gnolls down out of the hills, and hobgoblins to shout at them. All under the one '
            .. 'HORSE. They don\'t storm us. Why would they? They\'ve only to wait."' },
        { 'BRIDGE', '"The guild\'s bridge. The army had no hand in it, and I\'d like that written down somewhere. We '
            .. 'broke the last one for a reason."' },
        { 'HORSE', '"Black, on its hind legs. I\'d a letter from the captain south of the gorge. She has the same '
            .. 'horse. She\'d hoped that hers was the only one."' },
    },
}

M.TOWNSMAN = person {
    id = 'townsman', name = 'townsman',
    desc = [[A man in a good coat with an arrow hole in it, carrying a bucket of sand. Everybody here carries a
        bucket of sand.]],
    exp = 50, maxhp = 60, ac = 10, dr = 0,
    attacks = blow('bucket', 'hits', 'swings a bucket at', 2, 10),
    death = 'The townsman falls over his bucket.',
    names = { before = { 'thin', 'cheerful', 'worried' }, keep = true },
    greeting = '"You came up the SOUTH road? On your feet?" The townsman looks you over for holes.',
    answers = {
        { 'SOUTH', '"To the gorge, and over it, and there\'s Silvermere at the end. So they say. I\'ve not been able '
            .. 'to go and look."' },
    },
}

M.TOWNSWOMAN = person {
    id = 'townswoman', name = 'townswoman',
    desc = [[A woman pulling arrows out of a door and tying them up in dozens. They go to the guard house. They'll be
        back by the evening.]],
    gender = 'she', exp = 50, maxhp = 60, ac = 10, dr = 0,
    attacks = blow('arrow', 'stabs', 'stabs at', 2, 10),
    death = 'The townswoman drops her arrows all over the street.',
    names = { before = { 'brisk', 'elderly', 'freckled' }, keep = true },
    greeting = '"Mind your head after dark," says the townswoman. "They shoot at the lamps."',
}

M.OSTLER = person {
    id = 'ostler', name = 'ostler',
    desc = [[A bow-legged man with straw in his beard. He talks to the mules the whole time, and stops when he sees
        you.]],
    maxhp = 80, ac = 15, dr = 1,
    attacks = blow('fork', 'forks', 'jabs a hayfork at', 4, 14),
    death = 'The ostler sits down in the straw. Nine heads turn to look.',
    greeting = '"Nine," says the ostler. "I\'d forty MULES in the spring. Good ones."',
    answers = {
        { 'MULES', '"They go out with the wagons." He scratches the nearest between the ears. "They know the way '
            .. 'home, that\'s the pity of it. Some of them come back and tell me."' },
    },
}

M.CHANDLER = person {
    id = 'chandler', name = 'chandler',
    desc = [[A tall woman with a pencil through her hair and a coil of rope over each shoulder.]],
    gender = 'she',
    attacks = blow('rope', 'lashes', 'cracks a rope end at', 4, 14),
    death = 'The chandler goes down in a tangle of harness.',
    greeting = '"Rope I\'ve got," says the chandler. "Rope, and hats. Nobody besieges you for hats."',
}

M.WIZARD = person {
    id = 'wizard', name = 'Aldous Pell',
    desc = [[A stout old wizard in a dressing gown with stars on it. Some have come off, and he's sewn buttons on
        instead. He has the look of a man about to be proved right.]],
    level = 30, exp = 5000, maxhp = 600, hpregen = 30, ac = 60, dr = 8, magicres = 120, bsdefense = 60,
    attacks = {
        { name = 'bolt', verb = 'sends a crackling bolt into', miss_verb = 'sends a crackling bolt past',
          pct = 100, accuracy = 110, min = 15, max = 45, energy = 500 },
    },
    arrive = 'From %s, %s sweeps in.',
    death = 'Aldous Pell says that you\'ll be hearing from him, and dies.',
    greeting = '"Pell," says the wizard. "Aldous Pell. You\'ll have heard of me, or you\'ll have heard of JORAH, and '
        .. 'I\'m sorry for you. Mind the LETTERS, and you may go UPSTAIRS."',
    answers = {
        { 'JORAH', '"Oh, he has a blue tower. A tall one. And you pay for every inch of it! I taught that man to boil '
            .. 'an egg. By fire, by lightning AND by post. Has he ever once mentioned it?"' },
        { 'LETTERS', '"From my former towers. Read the signatures, not the words. Jealousy has a very particular '
            .. 'handwriting."' },
        { 'UPSTAIRS', '"Light BLADES, then heavy ones and things to hit people with, then BOWS and a very nice line '
            .. 'in SCALES. I\'m at the top, when I\'m TEACHING."' },
        { 'BLADES', '"Every one of them better than it was. I did that. Hence the PRICES."' },
        { 'BOWS', '"The fey-oak ones are still growing. Don\'t leave one in the umbrella stand."' },
        { 'SCALES', '"Drake. The drake objected, and then it didn\'t."' },
        { 'TEACHING', '"Anybody who can get up the stairs, and has something left to learn that I can still remember. '
            .. 'JORAH turns people away. I charge them."' },
        { 'PRICES', '"I\'m told Jorah asks as much for less. I\'m told it by me, but I have it on good authority."' },
        { 'SIEGE', '"Is it still going on?" says the wizard.' },
    },
}

M.INNKEEPER = person {
    id = 'innkeeper', name = 'innkeeper',
    desc = [[A broad, quick man with a towel on his shoulder, who's making one barrel do the work of three.]],
    maxhp = 150,
    attacks = blow('mug', 'cracks a mug over', 'swings a mug at', 5, 18),
    death = 'The innkeeper falls behind his own bar.',
    greeting = '"No beds," says the innkeeper. "I\'ve people here who only stopped for LUNCH."',
    answers = {
        { 'LUNCH', '"In the spring. It was a pie." He sighs. "They still talk about it."' },
    },
}

M.BANKER = person {
    id = 'banker', name = 'counting-house clerk',
    desc = [[A small, neat man behind a great many bars, writing figures very small to save the paper.]],
    maxhp = 80, ac = 20, dr = 1,
    attacks = blow('ruler', 'raps', 'swings an iron ruler at', 4, 12),
    death = 'The clerk blots the page, and falls across it.',
    greeting = '"It\'s perfectly safe," says the clerk, before you can ask. "It can\'t go anywhere. Nothing can."',
}

M.HEALER = person {
    id = 'healer', name = 'post healer',
    desc = [[A grey-haired woman, washing her hands. The water in the basin is pink, and she isn't looking at it.]],
    gender = 'she', maxhp = 100, ac = 15, dr = 1,
    attacks = blow('scissors', 'stabs', 'jabs scissors at', 4, 14),
    death = 'The healer looks round for whoever\'s next, and falls.',
    greeting = '"Sit," says the healer, and has looked at both your eyes and your tongue before you\'ve done it.',
}

M.TANNER = person {
    id = 'tanner', name = 'tanner',
    desc = [[A huge, silent man, brown to the elbows. He can't smell anything any more, and has forgotten that
        you can.]],
    maxhp = 160,
    attacks = blow('scraper', 'scrapes', 'swings a scraper at', 5, 18),
    death = 'The tanner goes backwards into a pit.',
    greeting = '"HIDES," says the tanner. He thinks about it. "Used to be cows."',
    answers = {
        { 'HIDES', 'He holds one up. It has spots, and it had been standing on two legs. "Gnoll," he says. "Makes '
            .. 'a poor glove. Laughs when you cut it."' },
    },
}

M.SMITH = person {
    id = 'smith', name = 'post smith',
    desc = [[A young woman with burned eyebrows, turning out arrowheads two at a time without looking at either.
        Half a breastplate waits on the bench behind her.]],
    gender = 'she', maxhp = 150,
    attacks = blow('hammer', 'hammers', 'swings a hammer at', 10, 26),
    death = 'The smith falls, and the hammer goes on ringing on the floor.',
    greeting = '"Blades are on the wall," says the smith. "ARROWHEADS come first. PLATE is for when they don\'t."',
    answers = {
        { 'ARROWHEADS', '"Forty a day. They shoot them, we shoot them back. I must have made some of these four '
            .. 'times."' },
        { 'PLATE', '"A piece at a time, between barrels. If it\'s on a peg it\'s for sale. If it isn\'t, it\'s on '
            .. 'somebody."' },
    },
}

M.STOREKEEPER = person {
    id = 'storekeeper', name = 'storekeeper',
    desc = [[A sharp-eyed woman with a pencil. She's looking at you, and then at a price, and then at you again.]],
    gender = 'she', maxhp = 80, ac = 15, dr = 1,
    attacks = blow('broom', 'swats', 'swings a broom at', 3, 12),
    death = 'The storekeeper falls, and a shelf comes down after her.',
    greeting = '"Those are Tuesday\'s PRICES," says the storekeeper. "It isn\'t Tuesday."',
    answers = {
        { 'PRICES', '"There\'s a price for what a thing costs, and then there\'s a price for getting it here. I only '
            .. 'pay the one. Ask the drivers about the other."' },
    },
}

M.GUILDMASTER = person {
    id = 'guildmaster', name = 'guildmaster',
    desc = [[An old merchant in a fur collar and a chain of office. She has a piece of chalk in her hand, and she's
        looking at the ceiling.]],
    gender = 'she', level = 15, maxhp = 120, exp = 700,
    attacks = blow('cane', 'raps', 'swings a cane at', 6, 18),
    death = 'The guildmaster falls. The chalk rolls the whole length of the table.',
    greeting = '"We trade," says the guildmaster. "It\'s what the place is FOR. Four ways, five, seven, it\'s all '
        .. 'one. You close a ROAD and we go by another, or we build a BRIDGE."',
    answers = {
        { 'BRIDGE', '"Ours! Nine weeks, and paid for in silver. The army sent a letter to say that it had no hand in '
            .. 'it. I\'ve had the letter framed."' },
        { 'ROAD', '"Any of them. A road\'s only shut until somebody\'s hungry enough."' },
        { 'SIEGE', '"I prefer to call it a delay."' },
    },
}

M.YARDMASTER = person {
    id = 'yardmaster', name = 'yardmaster',
    desc = [[A square, sunburnt man with a mallet in his belt, walking round a wheel and listening to it.]],
    maxhp = 150,
    attacks = blow('mallet', 'thumps', 'swings a mallet at', 8, 22),
    death = 'The yardmaster falls against the wheels, and they go over one after another.',
    greeting = '"Out, back, and home some other way," says the yardmaster, with a nod at the TALLY. "That\'s how '
        .. 'I count them."',
    answers = {
        { 'TALLY', '"The long one\'s wagons out. The other long one\'s wagons lost." He doesn\'t say what the short '
            .. 'one is.' },
    },
}

return M
