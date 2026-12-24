-- How the mere's monsters and people are made (design/monsters.md): the numbers of a tier, so a kind gives only what's its own.
--
--   make.kind{ id = 'ditch_eel', index = 3000, tier = 20, name = ..., desc = ..., blows = { { 'bites', 'snaps at', 100, 2 } } }
--   make.person{ id = 'nan_ferrier', name = 'Nan Ferrier', desc = ..., greeting = ..., answers = { ... } }

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

-- Of a common one, by the level it's for: experience a kill, hit points, ac, magic resistance, dr, accuracy, damage a round, and the most
-- gold it carries (design/realm/numbers.md)
M.TIERS = {
    [20] = { exp = 1250, hp = 215, ac = 45, mr = 55, dr = 3, acc = 92, dmg = 44, gold = 8 },
    [22] = { exp = 2000, hp = 245, ac = 48, mr = 58, dr = 3, acc = 98, dmg = 49, gold = 10 },
    [24] = { exp = 2700, hp = 285, ac = 51, mr = 61, dr = 4, acc = 102, dmg = 56, gold = 14 },
    [26] = { exp = 3100, hp = 320, ac = 54, mr = 64, dr = 4, acc = 105, dmg = 62, gold = 18 },
    [28] = { exp = 3700, hp = 345, ac = 57, mr = 67, dr = 5, acc = 109, dmg = 63, gold = 22 },
}
-- what an elite, a sub-zone's boss and the zone's are of it, and the hours until a boss is back
local RANK = {
    elite = { exp = 2, hp = 1.6, dmg = 1.25, gold = 3 },
    boss = { exp = 15, hp = 5, dmg = 1.6, gold = 15, hours = 1, regen = 35 },
    lord = { exp = 50, hp = 13, dmg = 2.1, gold = 40, hours = 3, regen = 60 },
}

local function round(n) return math.floor(n + 0.5) end

-- `blows`: { verb, how it misses, percent, blows a round, share of the damage, spell = n }, the third to fifth 100, one (two for a
-- ranked one) and 1 when left out. A common one's round is one blow: a warrior's armour takes the same off each, and shrugs off three small ones
local function attacks(blows, dmg, acc, each)
    local out = {}
    for i, b in ipairs(blows) do
        local n = b[4] or each
        local mean = dmg / n * (b[5] or 1)
        out[i] = { name = 'blow' .. i, verb = b[1], miss_verb = b[2], pct = b[3] or 100, accuracy = acc,
            min = round(mean * 0.55), max = round(mean * 1.45), energy = 1000 // n, hitspell = b.spell }
    end
    return out
end

--- Something that fights. With an `index` (its genindex) rooms make it; without, only a den or a script does. `rank` is 'elite', 'boss' or
--- 'lord'; `tune` = { hp = 1.1, ... } changes its tier's numbers, for a kind that's frail or quick; `drops` = { { item, percent }, ... }.
function M.kind(t)
    local tier = M.TIERS[t.tier] or error('no tier ' .. tostring(t.tier))
    local rank, tune = RANK[t.rank] or { exp = 1, hp = 1, dmg = 1, gold = 1 }, t.tune or {}
    local function of(k) return tier[k] * (rank[k] or 1) * (tune[k] or 1) end
    local drops = {}
    for i, d in ipairs(t.drops or {}) do drops[i] = { item = d[1] or error(t.id .. ': no such drop, ' .. i), pct = d[2] } end
    return monsters.build_monster{
        pack = 'sallow_mere', id = t.id, name = t.name, desc = t.desc,
        gender = t.gender or 'it', alignment = t.alignment or 'neutral evil',
        level = 10, exp = round(of('exp') / 10), maxhp = round(of('hp')), hpregen = rank.regen or 14, energy = 1000,
        ac = round(of('ac')), dr = round(of('dr')), magicres = round(of('mr')), bsdefense = rank.hours and 60 or 25,
        montype = t.index and 'Group13' or 'Lair', genindex = t.index or 0,
        followpct = rank.hours and 0 or t.follow or 35, maxalive = rank.hours and 1 or nil,
        charmlvl = t.rank and 999 or 34, charmres = 85, undead = t.undead, regenhrs = rank.hours,
        attacks = attacks(t.blows, of('dmg'), round(of('acc')), t.rank and 2 or 1), spells = t.spells,
        cash = t.poor and {} or { gold = round(of('gold')), silver = 20 }, items = drops,
        arrive = t.arrive or (t.names and '%s comes in from %s.' or 'From %s, %s comes in.'), death = t.death,
        names = t.names and { before = t.names, keep = true } or nil,
        greeting = t.greeting, answers = t.answers,
    }
end

--- Somebody who lives here, and leaves alone whoever leaves them alone.
function M.person(t)
    local p = {
        pack = 'sallow_mere', gender = 'he', alignment = 'lawful good',
        level = 15, exp = 60, maxhp = 200, hpregen = 10, energy = 1000, ac = 35, dr = 3, magicres = 65, bsdefense = 30,
        montype = 'NPC', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
        attacks = { { name = 'knife', verb = 'cuts', miss_verb = 'swings a knife at', pct = 100, accuracy = 85, min = 8, max = 24, energy = 500 } },
        arrive = 'From %s, %s comes in.',
    }
    for k, v in pairs(t) do p[k] = v end
    return monsters.build_monster(p)
end

return M
