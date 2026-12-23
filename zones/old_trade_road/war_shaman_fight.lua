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
-- What he shares with the goblin war-shaman of the corn maze (maze/heart.lua), the start, the wait and
-- the poison bolt, is shaman_fights.lua.
--
-- The chain is kept here, in Lua. The spell on the charged player only shows them they have it.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local shamans = sm.require('packs.old_trade_road.shaman_fights')

local M = {}

M.MAP = sm.id.map('old_trade_road')
M.SHAMAN = sm.require('packs.old_trade_road.monsters.orc_war_shaman')
M.BODYGUARD = sm.require('packs.old_trade_road.monsters.orc_bodyguard')

-- the rounds a chain lasts: the cast and 4 leaps
M.ROUNDS = 5
-- the lightning: stock frost jet's damage before its caster's level counts
M.MIN, M.MAX = 8, 14
-- what each leap adds to the most it can do
M.GROWS = 2

-- The stock spell the ones here are made like: elemental chaos, a damage spell at one target with no
-- magic resistance roll.
local UNRESISTED = 30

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

-- The charge is the usual do-nothing effect, with its lines: as it ends, nothing, and as it
-- starts.
sm.define.message { id = 'lightning_quiet', texts = { '', '', '' } }
sm.define.message { id = 'lightning_charge_lines', texts = {
    'Your skin stops crackling.', '',
    'Lightning crackles over your skin, looking for a way out!',
} }
sm.define.spell {
    id = 'lightning_charge', like = UNRESISTED, name = 'lightning charge', short = 'wchg',
    magic = 'Mon-0', element = 'lightning', msgnum = sm.id.message('lightning_quiet'),
    duration = shamans.FAILSAFE, minval = 0, maxval = 0, mana = 0,
    abilities = {
        { name = 'Dodge', value = 0 },
        { name = 'DescMsg', value = sm.id.message('lightning_charge_lines') },
    },
}

M.CHAIN = sm.id.spell('chain_lightning')
M.CHARGE = sm.id.spell('lightning_charge')

-- the fight (shaman_fights.lua), and in it `chain`: nil, or { holder = the charged player's id,
-- room = where they were last seen, fell = they died there, hits = how many so far }
local fight

local function shrine() return sm.id.room('shadowy_shrine', M.MAP) end

local targets, pick = shamans.targets, shamans.pick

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
    local chain = fight.now and fight.now.chain
    if chain and ctx.how == 'death' and p.id == chain.holder then
        chain.room, chain.fell = ctx.room.room, true
    end
end)

-- ---------------------------------------------------------------- the fight

fight = shamans.new {
    shaman = M.SHAMAN, room = shrine,
    guards = { M.BODYGUARD, M.BODYGUARD, M.BODYGUARD },
    call = 'The orc war-shaman bellows for his guards!',
    casts = {
        { spell = M.CHAIN, when = ('every %d rounds, with two or more players in his room; it then leaps between players for %d more rounds')
            :format(shamans.WAIT, M.ROUNDS - 1) },
        { spell = M.CHARGE, when = 'on whoever the chain lightning struck last' },
        { spell = shamans.BOLT, when = ('every %d rounds, with one player in his room'):format(shamans.WAIT) },
        { spell = shamans.VENOM, when = shamans.VENOM_WHEN },
    },
    each_round = function(now)
        if now.chain and not leap(now.chain) then now.chain = nil end
    end,
    cast = function(now, m, here)
        local p = pick(here)
        if #here == 1 then return shamans.poison_bolt(m, p) end
        local room = p.room
        local _, how = m:cast(M.CHAIN, p)
        if how == 'applied' then
            now.chain = { hits = 1 }
            charge(now.chain, p)
        elseif how == 'killed' then
            now.chain = { holder = p.id, room = room, fell = true, hits = 1 }
        end
    end,
    over = function(now, by_another)
        if not now.chain then return end
        uncharge(now.chain)
        if not by_another then sm.room.tell(M.MAP, now.chain.room, 'The lightning gutters out.', 'cyan') end
    end,
}

return M
