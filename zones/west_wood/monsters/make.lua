-- How the wood's monsters are made (design/monsters.md). `pays` is the experience a kill gives. Those that rooms make
-- by themselves are Group13 with a genindex of the zone's own; without a genindex, only a den or a script makes them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = {}

local function made(t, defaults)
    for k, v in pairs(defaults) do if t[k] == nil then t[k] = v end end
    if t.pays then t.exp, t.pays = t.pays // t.level, nil end
    return monsters.build_monster(t)
end

--- Something of the wood's that will fight.
function M.kind(t)
    local wild = t.genindex ~= nil
    return made(t, {
        pack = 'west_wood', level = 10, energy = 1000, alignment = 'neutral evil', gender = 'it', bsdefense = 10,
        montype = wild and 'Group13' or 'Lair', genindex = 0, followpct = 40, hpregen = t.maxhp // 14,
        charmlvl = 20, charmres = 80, arrive = t.names and '%s comes in from %s.' or 'From %s, %s comes in.',
    })
end

--- A boss: nobody charms it, it goes nowhere, and it's `hours` before there's another.
function M.boss(t)
    t.regenhrs, t.hours = t.hours or 1, nil
    return made(t, {
        pack = 'west_wood', level = 20, energy = 1000, alignment = 'neutral evil', gender = 'it', bsdefense = 60,
        montype = 'Lair', genindex = 0, followpct = 0, hpregen = t.maxhp // 40, maxalive = 1,
        charmlvl = 999, charmres = 100, arrive = 'From %s, %s comes in.',
    })
end

--- One of the wood's people, who leave everybody alone who leaves them alone.
function M.person(t)
    return made(t, {
        pack = 'west_wood', gender = 'he', alignment = 'lawful good', level = 10, exp = 200, maxhp = 160, hpregen = 10,
        energy = 1000, ac = 30, dr = 3, magicres = 60, bsdefense = 30, montype = 'NPC', genindex = 0, followpct = 0,
        charmlvl = 999, charmres = 100,
        attacks = { { name = 'knife', verb = 'cuts', miss_verb = 'swings a knife at', pct = 100, accuracy = 75,
            min = 6, max = 20, energy = 500 } },
        arrive = t.names and '%s walks in from %s.' or 'From %s, %s walks in.',
    })
end

--- One blow, `n` of them a round.
function M.blow(name, verb, miss, accuracy, min, max, n, more)
    local a = { name = name, verb = verb, miss_verb = miss, pct = 100, accuracy = accuracy, min = min, max = max,
        energy = 1000 // (n or 2) }
    for k, v in pairs(more or {}) do a[k] = v end
    return a
end

return M
