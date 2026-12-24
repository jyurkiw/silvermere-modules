-- How the march's monsters and people are made (design/monsters.md): the numbers of a tier, so a kind gives only what's its own.
--
--   make.kind{ id = 'nameless_pike', index = 6010, tier = 42, name = ..., desc = ..., blows = { { 'stabs', 'thrusts a pike at', 100, 2 } } }
--   make.person{ id = 'orla', name = 'Sergeant Orla Finch', desc = ..., greeting = ..., answers = {...} }

local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters
local kit = sm.require('packs.winter_march.kit')

local M = {}

-- Of a common one, by the level it's for: exp a kill, hp, ac, magic resistance, dr, accuracy, damage a round, and the most gold it carries
-- (design/realm/numbers.md)
M.TIERS = {
    [38] = { exp = 5000, hp = 430, ac = 58, mr = 70, dr = 5, acc = 114, dmg = 84, gold = 22 },
    [40] = { exp = 5600, hp = 470, ac = 60, mr = 72, dr = 5, acc = 118, dmg = 92, gold = 28 },
    [42] = { exp = 6300, hp = 520, ac = 61, mr = 74, dr = 6, acc = 123, dmg = 100, gold = 36 },
    [44] = { exp = 7200, hp = 575, ac = 63, mr = 76, dr = 6, acc = 128, dmg = 110, gold = 44 },
    [46] = { exp = 8100, hp = 630, ac = 65, mr = 78, dr = 7, acc = 133, dmg = 121, gold = 54 },
    [48] = { exp = 9200, hp = 690, ac = 67, mr = 80, dr = 7, acc = 138, dmg = 133, gold = 64 },
    [50] = { exp = 10300, hp = 750, ac = 69, mr = 82, dr = 8, acc = 142, dmg = 146, gold = 76 },
}
-- what an elite, a sub-zone's boss and the zone's are of it, and the hours until a boss is back
local RANK = {
    elite = { exp = 2, hp = 1.6, dmg = 1.25, gold = 3 },
    boss = { exp = 16, hp = 5.5, dmg = 1.7, gold = 20, hours = 1, regen = 60 },
    lord = { exp = 60, hp = 13, dmg = 2.1, gold = 60, hours = 3, regen = 120 },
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

--- A monster that rooms make, or a script. `rank` is 'elite', 'boss' or 'lord'; `tune` = { hp = 1.1, ... } changes its tier's numbers, for a
--- kind that's frail or quick; `drops` = { { item id, percent }, ... }. One with `script` is only made by a script.
function M.kind(t)
    local tier = M.TIERS[t.tier] or error('no tier ' .. tostring(t.tier))
    local rank, tune = RANK[t.rank] or { exp = 1, hp = 1, dmg = 1, gold = 1 }, t.tune or {}
    local function of(k) return tier[k] * (rank[k] or 1) * (tune[k] or 1) end
    local drops = {}
    for i, d in ipairs(t.drops or {}) do drops[i] = { item = sm.id.item(d[1]), pct = d[2] } end
    return monsters.build_monster{
        pack = 'winter_march', id = t.id, name = t.name, desc = t.desc,
        gender = t.gender or 'he', alignment = t.alignment or 'chaotic evil',
        level = 10, exp = round(of('exp') / 10), maxhp = round(of('hp')), hpregen = rank.regen or 15, energy = 1000,
        ac = round(of('ac')), dr = round(of('dr')), magicres = round(of('mr')), bsdefense = t.rank and 70 or 40,
        -- a boss is of the type that never wanders, so it stays in the room its tricks belong to (bosses/)
        montype = (t.script or rank.hours) and 'Lair' or 'Group13', genindex = t.index or 0,
        followpct = rank.hours and 0 or t.follow or 40,
        charmlvl = 999, charmres = 95, undead = t.undead, regenhrs = rank.hours and (t.hours or rank.hours) or nil,
        attacks = attacks(t.blows, of('dmg'), round(of('acc'))), spells = t.spells,
        cash = t.poor and {} or { gold = round(of('gold')), silver = 20 },
        items = drops, tags = t.tags,
        arrive = t.arrive or (t.names and '%s comes in from %s.' or 'From %s, %s comes in.'), death = t.death,
        names = t.names and { before = t.names, keep = true } or nil,
        greeting = t.greeting, answers = t.answers,
    }
end

--- Somebody who leaves alone whoever leaves them alone.
function M.person(t)
    local p = {
        pack = 'winter_march', gender = 'he', alignment = 'lawful good',
        level = 30, exp = 60, maxhp = 700, hpregen = 30, energy = 1000, ac = 55, dr = 5, magicres = 75, bsdefense = 60,
        montype = 'NPC', genindex = 0, followpct = 0, charmlvl = 999, charmres = 100,
        attacks = { { name = 'fist', verb = 'hits', miss_verb = 'swings at', pct = 100, accuracy = 110, min = 20, max = 55, energy = 500 } },
        arrive = 'From %s, %s comes in.',
    }
    for k, v in pairs(t) do p[k] = v end
    local n = monsters.build_monster(p)
    kit.friends[n] = true
    return n
end

-- A spell of theirs that hurts one player, in the Monster school. `you` and `room` are what's seen.
function M.bolt(id, name, short, element, min, max, you, room)
    sm.define.message{ id = id .. '_cast', texts = { 'You cast %s at %s for %d damage!', you, room } }
    sm.define.spell{ id = id, like = 1, name = name, short = short, magic = 'Mon-0', element = element,
        msgnum = sm.id.message(id .. '_cast'), minval = min, maxval = max, mana = 0,
        abilities = { { name = 'DamageNoArmour', value = 0 } } }
    return sm.id.spell(id)
end

-- Something that takes hold of somebody: nobody walks or strikes till it lets go.
function M.hold(id, name, short, rounds, start, stop)
    sm.define.message{ id = id .. '_lines', texts = { stop, '', start } }
    sm.define.message{ id = id .. '_quiet', texts = { '', '', '' } }
    sm.define.spell{ id = id, like = 395, name = name, short = short, magic = 'Mon-0', element = 'cold',
        msgnum = sm.id.message(id .. '_quiet'), minval = 1, maxval = 1, duration = rounds, mana = 0,
        abilities = { { name = 'HoldPerson', value = 0 }, { name = 'DescMsg', value = sm.id.message(id .. '_lines') } } }
    return sm.id.spell(id)
end

return M
