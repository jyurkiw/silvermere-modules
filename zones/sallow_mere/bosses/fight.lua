-- What the mere's bosses share: a round of the fight for the boss's own script, while there's somebody in the room with it.
--
--   fight.on{ boss = sm.id.monster('the_dowager'), room = 'dowagers_hall', round = function(f) ... end }
--
-- `f` has the monster `m`, the `players` in the room, `n` (rounds since somebody came in), and whatever the script puts on it. It's
-- forgotten, and the fight begins again, once there's nobody there. f:tell(text, colour), f:one() (a player at random),
-- f:call(kind, n) (n more of a kind, who go for somebody), f:count(kind), f:below(share).

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')
local dbg = sm.require('packs.debugger.debugger')
local zone = sm.require('packs.sallow_mere.zone')

local M = {}

local Fight = {}
Fight.__index = Fight

function Fight:tell(text, colour) sm.room.tell(self.m.map, self.m.room, text, colour) end
function Fight:one() return self.players[math.random(#self.players)] end
function Fight:below(share) return self.m.hp < self.m.maxhp * share end

function Fight:of(kind)
    local out = {}
    for _, o in ipairs(sm.room.monsters(self.m.map, self.m.room)) do if o.number == kind then out[#out + 1] = o end end
    return out
end
function Fight:count(kind) return #self:of(kind) end

function Fight:call(kind, n)
    local came = 0
    for _ = 1, n do
        local o = sm.room.spawn(self.m.map, self.m.room, { monster = kind, no_delay = true, crowd = true })
        if o then
            o:anger(self:one())
            came = came + 1
        end
    end
    dbg.log('sallow_mere', 'boss', 'info', '%s calls %d of %d', self.m.kind_name, came, n)
    return came
end

--- Whether this happens now, for the first time in the fight.
function Fight:once(what)
    if self.done[what] then return false end
    self.done[what] = true
    return true
end

--- Every `n` rounds, from round `from`.
function Fight:every(n, from) return self.n >= (from or n) and (self.n - (from or n)) % n == 0 end

function M.on(o)
    local going
    local room = zone:room(o.room)
    sm.room.on('tick', { map = zone.map, rooms = { room } }, function()
        local players, m = {}, nil
        for _, p in ipairs(sm.room.players(zone.map, room)) do if p.hp > 0 then players[#players + 1] = p end end
        for _, x in ipairs(sm.room.monsters(zone.map, room)) do if x.number == o.boss then m = x break end end
        if not m or #players == 0 then
            if going and o.over then o.over(going) end
            going = nil
            return
        end
        if not going or going.id ~= m.id then
            going = setmetatable({ id = m.id, n = 0, done = {} }, Fight)
            dbg.log('sallow_mere', 'boss', 'info', '%s: a fight begins, with %d', m.kind_name, #players)
        end
        going.m, going.players, going.n = m, players, going.n + 1
        o.round(going)
    end)
    -- for a command given in the fight
    return function() return going end
end

--- A command that means something only to who's in the fight: M.word{ fighting, words = { 'roll' }, things = { ... } or nil, run = fn(f, p, thing) }.
--- With `things` the last word has to be one of them. Anywhere else the word is the game's own.
function M.word(fighting, o)
    for _, w in ipairs(o.words) do
        sm.command{ word = w, min = math.min(#w, 4), run = function(p, words)
            local f = fighting()
            if not f or p.map ~= f.m.map or p.room ~= f.m.room then return false end
            local thing = (words[#words] or ''):lower():gsub('%p', '')
            if o.things and not o.things[thing] then return false end
            return o.run(f, p, thing)
        end }
    end
end

return M
