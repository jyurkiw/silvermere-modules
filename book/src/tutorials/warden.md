# Settings and another pack: the Warden

The Warden is a fighter who tames a beast and fights beside it. It builds on the `pets` pack, which does the work of owning a monster, so this tutorial is about using another pack, reading a pack's settings, and gear rules that change with level.

You'll use:

- `depends` and `sm.require`: calling another pack's functions
- `[settings]` and `sm.settings()`: values a sysop can tune, checked at load
- `can_use` and tags on stock items: gear rules by level and weapon
- `swing`, `cast` and `round_tick`: an action that takes the round
- the `rested` hook

The pack has three scripts: [`warden.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/classes/warden/warden.lua) (the class and its gear), [`tame.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/classes/warden/tame.lua) (the TAME command) and [`companion.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/classes/warden/companion.lua) (healing at rest).

## 1. The manifest and its settings

```toml
name = "warden"
version = "0.1.0"
description = "The Warden: a fighter who tames the beasts around it and fights beside them"
requires = ">=1"
depends = [
  { name = "pets", source = "jyurkiw/silvermere-modules:systems/pets" },
  { name = "help_format", source = "jyurkiw/silvermere-modules:tools/help_format" },
]

[settings]
tameable = [
  "giant rat", "filthbug", "lashworm", "carrion beast",
  "dire wolf", "silverfish", "dragonfish",
]
rest_multiplier = 3

[settings.odds]
base_pct = 50
per_level_pct = 5
max_pct = 90
```

- `depends = ["pets"]` loads `pets` first. The Warden won't load without it.
- `[settings]` is anything you want a sysop to be able to change without editing the script. A sysop edits these numbers in `pack.toml` and restarts.

## 2. Reading settings, and refusing bad ones

```lua
local S = sm.settings()

M.TAMEABLE = {}
for i, name in ipairs(S.tameable or {}) do
  if type(name) ~= 'string' then
    error('warden: settings.tameable entry ' .. i .. ' must be a monster name', 0)
  end
  M.TAMEABLE[name:lower()] = true
end

M.ODDS = S.odds or {}
for _, k in ipairs({ 'base_pct', 'per_level_pct', 'max_pct' }) do
  local v = M.ODDS[k]
  if math.type(v) ~= 'integer' or v < 0 or v > 100 then
    error('warden: settings.odds.' .. k .. ' must be a whole number from 0 to 100', 0)
  end
end
```

Check settings when the script loads. An `error` at load stops the pack with that message, so a typo in the config shows up at startup and not halfway through a fight. The `0` leaves Lua's file and line off the message.

## 3. Using another pack

```lua
local pets = sm.require('packs.pets.pets')
local warden = sm.require('packs.warden.warden')
```

`sm.require('packs.<pack>.<script>')` returns the table a script returned. That works for another pack's scripts and for the pack's own: `tame.lua` uses `warden.is_warden` from `warden.lua`, and `pets.adopt`, `pets.pet_of` and `pets.level_of` from the pets pack.

## 4. Gear by level

The class record allows everything up to scale mail. A `can_use` hook narrows it: leather to start, chain from level 10, and scale from level 20. The steps are data:

```lua
M.ARMOUR_STEPS = {
  { level = 1, heaviest = 'StuddedRigidLeather', words = 'leather' },
  { level = 10, heaviest = 'Chainmail', words = 'chainmail' },
  { level = 20, heaviest = 'Scalemail', words = 'scalemail' },
}
```

`M.armour_refusal(level, armour_type)` returns a line like "You may not wear chainmail until level 10.", or nil when the armour is allowed.

## 5. Gear by tag

Wardens fight with two-handed weapons and bows. Stock has no "ranged" weapon type, so the small `ranged_weapons` pack, which the Harrier uses too, tags the stock bows, crossbows and slings:

```lua
-- items/ranged_weapons/ranged_weapons.lua
M.RANGED = { 208, 591, 592, 610, 623, 624, 625, 626, 632, 1201, 1229, 1476, 1486, 1644, 1907, 1913 }
for _, n in ipairs(M.RANGED) do
  sm.define.item{ change = n, tags = { 'ranged' } }
end
```

The Warden depends on that pack and reads the tag:

```lua
local TWO_HANDED = { TwoHandBlunt = true, TwoHandSharp = true }

function M.may_wield(it)
  return TWO_HANDED[it.weapon_type] == true or it:has_tag('ranged')
end

sm.on('can_use', function(p, item, how)
  if not is_warden(p) then return end
  local it = sm.item(item)
  if how == 'wield' then
    if not M.may_wield(it) then
      return 'Wardens fight with two-handed and ranged weapons only.'
    end
  elseif how == 'wear' and it.armour_type ~= nil then
    return M.armour_refusal(p.level, it.armour_type)
  end
end)
```

Any pack can check for `ranged` too. A tag is just a label until a script reads it.

## 6. An action that takes the round

TAME is tried in place of the Warden's attacks. The command leaves a note in `sm.session(p)`, and three hooks enforce it:

```lua
local function tried(p) return sm.session(p).tamed end

-- no swings in the round after a tame
sm.on('swing', function(p, m, n)
  if n == 1 and warden.is_warden(p) and tried(p) then return false end
end)

-- no cast after a tame, and no tame after a cast by hand
sm.on('cast', function(p, m, spell, c)
  if not warden.is_warden(p) then return end
  if tried(p) then
    if not c.auto then p:tell('You have already spent this round taming.') end
    return false
  end
  if not c.auto then sm.session(p).cast = true end
end)

-- a new round clears both
sm.on('round_tick', function()
  for _, p in ipairs(sm.players()) do
    if warden.is_warden(p) then
      local st = sm.session(p)
      st.tamed, st.cast = nil, nil
    end
  end
end)
```

## 7. The TAME command

```lua
sm.command{
  word = 'tame', min = 4,
  allow = warden.is_warden,
  run = function(p, words, rest)
    if rest == '' then p:tell('Tame what?') return true end
    local m = find_here(p, rest)
    if m == nil then p:tell("You don't see " .. rest .. ' here.') return true end
    -- ... already tried, already cast, or in someone else's fight ...
    local chance = M.tameable(m) and M.chance(p.level, pets.level_of(m))
    if not chance then
      p:tell(the(m) .. ' ignores your offer of friendship.', 'red')
      return true
    end
    sm.session(p).tamed = true
    local name = m.name
    if math.random(1, 100) <= chance and pets.adopt(p, m) then
      p:tell('The ' .. name .. ' accepts your friendship.')
      p:say_room('The ' .. name .. ' accepts ' .. p.name .. "'s friendship.")
    else
      p:tell('The ' .. name .. ' snarls and attacks you!')
      m:anger(p)
    end
    return true
  end,
}
```

- `M.tameable` checks the settings list. It also refuses any monster the stock charm rules mark as never charmable (`charm_level` 999 and above), whatever the list says.
- `M.chance` is the odds from the settings: 50%, plus 5% for each level the beast is below the Warden, up to 90%.
- `M.busy` turns away a monster that's someone's pet, or in another player's fight.
- `pets.adopt(p, m)` makes the monster the player's pet. Everything a pet does from then on is the pets pack's job.
- `m:anger(p)` makes the monster attack the player.

## 8. Healing at rest

The `rested` hook fires on each of a resting player's heal ticks. The Warden's pet, in the same room, heals at the same time:

```lua
sm.on('rested', function(p)
  if not warden.is_warden(p) then return end
  local m = pets.pet_of(p)
  if m == nil or m.room ~= p.room or m.map ~= p.map then return end
  if m.hp < m.maxhp then m:heal(m.hpregen * M.REST_MULTIPLIER) end
end)
```

## 9. Testing it

The tests are in [`classes/warden/tests/`](https://github.com/jyurkiw/silvermere-modules/tree/main/classes/warden/tests):

- **`definitions.rs`**: the class record, the tagged bows, and the armour steps, called straight from Lua.
- **`gear.rs`**: armour by level, and two-handed and tagged weapons.
- **`tame.rs`**: the odds, the beasts that ignore you, busy monsters, the round a tame takes, and a new pet sending the old one away.
- **`rest.rs`**: the pet healing while the Warden rests, and not when it's elsewhere.
