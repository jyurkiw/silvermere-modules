-- The warlock weapon enchants' shared parts (design/enchants.md):
--
--   * M.sell(id, shops): puts an enchant's scroll in more shops. The enchants themselves, their
--     lines and their scrolls are JSON files (spells/, items/)
--   * M.on(p, id): whether the enchant is on the player
--   * procs: the short buffs an enchant's blows give, counted in combat rounds, that the
--     warlock's attack spells consume

local M = {}

-- the Warlock class, and the stock spells the enchants work with
M.WARLOCK = 11
M.FROST_JET = 5
M.LIGHTNING_BOLT = 8
M.SUNBOLT = 56
M.ELDRITCH_BOLT = 136
M.METEOR_SWARM = 285
M.DRAGONFIRE = 288

-- shops
M.AIKEN = 9           -- Mage Spell Shop, Silvermere
M.NEWHAVEN = 48       -- Newhaven Spell Shop
M.BLUE_TOWER = 174    -- Jorah's Mage Spells, Blue Tower
M.AGED_TITAN = 75     -- Very Powerful Spells, the aged titan in the Ancient Keep
-- the grizzled warlock's own shop, in the Arena Entrance (grizzled_warlock.lua): every
-- enchant's scroll. Aiken (9) is too full for them beside other packs' scrolls.
M.GRIZZLED_ROOM = { map = 1, room = 203 }

--- Puts enchant `id`'s scroll in those of the game's own shops too.
function M.sell(id, shops)
  for _, shop in ipairs(shops) do
    sm.define.shop{ change = shop, items = { sm.id.item(id .. '_scroll') } }
  end
end

--- Whether enchant `id` is on the player.
function M.on(p, id) return p:has_spell(sm.id.spell(id)) ~= nil end

--- The pack's settings for one enchant, every number checked.
function M.settings(name, keys)
  local s = (sm.settings() or {})[name] or {}
  for _, k in ipairs(keys) do
    local v = s[k]
    if math.type(v) ~= 'integer' or v < 0 then
      error('warlock_weapon_enchants: settings.' .. name .. '.' .. k
        .. ' must be a whole number, 0 or more', 0)
    end
  end
  return s
end

-- ------------------------------------------------------------------ procs

-- proc name -> { off = line told when it runs out, ran_out = function(p) or nil }
local PROCS = {}

--- Registers a proc, the line told when it runs out unused, and what else happens then
--- (`ran_out(p)`, optional).
function M.proc_kind(name, off, ran_out) PROCS[name] = { off = off, ran_out = ran_out } end

local function procs(p)
  local st = sm.session(p)
  st.procs = st.procs or {}
  return st.procs
end

--- Gives the player proc `name` for `rounds` combat rounds, or sets one they have back to
--- `rounds`. True when it's new.
function M.proc(p, name, rounds)
  local list = procs(p)
  local fresh = list[name] == nil
  list[name] = rounds
  return fresh
end

--- Whether the player has proc `name`.
function M.has_proc(p, name) return procs(p)[name] ~= nil end

--- Uses proc `name` up: true when the player had it.
function M.consume(p, name)
  local list = procs(p)
  if list[name] == nil then return false end
  list[name] = nil
  return true
end

-- each combat round counts the procs down; one that runs out says so
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    local list = sm.session(p).procs
    if list then
      for name, left in pairs(list) do
        if left <= 1 then
          list[name] = nil
          local k = PROCS[name]
          if k and k.off then p:tell(k.off) end
          if k and k.ran_out then k.ran_out(p) end
        else
          list[name] = left - 1
        end
      end
    end
  end
end)

return M
