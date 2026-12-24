-- What the march's bosses share: a round of the fight for the boss's own script, while there's somebody in the room with it.
--
--   fight.on{ boss = 'paymaster', room = 'pay_table', round = function(f) ... end }
--
-- `f` has the monster `m`, the `players` in the room, `n` (rounds since somebody came in), and whatever the script puts on it. It's forgotten, and the
-- fight begins again, once there's nobody there.

local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local kit = sm.require('packs.winter_march.kit')
local make = sm.require('packs.winter_march.monsters.make')
local zone = kit.zone

local M = {}

local Fight = {}
Fight.__index = Fight

function Fight:tell(text, colour, except) sm.room.tell(self.m.map, self.m.room, text, colour, except and { except = except }) end
function Fight:one() return self.players[math.random(#self.players)] end
function Fight:below(share) return self.m.hp < self.m.maxhp * share end
function Fight:named(name) for _, p in ipairs(self.players) do if p.name == name then return p end end end

function Fight:count(kind)
    local n = 0
    for _, o in ipairs(sm.room.monsters(self.m.map, self.m.room)) do if o.number == kind then n = n + 1 end end
    return n
end

--- `n` more of a kind come, and go for somebody.
function Fight:call(id, n)
    local came = 0
    for _ = 1, n do
        local o = sm.room.spawn(self.m.map, self.m.room, { monster = sm.id.monster(id), no_delay = true, crowd = true })
        if o then o:anger(self:one()); came = came + 1 end
    end
    dbg.log('winter_march', 'boss', 'info', '%s calls %d of %d', self.m.kind_name, came, n)
    return came
end

--- Hurts somebody for a share of their hit points, and says so; with no `element` nothing resists it. Returns what it did.
function Fight:hurt(p, share, element, line)
    local dealt = p:damage{ amount = math.max(1, math.floor(p.maxhp * share)), element = element }
    p:tell(line:format(dealt), 'red')
    return dealt
end

--- Whether this happens now, for the first time in the fight.
function Fight:once(what)
    if self.done[what] then return false end
    self.done[what] = true
    return true
end

--- Every `n` rounds, from round `from`.
function Fight:every(n, from) return self.n >= (from or n) and (self.n - (from or n)) % n == 0 end

--- The first time that it's under each of these shares of its hit points.
function Fight:falls(...)
    for _, share in ipairs{ ... } do if self:below(share) and self:once('under' .. share) then return share end end
end

function M.on(o)
    local going
    local room, boss = zone:room(o.room), sm.id.monster(o.boss)
    sm.room.on('tick', { map = zone.map, rooms = { room } }, function()
        local players, m = {}, nil
        for _, p in ipairs(sm.room.players(zone.map, room)) do if p.hp > 0 then players[#players + 1] = p end end
        for _, x in ipairs(sm.room.monsters(zone.map, room)) do if x.number == boss then m = x break end end
        if not m or #players == 0 then
            going = nil
            return
        end
        if not going or going.id ~= m.id then
            going = setmetatable({ id = m.id, n = 0, done = {} }, Fight)
            dbg.log('winter_march', 'boss', 'info', '%s: a fight begins, with %d', m.kind_name, #players)
        end
        going.m, going.players, going.n = m, players, going.n + 1
        o.round(going)
    end)
    -- the fight a player's in, for a command given in it
    return function(p)
        if going and p.map == zone.map and p.room == room then return going end
    end
end

--- Words said in a fight: `run(f, p, words)` when the player's in the fight, or the word is the game's.
function M.word(words, fighting, run)
    for _, w in ipairs(words) do
        sm.command{ word = w, min = #w, run = function(p, said)
            local f = fighting(p)
            if not f then return false end
            return run(f, p, said)
        end }
    end
end

M.HOLD = make.hold('white_hold', 'white hold', 'wmwh', 2, 'You can\'t feel anything below the neck, and it\'s a relief. You can\'t move.', 'Your heart gives a great thump, like somebody at a door. You can move.')

return M
