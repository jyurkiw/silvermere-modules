-- Default Meditation (design/default_meditation.md): Adds enhanced MP regenhrs
-- to the rest command.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local class_mageries = {
    ["Mage"] = 3,
    ["Priest"] = 3,
    ["Druid"] = 3,
    ["Warlock"] = 2,
    ["Cleric"] = 2,
    ["Bard"] = 2,
    ["Missionary"] = 2,
    ["Gypsy"] = 2,
    ["War Mage"] = 1,
    ["Paladin"] = 1,
    ["Ranger"] = 1,
}

local class_casting_stats = {
    ["Mage"] = "int",
    ["Warlock"] = "int",
    ["Gypsy"] = "int",
    ["War Mage"] = "int",
    ["Priest"] = "wil",
    ["Cleric"] = "wil",
    ["Missionary"] = "wil",
    ["Paladin"] = "wil",
    ["Bard"] = "cha",
}

local function casting_stat(p)
    local which = class_casting_stats[p.class_name]
    if which == 'int' then return p.int end
    if which == 'wil' then return p.wil end
    if which == 'cha' then return p.cha end
    return (p.wil + p.int) // 2         -- Druid and anything unlisted
end

sm.on('rested', function(p)
    sm.debug_write(p.class_name)
    if p.maxmana <= 0 or p.mana >= p.maxmana then return end
    local lvl = class_mageries[p.class_name]
    if not lvl then return end          -- not a caster
    local n = casting_stat(p) * (p.level + 20) * (lvl + 2) // 1650
    if n <= 0 then return end
    p:add_mana(n)                       -- clamps at maxmana
end)