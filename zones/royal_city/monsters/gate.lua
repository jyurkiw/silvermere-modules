-- The Gate Ward's and the wall's (design/monsters.md, section 1): the tollmen, who took over the ward's tolls when the
-- king's own collectors stopped coming, and what else lives off a street that leads nowhere.

local sm = sm or require('tools.mock_sm.mock_sm')
local make = sm.require('packs.royal_city.monsters.make')
local kind, person = make.kind, make.person

kind{ id = 'tollman', index = 4000, tier = 26, name = 'gate tollman', names = { 'loud', 'shabby', 'lame' },
    desc = [[He wears a toll collector's sash over a butcher's apron. The board round his neck has a price on it for walking,
        and another for standing still.]],
    blows = { { 'clubs', 'swings a cudgel at', 70 }, { 'knees', 'drives a knee at', 30, 2, 0.8 } },
    drops = { { 'iron_cudgel', 5 } },
    death = 'The tollman sits down hard, and his board swings to a stop.',
    greeting = '"Penny to pass," says the tollman. "Penny to stay. Penny for asking."' }

kind{ id = 'ward_mastiff', index = 4001, tier = 26, name = 'ward mastiff', gender = 'it', names = { 'brindled', 'torn-eared', 'huge' },
    desc = [[It was bred to guard a gate, and it still has the brass collar with the gate's number on it. Nobody has fed it
        since its number was struck off.]],
    tune = { hp = 0.92, ac = 0.96, dmg = 1.08, exp = 1.0 }, poor = true, follow = 70,
    blows = { { 'bites', 'snaps at', 75 }, { 'bears down on', 'leaps at', 25, 1, 0.9 } },
    drops = { { 'mastiff_collar', 60 } },
    arrive = '%s pads in from %s, head down.', death = 'The mastiff lies down as if it had been told to.' }

kind{ id = 'wall_deserter', index = 4002, tier = 26, name = 'wall deserter', names = { 'gaunt', 'jumpy', 'bearded' },
    desc = [[He left his post on the wall one winter and has never been missed. The royal blue has been turned inside out.
        The spear is still army issue, and still sharp.]],
    blows = { { 'spears', 'thrusts a spear at', 100 } },
    drops = { { 'ward_spear', 4 } },
    death = 'The deserter looks up at the wall, and stops.' }

kind{ id = 'toll_sergeant', index = 4003, tier = 26, rank = 'elite', name = 'toll sergeant',
    names = { 'one-eyed', 'broad', 'gap-toothed' },
    desc = [[Three sashes, one over another, and a ring of keys that he can't have come by honestly. He counts you the way a
        butcher counts a bullock.]],
    blows = { { 'breaks a truncheon across', 'swings a truncheon at', 60 }, { 'rakes a ring of keys over', 'lashes a ring of keys at', 40, 2, 0.9 } },
    drops = { { 'sorting_key', 35 }, { 'tollmans_buckler', 6 } },
    death = 'The toll sergeant goes down in a clatter of other people\'s keys.' }

kind{ id = 'hob_strake', tier = 26, rank = 'boss', name = 'Black Hob Strake',
    desc = [[A man as wide as the door he sits behind, in a mayor's chain made of padlocks. A tin whistle hangs on it. His
        hands are small and very clean.]],
    blows = { { 'brings a strongbox down on', 'swings a strongbox at', 40, 2 }, { 'punches', 'throws a punch at', 60, 3 } },
    drops = { { 'padlock_chain', 25 }, { 'strakes_gauntlets', 20 }, { 'tollmaster_maul', 15 } },
    death = 'Black Hob Strake falls across his own counter. The till opens, and rings.',
    greeting = '"It\'s my gate," says Hob Strake. "It doesn\'t open, does it? So who else would have it?"' }

-- the wall's, a little stronger
kind{ id = 'turned_sentry', index = 4010, tier = 28, name = 'turned sentry', names = { 'silent', 'stiff', 'grey' },
    desc = [[A sentry in good mail, better fed than anybody below. There's a second badge under his collar, a shut
        hand in silver. He's facing in, and not out.]],
    blows = { { 'hews', 'swings a halberd at', 70 }, { 'jabs a halberd butt into', 'jabs a halberd butt at', 30, 2, 0.8 } },
    drops = { { 'wall_halberd', 4 }, { 'sentry_hauberk', 3 } },
    death = 'The sentry falls without calling out. Nobody was going to come.' }

kind{ id = 'gibbet_kite', index = 4011, tier = 28, name = 'gibbet kite', gender = 'it', names = { 'ragged', 'red', 'bald-necked' },
    desc = [[A kite the size of a goose, gone bald about the neck from putting it in places. It isn't afraid of you. It
        looks as if it's trying to work out when.]],
    tune = { hp = 0.8, dmg = 1.0, ac = 1.04, exp = 0.85 }, poor = true,
    blows = { { 'rakes', 'stoops at', 60, 3 }, { 'tears at', 'stabs its beak at', 40, 2 } },
    arrive = '%s drops in from %s.', death = 'The kite folds up like an old umbrella, and blows along the wall.' }

kind{ id = 'wall_captain', index = 4012, tier = 28, rank = 'elite', name = 'wall captain', gender = 'she',
    names = { 'scarred', 'cold-eyed', 'tall' },
    desc = [[She has twenty years of the king's service on one sleeve, and a silver hand pinned over the top of them. The pay is
        better. She doesn't look as though she'd slept on it well.]],
    blows = { { 'slashes', 'slashes at', 100, 3 } },
    drops = { { 'captains_sabre', 7 } },
    death = 'The captain takes the silver hand off her sleeve as she falls, and drops it over the wall.' }

-- ---------------------------------------------------------------- people

person{ id = 'quill', name = 'Porter Quill', level = 26, maxhp = 500,
    desc = [[A tall, stooped old man in a porter's coat with every button polished. He keeps looking at the pigeonholes behind him,
        and then at your hands, to see if there are any letters in them.]],
    death = 'Porter Quill puts his cap straight, and dies on duty.',
    greeting = '"Highcrown Gate," says the porter, and has to clear his throat. "Porter Quill. You\'ll excuse me. I\'ve not had to say it '
        .. 'for some while. It\'s about the POST?"',
    answers = {
        { 'POST', 'The porter straightens a pen that was straight already.', clause = 'royal_city_quill' },
        { 'LETTERS', 'The porter looks along the pigeonholes.', clause = 'royal_city_quill_round' },
        { 'ROUND', 'The porter looks along the pigeonholes.', clause = 'royal_city_quill_round' },
        { 'STRAKE', '"Hob Strake? He used to carry coal for me. Now he has the TOLL House, and the sorting house, and my KEY."' },
        { 'KEY', '"One of his sergeants has it on a ring. They pass it about. I don\'t think they know what it\'s for."' },
        { 'HANDLE', 'He holds up his right hand, and closes it on nothing. "It was on the outside. They took it off with a '
            .. 'chisel, by lantern. I asked for a receipt."' },
        { 'GATE', '"Shut by order. I was told that it was for the night." He looks at the calendar on the wall. He\'s kept it '
            .. 'up. "I expect they\'ll send word."' },
        { 'PETITION', '"To put a thing before the king himself? It wants the SEAL of every ward. That\'s law. It\'s so old that the '
            .. 'council has forgotten to do away with it."' },
        { 'SEAL', '"Each ward has somebody who keeps it. The Weigh House, for the Market. The Guildhall, the Harbour Reeve, the '
            .. 'Temple, the Archive. There\'s a woman in the Warrens. There\'s a lady on the Heights. This ward\'s is mine."' },
        { 'COUNCIL', '"Five of them. They send me my wages, and a form to say that no post has come. I sign it."' },
        { 'KING', '"I\'ve written to him every New Year. It goes to the COUNCIL\'s clerk." He thinks about that, not for the '
            .. 'first time. "I\'ve never had an answer."' },
    } }

person{ id = 'bram_colley', name = 'Sergeant Bram Colley',
    desc = [[A heavy man in the watch's blue, sitting very still, so that the chair won't creak. There are eight pegs for
        cloaks on the wall behind him, and one cloak.]],
    death = 'The sergeant gets up, at last, and falls.',
    greeting = '"Watch," says the sergeant. "All of it. There were forty of us for the ward. If it\'s about STRAKE, I know. If it\'s '
        .. 'about the WATCH, ask me something easier."',
    answers = {
        { 'STRAKE', 'Colley looks at the seven empty pegs.', clause = 'royal_city_colley' },
        { 'WATCH', '"They pay us to keep the big streets lit, and quiet. So the big streets are quiet. Nobody pays us for the lanes. '
            .. 'Somebody pays us not to."' },
        { 'GATE', '"It\'s the plague that\'s out there. That\'s what my old captain said. He\'d a cousin saw a cart." He shrugs. "Twenty-two '
            .. 'years. That\'s a long plague."' },
    } }

person{ id = 'hepsy_marl', name = 'Widow Hepsy Marl', gender = 'she',
    desc = [[A small woman in a leather apron that's all tooth marks. Three old dogs lie on her feet, and a fourth is trying
        to.]],
    death = 'The widow falls, and the dogs start to howl.',
    greeting = '"Mind the step, that\'s Duchess," says the widow. "It\'s the DOGS you\'ll have noticed. You\'ll have noticed them with '
        .. 'your legs."',
    answers = {
        { 'DOGS', 'The widow scratches the nearest one behind what\'s left of its ear.', clause = 'royal_city_hepsy' },
        { 'GATE', '"There\'s no plague. It\'s wolves, that\'s what they shut it for. Wolves that walk upright. My husband went up on the '
            .. 'wall to look, and they told him to come down."' },
    } }

person{ id = 'nan_pottle', name = 'Nan Pottle', gender = 'she',
    desc = [[The landlady has a ladle in her belt like a sword. The room behind her has forty hooks for travellers' hats, and she has
        dusted every one.]],
    death = 'Nan Pottle falls behind the bar, and the lamp goes out.',
    greeting = '"A guest!" says Nan Pottle, and drops the ladle. "A real one? From OUTSIDE? You can have any room you like. They\'re '
        .. 'all made up."',
    answers = {
        { 'OUTSIDE', '"Is there still a Silvermere? Is the sea still there? Don\'t tell me all at once." She sits down. "My boy\'s '
            .. 'nineteen. He thinks that I made up cows."' },
        { 'ROOM', '"Sit. Rest. Nobody lifts a hand in here. I\'ve told Strake\'s lot that the ladle\'s iron, and it is."' },
        { 'GATE', '"The marshal took the army over to the enemy, and he\'ll be back for us. That\'s what the king\'s crier read out. '
            .. 'I had four of that army stay here the night before. One of them did the washing-up."' },
    } }

person{ id = 'gate_healer', name = 'Barber Sim Tuttle',
    desc = [[A brisk man with his sleeves rolled. He has a razor in one hand and a pan of leeches in the other, and doesn't
        always look to see which.]],
    greeting = '"Hair or blood?" says the barber. "It\'s the same chair."', death = 'The barber says "Next," and falls.' }

person{ id = 'pawnbroker', name = 'Ezra Coin',
    desc = [[A thin man behind a grille, with a glass screwed into one eye. Everything on his shelves has a ticket on it, and
        some of the tickets are older than he is.]],
    greeting = '"I buy," says Ezra Coin. "I sell, too, if you\'re sentimental. Don\'t tell me the story. They all have a story."',
    death = 'Ezra Coin falls, and his glass rolls away under the shelves.' }

person{ id = 'map_seller', name = 'Lettice Ash', gender = 'she',
    desc = [[A young woman with ink on her chin, colouring in a coast. She has never seen a coast. She has done the sea in
        three different blues.]],
    death = 'Lettice Ash falls over her table, and the sea runs into everything.',
    greeting = '"Maps of OUTSIDE," says the map seller. "I copied them from my father\'s. Have you been there? Is it that colour?"',
    answers = {
        { 'OUTSIDE', '"People buy them for the wall. They put a finger on a place and say that\'s where they\'d go." She looks at '
            .. 'your boots, and at the mud on them. "Is that from there?" she says. "Could I have it?"' },
        { 'ASH', '"It\'s only a name. There was a marshal with it. My mother spells it with two esses, now, when they ask."' },
        { 'GATE', '"The sea came up. That\'s what they told us at school. There\'s nothing out there but water, and we\'re on the top. Then '
            .. 'I thought, so why\'s the wall got a road going to it?"' },
    } }
