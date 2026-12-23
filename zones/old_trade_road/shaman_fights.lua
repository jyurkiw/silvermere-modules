-- What the zone's two war-shamans' fights have in common: the orc's (war_shaman_fight.lua) and the
-- goblin's, in the heart of the corn maze (maze/heart.lua).
--
--   * The first blow, either way, or a player's spell at him, starts it: he calls his guards, once
--     in his life.
--   * Every 5 rounds he casts something of his own (`cast`), at the end of a round and only with
--     somebody in his room.
--   * The poison bolt both of them have: a hit, then 3 a round for 5 rounds, which cure poison
--     ends.
--
--   local fight = shamans.new {
--     shaman = NUMBER, room = function() return room number end,
--     guards = { NUMBER, ... }, call = 'the line as he calls them',
--     cast = function(now, m, here) end,     -- here: the players he may cast at, one at least
--     casts = { { spell = NUMBER, when = 'when, in words' }, ... },  -- all he casts here, for tools
--     each_round = function(now) end,        -- before the cast, or nil
--     over = function(now, by_another) end } -- he's dead or gone, or another took his place; or nil
--
-- fight.now is the fight going on, or nil: { id = the war-shaman's, wait = rounds until he may
-- cast }, and whatever the functions keep in it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.MAP = sm.id.map('old_trade_road')
-- the rounds between casts
M.WAIT = 5
-- the poison bolt's hit, then its poison: so much a round, for so many rounds
M.BOLT_MIN, M.BOLT_MAX = 10, 16
M.VENOM_DAMAGE, M.VENOM_ROUNDS = 3, 5

-- The stock spells the ones here are made like. Elemental chaos (30) is a damage spell at one
-- target with no magic resistance roll; magic missile (1) is one with it.
local UNRESISTED, RESISTED = 30, 1

-- Longer than an effect lasts, so a server that forgets the fight leaves nothing behind for long;
-- the scripts end them on time.
M.FAILSAFE = 12

sm.define.spell {
    id = 'shaman_poison_bolt', like = RESISTED, name = 'poison bolt', short = 'wpbl',
    magic = 'Mon-0', element = 'poison',
    minval = M.BOLT_MIN, maxval = M.BOLT_MAX, mana = 0,
    abilities = { { name = 'DamageNoArmour', value = 0 } },
}
-- as the toad venom (toad_venom.lua): poison that cure poison ends and a kang never takes
sm.define.message { id = 'bolt_quiet', texts = { '', '', '' } }
sm.define.spell {
    id = 'bolt_venom', like = UNRESISTED, name = 'bolt venom', short = 'wbvn',
    magic = 'Mon-0', element = 'poison', msgnum = sm.id.message('bolt_quiet'),
    duration = M.FAILSAFE, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Poison', value = 0 } },
}

M.BOLT = sm.id.spell('shaman_poison_bolt')
M.VENOM = sm.id.spell('bolt_venom')
-- when the venom is cast, for `casts` below
M.VENOM_WHEN = 'on whoever the poison bolt hits'

-- The players in a room of the zone's map who are on their feet, but for the one with id `but`.
function M.targets(room, but)
    local out = {}
    for _, p in ipairs(sm.room.players(M.MAP, room)) do
        if p.id ~= but and p.hp > 0 then out[#out + 1] = p end
    end
    return out
end

-- One of a list, or nil from an empty one.
function M.pick(list) return #list > 0 and list[math.random(#list)] or nil end

-- ---------------------------------------------------------------- the poison bolt

-- rounds of poison left, by player id
local venom = {}

-- Casts the bolt at p, and leaves the poison in them if it hit.
function M.poison_bolt(m, p)
    local room = p.room
    local _, how = m:cast(M.BOLT, p)
    if how ~= 'applied' then return end
    sm.room.cast(p.map, room, M.VENOM, p)
    if p:has_spell(M.VENOM) then
        venom[p.id] = M.VENOM_ROUNDS
        p:tell('The poison seeps into your blood.', 'green')
    end
end

local function poison_round()
    -- the ids first: the table changes on the way
    local ids = {}
    for id in pairs(venom) do ids[#ids + 1] = id end
    table.sort(ids)
    for _, id in ipairs(ids) do
        local p = sm.player(id)
        -- gone, cured or dead since
        if p == nil or p.name == nil or not p:has_spell(M.VENOM) then
            venom[id] = nil
        else
            local dealt, died = p:damage { amount = M.VENOM_DAMAGE, element = 'poison' }
            venom[id] = venom[id] - 1
            if died then
                venom[id] = nil
            else
                if dealt > 0 then
                    p:tell(('The poison burns in your veins for %d damage!'):format(dealt), 'red')
                end
                if venom[id] == 0 then
                    venom[id] = nil
                    p:end_spell(M.VENOM)
                    p:tell('The poison runs its course.', 'green')
                end
            end
        end
    end
end

-- before the fights' own rounds, which are registered later
sm.on('round_tick', poison_round)

-- ---------------------------------------------------------------- a fight

function M.new(t)
    local F = { now = nil }

    -- his record doesn't list what's cast from here, so tools that show him are told. A server
    -- from before sm.define.cast does without
    if sm.define.cast then
        for _, c in ipairs(t.casts) do
            sm.define.cast { monster = t.shaman, spell = c.spell, when = c.when }
        end
    end

    local function stop(by_another)
        local now = F.now
        F.now = nil
        if now and t.over then t.over(now, by_another) end
    end

    -- The fight starts, once in his life.
    local function start(m)
        if m.hp == nil or m.hp <= 0 or (F.now and F.now.id == m.id) then return end
        stop(true)
        F.now = { id = m.id, wait = 0 }
        sm.room.tell(m.map, m.room, t.call, 'yellow')
        for _, guard in ipairs(t.guards) do
            sm.room.spawn(m.map, m.room, { monster = guard, no_delay = true })
        end
    end

    sm.on('hit_roll', function(attacker, defender)
        local m = attacker.number == t.shaman and attacker
            or defender.number == t.shaman and defender
        if m and not (F.now and F.now.id == m.id) then
            sm.after_blow(function() start(m) end)
        end
    end)
    sm.on('cast_done', function(_, target)
        if target and target.number == t.shaman then start(target) end
    end)

    sm.on('monster_loot', function(m)
        if m.number == t.shaman and F.now and F.now.id == m.id then stop() end
    end)

    sm.on('round_tick', function()
        local now = F.now
        if now == nil then return end
        local m = sm.monster(now.id)
        if m == nil or m.number ~= t.shaman then return stop() end
        if now.wait > 0 then now.wait = now.wait - 1 end
        if t.each_round then t.each_round(now) end
        if now.wait > 0 or m.room ~= t.room() or m.down then return end
        local here = M.targets(t.room())
        if #here == 0 then return end
        now.wait = M.WAIT
        t.cast(now, m, here)
    end)

    return F
end

return M
