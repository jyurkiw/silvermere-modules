-- What the valley's monsters and people have in common.
--
--   common.beast{ ... }    something to fight: evil, of the zone's own type, made by the rooms by its genindex
--   common.person{ ... }   somebody to talk to: lawful good, made only by the room they live in
--   common.spell(...)      a damage spell only a monster casts
--   common.BAND            the genindex of each family, for the rooms' spawning
--
-- A kill pays `exp`: `level` is only what the game multiplies it by, so it's 1 for all of them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

local M = { PACK = 'red_valley' }

-- The first number of each sub-zone's. The elites are its last, 8 and 9: a room that shouldn't have one stops at 7.
M.BAND = { DIGGINGS = 1000, REDFORD = 1010, ORCHARDS = 1020, PITS = 1030, GARDENS = 1040, HOUSE = 1050, BARROWS = 1060 }

function M.beast(t)
    local m = {
        pack = M.PACK, level = 1, energy = 1000, alignment = 'evil', gender = 'it', bsdefense = 10,
        montype = 'Group13', genindex = 0, followpct = 40, charmlvl = 12, charmres = 65,
    }
    for k, v in pairs(t) do m[k] = v end
    m.hpregen = m.hpregen or m.maxhp // 10
    return monsters.build_monster(m)
end

-- A boss: it stays in its room, and comes back an hour or more after it's killed (the room's den counts that).
function M.boss(t)
    t.montype, t.followpct, t.charmlvl, t.bsdefense = 'Lair', 0, 999, t.bsdefense or 40
    return M.beast(t)
end

function M.person(t)
    local m = {
        pack = M.PACK, gender = 'he', alignment = 'lawful good', level = 10, exp = 40, maxhp = 120, hpregen = 10,
        energy = 1000, ac = 20, dr = 1, magicres = 60, bsdefense = 30, montype = 'NPC', genindex = 0, followpct = 0,
        charmlvl = 999, arrive = t.names and '%s walks in from %s.' or 'From %s, %s walks in.',
        attacks = { { name = 'fist', verb = 'hits', miss_verb = 'swings at', pct = 100, accuracy = 65, min = 4,
            max = 14, energy = 500 } },
    }
    for k, v in pairs(t) do m[k] = v end
    return monsters.build_monster(m)
end

-- A spell like magic missile (stock 1) in the Monster school, which no player can learn. A monster casts it at
-- level 0, so its damage is what's written here. `you` and `other` are what the player and the room see.
function M.spell(id, name, short, element, min, max, you, other)
    sm.define.message { id = id .. '_cast', texts = { 'You cast %s at %s for %d damage!', you, other } }
    sm.define.spell {
        id = id, like = 1, name = name, short = short, magic = 'Mon-0', element = element,
        msgnum = sm.id.message(id .. '_cast'), minval = min, maxval = max, mana = 0,
        abilities = { { name = 'DamageNoArmour', value = 0 } },
    }
    return sm.id.spell(id)
end

return M
