-- The orc priest's strange larva (design/goatpath.md, section 4): a spit that lands leaves it under the
-- player's skin for 12 rounds, a minute. Every 2 to 4 rounds it does 5 to 7, as poison, the last
-- time as it ends: 25 in all on average. Another one starts the minute again; they don't add up.
--
-- Made as the toad venom is (toad_venom.lua): a Poison spell, so any cure poison ends it and those immune
-- to poison never get it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.ROUNDS = 12
M.WAIT_MIN, M.WAIT_MAX = 2, 4          -- rounds from one bite to the next
M.DAMAGE_MIN, M.DAMAGE_MAX = 5, 7

-- like elemental chaos (stock 30), which magic resistance doesn't stop: the spit has already hit. It says
-- nothing itself. The server counts it down every 3 seconds, and a round is 5: it's given longer than the minute, and
-- this file ends it on time.
sm.define.message { id = 'larva_quiet', texts = { '', '', '' } }
sm.define.spell {
    id = 'strange_larva', like = 30, name = 'strange larva', short = 'larv',
    magic = 'Mon-0', element = 'poison', msgnum = sm.id.message('larva_quiet'),
    duration = M.ROUNDS * 2 + 4, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Poison', value = 0 } },
}
M.LARVA = sm.id.spell('strange_larva')

-- by player id: { left = rounds to go, wait = rounds to the next bite }
local under = {}

-- The rounds to the next bite with `left` to go: never such that the rest are too few for another, so the last
-- bite comes in the last round.
local function wait(left)
    local fits = {}
    for n = M.WAIT_MIN, M.WAIT_MAX do
        if n == left or left - n >= M.WAIT_MIN then fits[#fits + 1] = n end
    end
    return fits[math.random(#fits)]
end

local function fresh()
    return { left = M.ROUNDS, wait = wait(M.ROUNDS) }
end

-- The server refuses a spell somebody already has, so the old larva makes way for the new one.
sm.on('monster_cast', function(_, p, spell)
    if spell == M.LARVA and p and p:has_spell(M.LARVA) then p:end_spell(M.LARVA) end
end)

sm.on('monster_cast_done', function(_, p, spell, r)
    if spell ~= M.LARVA or p == nil or r.outcome ~= 'applied' or not p:has_spell(M.LARVA) then return end
    under[p.id] = fresh()
    p:tell('It burrows under your skin!', 'red')
end)

local function round_of(p, now)
    now.left, now.wait = now.left - 1, now.wait - 1
    if now.wait == 0 then
        if now.left > 0 then now.wait = wait(now.left) end
        local dealt, died = p:damage {
            amount = math.random(M.DAMAGE_MIN, M.DAMAGE_MAX), element = 'poison',
        }
        if died then return nil end
        if dealt > 0 then
            p:tell(('Something squirms under your skin for %d damage!'):format(dealt), 'red')
        end
    end
    if now.left > 0 then return now end
    p:end_spell(M.LARVA)
    p:tell('Whatever was under your skin stops moving.', 'green')
end

sm.on('round_tick', function()
    local still = {}
    for _, p in ipairs(sm.players()) do
        if p:has_spell(M.LARVA) then
            -- nothing noted: they've had it since before a restart
            still[p.id] = round_of(p, under[p.id] or fresh())
        end
    end
    under = still
end)

return M
