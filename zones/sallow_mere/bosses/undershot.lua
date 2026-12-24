-- The Undershot shuts (design/monsters.md): five rounds in every nine it folds itself up, and the shell gives back most of whatever's done to it. There's
-- a gate on a chain over its pit. Somebody in the chain room above can PULL it, and what's under the gate stays open for a while after that, and
-- not very well.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.east')
local zone = sm.require('packs.sallow_mere.zone')
sm.require('packs.sallow_mere.areas.h_works')

local CLOSES, ROUND, SHUT = 80, 9, 5               -- of damage in a hundred, given back; rounds in a turn, and shut of those
local HITS, PINNED, WINDS = 260, 8, 60             -- what the gate does; rounds it's open; seconds to wind the gate up again
local M = { ready = 0 }

M.fighting = fight.on{ boss = kinds.UNDERSHOT, room = 'undershots_pit', round = function(f)
    if f.pinned then
        f.pinned = f.pinned - 1
        if f.pinned <= 0 then
            f.pinned = nil
            f:tell('The Undershot gets its back under the gate, and heaves, and the chain goes rattling up into the dark.', 'yellow')
        end
        f.last = f.m.hp
        return
    end
    local shut = (f.n + 6) % ROUND < SHUT
    if shut ~= f.shut then
        f.shut = shut
        f:tell(shut and 'The Undershot folds everything in, and there\'s only a blue-black wall, with your face in it. Over it, the gate swings a little on its chain.'
            or 'The shell opens a crack, and then a good deal more than a crack.', 'yellow')
    end
    local lost = (f.last or f.m.maxhp) - f.m.hp
    if shut and lost > 0 then f.m:heal(lost * CLOSES // 100) end
    f.last = f.m.hp
end }

sm.command{ word = 'pull', min = 4, run = function(p, words)
    local what = (words[#words] or ''):lower()
    if p.map ~= zone.map or p.room ~= zone:room('chain_room') or what ~= 'chain' and what ~= 'ratchet' and what ~= 'pull' then return false end
    if sm.now() < M.ready then p:tell('It\'s run right out. There\'s a little wheel winding it up again, a link at a time.') return end
    M.ready = sm.now() + WINDS
    p:tell('You put your weight on it. The ratchet jumps, and the chain goes by you like a team of horses, and there\'s a crash from under your feet.', 'yellow')
    p:say_room(p.name .. ' lets the chain run.')
    local f = M.fighting()
    if not f then return end
    f:tell('There\'s a scream of chain overhead. The gate comes down across the Undershot\'s back, and cracks it like a plate.', 'green')
    f.m:damage{ amount = HITS, by = f.players[1] }
    f.pinned = PINNED
    dbg.log('sallow_mere', 'boss', 'info', 'the gate comes down, let go by %s', p.name)
end }

return M
