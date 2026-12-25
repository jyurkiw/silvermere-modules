-- The goblins' feud with the farm's bulls: their camps, and who fights whom. The fenced field
-- (bull_yard.lua) and the corn maze (maze/goblins.lua) each have a feud of their own.
--
--   local feud = sm.require('packs.old_trade_road.goblin_feud').new{
--     map = MAP, goblins = { TRIBESMAN, HUNTSMAN },   -- the kinds that hunt the bull, and he them
--     exp = false }                                   -- their kills of each other pay nobody
--   feud.bull = function() return handle or nil end    -- where he is, when there's a bull
--   feud.meek = function() return bool end             -- he's hitting nobody just now
--
--   feud.camp(room, roster, kinds)  -- a camp in room `room`. roster(n, here) lists n kinds to
--                              -- spawn, with the goblins in `here` still standing in it. `kinds` is
--                              -- all it may list, for tools that draw the world: `goblins` if left out
--   feud.camp_hooks()          -- the room hooks a camp's room needs, for its `on`
--   feud.take_sides(b)         -- once a round in the bull's room
--   M.prey = function(b) end   -- for every feud: a player he wants before any goblin
--                              -- (knightly_cloak.lua), or nil
--   feud.prey = function(b) end -- the same for one bull: the maze's, and who carries its corn (maze/corn.lua)
--   feud.bull_enters(b)        -- he has walked into a room
--
-- A player walking into a camp finds 2 to 4 goblins, unless the bull is there: then each has only
-- a 25% chance to have stayed. If a player is there to see him charge into a camp, the whole camp
-- turns out. A feud counts its camps' waits on medium_tick by itself.

-- load sm if not the server for testing
local sm = sm or require('tools.mock_sm.mock_sm')

local M = {}

M.MIN, M.MAX = 2, 4          -- the goblins in a camp
M.STAYED_PCT = 25            -- each one's chance to be there when the bull is
M.CAMP_WAIT = 3              -- minutes before a camp fills again
local SCARED_TICKS = M.CAMP_WAIT * 60 // 3  -- the same wait, in medium ticks

function M.new(t)
  local F = { map = t.map, bull = function() return nil end, meek = function() return false end }
  local kinds = {}
  for _, n in ipairs(t.goblins) do kinds[n] = true end
  local at_war = { wild = true, exp = t.exp }
  -- [room number] = { roster, wait = medium ticks until a scared-off camp fills again, or 0 }
  local camps = {}

  function F.goblins(room)
    local out = {}
    for _, m in ipairs(sm.room.monsters(F.map, room)) do
      if kinds[m.number] then out[#out + 1] = m end
    end
    return out
  end

  -- Who fights whom next round, in the bull's room: he takes a goblin, the same one until it's
  -- dead, and only without one a player. Each goblin takes him or one of the players, evenly.
  function F.take_sides(b)
    local foes, meek = F.goblins(b.room), F.meek()
    local target = b:target()
    local prey = not meek and (M.prey and M.prey(b) or F.prey and F.prey(b)) or nil
    if target and (meek or prey or #foes == 0) then b:stop() end
    -- over whatever else he was after: a spell from somebody else turns him on them
    if prey then b:anger(prey) end
    if #foes == 0 then return end
    if not meek and not prey and not target then b:attack(foes[math.random(#foes)], at_war) end
    local players = #sm.room.players(F.map, b.room)
    for _, g in ipairs(foes) do
      if math.random(players + 1) == 1 then g:attack(b, at_war) else g:stop() end
    end
  end

  -- Spawns `n` of a camp's goblins, each with `pct` percent. `now` passes over the wait after a
  -- kill.
  local function turn_out(room, n, pct, now)
    if n <= 0 then return end
    for _, kind in ipairs(camps[room].roster(n, F.goblins(room))) do
      if math.random(100) <= pct then
        sm.room.spawn(F.map, room, { monster = kind, no_delay = now })
      end
    end
  end

  -- A player walks into a camp.
  local function player_enters(room)
    local camp = camps[room]
    if not camp or camp.wait > 0 or #F.goblins(room) > 0 then return end
    local b = F.bull()
    local here = b ~= nil and b.room == room
    turn_out(room, math.random(M.MIN, M.MAX), here and M.STAYED_PCT or 100, false)
    if here then
      -- those who ran stay away for a while: walking out and in doesn't ask again
      camp.wait = SCARED_TICKS
      F.take_sides(b)
    end
  end

  -- The bull has walked into a room.
  function F.bull_enters(b)
    local room = b.room
    if camps[room] and not F.meek() and #sm.room.players(F.map, room) > 0 then
      turn_out(room, math.random(M.MIN, M.MAX) - #F.goblins(room), 100, true)
    end
    F.take_sides(b)
  end

  function F.camp(room, roster, may)
    camps[room] = { roster = roster, wait = 0 }
    if sm.define.lair then
      sm.define.lair{ map = F.map, room = room, monsters = may or t.goblins, max = M.MAX }
    end
  end

  function F.camp_hooks()
    return {
      after_enter = function(ctx, _)
        if ctx.who.kind == 'player' then player_enters(ctx.room.room) end
      end,
      before_spawn = function(ctx) ctx.arrive = t.arrive or '%s springs up out of the tall grass!' end,
    }
  end

  sm.on('medium_tick', function()
    for _, camp in pairs(camps) do
      if camp.wait > 0 then camp.wait = camp.wait - 1 end
    end
  end)

  return F
end

return M
