-- Who stands up for Silvermere in a raid (design/raid.md, section 4). They take the places of the city's own
-- guards, its sheriff and its mayor until it's over. None of them heals by itself, and players can cast
-- healing and strengthening spells on them all (friendly_spells). city.lua puts them out.
--
-- Returns { CITY_GUARD, WATCHMAN, SHERIFF, MAYOR, GUARDSMAN, RUNNER, BODYGUARD, SOLDIER, VETERAN, OFFICER, REQUEST,
-- defender }: REQUEST is the letter the runner carries, and drops when he's killed (message.lua). defender makes
-- another like them, for the supply wagon.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- What they have in common. Lair: only the event walks them.
local function defender(t)
    t.pack = 'old_trade_road'
    t.level, t.energy, t.montype, t.genindex = 1, 1000, 'Lair', 0
    t.alignment, t.followpct, t.charmlvl, t.charmres = 'lawful good', 0, 999, 100
    t.hpregen, t.bsdefense, t.friendly_spells = t.hpregen or 0, 0, true
    return monsters.build_monster(t)
end
M.defender = defender

M.CITY_GUARD = defender {
    id = 'raid_city_guard', name = 'city guard',
    desc = [[A guard of the city in a dented breastplate, short of sleep and shorter of temper. There were more
        of them this morning.]],
    gender = 'he', exp = 75, maxhp = 100, ac = 35, dr = 3, magicres = 50,
    attacks = {
        { name = 'sword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 75, min = 5, max = 18, energy = 500 },
    },
    arrive = '%s runs in from %s.',
    death = 'The city guard falls at his post.',
    names = { before = { 'grim', 'tired', 'bloodied' }, keep = true },
}

M.WATCHMAN = defender {
    id = 'raid_watchman', name = 'watchman',
    desc = [[One of the sheriff's watch, with a pike, a lantern and a leather coat. This isn't what he signed
        on for.]],
    gender = 'he', exp = 35, maxhp = 46, ac = 15, dr = 1, magicres = 40,
    attacks = {
        { name = 'pike', verb = 'stabs', miss_verb = 'stabs at',
          pct = 80, accuracy = 50, min = 2, max = 12, energy = 750 },
        { name = 'swing', verb = 'swings a pike into', miss_verb = 'swings a pike at',
          pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000 },
    },
    arrive = '%s runs in from %s.',
    death = 'The watchman drops his lantern, and it goes out.',
    names = { before = { 'young', 'stout', 'pale' }, keep = true },
}

local settings = sm.settings()
local SHERIFF_HP = type(settings) == 'table' and settings.raid_sheriff_hp or 500
if math.type(SHERIFF_HP) ~= 'integer' or SHERIFF_HP < 1 or SHERIFF_HP > 30000 then
    error('old_trade_road: settings.raid_sheriff_hp is a whole number, 1 to 30000', 0)
end

M.SHERIFF = defender {
    id = 'raid_sheriff', name = 'Sheriff Lionheart',
    desc = [[The sheriff has sent everyone he can spare to the bridge, and has come to the bank to stand in
        front of the mayor himself. He's bleeding from somewhere, and hasn't noticed.]],
    gender = 'he', exp = 500, maxhp = SHERIFF_HP, ac = 50, dr = 5, magicres = 80,
    attacks = {
        { name = 'sword', verb = 'strikes', miss_verb = 'strikes at',
          pct = 100, accuracy = 95, min = 10, max = 30, energy = 333 },
    },
    arrive = '%s strides in from %s.',
    death = 'Sheriff Lionheart goes down on one knee, and then on both, and is still.',
}

M.MAYOR = defender {
    id = 'raid_mayor', name = 'Mayor Godfrey',
    desc = [[The mayor has a poker in one hand and the town seal in the other. He's frightened, and he's still
        here.]],
    gender = 'he', exp = 100, maxhp = 250, ac = 35, dr = 1, magicres = 80,
    attacks = {
        { name = 'poker', verb = 'clouts', miss_verb = 'swings a poker at',
          pct = 100, accuracy = 75, min = 6, max = 20, energy = 500 },
    },
    arrive = '%s hurries in from %s.',
    death = 'Mayor Godfrey falls across the counter of his own bank.',
}

-- One of the royal army's, sent from the camp when the message gets there (soldiers.lua).
M.SOLDIER = defender {
    id = 'raid_soldier', name = 'royal army soldier',
    desc = [[A soldier of the royal army who was asleep half an hour ago. The buckles are wrong and the sword is
        right.]],
    gender = 'he', exp = 35, maxhp = 46, ac = 15, dr = 1, magicres = 40,
    attacks = {
        { name = 'slash', verb = 'slashes at', miss_verb = 'slashes at',
          pct = 80, accuracy = 50, min = 2, max = 12, energy = 750 },
        { name = 'cleave', verb = 'cleaves', miss_verb = 'swings a longsword at',
          pct = 20, accuracy = 40, min = 3, max = 18, energy = 1000 },
    },
    arrive = '%s marches in from %s.',
    death = 'The royal army soldier falls, his longsword clattering to the ground.',
    names = { before = { 'young', 'grizzled', 'weary' }, keep = true },
}

-- The army that takes the city back (counter_attack.lua): each as strong as a city guard, and an officer to a
-- group.
M.VETERAN = defender {
    id = 'raid_veteran', name = 'royal army veteran',
    desc = [[A veteran of the royal army in good mail, shield up, walking in step with seven others.]],
    gender = 'he', exp = 75, maxhp = 100, ac = 35, dr = 3, magicres = 50,
    attacks = {
        { name = 'sword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 75, min = 5, max = 18, energy = 500 },
    },
    arrive = '%s marches in from %s.',
    death = 'The veteran falls, and the one behind him steps over him.',
    names = { before = { 'scarred', 'steady', 'grey' }, keep = true },
}

M.OFFICER = defender {
    id = 'raid_officer', name = 'royal army officer',
    desc = [[An officer of the royal army with her visor up and her sword out, calling the step.]],
    gender = 'she', exp = 150, maxhp = 180, ac = 45, dr = 4, magicres = 60,
    attacks = {
        { name = 'sword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 100, accuracy = 85, min = 8, max = 24, energy = 500 },
    },
    arrive = '%s marches in from %s.',
    death = 'The officer falls. Nobody breaks step.',
    names = { before = { 'tall', 'hoarse', 'stern' }, keep = true },
}

sm.define.item {
    id = 'request_for_aid', like = 486,  -- a plain thing to carry, as a hide is
    name = 'request for aid',
    desc = {
        'A folded letter under the seal of Silvermere, addressed to the captain of the',
        'royal army\'s camp. The seal is cracked, and through the gap you can read the',
        'last line: "Send everyone."',
    },
    weight = 1, cost = 0,
}
M.REQUEST = sm.id.item('request_for_aid')

M.RUNNER = defender {
    id = 'raid_runner', name = 'runner',
    desc = [[A thin young man in the sheriff's colours, breathing hard. He has one hand pressed flat against his
        coat, where the letter is.]],
    gender = 'he', exp = 10, maxhp = 30, ac = 10, dr = 0, magicres = 30,
    attacks = {
        { name = 'fist', verb = 'punches', miss_verb = 'flails at',
          pct = 100, accuracy = 30, min = 1, max = 4, energy = 1000 },
    },
    items = { { item = M.REQUEST, pct = 100 } },
    -- with no name list the game gives the direction first, then the name
    arrive = 'From %s, %s comes in at a run.',
    death = 'The runner falls with his hand still on his coat, and a letter slides out from under it.',
}

M.BODYGUARD = defender {
    id = 'raid_bodyguard', name = 'bodyguard',
    desc = [[One of the two the sheriff could spare to go with the runner. She doesn't look as if she expects to
        come back.]],
    gender = 'she', exp = 20, maxhp = 20, ac = 15, dr = 1, magicres = 40,
    attacks = {
        { name = 'sword', verb = 'cuts', miss_verb = 'cuts at',
          pct = 100, accuracy = 50, min = 2, max = 10, energy = 1000 },
    },
    arrive = 'From %s, %s comes in at a run.',
    death = 'The bodyguard falls. "Run," she says.',
}

-- One of the city's real guards, for the hunt when the raid is broken: as strong as they ever are.
M.GUARDSMAN = defender {
    id = 'raid_guardsman', name = 'guardsman',
    desc = [[A guardsman of Silvermere in clean mail, back at last, and very angry.]],
    gender = 'he', exp = 75, maxhp = 200, hpregen = 10, ac = 50, dr = 4, magicres = 65,
    attacks = {
        { name = 'broadsword', verb = 'slashes', miss_verb = 'slashes at',
          pct = 80, accuracy = 70, min = 8, max = 30, energy = 1000 },
        { name = 'cleave', verb = 'cleaves', miss_verb = 'swings a broadsword at',
          pct = 20, accuracy = 85, min = 32, max = 120, energy = 1000 },
    },
    arrive = '%s marches in from %s.',
    death = 'The guardsman falls.',
    names = { before = { 'fierce', 'angry', 'stern' }, keep = true },
}

return M
