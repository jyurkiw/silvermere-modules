-- What the warchief leaves (design/raid.md, section 2): his war chest, and the two things only it holds, the black
-- horse banner and the tribes' war-horn.
--
--   USE CHEST              opens it: coin, gems and two pieces of good gear, now and then something better
--   TURN IN BANNER         to Captain Janus or the captain in the army's camp: 50,000 experience, split evenly over
--                          the group. Their files' TURN IN commands call M.turn_in_banner
--   USE HORN               once a day: everyone hears what they hear when a raid begins

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local clues = sm.require('packs.old_trade_road.raid.clues')

local M = {}

M.BANNER_EXP = 50000
local DAY = 24 * 60 * 60

sm.define.item {
    id = 'war_chest', like = 486,  -- a plain thing to carry, as a hide is
    name = 'iron-bound war chest',
    desc = {
        'An iron-bound war chest with a rearing black horse burned into the lid. It has',
        'been carried a long way by people who didn\'t look after it. The lock gave up',
        'some time ago, and it would open if you were to USE it.',
    },
    weight = 200, cost = 0,
}
sm.define.item {
    id = 'black_horse_banner', like = 486,
    name = 'black horse banner',
    desc = {
        'A war banner of heavy red cloth, stiff with smoke. The black horse on it is',
        'rearing, and somebody took great care over the eyes. An officer of the royal',
        'army would give a good deal to see it in a corner.',
    },
    weight = 30, cost = 0,
}
sm.define.item {
    id = 'tribes_war_horn', like = 486,
    name = 'tribes\' war-horn',
    desc = {
        'A horn as long as your arm, off something you wouldn\'t want to meet, bound with',
        'copper wire. It\'s the kind that is heard a very long way off, by people who will',
        'come to their own conclusions.',
    },
    weight = 20, cost = 0,
}
M.CHEST, M.BANNER, M.HORN = sm.id.item('war_chest'), sm.id.item('black_horse_banner'), sm.id.item('tribes_war_horn')

-- ---------------------------------------------------------------- the chest

-- the game's own items
M.SMALL_GEMS = {
    { 884, 'a malachite stone' }, { 885, 'an obsidian stone' }, { 886, 'a turquoise stone' }, { 882, 'an agate stone' },
    { 883, 'a hematite stone' }, { 890, 'an onyx stone' }, { 887, 'a bloodstone' }, { 889, 'a moonstone' },
    { 892, 'a piece of amber' }, { 894, 'a piece of jade' },
}
M.LARGE_GEMS = {
    { 896, 'a garnet' }, { 898, 'a topaz' }, { 897, 'a pearl' }, { 895, 'an aquamarine' }, { 899, 'a black opal' },
    { 900, 'a fire opal' }, { 901, 'an opal' },
}
M.GEAR = {
    { 361, 'a glowing broadsword' }, { 116, 'a glowing warhammer' }, { 868, 'a dwarven axe' }, { 869, 'a dwarven hammer' },
    { 870, 'a three-headed flail' }, { 865, 'a black steel halberd' }, { 461, 'a bladed staff' },
    { 867, 'an ashwood staff' }, { 418, 'a fine breastplate' }, { 521, 'a silvery plate corselet' },
    { 362, 'a runed chainmail hauberk' }, { 847, 'an ogre-skin shirt' }, { 411, 'some runed robes' },
    { 848, 'a silvery shield' },
}
M.MAGICAL = {
    { 422, 'an elven cloak' }, { 445, 'a pair of elven boots' }, { 402, 'an eagle helm' }, { 408, 'an ethereal amulet' },
    { 428, 'a fingerbone bracelet' }, { 421, 'a crimson cloak' },
}
M.PRIZES = {
    { 430, 'the gauntlets of power' }, { 438, 'a belt of might' }, { 420, 'a shadow cloak' }, { 434, 'a mithril ring' },
}

local function any(list) return list[math.random(#list)] end

-- What one chest holds: gold, and a list of { item, name }
function M.fill()
    local out = { { M.BANNER, 'the black horse banner' } }
    for _ = 1, math.random(4, 6) do out[#out + 1] = any(M.SMALL_GEMS) end
    out[#out + 1] = any(M.LARGE_GEMS)
    -- two different pieces
    local first = math.random(#M.GEAR)
    local second = (first + math.random(#M.GEAR - 1) - 1) % #M.GEAR + 1
    out[#out + 1] = M.GEAR[first]
    out[#out + 1] = M.GEAR[second]
    if math.random(2) == 1 then out[#out + 1] = any(M.MAGICAL) end
    if math.random(10) == 1 then out[#out + 1] = any(M.PRIZES) end
    if math.random(10) == 1 then out[#out + 1] = { M.HORN, 'a war-horn of the tribes' } end
    return math.random(50, 100), out
end

local function open(p)
    if p:take(M.CHEST, 1) == 0 then return false end
    p:tell('You put a boot against the war chest and pull. The lid comes off in your hands.', 'yellow')
    p:say_room(p.name .. ' breaks open an iron-bound war chest.')
    local gold, things = M.fill()
    p:give{ gold = gold }
    p:tell(('You find %d gold.'):format(gold))
    for _, thing in ipairs(things) do
        local where = p:give(thing[1])
        p:tell('You find ' .. thing[2] .. '.' .. (where == 'floor' and ' It\'s too much to carry, and falls at your feet.' or ''))
    end
end

-- ---------------------------------------------------------------- the horn

local function carries(p, item)
    for _, n in ipairs(p:carries()) do if n == item then return true end end
    return false
end

local function blow(p)
    if not carries(p, M.HORN) then return false end
    local s = sm.saved(p)
    if s.war_horn and sm.now() - s.war_horn < DAY then
        return p:tell('You blow until you see spots, and get a noise like a sick goat. It will take you a day to get '
            .. 'your breath back.')
    end
    s.war_horn = sm.now()
    p:tell('You take a deep breath, and blow.')
    p:say_room(p.name .. ' puts a great horn to ' .. p.his .. ' lips, and blows.')
    clues.sound_horns()
end

local OPENS = { chest = true, ['war chest'] = true, ['iron-bound war chest'] = true }
local BLOWS = { horn = true, ['war-horn'] = true, ['war horn'] = true, ['tribes\' war-horn'] = true }

sm.command {
    word = 'use',
    run = function(p, _, rest)
        local what = (rest or ''):lower():gsub('%s+', ' '):match('^%s*(.-)%s*$')
        if OPENS[what] then return open(p) end
        if BLOWS[what] then return blow(p) end
        return false
    end,
}

-- ---------------------------------------------------------------- the banner

-- p hands it over; `who` is 'Captain Janus' or 'the captain'
function M.turn_in_banner(p, who)
    if p:take(M.BANNER, 1) == 0 then
        return p:tell('"What banner?" says ' .. who .. '. "Don\'t joke about that."')
    end
    p:tell('You lay the black horse banner in front of ' .. who .. '.')
    p:say_room(p.name .. ' lays the black horse banner in front of ' .. who .. '.')
    p:tell('Nobody says anything for a moment. "He\'s dead, then," says ' .. who .. '. "Good."')
    local group = p:group()
    for _, other in ipairs(group) do other:add_exp(M.BANNER_EXP // #group) end
end

return M
