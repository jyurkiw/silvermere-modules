-- The warlock weapon enchants' shared parts (design/enchants.md):
--
--   * M.define{...}: an enchant's lasting spell, its lines (and its own cast message, if
--     it has one), its scroll and the shops that sell it
--   * M.on(p, id): whether the enchant is on the player
--   * procs: the short buffs an enchant's blows give, counted in combat rounds, that the
--     warlock's attack spells consume

local M = {}

-- the Warlock class, and the stock records the enchants copy or work with
M.WARLOCK = 11
M.BLUR = 129          -- spell: the self buff the enchant spells copy
M.BLUR_SCROLL = 373   -- item: the scroll the enchant scrolls copy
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
M.ALL = { 'flametongue', 'shock_strike', 'shining_strike', 'athame', 'accretion_blade',
          'wyrmtongue' }

--- Defines an enchant: `id`, `name`, `short`, `level`, `mana`, `rounds` (its duration),
--- `desc` (up to 2 lines), `on` and `off` (the lines as it starts and ends), `cost` and
--- `currency` (its scroll's price) and `shops`. `cast_texts` (optional) replaces the cast
--- lines: the caster's, the target's and the room's.
function M.define(e)
  local lines = e.id .. '_lines'
  sm.define.message{ id = lines, texts = { e.off, '', e.on } }
  local msgnum
  if e.cast_texts then
    sm.define.message{ id = e.id .. '_cast', texts = e.cast_texts }
    msgnum = sm.id.message(e.id .. '_cast')
  end
  sm.define.spell{
    id = e.id, like = M.BLUR, name = e.name, short = e.short, desc = e.desc,
    level = e.level, mana = e.mana, duration = e.rounds, magery = 'Mage', magelvl = 2,
    msgnum = msgnum,
    -- the work is all in the scripts: blur's dodge, of nothing, only holds the slot
    minval = 0, maxval = 0,
    abilities = { { name = 'Dodge' }, { name = 'DescMsg', value = sm.id.message(lines) } },
  }
  local scroll = e.id .. '_scroll'
  sm.define.item{
    id = scroll, like = M.BLUR_SCROLL, name = 'scroll of ' .. e.name,
    cost = e.cost, currency = e.currency, classes = { M.WARLOCK },
    abilities = { { name = 'LinkSpell', value = sm.id.spell(e.id) } },
  }
  for _, shop in ipairs(e.shops) do
    sm.define.shop{ change = shop, items = { sm.id.item(scroll) } }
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
