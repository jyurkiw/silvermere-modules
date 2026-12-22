-- The orc war-shaman's fight (design/orc_shrine.md, section 2).
--
--   * The first blow, either way, or a player's spell at him, starts it: he calls three orc
--     bodyguards, once in his life.
--   * Chain lightning: at the end of a round he casts it at a random player in the shrine, who
--     is then charged. Each round after, it leaps from the charged player to another in the
--     same room as them, wherever that is: never the same player twice in a row. It lasts 5
--     rounds, each leap adding 2 to the most it can do. With nobody to leap to it fizzles, so
--     a charged player who runs out alone breaks it. One who dies or leaves the game doesn't:
--     it leaps on from where they were. The war-shaman's death ends it.
--   * With one player in the shrine he casts a poison bolt instead: a hit, then 3 a round for
--     5 rounds, which cure poison ends.
--   * One wait covers both: 5 rounds from the last cast, whatever became of it.
--
-- The chain is kept here, in Lua. The spell on the charged player only shows them they have it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.MAP = sm.id.map('old_trade_road')
M.SHAMAN = sm.require('packs.old_trade_road.monsters.orc_war_shaman')
M.BODYGUARD = sm.require('packs.old_trade_road.monsters.orc_bodyguard')
M.BODYGUARDS = 3

-- the rounds between casts, and the rounds a chain lasts: the cast and 4 leaps
M.WAIT = 5
M.ROUNDS = 5
-- the lightning: stock frost jet's damage before its caster's level counts
M.MIN, M.MAX = 8, 14
-- what each leap adds to the most it can do
M.GROWS = 2
-- the poison bolt's hit, then its poison: so much a round, for so many rounds
M.BOLT_MIN, M.BOLT_MAX = 10, 16
M.VENOM_DAMAGE, M.VENOM_ROUNDS = 3, 5

-- The stock spells the ones here are made like. Elemental chaos (30) is a damage spell at one
-- target with no magic resistance roll; magic missile (1) is one with it.
local UNRESISTED, RESISTED = 30, 1

-- Longer than either effect lasts, so a server that forgets the fight leaves nothing behind
-- for long; the scripts below end them on time.
local FAILSAFE = 12

sm.define.message { id = 'chain_lightning_cast', texts = {
    '',
    '%s slams his club on the altar, and %s tears through you for %d damage!',
    '%s slams his club on the altar, and %s tears through %s for %s damage!',
} }
sm.define.spell {
    id = 'chain_lightning', like = UNRESISTED, name = 'chain lightning', short = 'wchn',
    magic = 'Mon-0', element = 'lightning', msgnum = sm.id.message('chain_lightning_cast'),
    minval = M.MIN, maxval = M.MAX, mana = 0,
    -- plain damage, as a leap's is: elemental chaos's own kind (DamageArmour) is changed by
    -- the target's magic resistance
    abilities = { { name = 'DamageNoArmour', value = 0 } },
}

-- The two that last are the usual do-nothing effect, with their lines: as it ends, nothing,
-- and as it starts.
sm.define.message { id = 'lightning_quiet', texts = { '', '', '' } }
sm.define.message { id = 'lightning_charge_lines', texts = {
    'Your skin stops crackling.', '',
    'Lightning crackles over your skin, looking for a way out!',
} }
sm.define.spell {
    id = 'lightning_charge', like = UNRESISTED, name = 'lightning charge', short = 'wchg',
    magic = 'Mon-0', element = 'lightning', msgnum = sm.id.message('lightning_quiet'),
    duration = FAILSAFE, minval = 0, maxval = 0, mana = 0,
    abilities = {
        { name = 'Dodge', value = 0 },
        { name = 'DescMsg', value = sm.id.message('lightning_charge_lines') },
    },
}

sm.define.spell {
    id = 'shaman_poison_bolt', like = RESISTED, name = 'poison bolt', short = 'wpbl',
    magic = 'Mon-0', element = 'poison',
    minval = M.BOLT_MIN, maxval = M.BOLT_MAX, mana = 0,
    abilities = { { name = 'DamageNoArmour', value = 0 } },
}
-- as the toad venom (toad_venom.lua): poison that cure poison ends and a kang never takes
sm.define.spell {
    id = 'bolt_venom', like = UNRESISTED, name = 'bolt venom', short = 'wbvn',
    magic = 'Mon-0', element = 'poison', msgnum = sm.id.message('lightning_quiet'),
    duration = FAILSAFE, minval = 0, maxval = 0, mana = 0,
    abilities = { { name = 'Poison', value = 0 } },
}

M.CHAIN = sm.id.spell('chain_lightning')
M.CHARGE = sm.id.spell('lightning_charge')
M.BOLT = sm.id.spell('shaman_poison_bolt')
M.VENOM = sm.id.spell('bolt_venom')

-- the fight, or nil: { id = the war-shaman's, wait = rounds until he may cast, chain = nil or
-- the chain }. A chain is { holder = the charged player's id, room = where they were last
-- seen, fell = they died there, hits = how many so far }.
local fight
-- rounds of poison left, by player id
local venom = {}

local function shrine() return sm.id.room('shadowy_shrine', M.MAP) end

-- the players in a room of the road's map who are on their feet, but for the one with id `but`
local function targets(room, but)
    local out = {}
    for _, p in ipairs(sm.room.players(M.MAP, room)) do
        if p.id ~= but and p.hp > 0 then out[#out + 1] = p end
    end
    return out
end

-- one of a list, or nil from an empty one
local function pick(list) return #list > 0 and list[math.random(#list)] or nil end

-- ---------------------------------------------------------------- the chain

-- Charges p, the chain's new holder.
local function charge(chain, p)
    chain.holder, chain.room, chain.fell = p.id, p.room, false
    sm.room.cast(p.map, p.room, M.CHARGE, p)
end

local function uncharge(chain)
    local p = sm.player(chain.holder)
    if p and p.name then p:end_spell(M.CHARGE) end
end

-- One round of the chain. Returns whether it goes on.
local function leap(chain)
    if chain.hits >= M.ROUNDS then
        uncharge(chain)
        return false
    end
    -- where it is: with its holder, or where they were if they died or left the game. It
    -- doesn't leave the road's map.
    local holder = sm.player(chain.holder)
    if holder and holder.name == nil then holder = nil end
    if holder and not chain.fell then
        if holder.map ~= M.MAP then
            uncharge(chain)
            return false
        end
        chain.room = holder.room
    end
    local to = pick(targets(chain.room, chain.holder))
    if to == nil then
        uncharge(chain)
        if holder and not chain.fell then
            holder:tell('With nobody near to leap to, the lightning drains away into the ground.',
                'cyan')
        end
        return false
    end
    local from = holder and not chain.fell and holder.name or nil
    uncharge(chain)
    local amount = math.random(M.MIN, M.MAX + M.GROWS * chain.hits)
    chain.hits = chain.hits + 1
    local name, room = to.name, to.room
    sm.room.tell(M.MAP, room, from and ('Lightning leaps from %s to %s!'):format(from, name)
        or ('Lightning leaps from the ground to %s!'):format(name), 'cyan', { except = to })
    -- told before the damage, which may kill them
    to:tell(from and ('Lightning leaps from %s and tears through you!'):format(from)
        or 'Lightning leaps from the ground and tears through you!', 'cyan')
    local dealt, died = to:damage { amount = amount, element = 'lightning' }
    if died then
        chain.holder, chain.room, chain.fell = to.id, room, true
        return true
    end
    to:tell(('It burns you for %d damage!'):format(dealt), 'red')
    charge(chain, to)
    return true
end

-- a charged player who dies: the chain stays where they fell, and doesn't follow them to
-- where they wake
sm.room.on('after_exit', { map = M.MAP, who = 'player' }, function(ctx, p)
    local chain = fight and fight.chain
    if chain and ctx.how == 'death' and p.id == chain.holder then
        chain.room, chain.fell = ctx.room.room, true
    end
end)

-- ---------------------------------------------------------------- the poison bolt

local function poison_bolt(m, p)
    local room = p.room
    local _, how = m:cast(M.BOLT, p)
    if how ~= 'applied' then return end
    sm.room.cast(M.MAP, room, M.VENOM, p)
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

-- ---------------------------------------------------------------- the fight

local function call_bodyguards(m)
    sm.room.tell(m.map, m.room, 'The orc war-shaman bellows for his guards!', 'yellow')
    for _ = 1, M.BODYGUARDS do
        sm.room.spawn(m.map, m.room, { monster = M.BODYGUARD, no_delay = true })
    end
end

-- The fight starts, once in his life.
local function start(m)
    if m.hp == nil or m.hp <= 0 or (fight and fight.id == m.id) then return end
    if fight and fight.chain then uncharge(fight.chain) end
    fight = { id = m.id, wait = 0 }
    call_bodyguards(m)
end

sm.on('hit_roll', function(attacker, defender)
    local m = attacker.number == M.SHAMAN and attacker
        or defender.number == M.SHAMAN and defender
    if m and not (fight and fight.id == m.id) then
        sm.after_blow(function() start(m) end)
    end
end)
sm.on('cast_done', function(_, target)
    if target and target.number == M.SHAMAN then start(target) end
end)

local function stop()
    if fight and fight.chain then
        uncharge(fight.chain)
        sm.room.tell(M.MAP, fight.chain.room, 'The lightning gutters out.', 'cyan')
    end
    fight = nil
end

sm.on('monster_loot', function(m)
    if m.number == M.SHAMAN and fight and fight.id == m.id then stop() end
end)

local function cast(m)
    local here = targets(shrine())
    if #here == 0 or m.room ~= shrine() or m.down then return end
    fight.wait = M.WAIT
    local p = pick(here)
    if #here == 1 then return poison_bolt(m, p) end
    local room = p.room
    local _, how = m:cast(M.CHAIN, p)
    if how == 'applied' then
        fight.chain = { hits = 1 }
        charge(fight.chain, p)
    elseif how == 'killed' then
        fight.chain = { holder = p.id, room = room, fell = true, hits = 1 }
    end
end

sm.on('round_tick', function()
    poison_round()
    if fight == nil then return end
    local m = sm.monster(fight.id)
    if m == nil or m.number ~= M.SHAMAN then return stop() end
    if fight.wait > 0 then fight.wait = fight.wait - 1 end
    if fight.chain and not leap(fight.chain) then fight.chain = nil end
    if fight.wait == 0 then cast(m) end
end)

return M
