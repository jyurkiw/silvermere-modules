# Events: what's known so far

Status: **notes** (2026-12-17), not a design yet. Collects what's been said about events and
an event system, so the design starts from it.

## What an event is here

Things that happen on their own: on a timer, at a moment in the game, or across the world.
The first example, from the pack tables discussion (2026-12-03): **a trade caravan**, monsters
that travel a route and keep going whether or not players are near.

## What's built

- **Engine moments as hooks:** `round_tick`, `login` / `logout`, `equip_changed`,
  `monster_loot`, `counter`, and the room hooks (`before_enter`, `after_enter`,
  `before_exit`, `after_exit`, `tick`, `before_spawn`).
- **Pack events:** `sm.event{ name, returns }`, `sm.emit`, `sm.on('pack:name', fn)`,
  `sm.events(pack)`, `sm.listening(name)`, so packs can announce and answer each other.
- **State:** `sm.saved_world()` for world state that survives a restart.
- **Everyone:** `sm.players()` for announcements.
- The integration plan's blood moon example (every 500 rounds) works today.

## What events still need

- **Clock timers:** `sm.every(seconds, fn)`, by the clock, not the round (the caravan).
- **Monsters that keep acting with nobody around:** a way to **pin** a monster in the
  active-monster cache, or drive it from a script's own tick. Every active monster stays in
  memory; the cache (`game.buffers.monsbuf`, 301 by default, settable) only decides which
  act. Pinning belongs with the pets work.
- **Pack data for the event's state:** a caravan's route, cargo and position, a war's
  patrols. That's [pack tables](../../pack_tables/design/pack_tables.md)' memory stores, so
  world events of that size wait on them.
- **Hooks for:** a player's death, a level gained, and the day/night cycle.
- **Broadcasts** on the stock gossip or system-message channels.
- **"Every action gets hooks"** (2026-12-03): the rule events build on.

## What waits on pack tables

- Events with state beyond a few values (routes, cargo, patrols): memory stores.
- Events that tools should show: queryable tables.
- Small events (a timed announcement, a blood moon) don't wait.

## Next

A real design when an event pack is planned: probably the caravan on the Old Trade Road.
