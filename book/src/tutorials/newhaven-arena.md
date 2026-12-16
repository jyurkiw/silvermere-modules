# Rooms that run on hooks: the Newhaven arena

The `newhaven_arena` pack rebuilds the stock game's two arena rooms from room hooks:
- a level cap on who walks in;
- spawns while players outnumber the monsters.

Once the pack is installed, no room needs the Arena room type. Use the same pieces to make any room behave in a new way.

You'll use:

- `sm.define.room` changing a stock room
- `sm.room.on` with a filter, for `before_enter`, `after_enter` and `tick`
- `sm.room.players`, `sm.room.monsters`, `sm.room.spawn` and `sm.room.move`

The script is [`zones/newhaven_arena/newhaven_arena.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/newhaven_arena/newhaven_arena.lua). It needs silvermere-lua's room hooks (its pull requests #31 and #32).

## 1. The rooms

The arena is rooms 2150 (cap 3) and 2155 (cap 1) on map 1. Room numbers repeat from map to map, so a room is always a map and a number:

```lua
M.MAP = 1
M.CAPS = { [2150] = 3, [2155] = 1 }
```

Both become Normal rooms with no level band. The stock spawn pass makes nothing in a room with `maxlevel` 0, so the pack's spawns are the only ones:

```lua
for _, room in ipairs(M.ROOMS) do
  sm.define.room{ change = { map = M.MAP, room = room }, room_type = 'Normal',
                  minlevel = 0, maxlevel = 0 }
end
```

## 2. The filter

Every room hook names a map, so none runs for the whole world. This one also names the rooms, and that it's for players:

```lua
local arena = { map = M.MAP, rooms = M.ROOMS, who = 'player' }
```

The engine checks the filter before any Lua runs, so a hook costs nothing in a room it doesn't cover.

## 3. The cap: `before_enter`

`before_enter` runs before a player walks in. Returning a string refuses the walk and tells the player that line:

```lua
sm.room.on('before_enter', arena, function(ctx, p)
  if ctx.forced then return end
  if not M.allowed(p, ctx.room) then return M.TOO_HIGH end
end)
```

`ctx.room` is the room the hook is for, as `{ map, room }`. `M.allowed` looks up its cap.

## 4. Arrivals that can't be refused: `after_enter`

A teleport, a summons or a respawn also runs `before_enter`, but with `ctx.forced` set. Its answer is ignored, because the move is happening anyway. So the pack sends an over-level player back from `after_enter`, which runs once the move is done:

```lua
sm.room.on('after_enter', arena, function(ctx, p)
  if not ctx.forced or M.allowed(p, ctx.room) then return end
  local from = ctx.from
  if from and M.allowed(p, from) and sm.room.move(from.map, from.room, p) then
    p:tell(M.SENT_BACK)
  end
end)
```

- **The move:** `sm.room.move` moves the player as a teleport does and shows them the room.
- **Not back into another arena:** the pack doesn't send them to a room they couldn't be in either.
- **In a `before_` hook, moving is an error,** because the move being asked about hasn't happened yet.

## 5. The spawns: `tick`

The tick runs each combat round, once for each hooked room with someone in it. The `who = 'player'` in the filter limits it to rooms with a player in them:

```lua
sm.room.on('tick', arena, function(ctx)
  local map, room = ctx.room.map, ctx.room.room
  if #sm.room.players(map, room) <= #sm.room.monsters(map, room) then return end
  if math.random(100) > M.CHANCE then return end
  sm.room.spawn(map, room, { group = M.GROUP, minlevel = 1, maxlevel = M.cap(ctx.room),
                             no_delay = true })
end)
```

- **Pets don't count:** `sm.room.monsters` lists only the wild monsters, since pets are their owners'.
- **The game's own limits still hold:** `sm.room.spawn` goes through the game's generator, so the room's monster limit applies. `no_delay` skips the room's regeneration delay after a kill, as the Arena type did.

## 6. The tests

The tests are in [`zones/newhaven_arena/tests/arena.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/zones/newhaven_arena/tests/arena.rs). They build the two arena rooms as the stock game has them, with a hall between them, and put the rat and the kobold in group 6.

- **Walking:** they walk players in with `move_user`.
- **Teleports:** they move players directly with `set_user_location`.
- **The end of the event:** they run the after-hooks with `rooms::run_queued`, as the game does when an event ends.
- **Rounds:** they tick with `rooms::tick`, which the game calls each combat round.
