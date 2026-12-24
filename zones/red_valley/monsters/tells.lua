-- A boss that shows what it's about to do, and a word that gets out of the way of it.
--
--   on = { tick = tells.boss{ kind = MOLE, every = 4, word = 'jump', ... } }
--
-- Every `every` rounds of a fight the boss marks somebody (or everybody, with `all`): they're told `warn`. If they've
-- typed the word by the next round they're told `safe`, and if not, `hit`, and it hurts. Nobody is told the word. It's
-- in the warning, for those who read it.
--
--   kind, every, word      as above. A word may be several bosses': each answers in its own room
--   warn, room             to the marked player; to the others there, %s the player (or nil)
--   safe, hit, damage      to the player; { least, most }, and `element`
--   all                    marks everybody who's in the room
--   heals                  what the boss gets back for each one it hits
--   answer(p, m)           instead of only being safe: what the word does. Returns false when it didn't work
--   phases                 { { at = 50, run = function(m, ctx) end }, ... }: once each, when it's down to that percent

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

local marked = {}   -- [player's id] = { word, room, spec, monster, safe }
local words = {}

local function command(word)
    if words[word] then return end
    words[word] = true
    sm.command{ word = word, run = function(p)
        local mark = marked[p.id]
        -- any other time the line is the game's, or another pack's
        if not mark or mark.spec.word ~= word or mark.safe or p.room ~= mark.room or p.map ~= mark.map then return false end
        local m = sm.monster(mark.monster)
        if mark.spec.answer and m and mark.spec.answer(p, m) == false then return end
        mark.safe = true
        p:tell(mark.spec.safe, 'green')
        if mark.spec.others then p:say_room(mark.spec.others:format(p.name)) end
    end }
end

local function find(ctx, kind)
    for _, m in ipairs(sm.room.monsters(ctx.room.map, ctx.room.room)) do
        if m.number == kind then return m end
    end
end

-- what was coming comes
local function land(ctx, spec, m)
    for _, p in ipairs(sm.room.players(ctx.room.map, ctx.room.room)) do
        local mark = marked[p.id]
        if mark and mark.spec == spec then
            marked[p.id] = nil
            if not mark.safe and p.hp > 0 then
                p:tell(spec.hit, 'red')
                p:damage{ amount = math.random(spec.damage[1], spec.damage[2]), element = spec.element }
                if spec.heals and m then m:heal(spec.heals) end
            end
        end
    end
end

function M.boss(spec)
    command(spec.word)
    local now = { round = 0 }
    return function(ctx)
        local m = find(ctx, spec.kind)
        if not m then
            now = { round = 0 }
            return
        end
        if now.id ~= m.id then now = { round = 0, id = m.id, done = {} } end
        local players = sm.room.players(ctx.room.map, ctx.room.room)
        -- it's no fight until somebody has hurt it
        if m.hp >= m.maxhp and now.round == 0 then return end
        now.round = now.round + 1
        land(ctx, spec, m)
        for i, phase in ipairs(spec.phases or {}) do
            if not now.done[i] and m.hp * 100 <= m.maxhp * phase.at then
                now.done[i] = true
                phase.run(m, ctx)
            end
        end
        if now.round % spec.every ~= 0 then return end
        local whom = players
        if not spec.all and #players > 0 then whom = { players[math.random(#players)] } end
        for _, p in ipairs(whom) do
            marked[p.id] = { spec = spec, map = ctx.room.map, room = ctx.room.room, monster = m.id }
            p:tell(spec.warn, 'yellow')
            if spec.room and not spec.all then p:say_room(spec.room:format(p.name), 'yellow') end
        end
    end
end

return M
