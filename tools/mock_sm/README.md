# mock_sm

A stand-in for the server's `sm` object. With it, a pack's Lua file runs in a plain Lua
interpreter and prints what it would define, so you can check the definitions it builds
without starting a server.

It's a development tool, not a pack. It has no `pack.toml`, so it isn't installed with any
pack and the server never loads it.

## Using it

1. Put this line at the top of the pack's file, before anything uses `sm`:

   ```lua
   local sm = sm or require('tools.mock_sm.mock_sm')
   ```

   On the server, `sm` already exists, so the line keeps the real one and `require` never
   runs. In a plain Lua, `sm` is nil, so the mock is loaded, and it becomes the global `sm`
   too, so the files `sm.require` runs (commons' own, which use the global) see it. The line
   can stay in the file when it ships.

   Keep the `sm or`. The server's Lua has no `require`, so a line without it stops the pack
   at load with an error naming the file.

   `require` loads the mock once for the whole run: files that each have the line share
   one mock, and a name given to `sm.id.map` keeps its number across them.

2. Run the file **from the repository's root**. `require` takes a dotted module name, not a
   path, and finds `tools/mock_sm/mock_sm.lua` through Lua's default search path, `./?.lua`,
   which is read from the folder Lua runs in:

   ```powershell
   lua54 zones/old_trade_road/old_trade_road.lua
   ```

   Any Lua 5.3 or 5.4 works. With no Lua on your PATH, the LuaHelper VS Code extension ships
   one: `~/.vscode/extensions/yinfei.luahelper-*/debugger/luasocket/win/x64/lua5.4/lua54.exe`.
   A debugger launch needs its working folder set to the repository's root (LuaHelper's
   `"cwd": "${workspaceFolder}"`).

## What it prints

```text
sm.id.map('old_trade_road') -> 18
sm.define.room {
  id = 'trade_road_2',
  map = 18,
  name = 'The Old Trade Road',
  desc = 'The old trade road continues west, ...',
  exits = { east = 'trade_road_1', west = 'trade_road_3' },
}
```

- **`sm.id.map`, `sm.id.room`, `sm.id.monster`, `sm.id.message` and `sm.id.text`** give
  back a number, the same for the same name, and print it the first time a name gets one.
  They count from where a new server starts: maps from 18, rooms from 1 on each map
  (`sm.id.room(name, map)`), monsters from 9000, messages and text blocks from 20000. On
  your server the numbers come from `ids.lock` and may differ.
- **`sm.define.room{...}`**, **`sm.define.monster{...}`**, **`sm.define.message{...}`**,
  **`sm.define.text{...}`**, **`sm.define.lair{...}`**, **`sm.define.cast{...}`** and **`sm.define.map{...}`** print the table they were given:
  `id`, `change`, `map`, `room` and `name` first, then the other fields by name. Short tables
  stay on one line.
- **`sm.require('packs.<pack>.<file>')`** runs that pack's file from this repository, once,
  as the server does. It finds the pack by its `pack.toml` under the category folders
  (`systems`, `tools`, `zones`, ...), so `sm.require('packs.commons.commons')` loads
  `systems/commons/commons.lua` and the builders work under the mock. A pack it can't find
  is an error naming it; set `sm.mock.pack_paths.<name> = '<folder>'` for one somewhere
  else.
- **Names aren't given a pack.** On the server a pack's names are its own
  (`old_trade_road:trade_road_1`); the mock numbers each name as it's written, so a short
  name and a full one get different numbers.
- **`sm.room.on(event, filter, fn)`** prints the hook and keeps it. **`sm.room.spawn(map,
  room, opts)`** prints the spawn and puts a mock monster in the room (its `number` the
  kind spawned, as a real handle's), or answers nil when the
  room already holds its `maxmonsters` (from its `sm.define.room`). **`sm.room.players`** and
  **`sm.room.monsters`** answer from the same mock rooms. A room's own hooks, `on` in its
  definition, are kept too. Nothing runs a hook until you play rounds (below).
- **Anything else** (`sm.stock.monster`, `sm.room.move`, ...) prints its name and
  arguments with `(no mock)` and gives back a placeholder string such as
  `"<sm.stock.monster('orc rogue')>"`, so the file runs to the end. A placeholder shows where
  the real call's answer would go. It isn't a number, so code that does arithmetic on it
  fails.

## Stores

**`sm.store(name)`** keeps a pack's store rows in memory: `get`, `put`, `delete` and `rows`,
with a character-level store's player first, as on the server. `put` and `delete` print the
row, so you can watch a pack's data change:

```text
sm.store('quest_character_data'):put { pack_id = 1, quest_key = 'rats', status_json = { objectives = { rats = 1 } } }
```

- **Its key columns** come from the pack's `pack.toml` `[data.stores]`, read when
  `sm.require` loads the pack. For a store of a file run directly, set them first:
  `sm.mock.stores.cargo = { key = { 'id' } }` (`character = true` for a character-level
  store).
- **Nothing checks the columns**, the types or the sizes, and column defaults aren't filled
  in. The server checks them against the table; the pack's `cargo test` runs the real store.
- **`sm.tier()`** answers `'action'`, so code that refuses to run while packs load (the quest
  tracker's sync) runs under the mock.

## Playing combat rounds

A room that spawns on its tick, such as an arena-spawn lair or an arena, does nothing while the
file loads: its hook only runs in play. `run.lua` loads the file, then plays a few combat rounds
in every room a tick hook names, with mock players standing in it, and prints what spawns:

```powershell
lua54 tools/mock_sm/run.lua zones/old_trade_road/old_trade_road.lua 3 3
```

The two numbers are the players in each room (1 when left out) and the rounds to play (3).

```text
== combat rounds
-- room 18/34 (old_trade_road:orc_hole_1), 3 player(s), 3 round(s)
-- round 1: 0 monster(s) in the room
sm.room.spawn(18, 34, { monster = 9000, no_delay = true }) -> monster 1 (the room holds 1)
sm.room.spawn(18, 34, { monster = 6, no_delay = true }) -> monster 2 (the room holds 2)
-- round 2: 2 monster(s) in the room
sm.room.spawn(18, 34, { monster = 479, no_delay = true }) -> monster 3 (the room holds 3)
-- round 3: 3 monster(s) in the room
-- after 3 round(s): 3 monster(s)
```

- **What to look for:** the room fills to the count you expect for that many players, no
  faster than its `per_round`, and only with monsters from its list.
- **The same each run:** the rounds use a fixed random seed.
- **What it runs:** each round calls the room's tick hooks with `ctx.room`, and the room's own
  `on.tick`. A `who = 'player'` filter is met while the mock players are there. Enter and exit
  hooks aren't played.
- **From your own script:** `sm.mock.tick{ players = 3, rounds = 3 }` does the same after a
  file has loaded. `map` and `room` play one room.

## What it doesn't check

It only prints. It doesn't check what the server checks: required fields, ranges, exits
that name rooms no script defines, or a description too long for the room. A clean run here
can still be refused at server start. The pack's tests (`cargo test`) and a server start
are the real checks.

Lua errors in the file itself do show up: a name used before its `local`, a nil indexed, a
typo in a function name.

## Adding a mock

To add a mock, add a function to the table `mock_sm.lua` returns. Each area (`sm.id`,
`sm.define`) is made with `area(path, fields)`; give the new function under its area, such as
`item = numberer('item', 9000)` in `sm.id` or `item = definer('sm.define.item')` in
`sm.define`. A new area is another `area('sm.<name>', { ... })`. `sm.mock.show(value)` gives the same readable text the
mocks print, for your own debug prints.
