-- The Bellman stops, and asks what time it is (design/monsters.md). The clock over his head has said the same for twenty-two years. SAY MIDNIGHT, or
-- twelve, and he's glad of it, and forgets himself for a round. Anything else, or nothing, and he tolls for everybody.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.town')
sm.require('packs.sallow_mere.areas.f_streets')

local EVERY, WAITS, LOW, HIGH = 7, 2, 75, 115
local HOUR = { midnight = true, twelve = true, ['12'] = true }

local function toll(f, line)
    f.asked = nil
    f:tell(line, 'yellow')
    f:tell('The Bellman lifts the great bell over his head in both hands, and swings it down. It isn\'t a sound. It\'s a wall.', 'red')
    for _, p in ipairs(f.players) do p:damage(math.random(LOW, HIGH)) end
end

local fighting = fight.on{ boss = kinds.BELLMAN, room = 'the_bellmans_round', round = function(f)
    if f.asked then
        f.asked = f.asked - 1
        if f.asked <= 0 then toll(f, 'Nobody tells him. "Past the hour," says the Bellman.') end
    elseif f:every(EVERY, 3) then
        f.asked = WAITS
        f:tell('The Bellman stops. He puts his head on one side, with the water running out of his hat. "What\'s the hour?" he says.', 'cyan')
    end
end }

for _, w in ipairs{ 'say', 'answer' } do
    sm.command{ word = w, min = 3, run = function(p, words)
        local f = fighting()
        if not (f and f.asked and p.map == f.m.map and p.room == f.m.room) or #words == 0 then return false end
        for _, x in ipairs(words) do
            if HOUR[(x:lower():gsub('%p', ''))] then
                f.asked = nil
                f:tell('"Twelve o\'clock," cries the Bellman, "and all\'s," and he looks up at the clock, and round at the doors. The bell hangs down in his hand.', 'green')
                f.m:stun(2)
                return w == 'say' and false or nil
            end
        end
        return false
    end }
end

return { fighting = fighting }
