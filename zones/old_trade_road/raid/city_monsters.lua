-- Who stands up for Silvermere in a raid (design/raid.md, section 4). They take the places of the city's own
-- guards, its sheriff and its mayor until it's over. None of them heals by itself, and players can cast
-- healing and strengthening spells on them all (friendly_spells). city.lua puts them out.
--
-- Returns { CITY_GUARD, WATCHMAN, SHERIFF, MAYOR, GUARDSMAN }.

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
