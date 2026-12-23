# Scripts, hooks and events

Functions that connect a script to the game: registering what the game should call, talking to other packs, and the clock and debug files.

## Registering

These are called at a file's top level, as it loads.

### `sm.on(event, fn)`

Calls `fn` each time `event` happens. [Hooks](../hooks.md) lists every event, with what `fn` is given and may return.

| Argument | What it is |
|---|---|
| `event` | The hook's name, `'login'`, or another pack's event, `'war:front_moved'`. |
| `fn` | Your function. Several hooks on one event run in the order they were registered. |

- **Returns:** nothing. A hook can't be taken off again: have it check a condition instead.

```lua
sm.on('login', function(p)
  p:tell('Welcome back, ' .. p.name .. '.', 'yellow')
end)
```

> **Watch the name.** An event name the game doesn't have isn't an error: the function is kept and never called. If a hook seems dead, check its spelling first.

### `sm.command{ ... }`

Adds a command players can type. Script commands are tried before the game's own, so one can also take over a stock word.

| Field | What it is |
|---|---|
| `word` | The command (required): letters, digits and `_`, starting with a letter, `/` or `#`. |
| `min` | The fewest letters a player may type, 1 to the word's length. The whole word when left out. |
| `allow` | `function(p)`: who has the command. Anyone it doesn't return true for goes on to the game's commands as if yours weren't there. Everyone when left out. |
| `run` | `function(p, words, rest)` (required). `words` is the list of words after the command, `rest` the same text as one string. Return `false` to let the stock command, or the next script, have the line. |

- **`run`'s tier:** Action.

```lua
sm.command{
  word = 'tactic', min = 3,
  allow = function(p) return p.class_name == 'Armsman' end,
  run = function(p, words, rest)
    if #words == 0 then return false end
    p:tell('Your tactic is now ' .. words[1] .. '.')
  end,
}
```

`min = 3` means `tac`, `tact` and `tactic` all work, but `ta` doesn't, so it won't catch a player abbreviating some other command. With no word after it, `run` returns `false` and the line carries on to the game.

### `sm.clause(name, fn)`

Names a function that a text script can run with `lua name`. It's how a monster's ASK answer, or a stock text block, reaches Lua.

| Argument | What it is |
|---|---|
| `name` | Letters, digits, `_` and `.`. Every pack shares the names, so start yours with your pack's. Registering one twice is an error. |
| `fn` | `function(p)`, given the player who set the text off. Return `false` to stop the rest of the text's line. |

- **`fn`'s tier:** Event.

```lua
sm.clause('my_pack_gavel', function(p)
  p:give(sm.id.item('incineration_gavel'))
end)
sm.define.text{ id = 'gavel_prize', text = 'lua my_pack_gavel' }
```

The text block is one line, `lua my_pack_gavel`, which runs the function. Whatever runs that text block, an ASK answer say, now gives the gavel.

### `sm.require(name)`

Runs another script file, once, and returns what it returned.

- **`name`** is its path under `scripts/`, with dots for slashes and no `.lua`: `sm.require('packs.my_pack.tables')`.
- **Use it, not Lua's `require`,** which isn't there. The first call runs the file, and later ones return the same value.
- **Another pack's file** needs that pack in your `depends`.

```lua
local commons = sm.require('packs.commons.commons').at_least(2)
```

## A pack's own events

### `sm.event{ name, returns }`

Declares an event other packs can hook, and returns the function that fires it. Only at load.

| Field | What it is |
|---|---|
| `name` | Lower-case letters, digits and `_`, up to 48. Others hook it as `'your_pack:name'`. |
| `returns` | What happens to what the hooks return. `'none'` (left out): ignored. `'first'`: the first answer that isn't `nil` is given back, and the rest aren't asked. `'edit'`: every hook is called, and changes the tables you pass in place. |

- **Returns:** a function. Whatever you pass it goes to each hook.

```lua
-- in packs/war/war.lua
local front_moved = sm.event{ name = 'front_moved' }
sm.command{ word = 'advance', run = function(p) front_moved('north', p) end }

-- in any other pack
sm.on('war:front_moved', function(front, p)
  p:tell('The ' .. front .. ' front moves.')
end)
```

The `war` pack keeps `front_moved` in a local variable, so nobody else can fire its event. An event may fire another from inside a hook, up to 8 deep; past that it isn't fired, and a warning is logged.

### `sm.events(pack)`

A list of the events packs have declared, sorted by name: each `{ name = 'war:front_moved', pack = 'war', event = 'front_moved', returns = 'none' }`. Give a pack's name for only its own, or nothing for all of them. A pack's events are listed once it has loaded.

### `sm.listening(event)`

Whether any script hooks `event`, a pack's or the game's. It's cheap: ask before building something nobody will read.

```lua
if sm.listening('war:front_moved') then front_moved(describe_front()) end
```

## While running

### `sm.tier()`

The tier your code is running at: `'blow'`, `'action'`, `'event'`, `'long'` or `'load'`. Use it in a helper that both blow hooks and commands call. **Tier:** any.

### `sm.after_blow(fn)`

Runs `fn` as soon as the current blow is over, at the Action tier. This is how a blow's hook does what a blow may not: damage, moves, spawns.

- **Only in a Blow hook.** Anywhere else it's an error, since you can do the thing at once.
- **`fn`** takes no arguments: use the variables around it. The blow may have killed the target by then, so check.

```lua
sm.on('blow', function(attacker, defender, b, move)
  if b.critical and move == 'attack' then
    sm.after_blow(function()
      if defender.hp then defender:walk({ 'north', 'south' }, { forced = true }) end
    end)
  end
end)
```

`defender` is a monster here only if a player struck it. A real pack checks that first: see [telling a player from a monster](players.md#telling-a-player-from-a-monster).

### `sm.now()`

The server's clock: seconds since 1970, UTC. **Tier:** any.

```lua
local s = sm.saved(p)
if sm.now() - (s.last_prayer or 0) < 3600 then
  p:tell('You have prayed within the hour.')
  return
end
s.last_prayer = sm.now()
```

3600 is the seconds in an hour. `or 0` covers a player who has never prayed, whose saved value is `nil`.

### `sm.log(level, text)`

A line in the server's own log, for its sysop: a setting that's wrong, or something worth a record. The line has your pack's name on it.

- **`level`** is `'info'`, `'warn'` or `'error'`.
- **`text`** is put on one line, and cut at 1,000 characters.
- **Tier:** Action. To follow what your script does while you write it, use `sm.debug_write` below.

### `sm.debug_write(name, line)`

Adds a line to the file `logs/debug/<your pack>--<name>.log` in the server's data folder, with the time in front.

- **`name`** is 1 to 48 lower-case letters, digits, `_` and `-`.
- **Returns:** `true` when it was written, `false` when the sysop has debug files off (`[scripts.debug]`). So you can leave the calls in.
- **Tier:** any, but don't write on every blow of a live server: it's done at once, on the game's own thread.

[The debugger](../debugger.md) covers the other ways to watch a pack.

### `sm.rng_guard(opts)`

Gives every script a random stream of its own, apart from the game's. Only at load. The [rng_guard](https://github.com/jyurkiw/silvermere-modules/tree/main/systems/rng_guard) pack makes this call and nothing else, so install that rather than calling it.

- **`opts`** is `{ seed = n }` for repeatable numbers, or nothing for a random seed.
- **Returns:** `true`, or `false` on a server built without it.
