<!-- Written by reference/generate.rs from reference/source. Don't edit it here: see reference/README.md. -->

# `sm.room.spawn`

Makes a wild monster in a room: a kind you name, or one picked from a band.

```lua
sm.room.spawn(map, room, spec)
```

**Tier:** Action. In a Blow hook it's an error: hand it to `sm.after_blow`.

## Example

### Call a rat, until the den is full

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

What Ann sees:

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

<details>
<summary>Line by line</summary>

- `{ monster = RAT }` names the kind. Everything else is left to the room's own rules.
- `if rat then`: the den's `maxmonsters` is 2, so the third whistle gets `nil`.

</details>

## Parameters

- **`map`** (`integer`): The room's map, by number.
- **`room`** (`integer`): The room's number on that map.
- **`spec`** (`RoomSpawn`): What to make, and which of the room's rules to pass over.

### What to make

| Field | Type | Needed | What it is |
|---|---|---|---|
| `monster` | `integer` | no | The kind to make: `sm.id.monster('orc_thief')`. Give this, or `maxlevel` for a pick from a band. |
| `group` | `integer` | no | For a pick: the monster type to pick from, by number. Any type when left out. |
| `minlevel` | `integer` | no | For a pick: the lowest `genindex`. 0 when left out. |
| `maxlevel` | `integer` | no | For a pick: the highest `genindex`, above 0. Despite the names, neither is the monster's level. |
| `no_delay` | `boolean` | no | `true` skips the room's wait after a kill (`regendelay`). |
| `crowd` | `boolean` | no | `true` lets it in when the room already has its `maxmonsters`. |

## Return value

`monster` (`Monster?`): Its handle, or `nil` when nothing was made.

## How it works

It returns `nil`, and says nothing to anybody, when any of these stops it:

- **The room is full.** It has its `maxmonsters`, which `crowd` skips, or 15 monsters, which nothing skips. A room you define holds none until you give it `maxmonsters`.
- **The room is waiting after a kill** (`regendelay`). `no_delay` skips this.
- **The area is full:** the room's controlling room (`ctlroom`) has its `areamax`.
- **The kind is at its limit:** `maxalive` are alive, or a unique monster killed lately isn't due back.
- **A `before_spawn` hook refused it** ([`sm.room.on`](sm-room-on.md)).
- **There's no such room, or no such kind,** or nothing fits the band.

A room counts the monsters **made in it** that are still alive, wherever they've wandered since. So a room that looks empty can still be full.

The room sees the monster arrive, as it does any other. To keep a room stocked from a list, use `spawns.room` rather than a loop of your own.

## Common mistakes

### Using the handle without looking

`sm.room.spawn(...):attack(p)` fails on the day the room is full. Keep the result, and test it: `if rat then ... end`.

### Taking `minlevel` and `maxlevel` for levels

They're compared with a kind's `genindex`, its place in its group.

## Errors

Each stops the script at the line that made the call.

| Call | Error |
|---|---|
| `sm.room.spawn(1, 5)` | `sm.room.spawn(map, room, { group = n, minlevel = n, maxlevel = n, no_delay = true, crowd = true } or { monster = n })` |
| `sm.room.spawn(1, 5, {})` | `sm.room.spawn: give monster = n, or a level band with maxlevel above 0` |
| `sm.room.spawn(1, 5, { monster = 'rat' })` | `sm.room.spawn: monster must be a whole number` |

## More examples

### Let one more in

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

What Ann sees:

```text
> howl
You hear movement to the north.
You hear movement to the north.
You hear movement to the north.
3 in the den.
```

<details>
<summary>Line by line</summary>

- `crowd = true` puts the wolf in though two rats fill the den. Use it for one that joins a fight, not to stock a room: the room then stays over its limit until enough of them die.
- Ann is in the yard, so she doesn't see them arrive. She hears each one.

</details>

## See also

`sm.room.monsters`, [`sm.room.on`](sm-room-on.md), `spawns.room`, `rooms.lair`
