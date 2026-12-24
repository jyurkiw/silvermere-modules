-- Wat Sallow at his wheel (design/monsters.md). He runs the water up, a step every few rounds. At the waist it hurts, and over the head it hurts a good
-- deal. The windlasses, one in the arch on either side, let it down again: somebody HEAVEs. At two thirds and at one third the men who came to help him
-- come and help him.
--
-- When he's beaten he sits down on the edge of the pit, for ten minutes, and can be talked to, and read to (story/east.lua).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local fight = sm.require('packs.sallow_mere.bosses.fight')
local kinds = sm.require('packs.sallow_mere.monsters.east')
local people = sm.require('packs.sallow_mere.monsters.people')
local zone = sm.require('packs.sallow_mere.zone')
sm.require('packs.sallow_mere.areas.h_works')

local RISES, TOP, WAIST = 3, 5, 3           -- rounds to a step, the highest, and where it begins to hurt
local HURTS = { [3] = 4, [4] = 9, [5] = 16 }  -- of all their hit points in a hundred, each round
local HEAVE, SITS = 5, 600                  -- seconds between two heaves at one windlass; that he sits there
local LEVEL = { 'at your ankles', 'at your knees', 'at your waist, and pulling', 'at your neck', 'over your head' }

local M = { heaved = {} }
local windlass = { [zone:room('windlass_west')] = 'west', [zone:room('windlass_east')] = 'east' }

local function told(text, colour)
    for r in pairs(windlass) do sm.room.tell(zone.map, r, text, colour) end
end

M.fighting = fight.on{ boss = kinds.WAT, room = 'wats_wheel', round = function(f)
    f.water = f.water or 1
    if f:every(RISES) and f.water < TOP then
        f.water = f.water + 1
        f:tell(('Wat Sallow throws his weight on the wheel. The water\'s %s.'):format(LEVEL[f.water]), f.water >= WAIST and 'red' or 'yellow')
        told(('Through the arch you see the water climb. It\'s %s of whoever\'s in there. The windlass rattles against its pawl.'):format(
            ({ 'at the ankles', 'at the knees', 'at the waist', 'at the neck', 'over the head' })[f.water]), 'yellow')
    end
    local share = HURTS[f.water]
    if share then
        for _, p in ipairs(f.players) do p:damage{ amount = math.max(1, p.maxhp * share // 100), element = 'water' } end
        if f:every(2) then f:tell('The water has hold of you, and it wants you to go round.', 'red') end
    end
    for _, at in ipairs{ 0.66, 0.33 } do
        if f:below(at) and f:once(at) then
            f:tell('"There\'s people in there!" shouts Wat Sallow. Men come wading out of the dark, leaning, to help him.', 'yellow')
            f:call(kinds.WHEELBOUND, 2)
        end
    end
end }

sm.command{ word = 'heave', min = 3, run = function(p)
    if p.map ~= zone.map or not windlass[p.room] then return false end
    local f = M.fighting()
    if not f then p:tell('It turns quite easily. The water in the pit goes down an inch, and comes up an inch.') return end
    if sm.now() < (M.heaved[p.room] or 0) then p:tell('It\'s still running down from the last one. Wait for it.') return end
    M.heaved[p.room] = sm.now() + HEAVE
    if f.water <= 1 then p:tell('It\'s as low as it goes. Keep your hands on it.') return end
    f.water = f.water - 1
    p:tell('You heave, and it comes round, and the water goes down with a groan.', 'green')
    p:say_room(p.name .. ' heaves on the windlass.')
    f:tell(('A windlass clanks in the %s arch. The water drops. It\'s %s.'):format(windlass[p.room], LEVEL[f.water]), 'green')
end }

-- ---------------------------------------------------------------- after

sm.on('monster_loot', function(m)
    if m.number ~= kinds.WAT then return end
    M.sits = sm.now() + SITS
    M.come = true
end)

local ROOM = zone:room('wats_wheel')
sm.on('medium_tick', function()
    if M.come then
        M.come = false
        sm.room.spawn(zone.map, ROOM, { monster = people.WAT, no_delay = true, crowd = true })
        sm.room.tell(zone.map, ROOM, 'The coat gets up. There\'s a man in it, only a man, an old one, and he sits down on the edge of the pit and looks about for the rest of you.', 'cyan')
        dbg.log('sallow_mere', 'boss', 'info', 'Wat Sallow can be read to')
    elseif M.sits and sm.now() >= M.sits then
        M.sits = nil
        for _, m in ipairs(sm.room.monsters(zone.map, ROOM)) do
            if m.number == people.WAT then
                m:despawn('nobody read to him')
                sm.room.tell(zone.map, ROOM, '"I ought to get on," says Wat Sallow, and gets up, and goes to look for his wheel.', 'yellow')
            end
        end
    end
end)

return M
