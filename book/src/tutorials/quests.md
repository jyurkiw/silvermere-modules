# Tracking a quest: the quest tracker

The `quest_tracker` pack keeps track of quests for other packs. A quest pack defines its quests and their objectives; the tracker counts kills as players play, tells each player how far they've got, and keeps every character's progress in its own tables. The quest pack still does the parts that make it a quest: the giver's talk, when the quest starts, and the reward.

You'll use:

- `tracker.for_pack`, your pack's handle on the tracker
- `define`, a quest and its objectives
- `start`, `state`, `done`, `progress` and `finish`
- `credit`, who a kill counts for
- `data` and `flags`, your own per-character notes on a quest

The tracker is [`tracker.lua`](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/quest_tracker/tracker.lua). Its tables are designed in [`design/tables.md`](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/quest_tracker/design/tables.md).

> **The tracker needs pack tables on PostgreSQL.** It keeps its data in its own pack tables, so a server running it has `[scripts.tables] enabled = true` and a PostgreSQL database. Your quest pack needs neither: it only calls the tracker.

## 1. Depend on the tracker

```toml
name = "orc_quests"
version = "0.1.0"
requires = ">=1"
depends = [{ name = "quest_tracker" }]
```

`depends` makes the tracker load first, so `sm.require` finds it. Your pack needs no `[data]` section and no tables of its own.

## 2. Your pack's handle

```lua
local sm = sm or require('tools.mock_sm.mock_sm')
local tracker = sm.require('packs.quest_tracker.tracker')
local quests = tracker.for_pack('orc_quests')
```

<details>
<summary>Why does the handle take my pack's name?</summary>

The tracker keeps every pack's quests apart: your `rats` and another pack's `rats` are different quests. A call into the tracker runs the tracker's code, so the tracker can't see which pack called it. You tell it once, here, and every call through `quests` is for your pack.

Give the name exactly as your `pack.toml` has it. A different name is a different pack to the tracker, and it keeps that pack's quests and progress apart from yours.
</details>

## 3. Define a quest

At your file's top level, while it loads:

```lua
quests.define{
  key = 'orchole1',
  name = 'The orc hole',
  description = 'Captain Janus wants the orcs at the hole east of camp thinned out.',
  objectives = {
    { id = 'orcs', kind = 'kill', count = 10,
      monsters = { ORC, ORC_ROGUE },
      where = { map = MAP, rooms = { HOLE_1, HOLE_2 } },
      text = 'Orcs slain at the orc hole' },
  },
}
```

- **`key`** is the quest's name inside your pack: 1 to 8 of `a`-`z`, `0`-`9` and `_`. It's how the tables know the quest, so **don't change it** once players have started the quest: a new key is a new quest, and everyone's progress on the old one stops counting.
- **`name`** and **`description`** are what players see. `short_name` (at most 27 characters) is for narrow displays; it defaults to `name` when that fits.
- **`objectives`** are what the tracker counts. Each has an `id` (its name within the quest), a `kind`, and the `text` the player sees as it moves.

<details>
<summary>The objective kinds</summary>

- **`kill`** counts `count` kills. `monsters` limits it to those kinds (monster kind numbers, from `sm.id.monster` or the stock world); left out, any monster counts. `where` limits it to a map, or to rooms on it: `{ map = n }`, `{ map = n, room = n }` or `{ map = n, rooms = { ... } }`.
- **`kill_named`** counts one kill of one kind: `monster = n`. For a boss.

More kinds (`carry`, `visit`) are planned.
</details>

<details>
<summary>The other fields</summary>

- **`series`** (at most 24 characters) and **`step`** (0 or more) put quests in order, as parts of a longer story. The tracker keeps them; moving a player from one step to the next is your pack's, with `start` on the next quest when the last one finishes.
- **`general`** is a table of your own data about the quest, the same for every player. It's kept in the tracker's tables, for tools to read.
- **`ui_tracking = { opt_out = true }`** leaves the quest out of the tracker's display (the `quests` command). Use it for a quest you show yourself: its progress is still kept, and you write your own display.
- **`credit`**: see [step 5](#5-who-a-kill-counts-for).
</details>

A mistake in a definition stops your pack at load with a line saying what to fix:

```text
quest_tracker: orc_quests:orchole1 objective 1: a kill objective has a count, 1 or more
```

## 4. Start, check, finish

From the giver's talk, a `lua` clause, or any hook:

```lua
quests.start(p, 'orchole1')     -- true, or false when p has started it before
quests.state(p, 'orchole1')     -- nil (never started), 'active' or 'complete'
quests.done(p, 'orchole1')      -- active, with every objective met?
quests.progress(p, 'orchole1', 'orcs')   -- 4, 10
quests.finish(p, 'orchole1')    -- marks it complete: true, or false when p isn't on it
```

Players see their quests with the tracker's **QUESTS** command: each quest they're on and haven't finished, with its objectives' counts. A finished quest leaves the list.

```text
Your quests:
  The orc hole
    Orcs slain at the orc hole: 4/10
```

Once a quest is started, every kill that fits an objective adds one and tells the player:

```text
Orcs slain at the orc hole: 4/10
Orcs slain at the orc hole: done
```

The tracker stops counting an objective at its count, and stops counting a quest once it's complete.

**The reward is yours.** `finish` only records that the quest is complete. A hand-in looks like this:

```lua
if quests.done(p, 'orchole1') then
  quests.finish(p, 'orchole1')
  p:give(REWARD_SWORD)
  p:tell('"Good work," says Captain Janus.')
end
```

<details>
<summary>Why doesn't the tracker give the reward?</summary>

Rewards are where quests differ most: an item, money, experience, an ability, a door that opens. The tracker would need a rule for each, and a pack would still want one it didn't have. So the tracker records and your pack rewards, with the tools a pack already has (`p:give`, stock clauses on a talk line).
</details>

## 5. Who a kill counts for

By default a kill counts for the player who made it (a pet's kill counts for its owner). `credit` changes that:

```lua
quests.define{
  key = 'kobold', name = 'The kobold', description = 'Kill the kobold.',
  objectives = { { id = 'k', kind = 'kill_named', monster = KOBOLD, text = 'The kobold slain' } },
  credit = function(m, killer, pet)
    return sm.room.players(m.map, m.room)   -- everyone in the room
  end,
}
```

`credit` gets the monster, the killer (nil when no one killed it) and the pet that struck the blow (or nil), and returns the players to count for. Each player still has to have started the quest.

## 6. Your own notes on a quest

Each character's progress on a quest has room for your pack's own use:

```lua
quests.set_flags(p, 'orchole1', quests.flags(p, 'orchole1') | 1)   -- 64 true/false flags
quests.set_data(p, 'orchole1', { met_janus = true })               -- a table
local d = quests.data(p, 'orchole1')                               -- a copy, or nil
```

Both start empty when the quest starts, and only your pack reads them.

<details>
<summary>Why can't my data have an <code>objectives</code> field?</summary>

Your data and the tracker's counts are kept together, in one document per character and quest. The counts are under `objectives`, so that name is the tracker's: `set_data` refuses it, and `data` leaves it out. Read counts with `progress`.
</details>

## 7. Test it

Your pack's tests run the tracker for real. Copy the setup from [`systems/quest_tracker/tests/tracker.rs`](https://github.com/jyurkiw/silvermere-modules/blob/main/systems/quest_tracker/tests/tracker.rs):

```rust
pack_stores::install(&mut w, TRACKER_PACK, &[TRACKER_TABLES])?;   // the tracker's tables
// sources: the tracker's pack.toml and tracker.lua, then yours
lua::start(&mut w)?;
w.pack_stores.load_character(account, Vec::new());                // as a login does
```

<details>
<summary>What <code>pack_stores::install</code> and <code>load_character</code> do</summary>

On a server the tracker's tables are read from PostgreSQL at start. Tests have no database, so `silvermere_testkit::pack_stores` builds the same stores from the tracker's `pack.toml` and its migration. `load_character` is what a login does: it loads the character's progress, here none yet, so the tracker can read and write it.
</details>

Under `mock_sm` the tracker runs too, and prints every row it writes, so you can watch a quest's progress move without a server.
