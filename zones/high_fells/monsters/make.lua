-- How the Fells' monsters and people are made (design/monsters.md): the numbers of a tier, so a kind gives only what's its own.
--
--   make.kind{ id = 'gorge_troll', index = 5000, tier = 33, name = ..., desc = ..., blows = { { 'clubs', 'swings a rock at', 100, 2 } } }
--   make.person{ id = 'odd', name = 'Odd', desc = ..., greeting = ..., answers = { ... } }
--   make.bolt(...)         a spell of theirs, which hurts one player
--
-- genindex 5000-5999 is the zone's, a hundred to a sub-zone: 5000 the gorge, 5100 the heather, 5200 the steadings, 5300 the circles, 5400
-- the cliffs, 5500 the hold, 5600 the mines, 5700 the king's hall. An elite is the 9 at the end of its first ten.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- Of a common one, by the level it's for: exp a kill, hp, ac, magic resistance, dr, accuracy, damage a round, and the most gold it
-- carries (design/realm/numbers.md)
M.TIERS = {
    [33] = { exp = 4600, hp = 430, ac = 60, mr = 71, dr = 5, acc = 115, dmg = 82, gold = 28 },
    [35] = { exp = 5200, hp = 465, ac = 61, mr = 72, dr = 6, acc = 118, dmg = 90, gold = 33 },
    [37] = { exp = 5800, hp = 500, ac = 62, mr = 74, dr = 6, acc = 122, dmg = 98, gold = 40 },
    [39] = { exp = 6400, hp = 540, ac = 63, mr = 76, dr = 6, acc = 126, dmg = 107, gold = 48 },
    [41] = { exp = 7200, hp = 600, ac = 65, mr = 78, dr = 7, acc = 131, dmg = 118, gold = 60 },
}
-- what an elite, a sub-zone's boss and the zone's own are of it, and the hours until a boss is back
local RANK = {
    elite = { exp = 2, hp = 1.6, dmg = 1.25, gold = 3 },
    boss = { exp = 15, hp = 5.5, dmg = 1.7, gold = 20, hours = 1, regen = 60 },
    lord = { exp = 55, hp = 12, dmg = 2.4, gold = 80, hours = 3, regen = 120 },
}

local function round(n) return math.floor(n + 0.5) end

-- `blows`: { verb, how it misses, percent, blows a round, share of the damage }, the last two 2 and 1 when left out
local function attacks(blows, dmg, acc)
    local out = {}
    for i, b in ipairs(blows) do
        local n = b[4] or 2
        local mean = dmg / n * (b[5] or 1)
        out[i] = { name = 'blow' .. i, verb = b[1], miss_verb = b[2], pct = b[3], accuracy = acc,
            min = round(mean * 0.55), max = round(mean * 1.45), energy = 1000 // n, hitspell = b.spell }
    end
    return out
end

--- Something to fight. `rank` is 'elite', 'boss' or 'lord'; `tune` = { hp = 1.1, ... } changes its tier's numbers, for a kind that's
--- frail or quick; `drops` = { { item id, percent }, ... }; `script` for one that only a script makes.
function M.kind(t)
    local tier = M.TIERS[t.tier] or error('no tier ' .. tostring(t.tier))
    local rank, tune = RANK[t.rank] or { exp = 1, hp = 1, dmg = 1, gold = 1 }, t.tune or {}
    local function of(k) return tier[k] * (rank[k] or 1) * (tune[k] or 1) end
    local drops = {}
    for i, d in ipairs(t.drops or {}) do drops[i] = { item = sm.id.item(d[1]), pct = d[2] } end
    return monsters.build_monster{
        pack = 'high_fells', id = t.id, name = t.name, desc = t.desc,
        gender = t.gender or 'he', alignment = 'chaotic evil',
        level = 10, exp = round(of('exp') / 10), maxhp = round(of('hp')), hpregen = rank.regen or 15, energy = 1000,
        ac = round(of('ac')), dr = round(of('dr')), magicres = round(of('mr')), bsdefense = t.rank and 60 or 35,
        -- a boss is of the type that never wanders, so it stays in the room its tricks belong to (story/bosses.lua)
        montype = (t.script or rank.hours) and 'Lair' or 'Group13', genindex = t.index or 0,
        followpct = rank.hours and 0 or t.follow or 40,
        charmlvl = t.rank and 999 or 45, charmres = 95, undead = t.undead, regenhrs = rank.hours,
        attacks = attacks(t.blows, of('dmg'), round(of('acc'))), spells = t.spells,
        cash = t.poor and {} or { gold = round(of('gold')), silver = 30 },
        items = drops, tags = t.tags, abilities = t.abilities,
        arrive = t.arrive or (t.names and '%s comes in from %s.' or 'From %s, %s comes in.'), death = t.death,
        names = t.names and { before = t.names, keep = true } or nil,
        greeting = t.greeting, answers = t.answers,
    }
end

--- Somebody who lives here, and leaves alone whoever leaves them alone.
function M.person(t)
    local p = {
        pack = 'high_fells', gender = 'he', alignment = 'lawful good',
        level = 20, exp = 50, maxhp = 300, hpregen = 15, energy = 1000, ac = 40, dr = 3, magicres = 75, bsdefense = 30,
        montype = 'NPC', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
        attacks = { { name = 'fist', verb = 'hits', miss_verb = 'swings at', pct = 100, accuracy = 95, min = 12, max = 34, energy = 500 } },
        arrive = t.names and '%s comes in from %s.' or 'From %s, %s comes in.',
    }
    for k, v in pairs(t) do p[k] = v end
    if t.names then p.names = { before = t.names, keep = true } end
    return monsters.build_monster(p)
end

--- A spell of theirs that hurts one player, in the Monster school. `you` and `room` are what's seen: '%s ... you ... %d', '%s ... %s ... %s'.
function M.bolt(id, name, short, element, min, max, you, room)
    sm.define.message{ id = id .. '_cast', texts = { 'You cast %s at %s for %d damage!', you, room } }
    sm.define.spell{ id = id, like = 1, name = name, short = short, magic = 'Mon-0', element = element,
        msgnum = sm.id.message(id .. '_cast'), minval = min, maxval = max, mana = 0,
        abilities = { { name = 'DamageNoArmour', value = 0 } } }
    return sm.id.spell(id)
end

return M
