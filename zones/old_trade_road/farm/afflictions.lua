-- What the farm's animals leave on whoever they hit (design/farm.md):
--
--   * the ravens' and the crows' beaks: one hit in 20 blinds for 3 to 5 rounds
--   * the rats' bites: one in 20 gives the rat plague, 30 to 45 damage over 30 rounds (150 seconds). Any
--     cure poison ends it, and those immune to poison never get it
--   * the skeletal horse's kick: one in 4 stuns for a round
--
-- Each is a spell an attack carries as its hit spell, which the engine tries on every hit that does damage.
-- This file decides which of them take, and ends them on time.
--
-- Returns the spells' numbers: BLIND, PLAGUE, STUN.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
-- like elemental chaos (stock 30), which magic resistance doesn't stop: the blow has already hit
local UNRESISTED = 30

local M = {}

M.BLIND_PCT, M.BLIND_MIN, M.BLIND_MAX = 5, 3, 5
M.PLAGUE_PCT, M.PLAGUE_ROUNDS = 5, 30
M.PLAGUE_MIN, M.PLAGUE_MAX = 30, 45
M.PLAGUE_EVERY = 3                      -- rounds from one bout of it to the next
M.STUN_PCT = 25

-- The server counts a spell down every 3 seconds, and a combat round is 5: so long that it can't end one
-- before this file does.
local function lasting(rounds) return rounds * 2 + 4 end

sm.define.message { id = 'affliction_quiet', texts = { '', '', '' } }

-- `lines` are what the player is told as it starts and as it ends
local function define(id, name, short, element, rounds, lines, abilities)
    if lines then
        sm.define.message { id = id .. '_lines', texts = { lines[2], '', lines[1] } }
        abilities[#abilities + 1] = { name = 'DescMsg', value = sm.id.message(id .. '_lines') }
    end
    sm.define.spell {
        id = id, like = UNRESISTED, name = name, short = short,
        magic = 'Mon-0', element = element, msgnum = sm.id.message('affliction_quiet'),
        duration = lasting(rounds), minval = 0, maxval = 0, mana = 0, abilities = abilities,
    }
    return sm.id.spell(id)
end

-- as the stock blinding spells: they can't see, and fight the worse for it
M.BLIND = define('pecked_eyes', 'pecked eyes', 'peck', 'normal', M.BLIND_MAX,
    { 'Beaks and claws rake your eyes. You can\'t see!', 'You blink the blood away. You can see again.' },
    { { name = 'BlindUser', value = 1 }, { name = 'Defence', value = -5 }, { name = 'AvBless', value = -8 } })

M.PLAGUE = define('rat_plague', 'rat plague', 'rplg', 'poison', M.PLAGUE_ROUNDS, nil,
    { { name = 'Poison', value = 0 } })

sm.define.message { id = 'horse_kick_reel', texts = {
    'Your head is still ringing from the kick!', '%s reels from the kick!', '' } }
M.STUN = define('horse_kick', 'horse kick', 'hkck', 'normal', 1,
    { 'The kick knocks the wind out of you!', 'You get your breath back.' },
    { { name = 'Confusion', value = 100 }, { name = 'ConfuseMsg', value = sm.id.message('horse_kick_reel') } })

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
