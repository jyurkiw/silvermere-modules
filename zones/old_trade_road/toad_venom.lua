-- Toad venom (design/ruined_farmstead.md, "The toad venom"): the poison a giant poison toad's
-- bite carries. A Monster school spell (Mon-0), so no player can learn or cast it, given to the
-- bite as its hit spell; the engine tries it on every bite that does damage, and this file
-- decides the rest:
--
--   * the chance: a `monster_cast` hook lets 10% of bites through and cancels the rest
--   * the damage: each round (5 seconds) a poisoned player takes 1, or 2 a quarter of the
--     time, as poison: a kang's racial immunity lets none through
--   * shaking it off: after each round's damage, a 7.5% roll ends it early; with the 1 or 2,
--     that comes to 6 on average over its 6 rounds (at most 12)
--   * the cure: it's a Poison-element spell, so any cure poison ends it
--
-- A kang never gets it at all: the spell's Poison ability skips the poison-immune.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

-- the percent of damaging bites that poison
M.BITE_PCT = 10
-- the percent of rounds that deal 2 rather than 1
M.TWO_PCT = 25
-- the chance a round of shaking it off, in tenths of a percent
M.SHAKE_PERMILLE = 75
-- how long it lasts, in combat rounds
M.ROUNDS = 6

-- like magic missile (stock 1): a spell at one target. The Poison ability at strength 0 marks
-- the player poisoned without the stock poison level (which hits every 30 seconds): the
-- damage is this file's. So is its end: the server counts a spell down every 3 seconds, and a round is 5, so
-- it's given longer than its rounds.
sm.define.spell {
    id = 'toad_venom', like = 1, name = 'toad venom', short = 'tvnm',
    magic = 'Mon-0', element = 'poison',
    duration = M.ROUNDS * 2 + 4, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Poison', value = 0 } },
}

-- a bite: only BITE_PCT in 100 poison; a cancelled one says nothing
sm.on('monster_cast', function(m, p, spell, c)
    if spell == M.VENOM and c.kind == 'hit' and math.random(100) > M.BITE_PCT then
        return false
    end
end)

-- by player id: the rounds it has left
local left = {}

sm.on('monster_cast_done', function(_, p, spell, r)
    if spell == M.VENOM and p and r.outcome == 'applied' then left[p.id] = M.ROUNDS end
end)

-- each round: the venom's damage, then its end, or the roll to shake it off
sm.on('round_tick', function()
    local still = {}
    for _, p in ipairs(sm.players()) do
        if p:has_spell(M.VENOM) then
            -- nothing noted: they've had it since before a restart
            local rounds = (left[p.id] or M.ROUNDS) - 1
            local amount = math.random(100) <= M.TWO_PCT and 2 or 1
            local dealt, died = p:damage { amount = amount, element = 'poison' }
            if dealt > 0 and not died then
                p:tell(('The toad venom burns in your veins for %d damage!'):format(dealt), 'red')
            end
            if died then
                -- the spell went with them
            elseif rounds == 0 then
                p:end_spell(M.VENOM)
                p:tell('The toad venom wears off.', 'green')
            elseif math.random(1000) <= M.SHAKE_PERMILLE then
                p:end_spell(M.VENOM)
                p:tell('You shake off the toad venom.', 'green')
            else
                still[p.id] = rounds
            end
        end
    end
    left = still
end)

M.VENOM = sm.id.spell('toad_venom')

return M
