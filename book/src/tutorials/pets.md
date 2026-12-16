# A monster of your own: pets

The `pets` pack gives a player a pet: a real monster that follows its owner, fights beside them, and comes back at the next login. The pack doesn't decide how a player *gets* a pet. Other packs do that by calling it, as [the Warden's TAME](warden.md) does. This tutorial shows how to write a pack for other packs to build on, and how to use owned monsters.

You'll use:

- owned monsters: `m:set_owner`, `p:pets()`, `sm.spawn{ owner = p }`
- `sm.saved` records, and `s:update`
- the pet hooks: `owner_attacks`, `owner_attacked`, `pet_attacked`, `pet_died`, `owner_died`, `pet_left_behind`
- `monster_may_attack`, to hold a monster back
- `login`, `logout`, `level_changed` and `monster_loot`
- `m:set_bonus` and `m:set_display_name`
- commands that hand the line on when it isn't theirs

The pack is two scripts: [`pets.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/pets/pets.lua), the pet itself, and [`commands.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/pets/commands.lua), the players' commands.

## 1. A pack for other packs

`pets.lua` returns a table of functions, and that table is how other packs use it:

```lua
local pets = sm.require('packs.pets.pets')
pets.adopt(p, m)          -- m becomes p's pet; any pet p had leaves
```

Everything a pet does once it's owned lives here, so a later way of getting a pet (a leash, a summoning) only has to call `adopt`.

## 2. Settings: a level table

A monster has no level of its own. The pack works one out from its kind's experience value, using a table in `pack.toml`:

```toml
[settings]
levels = [
  { exp = 0, level = 1 },
  { exp = 15, level = 2 },
  { exp = 25, level = 3 },
  # ...
]

[settings.bonus]
per_level_pct = 4       # hit points and damage
accuracy_per_level = 1
max_levels = 10
```

The script checks that the rows rise, and stops the pack with a message if they don't:

```lua
M.LEVELS = S.levels or { { exp = 0, level = 1 } }
do
  local last_exp, last_level = -1, 0
  for i, row in ipairs(M.LEVELS) do
    if math.type(row.exp) ~= 'integer' or math.type(row.level) ~= 'integer'
      or row.exp <= last_exp or row.level < last_level then
      error('pets: settings.levels row ' .. i .. ' needs a whole exp and level, both rising', 0)
    end
    last_exp, last_level = row.exp, row.level
  end
end

function M.level_of(m)
  local exp = m:level_value() or 0
  local level = M.LEVELS[1] and M.LEVELS[1].level or 1
  for _, row in ipairs(M.LEVELS) do
    if exp >= row.exp then level = row.level end
  end
  return level
end
```

## 3. Adopting a monster

```lua
function M.pet_of(p)
  return p:pets()[1]
end

function M.adopt(p, m)
  if m:owner() ~= nil then return false end
  local old = M.pet_of(p)
  if old then leaves(p, old) end
  if not m:set_owner(p) then return false end
  keep(p, { monster = m.number, maxhp = m.maxhp, hp = m.hp, kills = 0, since = p.level })
  M.apply_bonus(p, m)
  return true
end
```

- `m:set_owner(p)` makes the monster the player's. From then on the engine has it follow its owner. It carries nothing and is worth nothing when killed.
- `p:pets()` lists the player's owned monsters. This pack allows one.
- `keep` writes the pet's record to `sm.saved(p).pet`, so it lasts across logoffs. A saved value can be a table.

A pet weaker than its owner gets a bonus that grows with the level gap:

```lua
function M.bonus_for(owner_level, pet_level)
  local gap = math.min(owner_level - pet_level, M.BONUS.max_levels)
  if gap <= 0 then return nil end
  local pct = gap * M.BONUS.per_level_pct
  return { hp_pct = pct, damage_pct = pct, accuracy = gap * M.BONUS.accuracy_per_level }
end

function M.apply_bonus(p, m)
  m:set_bonus(M.bonus_for(p.level, M.level_of(m)))
end
```

`m:set_bonus(nil)` takes a bonus off. A `level_changed` hook calls `apply_bonus` again, so the bonus follows the owner's level.

## 4. Changing a saved record

Reading `sm.saved(p).pet` gives a copy. Changing the copy saves nothing. `update` changes it in place:

```lua
function M.update(p, f)
  if record(p) == nil then return end
  sm.saved(p):update('pet', function(rec) f(rec); return rec end)
end
```

## 5. Coming and going

At logoff the engine takes the pet out of the world, so the pack keeps its hit points first. At login it spawns the pet again, owned:

```lua
sm.on('logout', function(p)
  local m = M.pet_of(p)
  if m then M.update(p, function(rec) rec.hp = base_hp(m, rec) end) end
end)

sm.on('login', function(p)
  local rec = record(p)
  if rec == nil or M.pet_of(p) then return end
  local m = sm.spawn{ monster = rec.monster, owner = p, hp = rec.hp }
  if m == nil then return end
  if rec.name then m:set_display_name(rec.name) end
  M.apply_bonus(p, m)
end)
```

`base_hp` stores the hit points without the bonus, as a share of the maximum. That way a pet that comes back with a different bonus keeps the same proportion of its health.

The rest of a pet's life is a hook each:

```lua
sm.on('pet_died', function(m, killer)           -- gone for good
  local p = m:owner()
  if p == nil then return end
  p:tell('Your pet ' .. m.name .. ' has died.')
  keep(p, nil)
end)

sm.on('owner_died', function(p, list)           -- it wanders off
  for _, m in ipairs(list) do leaves(p, m) end
end)

sm.on('pet_left_behind', function(m, p)         -- no room to follow: wait, catch up later
  return p ~= nil
end)
```

## 6. Fighting

A pet attacks what its owner attacks. When nothing its owner is attacking is in the room, it attacks a monster that's attacking its owner. When it's fighting nothing, it attacks whatever attacks it.

```lua
sm.on('owner_attacks', function(p, target)
  local m = M.pet_of(p)
  if m and beside(m, target) then set_on(m, target) end
end)

sm.on('owner_attacked', function(p, attacker)
  local m = M.pet_of(p)
  if m == nil then return end
  local t = owners_target(p, m)
  if t then
    set_on(m, t)
  elseif beside(m, m:target()) == nil and beside(m, attacker) then
    m:attack(attacker)
  end
end)

sm.on('pet_attacked', function(m, attacker)
  if beside(m, m:target()) == nil and beside(m, attacker) then m:attack(attacker) end
end)
```

`m:attack(t)` sets the pet on a monster. `beside` makes sure the target is still alive and in the pet's room.

The game has two more ways a monster turns on a player by itself:
- **The free swing:** one monster in the room may take a swing at a player walking out.
- **Watching:** HIDE, SNEAK, CLOSE and LOCK ask whether a monster in the room would attack.

A pet with an evil alignment passes both of the game's tests, so it would bite its own owner on the way out. `monster_may_attack` lets the pack hold it back. Returning `false` refuses; any other answer leaves it to the game:

```lua
sm.on('monster_may_attack', function(m, p, why)
  if m:owner() ~= nil then return false end
end)
```

`why` is `"free"` or `"watching"`. A pack that wants an unruly pet could let it through now and then.

A pet's kills go to its owner. `monster_loot` gets the pet that made the kill, so the pack counts it on the record:

```lua
sm.on('monster_loot', function(dead, killer, pet)
  if pet == nil or killer == nil then return end
  M.update(killer, function(rec) rec.kills = (rec.kills or 0) + 1 end)
end)
```

## 7. Commands

`commands.lua` adds COMPANION (the pet's sheet), NAME COMPANION, FREE, and PET, SCRATCH and BELLYRUB, and the HELP COMPANION topic that explains them. The topic is built where the `name_max` setting is read, so the limit it quotes is always the one the server uses. Two patterns are worth copying.

**Hand the line on when it isn't yours.** NAME is a stock word too, so the command takes only `name companion ...` and returns `false` for anything else:

```lua
sm.command{
  word = 'name', min = 4,
  run = function(p, words, rest)
    local what, name = rest:match('^(%S+)%s*(.-)%s*$')
    if what == nil or #what < 4 or not starts('companion', what) then
      return false
    end
    -- ... check the name, then:
    pets.update(p, function(rec) rec.name = name end)
    m:set_display_name(name)
    return true
  end,
}
```

PET without a pet, or naming something else, returns `false` the same way, so the stock socials still work.

**Text in settings.** The social lines are in `pack.toml`, per monster kind, with a default:

```toml
[settings.socials.default]
pet = { you = "You pet {pet}. It leans into your hand.", room = "{owner} pets {pet}." }

[settings.socials."giant rat"]
pet = { you = "You stroke {pet}. Its whiskers twitch.", room = "{owner} strokes {pet}." }
```

A sysop can add a kind's lines without touching the script.

## 8. Testing it

The tests are in [`systems/pets/tests/`](https://github.com/jyurkiw/silvermere-modules/tree/main/systems/pets/tests):

- **`core.rs`**: levels from experience, adopting and the bonus, bad settings, one pet at a time, logoff and login, and a pet dying or outliving its owner.
- **`fighting.rs`**: what a pet attacks, and its kills counting on its record.
- **`commands.rs`**: the sheet, naming, FREE, the socials per kind, and a name longer than the settings allow.
