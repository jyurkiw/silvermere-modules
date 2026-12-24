-- Mother Alder, who's asked everybody else to stand with her till there was nobody left (design/monsters.md).
--
--   from the start    roots take somebody by the ankles
--   under two thirds  suckers come up out of the floor, four at the most
--   under two fifths  she asks one of them to stay. Whoever says NO, aloud, is let be. Whoever says nothing, or yes, takes root for a while
--
-- When she's beaten she can hear, and an old woman's there to be talked to (story/heart.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.west_wood.bosses.fight')
local kinds = sm.require('packs.west_wood.monsters.heart')
local ROOTS = sm.require('packs.west_wood.spells').ROOT_HOLD
sm.require('packs.west_wood.areas.heart')

local ROOTS_EVERY, SUCKERS_EVERY, MOST, ASKS_EVERY = 5, 7, 4, 6
local GIVES = 180      -- hit points she has of anybody who stays

local function stays(f, p, line)
    p:tell(line, 'red')
    p:damage(math.max(1, p.maxhp * 3 // 10))
    f.m:heal(GIVES)
    if p.hp > 0 then f.m:cast(ROOTS, p) end
    sm.room.tell(f.m.map, f.m.room, ('Bark goes up %s to the knee, and the boughs lift.'):format(p.name), 'yellow', { except = p })
end

local function asked(f)
    for _, p in ipairs(f.players) do if p.name == f.asked then return p end end
end

local fighting = fight.on{ boss = kinds.ALDER, room = 'mother_alder', round = function(f)
    if f.asked then
        f.waits = f.waits - 1
        if f.waits > 0 then return end
        local p = asked(f)
        f.asked = nil
        if p then stays(f, p, 'You stand there with your mouth open. It isn\'t so bad. It\'s warm. Your feet have gone a long way down.') end
        return
    end
    if f:below(0.4) and f:every(ASKS_EVERY) then
        local p = f:one()
        f.asked, f.waits = p.name, 2
        p:tell('She looks at you, and for a moment she sees you. "You\'re not tired yet," says Mother Alder. "Will you stand here with me?"', 'green')
        sm.room.tell(f.m.map, f.m.room, ('Mother Alder looks at %s. "Will you stand here with me?" she says.'):format(p.name), 'green', { except = p })
        return
    end
    if f:below(0.66) and f:every(SUCKERS_EVERY) then
        local n = math.min(2, MOST - f:count(kinds.SUCKER))
        if n > 0 then
            f:tell('The floor splits, and green shoots come up out of it as fast as you could pull a rope.', 'yellow')
            f:call(kinds.SUCKER, n)
            return
        end
    end
    if f:every(ROOTS_EVERY, 3) then f.m:cast(ROOTS, f:one()) end
end }

-- 'no', 'say no', 'answer no', and the same with yes. SAY goes on to the game, so that everybody hears it
local function answer(p, word)
    local f = fighting()
    if not (f and f.asked == p.name and p.map == f.m.map and p.room == f.m.room) then return false end
    if word == 'no' then
        f.asked = nil
        p:tell('"No," says Mother Alder. "No. That\'s right." She sounds nearly glad.', 'green')
        sm.room.tell(p.map, p.room, p.name .. ' says no to her.', nil, { except = p })
        return true
    elseif word == 'yes' then
        f.asked = nil
        stays(f, p, 'You say yes. The quiet comes up through the soles of your feet like cold water, and you find that you\'re asking too.')
        return true
    end
    return false
end
for _, w in ipairs{ 'no', 'yes' } do
    sm.command{ word = w, min = #w, run = function(p) if not answer(p, w) then return false end end }
end
for _, w in ipairs{ 'say', 'answer' } do
    sm.command{ word = w, min = 3, run = function(p, words)
        local said = (words[1] or ''):lower():gsub('%p', '')
        if not answer(p, said) or w == 'say' then return false end
    end }
end

return { fighting = fighting }
