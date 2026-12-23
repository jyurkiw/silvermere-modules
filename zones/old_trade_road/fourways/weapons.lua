-- What Aldous Pell sells that cuts, breaks and shoots (design/trade_town.md, section 3, "What it sells"): each a
-- plain stock weapon a grade better. Damage, accuracy and speed are given here; class limits, strength, weight and
-- the plain weapon's other abilities come with `like`. A silvered weapon is tagged 'silvered', and does
-- 2 more damage to the undead.
--
-- Returns { LIGHT, HEAVY, BOWS }, the item numbers for each floor, the stock ones sold again among them.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = { LIGHT = {}, HEAVY = {}, BOWS = {} }

-- price in gold before markup; quality over the plain weapon's; the lowest level
local GRADES = {
    fine = { cost = 250, acc = 0, quality = 1, say = { 'It has been made with more care than most, and it sits',
        'well in the hand.' } },
    silvered = { cost = 350, acc = 2, quality = 1, level = 10, say = { 'A thread of bright silver has been run into it,',
        'and somebody keeps it polished.' } },
    glowing = { cost = 400, acc = 3, quality = 2, level = 10, magical = true, say = {
        'Small runes have been cut into it. They give off a', 'soft, steady light.' } },
    silvery = { cost = 600, acc = 5, quality = 2, level = 12, magical = true, say = {
        'The whole of it shines like a new coin. It is lighter', 'than it has any right to be.' } },
}
local ORDER = { 'fine', 'silvered', 'glowing', 'silvery' }

-- How much each grade adds to the least and the most damage, by the weapon's size; silvery is also this much faster.
local SMALL = { fine = { 0, 1 }, silvered = { 0, 1 }, glowing = { 1, 2 }, silvery = { 2, 3 } }
local MIDDLE = { fine = { 0, 1 }, silvered = { 0, 1 }, glowing = { 1, 3 }, silvery = { 2, 4 } }
local LARGE = { fine = { 0, 1 }, silvered = { 0, 1 }, glowing = { 1, 4 } }
local QUICKER = 50

-- The plain weapon: stock number, damage, speed, backstab and quality. A grade it has a stock item for is that
-- item's number; a grade it has neither is not made.
local MELEE = {
    { floor = 'LIGHT', name = 'rapier', like = 633, min = 3, max = 12, speed = 1350, bs = -10, quality = 1,
        step = MIDDLE, look = 'A long, thin blade, made for the thrust.',
        fine = true, silvered = true, glowing = true, silvery = true },
    { floor = 'LIGHT', name = 'sabre', like = 514, min = 3, max = 14, speed = 1485, bs = -15, quality = 1,
        step = MIDDLE, look = 'A curved blade with a very keen edge.',
        fine = true, silvered = true, glowing = true, silvery = true },
    { floor = 'LIGHT', name = 'longsword', like = 64, min = 3, max = 12, speed = 1350, bs = -10,
        step = MIDDLE, look = 'A slender sword, three feet of good steel.',
        fine = true, silvered = true, glowing = true, silvery = true },
    { floor = 'LIGHT', name = 'shortsword', like = 67, min = 2, max = 9, speed = 1000, bs = 5,
        step = SMALL, look = 'A short, broad blade for close quarters.',
        fine = true, silvered = true, glowing = true, silvery = true },
    { floor = 'LIGHT', name = 'dagger', like = 68, min = 1, max = 5, speed = 900, bs = 10,
        step = SMALL, look = 'A small, sharp knife that is easy to hide.',
        fine = true, silvered = true, glowing = true, silvery = true },
    { floor = 'HEAVY', name = 'broadsword', like = 65, min = 3, max = 13, speed = 1500, bs = -15,
        step = MIDDLE, look = 'A heavy, double-edged sword.',
        fine = 295, silvered = true },
    { floor = 'HEAVY', name = 'battle axe', like = 71, min = 4, max = 15, speed = 1725, bs = -20,
        step = LARGE, look = 'A double-bladed axe, swung in one hand.',
        fine = true, silvered = true, glowing = true },
    { floor = 'HEAVY', name = 'mace', like = 87, min = 3, max = 12, speed = 1350, bs = -10,
        step = MIDDLE, look = 'A steel head on a stout haft, well balanced.',
        fine = 864, silvered = true, glowing = true, silvery = 178 },
    { floor = 'HEAVY', name = 'warhammer', like = 91, min = 4, max = 14, speed = 1625, bs = -15,
        step = MIDDLE, look = 'A flat hammer head, backed by a blunt spike.',
        fine = true, silvered = true, glowing = 116 },
    { floor = 'HEAVY', name = 'greatsword', like = 78, min = 6, max = 21, speed = 2200,
        step = LARGE, look = 'Four feet of blade, and both hands to lift it.',
        fine = 863, silvered = true, glowing = true },
    { floor = 'HEAVY', name = 'quarterstaff', like = 100, min = 2, max = 12, speed = 1200,
        step = MIDDLE, look = 'Six feet of seasoned wood, bound about the middle.',
        fine = true, silvered = true, glowing = true },
}

local function add(floor, spec)
    sm.define.item(spec)
    local list = M[floor]
    list[#list + 1] = sm.id.item(spec.id)
end

local function abilities(grade, quality, extra)
    local list = { { name = 'Quality', value = quality } }
    if grade.magical then list[#list + 1] = { name = 'Magical', value = 1 } end
    if grade.level then list[#list + 1] = { name = 'MinLevel', value = grade.level } end
    return table.move(extra, 1, #extra, #list + 1, list)
end

for _, w in ipairs(MELEE) do
    for _, key in ipairs(ORDER) do
        local made, grade = w[key], GRADES[key]
        if type(made) == 'number' then
            local list = M[w.floor]
            list[#list + 1] = made
        elseif made then
            local add_min, add_max = table.unpack(w.step[key])
            local quicker, extra = 0, {}
            if key == 'silvery' then
                -- easier to backstab with
                quicker, extra = QUICKER, { { name = 'BackstabAv', value = w.bs + 5 } }
            end
            add(w.floor, {
                id = key .. '_' .. w.name:gsub(' ', '_'), like = w.like, name = key .. ' ' .. w.name,
                desc = { w.look, grade.say[1], grade.say[2] },
                mindmg = w.min + add_min, maxdmg = w.max + add_max, speed = w.speed - quicker, accuracy = grade.acc,
                cost = grade.cost, currency = 'Gold', tags = key == 'silvered' and { 'silvered' } or nil,
                abilities = abilities(grade, (w.quality or 0) + grade.quality, extra),
            })
        end
    end
end

-- The bows: the plain one (stock number, speed, accuracy), then the glowing and the fey-oak damage. Stock bows give
-- 5 to dodge; fey-oak gives 2 more, and shoots a little faster.
local BOWS = {
    { name = 'shortbow', like = 208, speed = 1300, acc = 5, glowing = { 3, 13 }, fey = { 4, 15 } },
    { name = 'longbow', like = 591, speed = 1575, acc = 7, glowing = { 4, 17 }, fey = { 6, 20 } },
    { name = 'crossbow', like = 623, speed = 1800, acc = 5, glowing = { 5, 20 }, fey = { 7, 23 } },
    { name = 'heavy crossbow', like = 624, speed = 2025, acc = 5, glowing = { 8, 26 }, fey = { 10, 30 } },
}
local FEY = { level = 20, magical = true }
local BOW_DODGE, FEY_DODGE, FEY_QUICKER, FEY_COST = 5, 2, 100, 1200

for _, w in ipairs(BOWS) do
    local id = w.name:gsub(' ', '_')
    local glow = GRADES.glowing
    add('BOWS', {
        id = 'glowing_' .. id, like = w.like, name = 'glowing ' .. w.name,
        desc = { 'Small runes have been cut along the stock. They give off', 'a soft, steady light.' },
        mindmg = w.glowing[1], maxdmg = w.glowing[2], speed = w.speed, accuracy = w.acc + glow.acc,
        cost = glow.cost, currency = 'Gold', abilities = abilities(glow, glow.quality, {}),
    })
    add('BOWS', {
        id = 'fey_oak_' .. id, like = w.like, name = 'fey-oak ' .. w.name,
        desc = { 'The wood is pale, and warm to the touch. It has a few',
            'green buds on it, which nobody has had the heart to trim.' },
        mindmg = w.fey[1], maxdmg = w.fey[2], speed = w.speed - FEY_QUICKER, accuracy = w.acc + GRADES.silvery.acc,
        cost = FEY_COST, currency = 'Gold',
        abilities = abilities(FEY, GRADES.glowing.quality, { { name = 'Dodge', value = BOW_DODGE + FEY_DODGE } }),
    })
end

local SILVER = 2
sm.on('damage_roll', function(attacker, defender, r)
    -- a player's blow: only they have a weapon's number
    if not defender.undead or (attacker.weapon or 0) == 0 then return end
    if sm.item(attacker.weapon):has_tag('silvered') then r.damage = r.damage + SILVER end
end)

return M
