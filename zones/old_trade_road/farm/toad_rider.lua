-- The goblin bog warlock's fight (design/farm.md), in the middle of the pond:
--
--   * He tries a lightning bolt after nearly half of the toad's rounds, and it nearly always fizzles.
--   * Beaten, he doesn't die: the toad throws him, and the two are monsters of their own.
--   * The toad eats him: its next bites are his, can't miss and swallow him whole. No blow of a player's
--     lands on him first. If the toad is killed before its next round, it takes him with it.
--   * Then there's only the toad to finish, and it leaves what he had: his purse and a fine weapon.
--
-- Returns busy(): whether any of it is going on in the room, so no second one comes.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local P = sm.require('packs.old_trade_road.monsters.pond_warlock')
local WEAPONS = sm.require('packs.old_trade_road.farm.etched_weapons')

local BOLT_PCT = 15        -- of the bolts he tries, those that work

local MAP = sm.id.map('old_trade_road')
local M = {}
local EATS = { wild = true, exp = false, unseen = true }

local function find(room, kind)
    for _, m in ipairs(sm.room.monsters(MAP, room)) do
        if m.number == kind then return m end
    end
end

sm.on('monster_cast', function(m, _, spell, c)
    if spell == P.BOLT and m.number == P.WARLOCK and c.kind == 'spells' then c.chance_add = BOLT_PCT - 100 end
end)

local function throw(room)
    sm.room.tell(MAP, room, 'The warlock leaves the saddle, turns over twice in the air, and lands in the mud!', 'yellow')
    local toad = sm.room.spawn(MAP, room, { monster = P.TOAD, no_delay = true, crowd = true })
    local goblin = sm.room.spawn(MAP, room, { monster = P.THROWN, no_delay = true, crowd = true })
    if toad and goblin then toad:attack(goblin, EATS) end
end

sm.room.on('before_spawn', { map = MAP }, function(ctx)
    if ctx.monster == P.TOAD then ctx.arrive = 'The %s turns round, slowly, to see where he went.' end
    if ctx.monster == P.THROWN then ctx.arrive = 'A %s sits up, and says, "Good toad. Nice toad."' end
end)

sm.on('hit_roll', function(attacker, defender, r)
    if defender.number == P.THROWN then r.hit = attacker.number == P.TOAD end
end)
sm.on('damage_roll', function(attacker, defender, r)
    if defender.number == P.THROWN and attacker.number == P.TOAD then r.damage = defender.maxhp end
end)

sm.on('monster_loot', function(m)
    if m.map ~= MAP then return end
    if m.number == P.WARLOCK then
        throw(m.room)
    elseif m.number == P.TOAD then
        local goblin = find(m.room, P.THROWN)
        if goblin then
            sm.room.tell(MAP, m.room, 'With its last breath the toad\'s tongue shoots out, and the goblin is gone.', 'yellow')
            goblin:despawn('eaten')
        end
        sm.room.tell(MAP, m.room, 'Something heavy slides out of its mouth, dripping.', 'yellow')
        m:drop(WEAPONS[math.random(#WEAPONS)])
    end
end)

local room     -- the boss's room, once the rooms have their numbers

function M.busy() return room ~= nil and (find(room, P.TOAD) or find(room, P.THROWN)) ~= nil end

function M.ready(number) room = number end

-- after a restart the toad has forgotten its dinner
sm.on('round_tick', function()
    local goblin = room and find(room, P.THROWN)
    if not goblin then return end
    local toad = find(room, P.TOAD)
    if not toad then
        goblin:despawn('nobody left to eat him')
    elseif not toad:target() then
        toad:attack(goblin, EATS)
    end
end)

return M
