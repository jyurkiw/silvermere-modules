<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# sm.room

## sm.room.on

Runs your function when somebody enters or leaves a room, each combat round there, or before a monster is made in it.

```lua
sm.room.on(event, filter, fn)
```

Tier: Call it while your pack loads. Your function then runs at the Action tier, and a `tick` at the Event tier.

Parameters (`?`: may be left out):
- `event: 'before_enter'|'after_enter'|'before_exit'|'after_exit'|'tick'|'before_spawn'` What to wait for. The table of events below says when each comes.
- `filter: RoomFilter` Which rooms, and who.
- `fn: fun(ctx: RoomHookCtx, who: Player|Monster|nil): boolean|string|nil` Your function. `ctx` says what happened, and `who` is the player's handle, or `nil`.

The filter (`?`: may be left out):
- `map?: integer` The map, by number: `sm.id.map('name')`. Give this or `maps`.
- `maps?: integer[]` Several maps.
- `rooms?: integer[]` Only these rooms, by number: `{ sm.id.room('den', MAP) }`. Every room of the map when left out.
- `room_type?: string` Only rooms of this type: `'Lair'`, `'Shop'`, `'Arena'` and so on, in any case.
- `who?: 'player'|'monster'` Only what this sets off. For `tick`, only while one of them is in the room.

What `ctx` holds (`?`: may be nil):
- `event: string` The event's name.
- `room: table` The hooked room: `ctx.room.map` and `ctx.room.room`.
- `from?: table` Where they came from, `{ map, room }`, when entering.
- `to?: table` Where they're going, `{ map, room }`, when leaving.
- `how?: 'walk'|'teleport'|'respawn'|'death'` How they came or went. A dead player leaves by `'death'` and arrives by `'respawn'`.
- `dir?: string` In `before_exit`, the way they're going: `'north'`.
- `forced: boolean` `true` for an arrival that can't be refused.
- `who?: table` `{ kind, id }`: `kind` is `'player'` or `'monster'`.
- `reason?: string` In `before_spawn`, why it's being made: `'pass'` (the game's own spawning), `'lair'`, `'specmon'`, `'preload'` (the start), `'script'`, `'summon'`, `'sysop'` or `'action'`.
- `monster?: integer` In `before_spawn`, the kind's number. Set another to have that kind made instead.
- `refuse?: boolean` In `before_spawn`, set this to `true` and nothing is made.
- `arrive?: string` In `before_spawn`, set this to the line the room sees. `%s` is the monster's name.

Returns: Nothing. What your function returns matters only for `before_enter` and `before_exit`: `false` refuses a walk, and a string refuses it and is told to the player. Anything else lets it go on. For `before_enter`, the stock line "You are not permitted in that room!" follows yours.

Rules:

| Event | When | `who` |
|---|---|---|
| `before_enter` | before a player comes in | the player |
| `after_enter` | once they're in and have seen the room | the player |
| `before_exit` | before a player walks out | the player |
| `after_exit` | once they've gone | the player |
| `tick` | each combat round, while a player or a monster is in the room | `nil` |
| `before_spawn` | before a monster is made in the room, whatever makes it | `nil` |

- **Only a walk can be refused.** A teleport, a summons or a respawn runs `before_enter` with `ctx.forced`, and goes ahead whatever you return.
- **Only players set off the four enter and exit events.** A monster that wanders in runs none of them.
- **Every hook runs,** in the order they were registered, even after one has refused. Two that refuse with a line both tell it.
- **`before_spawn` hooks share one `ctx`,** so a later hook sees what an earlier one set. The room's and the kind's limits are checked again after them.
- **Hooks that move people** set off the hooks of the rooms they move to, up to 8 deep. Past that the move goes ahead without hooks, and the server logs it.
- **A hook that fails** is logged and skipped, and the game goes on as if it weren't there.
- **For a room you define yourself,** `on = { before_enter = function(ctx, p) ... end }` in its definition does the same, and needs no filter.

Mistakes to avoid:

**Writing `room = DEN`** The filter has `rooms`, a list. It has no `room`, and an unknown name is ignored without a word, so the hook runs for **every room of the map**. Write `rooms = { DEN }`. (`sm.exit.on` does take `room`, which is how the two get mixed up.) The last example shows it going wrong.

**Returning `false` from `before_spawn`** Its return value isn't read, and the monster is made. Set `ctx.refuse = true`.

**Waiting for monsters with `who = 'monster'`** On an enter or exit event this never runs, since only players set those off. Use a `tick`, and look at `sm.room.monsters`.

Errors:
- `sm.room.on('enter', { map = 1 }, f)` -> `sm.room.on: the events are before_enter, after_enter, before_exit, after_exit, tick and before_spawn`
- `sm.room.on('tick', { rooms = { 5 } }, f)` -> `sm.room.on: name the map (map = n) or maps (maps = { n, ... })`
- `sm.room.on('tick', { map = 1, rooms = 5 }, f)` -> `sm.room.on: rooms is a list of room numbers`
- `sm.room.on('tick', { map = 1, rooms = { 'den' } }, f)` -> `sm.room.on: rooms is a list of room numbers`
- `sm.room.on('tick', { map = 1, who = 'pet' }, f)` -> `sm.room.on: who is "player" or "monster"`
- `sm.room.on('tick', { map = 1, room_type = 'Cave' }, f)` -> `sm.room.on: no room type "Cave"`

Example: Keep somebody out

```lua
local MAP = sm.id.map('practice:practice')
local DEN = sm.id.room('practice:den', MAP)

sm.room.on('before_enter', { map = MAP, rooms = { DEN } }, function(ctx, p)
  if p.level < 5 then return 'A growl from the den stops you.' end
end)
```

```text
> north
A growl from the den stops you.
You are not permitted in that room!
```

- `sm.id.room('practice:den', MAP)` is the den's number. `practice:` is the pack that made it; leave it off for your own rooms.
- `rooms = { DEN }` is a list, even for one room.
- `p` is the player walking in. Ann is level 1, so she's told the line and stays where she is. The game adds its own line after it. For anybody of level 5 or more the function returns nothing, and they walk in.

Example: Change what spawns, and how it arrives

```lua
local MAP = sm.id.map('practice:practice')
local DEN = sm.id.room('practice:den', MAP)
local RAT, WOLF = sm.id.monster('practice:rat'), sm.id.monster('practice:wolf')

sm.room.on('before_spawn', { map = MAP, rooms = { DEN } }, function(ctx)
  if ctx.monster == WOLF then
    ctx.refuse = true
  else
    ctx.arrive = 'A %s squeezes out of the straw.'
  end
end)

sm.command{ word = 'whistle', run = function(p)
  sm.room.spawn(MAP, DEN, { monster = RAT })
  local wolf = sm.room.spawn(MAP, DEN, { monster = WOLF })
  p:tell(wolf and 'A wolf comes too.' or 'No wolf comes.')
end }
```

```text
> north
The Den
Obvious exits: south
> whistle
A giant rat squeezes out of the straw.
No wolf comes.
```

- `ctx.monster` is the kind about to be made. The function takes no `who`: there's no monster yet.
- `ctx.refuse = true` stops the wolf, so `sm.room.spawn` returns `nil` for it.
- `ctx.arrive` replaces the stock arrival line, for this one monster.

Example: What `room` does instead of `rooms`

```lua
local MAP = sm.id.map('practice:practice')
local DEN = sm.id.room('practice:den', MAP)

-- wrong: `room` isn't a filter, so this is every room of the map
sm.room.on('after_enter', { map = MAP, room = DEN }, function(ctx, p)
  p:tell('Straw rustles.')
end)
```

```text
> north
The Den
Obvious exits: south
Straw rustles.
> south
The Practice Yard
Obvious exits: north
Straw rustles.
```

- The straw should rustle in the den alone. It rustles in the yard as well.

See: `sm.room.spawn`, `sm.exit.on`, `sm.room.monsters`, `sm.on`

## sm.room.spawn

Makes a wild monster in a room: a kind you name, or one picked from a band.

```lua
sm.room.spawn(map, room, spec)
```

Tier: Action. In a Blow hook it's an error: hand it to `sm.after_blow`.

Parameters (`?`: may be left out):
- `map: integer` The room's map, by number.
- `room: integer` The room's number on that map.
- `spec: RoomSpawn` What to make, and which of the room's rules to pass over.

What to make (`?`: may be left out):
- `monster?: integer` The kind to make: `sm.id.monster('orc_thief')`. Give this, or `maxlevel` for a pick from a band.
- `group?: integer` For a pick: the monster type to pick from, by number. Any type when left out.
- `minlevel?: integer` For a pick: the lowest `genindex`. 0 when left out.
- `maxlevel?: integer` For a pick: the highest `genindex`, above 0. Despite the names, neither is the monster's level.
- `no_delay?: boolean` `true` skips the room's wait after a kill (`regendelay`).
- `crowd?: boolean` `true` lets it in when the room already has its `maxmonsters`.

Returns `monster: Monster?` Its handle, or `nil` when nothing was made.

Rules:

It returns `nil`, and says nothing to anybody, when any of these stops it:

- **The room is full.** It has its `maxmonsters`, which `crowd` skips, or 15 monsters, which nothing skips. A room you define holds none until you give it `maxmonsters`.
- **The room is waiting after a kill** (`regendelay`). `no_delay` skips this.
- **The area is full:** the room's controlling room (`ctlroom`) has its `areamax`.
- **The kind is at its limit:** `maxalive` are alive, or a unique monster killed lately isn't due back.
- **A `before_spawn` hook refused it** (`sm.room.on`).
- **There's no such room, or no such kind,** or nothing fits the band.

A room counts the monsters **made in it** that are still alive, wherever they've wandered since. So a room that looks empty can still be full.

The room sees the monster arrive, as it does any other. To keep a room stocked from a list, use `spawns.room` rather than a loop of your own.

Mistakes to avoid:

**Using the handle without looking** `sm.room.spawn(...):attack(p)` fails on the day the room is full. Keep the result, and test it: `if rat then ... end`.

**Taking `minlevel` and `maxlevel` for levels** They're compared with a kind's `genindex`, its place in its group.

Errors:
- `sm.room.spawn(1, 5)` -> `sm.room.spawn(map, room, { group = n, minlevel = n, maxlevel = n, no_delay = true, crowd = true } or { monster = n })`
- `sm.room.spawn(1, 5, {})` -> `sm.room.spawn: give monster = n, or a level band with maxlevel above 0`
- `sm.room.spawn(1, 5, { monster = 'rat' })` -> `sm.room.spawn: monster must be a whole number`

Example: Call a rat, until the den is full

```lua
local MAP = sm.id.map('practice:practice')
local DEN = sm.id.room('practice:den', MAP)
local RAT = sm.id.monster('practice:rat')

sm.command{ word = 'whistle', run = function(p)
  local rat = sm.room.spawn(MAP, DEN, { monster = RAT })
  if rat then
    p:tell('That one has ' .. rat.hp .. ' hit points.')
  else
    p:tell('Nothing answers.')
  end
end }
```

```text
> north
The Den
Obvious exits: south
> whistle
giant rat just arrived from the south.
That one has 12 hit points.
> whistle
giant rat just arrived from the south.
That one has 12 hit points.
> whistle
Nothing answers.
```

- `{ monster = RAT }` names the kind. Everything else is left to the room's own rules.
- `if rat then`: the den's `maxmonsters` is 2, so the third whistle gets `nil`.

Example: Let one more in

```lua
local MAP = sm.id.map('practice:practice')
local DEN = sm.id.room('practice:den', MAP)
local RAT, WOLF = sm.id.monster('practice:rat'), sm.id.monster('practice:wolf')

sm.command{ word = 'howl', run = function(p)
  sm.room.spawn(MAP, DEN, { monster = RAT })
  sm.room.spawn(MAP, DEN, { monster = RAT })
  sm.room.spawn(MAP, DEN, { monster = WOLF, crowd = true })
  p:tell(#sm.room.monsters(MAP, DEN) .. ' in the den.')
end }
```

```text
> howl
You hear movement to the north.
You hear movement to the north.
You hear movement to the north.
3 in the den.
```

- `crowd = true` puts the wolf in though two rats fill the den. Use it for one that joins a fight, not to stock a room: the room then stays over its limit until enough of them die.
- Ann is in the yard, so she doesn't see them arrive. She hears each one.

See: `sm.room.monsters`, `sm.room.on`, `spawns.room`, `rooms.lair`
