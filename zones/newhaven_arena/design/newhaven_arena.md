# The Newhaven arena

The stock game has an Arena room type with two rooms in it, both on map 1 and both named "Newhaven, Arena". They're where new characters fight their first monsters. This pack rebuilds them from room hooks, so the game no longer needs an Arena room type. A pack can make an arena of its own in the same way. The room plan is silvermere-lua's `design/rooms.md`.

## What the Arena type did

| Room | Level cap | Spawns from |
|---|---|---|
| 2150 | 3 | group 6, levels 1-3, at most 2 monsters |
| 2155 | 1 | group 6, level 1, at most 2 monsters |

- **The cap:** a player above the room's `maxlevel` can't walk in. They're told "You have progressed too far for this room."
- **The spawns:** while there are more players in the room than monsters, the spawn pass makes one 90 times in 100, with no regeneration delay after a kill.

## What the pack does: built

- **The rooms** become Normal rooms with no level band (`minlevel` and `maxlevel` 0). The stock spawn pass makes nothing in a room like that, so the pack's spawns are the only ones. The group (6) and the room's monster limit (2) are kept.
- **The cap:** a `before_enter` hook refuses a walk in with the stock line.
  - A player who arrives another way, by a teleport or a summons, can't be refused. An `after_enter` hook sends them back where they came from, and tells them so.
  - If they couldn't be there either (they've outgrown the other arena), they stay.
  - Only map 1's rooms are the arena: a room 2150 on another map isn't.
- **The spawns:** a `tick` hook runs each combat round for each arena room with a player in it. While the room has more players than wild monsters, it spawns one 90 times in 100, from group 6, levels 1 to the room's cap, with no regeneration delay. Pets are their owners', not the room's, so they don't count.
- **Deaths:** a death in these rooms is a normal death. The stock arena rooms already had no death protection; that's the Colliseum. The Silvermere PvP arena (room 2313) is a Colliseum and stays stock.

## Settings

```toml
[settings]
chance = 90   # percent, each round, while players outnumber the wild monsters
group = 6     # the monster group the arena spawns from
```

## Differences from the stock rooms

- **The roll comes more often:** each combat round rather than each spawn pass. A room is full at one monster per player (at most the room's 2), so a fight starts sooner after a kill but isn't bigger.
- **The cap is the pack's,** not the room's `maxlevel`. That field now only sets the spawn band, and the pack sets it to 0.

## Removing the pack

The rooms' definitions go with it, so the rooms are stock Arena rooms again at the next start.
