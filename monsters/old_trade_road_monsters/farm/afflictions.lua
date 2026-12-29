-- What the farm's animals leave on whoever they hit (zones/old_trade_road/design/farm.md):
--
--   * the ravens' and the crows' beaks: one hit in 20 blinds for 3 to 5 rounds
--   * the rats' bites: one in 20 gives the rat plague, 30 to 45 damage over 30 rounds (150 seconds). Any
--     cure poison ends it, and those immune to poison never get it
--   * the skeletal horse's kick: one in 4 stuns for a round
--
-- Each is a spell an attack carries as its hit spell, which the engine tries on every hit that does damage.
-- This file decides which of them take, and ends them on time. The spells are in spells/farm/: their durations
-- only have to outlast the rounds here.
--
-- Returns the spells' numbers: BLIND, PLAGUE, STUN.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local M = {}

M.BLIND_PCT, M.BLIND_MIN, M.BLIND_MAX = 5, 3, 5
M.PLAGUE_PCT, M.PLAGUE_ROUNDS = 5, 30
M.PLAGUE_MIN, M.PLAGUE_MAX = 30, 45
M.PLAGUE_EVERY = 3                      -- rounds from one bout of it to the next
M.STUN_PCT = 25

M.BLIND, M.PLAGUE = sm.id.spell('pecked_eyes'), sm.id.spell('rat_plague')
M.STUN = sm.id.spell('horse_kick')

-- [spell] = { pct, rounds(), start(p) or nil, round(p, state) or nil }
local KINDS = {
    [M.BLIND] = { pct = M.BLIND_PCT, rounds = function() return math.random(M.BLIND_MIN, M.BLIND_MAX) end },
    [M.STUN] = { pct = M.STUN_PCT, rounds = function() return 1 end },
    [M.PLAGUE] = {
        pct = M.PLAGUE_PCT,
        rounds = function() return M.PLAGUE_ROUNDS end,
        start = function(p) p:tell('The bite burns, and your stomach turns over. You have the rat plague!', 'red') end,
        -- its share of the total at every bout, so it always comes to the number drawn
        round = function(p, state)
            state.total = state.total or math.random(M.PLAGUE_MIN, M.PLAGUE_MAX)
            local gone = M.PLAGUE_ROUNDS - state.left
            if gone % M.PLAGUE_EVERY ~= 0 then return end
            local due = state.total * gone // M.PLAGUE_ROUNDS - (state.done or 0)
            state.done = (state.done or 0) + due
            local dealt, died = p:damage { amount = due, element = 'poison' }
            if died then return true end
            if dealt > 0 then p:tell(('The rat plague burns in your veins for %d damage!'):format(dealt), 'red') end
        end,
        over = function(p) p:tell('The fever breaks. The rat plague is gone.', 'green') end,
    },
}

-- [spell][player id] = { left = whole rounds to go, new = true until the round it came in is over }
local on = {}
for spell in pairs(KINDS) do on[spell] = {} end

-- a hit: only so many take, and nobody has the same one twice
sm.on('monster_cast', function(_, p, spell, c)
    local kind = KINDS[spell]
    if not kind or c.kind ~= 'hit' then return end
    if p == nil or p:has_spell(spell) or math.random(100) > kind.pct then return false end
end)

sm.on('monster_cast_done', function(_, p, spell, r)
    local kind = KINDS[spell]
    if not kind or p == nil or r.outcome ~= 'applied' or not p:has_spell(spell) then return end
    on[spell][p.id] = { left = kind.rounds(), new = true }
    if kind.start then kind.start(p) end
end)

-- One round of `spell` on p. Returns whether they still have it.
local function round_of(p, spell, kind, state)
    if state.new then
        state.new = nil
        return true
    end
    state.left = state.left - 1
    if kind.round and kind.round(p, state) then return false end
    if state.left > 0 then return true end
    p:end_spell(spell)
    if kind.over then kind.over(p) end
    return false
end

sm.on('round_tick', function()
    for _, spell in ipairs({ M.BLIND, M.PLAGUE, M.STUN }) do
        local kind, still = KINDS[spell], {}
        for _, p in ipairs(sm.players()) do
            if p:has_spell(spell) then
                -- nothing noted: they've had it since before a restart, or logged off with it
                local state = on[spell][p.id] or { left = kind.rounds() }
                if round_of(p, spell, kind, state) then still[p.id] = state end
            end
        end
        on[spell] = still
    end
end)

return M
