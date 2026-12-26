-- The people of the royal army's camp (design/army_camp.md): lawful good, so they leave everyone alone who
-- leaves them alone, but for the gate's sentries, who are Guards and attack an outlaw on sight. Striking one
-- costs evil points. The sentries are as strong as the orc lieutenant, the captain a good deal past Janus.
--
-- Returns { SENTRY, SERGEANT, LOOKOUT, WAGONER, QUARTERMASTER, SMITH, RECRUIT, OFF_DUTY, DRILLMASTER, SURGEON,
-- CHAPLAIN, PRISONER, CAPTAIN }, and person(t), which makes one more of their kind (Fourways' people).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- A soldier who works in the camp: sword at the hip, and not to be trifled with. `t` changes any of it.
function M.person(t)
    local p = {
        pack = 'old_trade_road', gender = 'he', alignment = 'lawful good',
        level = 10, exp = 350, maxhp = 120, hpregen = 8, energy = 1000,
        ac = 30, dr = 3, magicres = 60, bsdefense = 30,
        -- genindex 0: only the camp's own rooms make them
        montype = 'NPC', genindex = 0, followpct = 0,
        attacks = {
            { name = 'sword', verb = 'slashes', miss_verb = 'slashes at',
              pct = 100, accuracy = 70, min = 6, max = 20, energy = 750 },
        },
        -- with no name list the game gives the direction first, then the name
        arrive = t.names and '%s walks in from %s.' or 'From %s, %s walks in.',
    }
    for k, v in pairs(t) do p[k] = v end
    return monsters.build_monster(p)
end
local person = M.person

M.SENTRY = person {
    id = 'camp_sentry', name = 'royal sentry', montype = 'Guard',
    desc = [[A royal army sentry in a mail coat, with a halberd and a very straight back. He's looking at your
        face, and comparing it with something.]],
    exp = 950, maxhp = 180, ac = 40,
    attacks = {
        { name = 'halberd', verb = 'hews', miss_verb = 'swings a halberd at',
          pct = 100, accuracy = 80, min = 10, max = 30, energy = 750 },
    },
    death = 'The royal sentry falls across the gate.',
    names = { before = { 'stern', 'tall', 'weathered' }, keep = true },
    greeting = '"Business in the camp? In you go, then," says the sentry. "Mind the wagons."',
}

M.SERGEANT = person {
    id = 'camp_sergeant', name = 'camp sergeant',
    desc = [[A broad sergeant with a slate under one arm. Everything that comes in at the gate goes down on the
        slate, and she's looking at you with the chalk ready.]],
    gender = 'she', maxhp = 150,
    death = 'The sergeant\'s slate breaks under her.',
    greeting = '"Name? No, never mind," says the sergeant. "Ask what you want to know. The ROAD, the CAMP, '
        .. 'the SUPPLIES, or the CAPTAIN. If it\'s about breakfast, you\'ve missed it."',
    answers = {
        { 'CAMP', '"Stores and the smith by the gate, the yard to the east for training, the surgeon at the top '
            .. 'end. The CAPTAIN\'s tent is north of that. Don\'t feed the PRISONER."' },
        { 'SUPPLIES', 'The sergeant runs a finger down her slate.', clause = 'old_trade_road_supplies' },
        { 'ROAD', '"Ours, from here to the bridge. Not one orc has marched past this gate since it was hung." '
            .. 'She taps the slate. "Not one."' },
        { 'BRIDGE', '"Which? The one over the river\'s ours. The one over the gorge is the merchants\'. The army had '
            .. 'no hand in it." She finds the line on her slate, and reads it to you. "No hand in it."' },
        { 'CAPTAIN', '"North, all the way up. Knock on the tent pole. She doesn\'t like surprises."' },
        { 'PRISONER', '"In the stockade, west of the barracks. Caught him with a goat. He won\'t say why."' },
        { 'HORNS', '"Oh, we hear them. Every time." She frowns at the slate. "And every time I turn out the '
            .. 'guard, and nobody comes. What do they want, blowing horns at an empty road?"' },
        { 'HORN', '"Oh, we hear them. Every time." She frowns at the slate. "And every time I turn out the '
            .. 'guard, and nobody comes. What do they want, blowing horns at an empty road?"' },
    },
}

M.LOOKOUT = person {
    id = 'camp_lookout', name = 'royal lookout',
    desc = [[A young archer leaning on the rail, watching the road through a brass spyglass. The spyglass has
        never once been pointed west.]],
    gender = 'she', maxhp = 80, ac = 20, dr = 1,
    attacks = {
        { name = 'arrow', verb = 'fires an arrow into', miss_verb = 'fires an arrow at',
          pct = 100, accuracy = 75, min = 5, max = 18, energy = 500 },
    },
    death = 'The lookout drops her spyglass, and goes over the rail after it.',
    greeting = '"You can see the whole ROAD from up here," says the lookout. "Nothing gets by me."',
    answers = {
        { 'ROAD', '"From the bridge right up to the bend. A rabbit couldn\'t cross it without I\'d see."' },
        { 'WEST', '"West?" She doesn\'t turn round. "It\'s only rocks. What would come from there, goats?"' },
        { 'ROCKS', '"Nothing up there but goats."' },
        { 'GOATS', '"You do hear them some nights. Big ones, by the sound."' },
    },
}

M.WAGONER = person {
    id = 'camp_wagoner', name = 'army wagoner',
    desc = [[An old man in a waxed coat, greasing an axle with what looks like his own supper.]],
    maxhp = 80, ac = 15, dr = 1,
    attacks = {
        { name = 'whip', verb = 'lashes', miss_verb = 'cracks a whip at',
          pct = 100, accuracy = 65, min = 4, max = 14, energy = 750 },
    },
    death = 'The wagoner sits down against a wheel, and doesn\'t get up.',
    greeting = '"Flour, nails, bandages," says the wagoner. "Out from the city and back again. Ask me about the '
        .. 'ROAD some time. No, don\'t."',
    answers = {
        { 'ROAD', '"Dead BUSHES that weren\'t there last week. Reeds with elbows. I just whip up the mules."' },
        { 'BUSHES', '"Just outside the city. You ever see a bush scratch itself?"' },
    },
}

M.QUARTERMASTER = person {
    id = 'camp_quartermaster', name = 'army quartermaster',
    desc = [[A thin man with three pairs of spectacles, wearing one and hunting for another. Behind him the
        crates go up to the canvas.]],
    death = 'The quartermaster falls among his crates, and every list in the tent goes up in the air.',
    greeting = '"Everything here is counted," says the quartermaster. "LIST is what I can spare, and you BUY it '
        .. 'or you don\'t. No, I don\'t know when there\'ll be more."',
}

M.SMITH = person {
    id = 'camp_smith', name = 'army smith',
    desc = [[A woman with arms like a bridge's timbers, beating the dents out of a breastplate. There's a hole in
        it that she isn't going to be able to beat out.]],
    gender = 'she', maxhp = 150,
    attacks = {
        { name = 'hammer', verb = 'hammers', miss_verb = 'swings a hammer at',
          pct = 100, accuracy = 70, min = 10, max = 26, energy = 1000 },
    },
    death = 'The smith goes down like an anvil.',
    greeting = '"Mending first, making after," says the smith, and doesn\'t stop. "What\'s made is on the wall: '
        .. 'LIST it, and mind the hot end. There\'d be more if I\'d the IRON."',
    answers = {
        { 'IRON', '"It comes up from the city by wagon. When the wagon comes."' },
    },
}

M.RECRUIT = person {
    id = 'camp_recruit', name = 'recruit',
    desc = [[A recruit with a new helmet and an old pike, trying to keep both of them straight.]],
    exp = 35, maxhp = 46, hpregen = 4, ac = 15, dr = 1, magicres = 40, bsdefense = 0,
    attacks = {
        { name = 'pike', verb = 'stabs', miss_verb = 'stabs at',
          pct = 100, accuracy = 45, min = 2, max = 12, energy = 750 },
    },
    death = 'The recruit falls out of line.',
    names = { before = { 'nervous', 'sunburnt', 'eager' }, keep = true },
    greeting = '"Can\'t talk," whispers the recruit. "Drilling."',
}

M.OFF_DUTY = person {
    id = 'camp_off_duty', name = 'off-duty soldier',
    desc = [[A soldier with his boots off, playing dice against himself and losing.]],
    exp = 75, maxhp = 80, ac = 15, dr = 1,
    death = 'The off-duty soldier drops his dice. Two ones.',
    greeting = '"Sit down, if you can find a cot," says the soldier. "You want RUMOURS, this is the tent."',
    answers = {
        { 'RUMOURS', '"There\'s the MAGES, and there\'s the GOAT. Pick one."' },
        { 'MAGES', '"The army has a camp of warmages out here that nobody\'s meant to know about. Off a game '
            .. 'trail, this side of the city. You didn\'t hear it from me."' },
        { 'GOAT', '"We took a PRISONER by himself, up in the rocks, with a goat on a rope. What does an orc want '
            .. 'with a live goat? He was following it. Not the other way about."' },
        { 'PRISONER', '"Next tent west. Ask him yourself. He likes the company."' },
    },
}

M.DRILLMASTER = person {
    id = 'camp_master_at_arms', name = 'master-at-arms',
    desc = [[A grizzled woman with one eye and a wooden sword. The recruits are more afraid of the sword.]],
    gender = 'she', level = 15, exp = 700, maxhp = 220, ac = 45, dr = 4,
    attacks = {
        { name = 'practice', verb = 'cracks a wooden sword into', miss_verb = 'swings a wooden sword at',
          pct = 100, accuracy = 95, min = 8, max = 24, energy = 500 },
    },
    death = 'The master-at-arms drops to one knee, and salutes you with the wooden sword.',
    greeting = '"Feet," says the master-at-arms, without looking up. "It\'s always the feet. If yours have '
        .. 'carried you past your own trainer, TRAIN here."',
}

M.SURGEON = person {
    id = 'camp_surgeon', name = 'army surgeon',
    desc = [[A tired woman in a leather apron, with a needle held in her teeth and another behind her ear.]],
    gender = 'she', maxhp = 80, ac = 15, dr = 1,
    attacks = {
        { name = 'knife', verb = 'cuts', miss_verb = 'cuts at',
          pct = 100, accuracy = 70, min = 4, max = 16, energy = 750 },
    },
    death = 'The surgeon presses a hand to the wound, nods, and dies of it.',
    greeting = '"If you can stand, you can wait," says the surgeon round the needle. "If you can\'t, BUY HEALING. '
        .. 'I\'ve enough lying down."',
}

M.CHAPLAIN = person {
    id = 'camp_chaplain', name = 'army chaplain',
    desc = [[A round, bald man in a cassock with mail showing at the cuffs, trimming candles.]],
    maxhp = 100,
    attacks = {
        { name = 'mace', verb = 'smites', miss_verb = 'swings a mace at',
          pct = 100, accuracy = 70, min = 6, max = 18, energy = 750 },
    },
    death = 'The chaplain falls among his candles, and they gutter one after another.',
    greeting = '"One for each of them," says the chaplain, and lights another candle. There are a great many '
        .. 'candles. "Ask me their NAMES, and I\'ll tell you every one."',
    answers = {
        { 'NAMES', 'He tells you. It takes a while, and he doesn\'t look at a list.' },
    },
}

M.PRISONER = person {
    id = 'camp_prisoner', name = 'orc prisoner', alignment = 'neutral',
    desc = [[An old orc on a chain, with a grey beard plaited in three. He looks quite comfortable. There's goat
        hair all over his coat.]],
    exp = 35, maxhp = 60, ac = 5, dr = 1,
    attacks = {
        { name = 'fists', verb = 'punches', miss_verb = 'swings his chain at',
          pct = 100, accuracy = 45, min = 2, max = 10, energy = 1000 },
    },
    death = 'The orc prisoner laughs, once, at something behind you, and dies.',
    greeting = 'The orc looks you over. "Big GATE," he says. "Good gate. Soldiers look at gate all day." He '
        .. 'seems to find this funny.',
    answers = {
        { 'GATE', '"Gate. Hah. Goats don\'t use gate."' },
        { 'GOATS', '"Goat goes up. Goat goes round. Goat drinks from the river, in the reeds, where bridge is." '
            .. 'He shrugs, and the chain rattles. "Where goat goes, orc goes."' },
        { 'GOAT', '"Goat goes up. Goat goes round. Goat drinks from the river, in the reeds, where bridge is." '
            .. 'He shrugs, and the chain rattles. "Where goat goes, orc goes."' },
        { 'HORNS', '"Horn for the road? No. Horn for the goats."' },
        { 'HORN', '"Horn for the road? No. Horn for the goats."' },
    },
}

M.CAPTAIN = person {
    id = 'camp_captain', name = 'royal army captain',
    desc = [[A tall, scarred captain in good plate that has been badly used. She's standing over the map table
        with both fists on it, as if it might try to get away.]],
    gender = 'she', level = 15, exp = 1500, maxhp = 400, hpregen = 20, ac = 55, dr = 7, magicres = 90,
    bsdefense = 60,
    attacks = {
        { name = 'broadsword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 95, min = 12, max = 34, energy = 500 },
    },
    death = 'The captain falls across the map, and the little lead soldiers go everywhere.',
    greeting = '"Be quick," says the captain. "I\'ve a BRIDGE to hold and a CITY to hold it for, half the '
        .. 'men I asked for, and ORCS where there can\'t be any."',
    answers = {
        { 'BRIDGE', '"If they want Silvermere, they have to cross the river. There\'s one bridge. I hold it with a '
            .. 'squad, because a squad is what I have."' },
        { 'CITY', '"The sheriff has my word. If he\'s in trouble he sends a runner, and I send him soldiers. Every '
            .. 'one I\'ve got." She looks at the map. "He has to send, though. I can\'t see through a hill."' },
        { 'ORCS', 'The captain looks up from the map.', clause = 'old_trade_road_captain_orcs' },
        { 'BANNER', '"The black horse. Whoever carries it is why they fight together. TURN IN BANNER here and I\'ll '
            .. 'see that the whole army knows your name."' },
        -- Old Forde's quest: forde_quest.lua
        { 'SERVICE', 'The captain straightens up from the map.', clause = 'old_trade_road_captain_service' },
        { 'RUNNER', '"From the sheriff\'s office to this tent. An hour, for a good one."' },
        { 'HORNS', '"My sergeant hears them. She turns out the guard, and nobody comes by. I don\'t like it '
            .. 'either."' },
        { 'HORN', '"My sergeant hears them. She turns out the guard, and nobody comes by. I don\'t like it '
            .. 'either."' },
    },
}

return M
