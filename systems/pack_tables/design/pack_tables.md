# Pack tables

Status: **draft** (2026-12-17), being designed in discussion. Gives each script pack a
database space of its own, beside silvermere's, and says how the work is split up. It
replaces silvermere-lua's `design/mod-tables.md` (2026-12-02), whose still-standing parts
are folded in here.

- [Terminology](#terminology)
- [Summary](#summary)
- [Today](#today)
- [Who needs it](#who-needs-it)
- [The rules](#the-rules)
- [A pack's space](#a-packs-space)
- [Defining tables](#defining-tables)
- [Checks and failures](#checks-and-failures)
- [Keeping data in memory](#keeping-data-in-memory)
- [Load levels](#load-levels)
- [Other packs' tables](#other-packs-tables)
- [Silvermere's tables that get rewritten](#silvermeres-tables-that-get-rewritten)
- [Hooks instead of writes](#hooks-instead-of-writes)
- [Installing, removing and backups](#installing-removing-and-backups)
- [Not in this design](#not-in-this-design)
- [How it splits](#how-it-splits)
- [The parts](#the-parts)
- [Testing](#testing)
- [Still to settle](#still-to-settle)
- [Decisions](#decisions)

## Terminology

**Pack tables** is the name for this feature: tables a script pack owns, in a space of its
own. Not "mod tables" or "module DB": silvermere already uses "mod" for Nightmare Redux
`.mdb` mods (the admin API's `/v1/mods`), and the two must never be confused. The docs file
is `docs/pack-tables.md`, error links point there, and the book uses "pack tables"
throughout and says so explicitly.

- **Pack:** a script pack, installed with `silvermere scripts install`.
- **Space:** a pack's own part of the database: a PostgreSQL schema, or a SQLite file.
- **Echo:** copies of silvermere's tables inside a pack's space ([below](#the-echo-of-silvermeres-schema)).
- **Store:** a pack table the engine keeps in memory for the pack's scripts.

## Summary

- **A pack asks for a space** in `pack.toml` (`[data] db_support = true`) and
  `silvermere scripts install` makes it: a PostgreSQL schema, or a SQLite file in the pack's
  data folder.
- **Restrictions go one way.** A pack can't write silvermere's tables or another pack's
  space. Silvermere's own database user can read and write every pack's space, without
  changing users, and so can tools that connect as it.
- **Silvermere's code doesn't change how it uses its database.** It never queries the packs'
  spaces; pack content already joins the world in memory through `sm.define`. Using the
  database correctly is the pack's job.
- **Opt-in copies of silvermere's tables** (the echo) let a pack keep rows shaped like
  silvermere's, to combine with a `UNION`.
- **Data lives in memory**, in stores, and is written back behind, so scripts never wait on
  the database. Scripts make no database calls.
- **PostgreSQL first, SQLite second.** Most testing, most BBS installs and the author's own
  play run on PostgreSQL.
- **Rope, not guardrails.** Beyond what would break silvermere, nothing is forbidden; the
  docs say what's risky.
- **The sysop opts in:** pack tables are off until `[scripts.tables]` turns them on.
- **Nothing is built yet.** It builds on the pack installer that is (`silvermere scripts
  install`, `update`, `remove`).

## Today

- **Data:** `sm.saved(p)` (per character) and `sm.saved_world()` keep Lua tables that the
  engine saves, with size limits ([script-store.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/script-store.md)).
  The Armsman's tactics and cooldowns live there. That stays as the simple option.
- **No database and no files from scripts.** The sandbox has no `io` or `os`.
- **Packs are installed with `silvermere scripts`:** `install` fetches a pack and its
  dependencies into `scripts/packs/`, runs the start check, and takes it out again if the
  check fails; `update` shows what would change, asks, and puts the old folders back on a
  failure; `remove` refuses while characters use the pack (`bin/silvermere/src/packs/`).
- **Packs never change the database.** Their definitions are made in memory at every start
  ([lua.md](../../../book/src/docs/lua.md)). Some state is lost at a restart because of it:
  a pack monster's alive count and last kill, and the monsters and floor items in rooms a
  pack made.
- **Silvermere reads its content once, at start,** and runs from memory; during play it
  writes (characters every 60 s, room state, active monsters) and almost never reads.

## Who needs it

| User | Wants | Part |
|---|---|---|
| Tools (`smt mudplay-set`, `smt serve`) | to show `arena-spawn` lairs (the orc hole, the Western Bridge, Newhaven's arena). Their spawns are declared already; the list just has to reach tools. Needs no pack tables | [9](#9-tools-see-arena-spawn-lairs) |
| Packs with data of their own shape | tables, indexes and joins: a war's patrols, a caravan's route and cargo, an auction's lots, a guild's ranks. None is built | [5](#5-stores-at-the-memory-level) onward |
| Classes (Armsman, War Mage) | nothing yet: `sm.saved` covers them | none |

## The rules

1. **Read silvermere, write your own space.** A pack may read every silvermere table, and
   may create, change and drop anything in its own space. It may not write silvermere's
   tables. To change the game, it calls `sm.*` or answers a hook.
2. **Your space is yours unless you share it.** Another pack reaches it only by declaring
   it as a dependency, with the access it needs ([Other packs' tables](#other-packs-tables)).
3. **Silvermere is not restricted.** Silvermere's database user reads and writes every
   pack's space directly. Tools connect as that user and get the same access.
4. **Copying is encouraged.** A pack that wants silvermere data in a shape of its own copies
   it into its own tables.
5. **Key rows by the game's numbers**: an account, character, `(map, room)`, item, monster,
   spell or class number, never a table's internal `id`.
6. **Don't break silvermere.** Anything that would make silvermere's own saves fail stops
   the install ([Checks and failures](#checks-and-failures)). Anything merely risky gets a
   warning and a docs section.
7. **Use the database correctly; that's the pack's job.** Name the schema on every table,
   always. Silvermere's database use doesn't change to help.

## A pack's space

### Asking for one

```toml
[data]
db_support = true
username = "armsman_db_user"   # default: {pack}_db_user
schema_name = "armsman"        # default: {pack}
database = "any"               # or "postgres", for a pack that ships only PostgreSQL SQL

[db]
echo = ["rooms", "room_exits"] # silvermere tables to copy; default: none
# echo = "all"                 # or every table the echo may copy
```

- **`db_support = true`** is the request. Without it a pack has no space, and the rest is
  ignored.
- **`username` and `schema_name`** matter only on PostgreSQL, for when the defaults collide
  with something already there (two authors' packs with the same name, see silvermere-lua's
  [pack-namespaces.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/pack-namespaces.md)).
- **`database = "postgres"`** makes installing on SQLite fail at once, saying so. A pack
  with only `migrations/postgres/` needs PostgreSQL whatever this says.

### Making it

| | PostgreSQL | SQLite |
|---|---|---|
| The space | the schema `schema_name`, owned by the role `username` | a database file in the pack's data folder ([below](#the-data-folder)) |
| Names | from `pack.toml`, or the defaults | `username` and `schema_name` ignored: the file's path is the pack's own, so it can't collide |
| A collision | the schema or role already exists: **the install stops**, and nothing is made | can't happen |
| Who makes it | the install, on an admin connection given once, or `--print-sql` | the server, with no extra rights |

**After a collision**, the sysop sets `username` / `schema_name` to free names (or removes
what's in the way), then runs the space's setup on its own:

```sh
silvermere scripts db init <pack>
```

It does what the install would have: makes the space, makes the echo tables, runs the
migrations.

### Access on PostgreSQL

- **`username` is a role with no login**, so no password exists to store or hand out.
- **Silvermere's user is a member of it, with `INHERIT`,** so it has the role's rights on
  the pack's schema directly: it and tools read and write the space without `SET ROLE`.
- **Writes made for the pack run as the pack:** the store writer runs each pack's batch in a
  transaction that starts `SET LOCAL ROLE <username>`, so the database itself refuses a
  pack write to silvermere's tables or another pack's schema, even if silvermere's code has
  a bug. Migrations run the same way.
- **The pack's role gets** `USAGE` on silvermere's schema and `SELECT` on its tables,
  `REFERENCES` on the tables a pack may point at, and everything on its own schema.
- **`search_path`** for the pack's work is `<schema_name>, <silvermere's schema>`. Pack SQL
  names the schema anyway (rule 7).
- **The admin connection:** creating schemas and roles needs rights the game's user never
  gets, so the install takes `--admin-url` for that install only, never stored, or prints
  the SQL with `--print-sql` for the sysop to run, after which `scripts install` finds it
  done. `scripts update` needs it only when a new migration or dependency needs a new
  grant. Setup also runs `REVOKE CREATE ON SCHEMA public FROM PUBLIC` when silvermere's
  schema is `public` (PostgreSQL 15 and later do that already).

### Access on SQLite

SQLite has no users, so the line is held by how silvermere opens the files:

- **For the pack's work** (migrations, store writes), silvermere opens the pack's file for
  writing and attaches silvermere's database read-only (`mode=ro`), so a write to it fails.
- **Silvermere itself** opens any pack's file read-write, and tools open them directly.
- Scripts have no file access, so a pack can't open a file another way. Only silvermere's
  code holds the line; that's acceptable for SQLite, the small-server option.
- **Foreign keys can't cross files.** A pack's columns that point at silvermere rows are
  plain numbers, so a row can outlive the silvermere row it's keyed by: a deleted character,
  a removed room. The docs set the pattern: check that the ID still exists before using the
  row, and clean up in hooks such as `character_deleted`.

### The data folder

A pack's SQLite file lives in a data folder that mirrors the packs folder:

```
scripts/packs/armsman/       the pack: replaced by scripts update, deleted by scripts remove
data/packs/armsman/          its data: never touched by either
  armsman.db
```

`scripts update` swaps pack folders and `scripts remove` deletes them; neither reaches the
data folder, so a pack's data survives both. It's the same folder silvermere-lua's planned
pack files (`sm.file`, phase 7 of its implementation plan) use: a pack's text files and its
SQLite file sit side by side.

### The echo of silvermere's schema

A pack can ask for **copies of silvermere's tables** in its own space, to keep rows (its
rooms, its exits) shaped like silvermere's and combine them with a `UNION`:

```sql
SELECT map, room, name FROM public.rooms     -- silvermere's
UNION ALL
SELECT map, room, name FROM armsman.rooms    -- the pack's, same columns
```

- **Opt-in, table by table:** `[db] echo` lists the tables, default none. `echo = "all"`
  copies every table the echo may copy.
- **Content tables only.** The tables that describe the world:

  > `rooms`, `room_exits`, `room_placed_items`, `items`, `item_abilities`, `item_classes`,
  > `item_races`, `item_negates`, `monsters`, `monster_abilities`, `monster_attacks`,
  > `monster_items`, `monster_spells`, `spells`, `spell_abilities`, `classes`,
  > `class_abilities`, `races`, `race_abilities`, `shops`, `shop_items`, `actions`,
  > `action_texts`, `messages`, `text_blocks`, `help_topics`

  (checked against silvermere's tables when the echo is built). Account, character and
  live-state tables (`accounts`, `characters`, `character_*`, `active_monster*`,
  `room_state`, `room_monsters`, `shop_stock`, `bank_books` and the rest) can't be copied,
  not even with `"all"`. Naming one is an install error.
- **A copy is the columns, not the rules:** silvermere's columns and types, with **no
  foreign keys** (they'd point at the pack's own copies, so it couldn't store an exit from a
  stock room) and **no sequence on `id`** (both sides would have `rooms.id = 1`). Unions
  join on the game's numbers (rule 5). Indexes a pack wants, it adds in its migrations.
- **The pack fills its copies.** They start empty and the engine never writes a pack's
  records into them. The pack chooses, in its own start hook: **rebuild** them at every
  start, so they match its definitions, or **keep** rows between starts, as persistent
  data (room descriptions players rewrote, say).
- **Room and map numbers** for pack rooms are given out at start so they don't collide with
  silvermere's, and the tables are rewritten the way upstream silvermere rewrites them.
- **When silvermere's schema changes**, nothing updates the copies. The base game's schema
  hasn't changed in decades; if upstream ever changes it, we follow upstream. Sysops who run
  packs accept the risk, and the docs say so.
- **SQLite's attach limit:** a connection attaches about ten files, so a single query across
  many packs' copies stops there. Tools query each file in turn.

### Beyond the echo

A pack may make any tables it wants and use them however it likes. **The space is the
pack's: it owns it, and it's responsible for it.**

## Defining tables

**In SQL**, as migrations in the pack, one folder per dialect, numbered like silvermere's:

```
packs/caravans/
  pack.toml
  caravans.lua
  migrations/
    postgres/0001_routes.sql
    sqlite/0001_routes.sql
```

- The applied migrations are kept in a table in the pack's own space, with a checksum of
  each file. `scripts update` runs the new ones. A changed migration that was already
  applied stops the update, as silvermere's own migrations do.
- On PostgreSQL a pack's migrations run in one transaction: a failure rolls back
  everything, and the install changes nothing. On SQLite each file is a transaction, and a
  failed install deletes the new file.
- At server start, a pack whose applied migrations don't match its files stops the start,
  naming the pack, until `scripts update` is run.
- A declarative format (tables in TOML, turned into each dialect) would save authors two
  dialects. We'd add one only if a good one turns up that's easy to support.

## Checks and failures

Run after the pack's migrations, inside the transaction on PostgreSQL.

| Check | When | On failure |
|---|---|---|
| The pack needs PostgreSQL and the database is SQLite | install, before anything runs | the install stops and says why |
| Pack tables are off (`[scripts.tables] enabled = false`) and the pack has `db_support` | install | the install stops and names the setting |
| The schema or role already exists (PostgreSQL) | install | the install stops; `scripts db init` once it's resolved |
| `echo` names a table that isn't a content table | install | the install stops and names the table |
| A foreign key into a silvermere table blocks deletes (`NO ACTION` or `RESTRICT`) | install (PostgreSQL, from `pg_constraint`) | **the install stops**, naming the pack, table, column and silvermere table |
| A foreign key points at a silvermere table that's rewritten, or whose numbers are reused ([the list](#silvermeres-tables-that-get-rewritten)) | install (PostgreSQL) | **a warning**, naming the table and how often it's rewritten. The install goes on |
| A migration writes to silvermere's tables | install | fails on its own: the database refuses it, or the file is read-only |
| An applied migration's file changed | `scripts update` | the update stops and names the file |

**Why a blocking foreign key stops the install:** with the default delete rule, silvermere
can't delete the row it points at, so silvermere's own save fails, for everyone. References
into silvermere must be `ON DELETE CASCADE` or `ON DELETE SET NULL`.

**Why a reference to a rewritten table is only a warning:** it hurts only the pack that made
it. Its rows vanish whenever silvermere rewrites that table.

**Errors point at the docs.** Every failure and warning ends with the section to read:

```
pack `caravans`: table `cargo`, column `owner` references `characters` without
ON DELETE CASCADE or SET NULL, so silvermere could never delete a character it points
at. See docs/pack-tables.md#references-into-silvermere
```

A docs test keeps those links alive: it scans the source for every `docs/<file>.md#<anchor>`
and fails unless that file has a heading that makes exactly that anchor. It covers the link
there is today (`docs/admin-api.md#reserved-routes`) too.

## Keeping data in memory

Scripts run inside the game loop and can't wait on the database, so a pack's data works the
way silvermere's does: read into memory at start, changed there, written back behind.

```lua
local cargo = sm.store('cargo')                    -- declared in pack.toml; loaded at start
local row = cargo:get(17)                         -- a copy, as sm.saved gives
row.qty = row.qty - 1
cargo:put(row)                                    -- marked changed; written behind
cargo:delete(17)
for id, row in cargo:rows() do ... end
```

- Rows are copies, as with `sm.saved`, so a save is always explicit.
- The writer is silvermere's existing write-behind, which already saves characters and
  `sm.saved`. A crash loses the same few seconds it would lose of a character.
- **Scripts make no database calls.** A pack works only with the data in its stores. Script
  queries are designed and shelved in silvermere-lua's
  [mod-queries.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/mod-queries.md).
- **Reading silvermere's data** at run time: ask the engine (`sm.*`). A read from
  silvermere's tables can be a save cycle (up to 60 s) behind: fine at start, wrong for "how
  much gold does this player have now".
- **A store's size is capped**, like `sm.saved`'s, set in `[scripts.tables]` with a
  per-store limit. A write past it fails and changes nothing.

## Load levels

Packs differ hugely in what they need: a class keeps a few values per character; a war with
roving patrols keeps a lot, much of it where no player stands. Each store declares its load
level in `pack.toml`:

```toml
[data.stores]
cargo = { key = "id" }                                # "memory", the default
journals = { key = "id", load = "character" }         # keyed by account
```

| Level | When rows are in memory | For |
|---|---|---|
| `memory` | all of them, loaded at start | data needed at any moment: settings, a quest line, a war's patrols |
| `character` | a character's rows, loaded when they enter, written back and dropped when they leave | per-character data too big to hold for everyone |

- The level is per store; the pack's level is the highest of its stores.
- The sysop sees each pack's stores and level at install, and can cap it:

  ```toml
  [scripts.tables]
  enabled = true
  max_load = "memory"   # refuse packs with character-level stores
  ```

- A level that loads rows on demand would need waiting that scripts can't do; it's part of
  the shelved script queries.

## Other packs' tables

A pack may use another pack's tables by declaring it as a dependency, with the access it
needs:

```toml
depends = [
  { name = "stdlib" },                               # scripts only, no tables
  { name = "caravans", tables = "read" },            # read its stores
  { name = "war-core", tables = "write" },           # read and change its stores
]
```

- **Stores are shared, not copied.** Every script runs in the same engine, so
  `sm.store('caravans.cargo')` from a pack allowed to gets the owner's own store. Two copies
  written back separately would clobber each other.
- **The grants follow:** a dependency's tables are readable by this pack's role, so its
  migrations can point at them or build views over them, with default privileges so tables
  added later are covered. On SQLite the other pack's file is attached read-only to the
  migrations.
- **The sysop sees every grant** and can limit what packs may ask for:

  ```toml
  [scripts.tables]
  between_packs = "declared"   # "declared" (the default), "read" (no write access) or "none"
  ```

- Granting write access is one pack's author asking and the sysop agreeing. It never
  changes the rule that silvermere's tables are read-only to packs.

## Silvermere's tables that get rewritten

Some silvermere tables are written by deleting a parent's rows and inserting them again. A
pack row keyed by one of those rows is lost each time. The parent rows (accounts,
characters, rooms, items, monster types) are updated in place, so references to them are
safe; they go only on a real delete.

| Tables | Rewritten when | How often |
|---|---|---|
| `character_inventory`, `character_keys`, `character_spellbook`, `character_worn`, `character_trail`, `character_abilities` | each save of the character | **every 60 s** for every player in the game, plus about 30 other moments (logoff, death, trades, training...) |
| `room_floor_items`, `room_monsters` | the room's contents change | constantly in busy rooms |
| `active_monster_trail`, `active_monster_hunters`, `active_monster_items`, `active_monster_spells` | the monster changed | every 60 s per changed monster. **`active_monsters` rows are deleted on death and their numbers reused**, so it isn't safe to point at either |
| `shop_stock` | a sale or purchase | every trade |
| `shop_items` | a gang shop's STOCK, UNSTOCK or MARKUP, or an import | rare |
| `account_roles` | a role granted or revoked | rare |
| `room_exits`, `room_placed_items`, `item_*`, `monster_*`, `class_abilities`, `race_abilities`, `spell_abilities`, `action_texts` | content imported or rewritten | never during play |

The right tool for each: hooks for characters and rooms; key active monsters by monster
type, or track your own; shops at your own risk; accounts, don't; game content, an overlay.

## Hooks instead of writes

**Every action gets hooks**, destructive ones first, so a pack reacts to the game instead of
writing to its tables:

| Hook | When | Gets |
|---|---|---|
| `character_deleted` | a character is deleted | the account and character IDs: the moment to clean up the pack's rows |
| `character_saving` | before a character is saved | the record being written, which the hook may change, and the save point |
| `character_saved` | after the save is queued | the same, read-only |
| room events | an item dropped or taken, a monster entering or leaving | the room, the item or monster, who did it |

A pre-hook that fails or goes over its budget changes nothing: the record is saved as it
was, and the error is logged with the pack's name. Names follow the existing hooks and are
settled when each is built.

## Installing, removing and backups

- **Installing is what's supported.** The install runs the migrations and the checks, and
  nothing changes if any fails.
- **There's no real uninstall.** `scripts remove` takes the pack's scripts away and leaves
  its space and data, as it leaves `sm.saved` values. Undoing a pack means restoring a
  backup.
- **Back up first.** Installing a pack with tables to a world with players reminds the sysop
  to run `silvermere backup`.
- **Backups include the spaces.** On PostgreSQL the pack schemas are in the same database,
  so `pg_dump` takes them; a restore must bring them back too. On SQLite the backup copies
  `data/packs/` beside the database copy, as it already copies `data/assets/`.

## Not in this design

- **Script queries** (an in-memory SQLite per pack, checked at install): shelved, in
  silvermere-lua's [mod-queries.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/mod-queries.md).
- **Monsters that keep acting with nobody around** (a trade caravan): pinning a monster in
  the active-monster cache belongs with the pets work.
- **Content overlays** for data that changes only with the pack (classes, items, help):
  the old Rust fork's design (`design/content-overlay.md` in jyurkiw/silvermere) comes
  over in a design and PRs of its own.
- **Tools seeing `arena-spawn` lairs** needs no pack tables: it's [part 9](#9-tools-see-arena-spawn-lairs)
  only because it came up here.

## How it splits

**By database: PostgreSQL first, then SQLite.** Most testing, most BBS installs and the
author's own play are on PostgreSQL. Each layer is built for PostgreSQL, then gets its
SQLite half.

| Layer | PostgreSQL | SQLite |
|---|---|---|
| The space | the schema `schema_name` and the role `username` | a file in `data/packs/<pack>/` |
| Who makes it | an admin connection given once, or `--print-sql` | the server, with no extra rights |
| Restricting the pack | the database (grants, `SET LOCAL ROLE` on pack writes) | silvermere's code (the read-only attach) |
| Silvermere's access | member of the role, with `INHERIT` | opens the file |
| References into silvermere | foreign keys, checked at install | plain numbers; dead IDs possible |
| Migrations | one transaction per pack | one transaction per file |
| Backups | in the dump | `data/packs/` beside the copy |
| Sharing between packs | grants, with default privileges | the other file attached read-only (about ten at most) |

**By layer:** spaces, then checks, then stores, then load levels, then sharing, then hooks.

**By repo:** silvermere-lua for parts 0 to 8 and `docs/pack-tables.md`; this repo for
`mock_sm` stores, the book chapter and the skills; silvermere-tools for part 9.

## The parts

Each part is a run of small stacked PRs with its own tests. With `[scripts.tables]` off,
nothing changes for a server. The PRs are listed as steps T0 to T12 (and T-L1, T-L2 for
part 9) in phase 9 of silvermere-lua's implementation plan,
[debug-plan.md](https://github.com/jyurkiw/silvermere-lua/blob/main/design/debug-plan.md#phase-9-pack-tables).

### 0. Groundwork

silvermere-lua, independent of the rest.

- The docs-anchor test ([Checks and failures](#checks-and-failures)).
- `mod-tables.md` deleted, its links pointed here.

### 1. Settings and the manifest

silvermere-lua. No database work yet.

- `[scripts.tables]` in silvermere.toml: `enabled`, `max_load`, `between_packs`, the size
  limits.
- `[data]` (`db_support`, `username`, `schema_name`, `database`, `stores`) and `[db]`
  (`echo`) in `pack.toml`, and `tables = "read" | "write"` on a `depends` entry.
- Read and checked at start, with errors that name the pack and the field.

### 2. Spaces on PostgreSQL

silvermere-lua.

- The schema, the role, silvermere's membership, the grants; `--admin-url` and
  `--print-sql` on `scripts install` and `update`.
- The collision check, and `scripts db init`.
- The echo tables.
- The migration runner, its table and checksums, in `install` (after the start check, rolled
  back with it) and `update`; the start check on applied migrations.

### 3. Spaces on SQLite

silvermere-lua. Part 2's runner, plus the data folder, the file, the read-only attach of
silvermere's database, and `database = "postgres"` refused here.

### 4. Backups and install checks

silvermere-lua.

- `silvermere backup` / `restore` cover the spaces.
- The checks, each a PR with its docs section in `docs/pack-tables.md`, PostgreSQL first.

### 5. Stores at the memory level

silvermere-lua, the part scripts see. `sm.store`, written behind under `SET LOCAL ROLE`
(PostgreSQL), then on the pack's file (SQLite); size limits. In this repo, `mock_sm` gets
`sm.store` so pack tests run without a database.

### 6. The character load level

silvermere-lua. Rows loaded when a character enters, written and dropped when they leave;
`max_load`.

### 7. Sharing between packs

silvermere-lua. Waits on packs loading in dependency order
([silvermere-lua#88](https://github.com/jyurkiw/silvermere-lua/issues/88)).

### 8. Hooks instead of writes

silvermere-lua. `character_deleted`, then `character_saving` / `character_saved`, then room
events.

### 9. Tools see arena-spawn lairs

This repo and silvermere-tools. **Needs no pack tables**, so it can go first.

- **Built:** the orc hole, the Western Bridge and Newhaven's arena declare their spawns with
  `rb.lair{ type = 'arena-spawn', monsters = { ... } }` (`systems/commons/rooms.lua`).
- **The gap:** `commons` passes `sm.define.room` only `maxlevel = 0` and `maxmonsters`, and
  hands the list to `commons.spawns` (a `tick` hook). `smt mudplay-set` reads room records,
  so it sees no lair.
- **Why:** `smt mudplay-set` runs the packs' definition pass in its own Lua VM, so
  `commons.spawns.room` runs there with every list, but it only hands the list to a
  `sm.room.on('tick')` closure, and in the definition pass `sm.room.on` is a stub. The list
  is dropped.
- **The fix:**
  - **commons:** `spawns.room` also keeps each room's spec, by map and room, and a public
    `spawns.list()` returns them: map, room, `monsters` (with weights), `always`, `min`,
    `max`. Documented as being for tools.
  - **smt:** after the definition pass, when `commons` is loaded, it calls `spawns.list()`
    in the same VM and writes a `Lair` for each room in the MudPlay set (the list's monsters
    and `(Max n)`), so MudPlay's lairs for those monsters fill in too; `smt serve` shows
    them as lairs on the map and the monster pages.
  - **silvermere:** unchanged.
- **The limit:** a pack with its own tick spawner, not `commons.spawns`, stays invisible to
  tools. The book says to use `commons.spawns` for spawns tools should see.
- **Not taken:** a spawn-list field on `sm.define.room`. It would work without `commons`,
  but it changes silvermere's room type for a tool's sake.

### 10. Docs

- silvermere-lua's `docs/pack-tables.md`: the rules, the rewritten tables, dead IDs on
  SQLite, the SQL patterns. Written alongside parts 4 to 8.
- This repo: a book chapter on pack tables, and the pack skills (`silvermere-pack-pr`,
  `silvermere-rooms-zones`) told about stores.
- **The book must say:** the term is "pack tables", not "mods" (which are Nightmare Redux
  `.mdb` files); name the schema on every table, always (`armsman.rooms`, `public.rooms`),
  and find silvermere's schema yourself; unions join on game numbers, never `id`; echo
  copies start empty and the pack fills them, rebuilt or kept; after a PostgreSQL
  collision, fix the names and run `scripts db init`; a silvermere schema change can break
  echoes.

## Testing

- **PostgreSQL first.** silvermere-lua's tests for this run on PostgreSQL
  (`SILVERMERE_DATABASE_URL`), then SQLite as each SQLite half lands.
- **The one-way line is tested, not trusted:** on each database, a pack migration and a
  pack store write that reach silvermere's tables or another pack's space must fail, and
  silvermere's own user must read and write a pack's space.
- **Packs** test their store use through `mock_sm`, without a database.
- **A restart test:** rows written, the server stopped, the rows back after a start.

## Still to settle

Nothing at the moment.

## Decisions

**2026-12-02** (from mod-tables.md, still standing):

1. Silvermere's tables are read-only to every pack; there's no trusted pack.
2. Tables are defined in SQL, unless an easy declarative tool turns up.
3. Rope, not guardrails: only what breaks silvermere stops an install; risky choices get a
   warning and a docs section.
4. Every install error points at a docs section, and a test checks the section exists.
5. A pack may require PostgreSQL.
6. Dead IDs on SQLite are a documented limitation; checking an ID still exists is the
   required pattern.
7. No uninstall beyond removing scripts; restoring a backup undoes a pack.
8. A pre-hook that fails or goes over budget leaves the save as it was.
9. Every action gets hooks, destructive ones first; `character_deleted` is the first.
10. Overlays come over from the old fork for content that changes only with the pack.
11. The install creates schemas and roles on an admin URL given for that install only, or
    prints the SQL with `--print-sql`.
12. No database calls from scripts; packs use only their stores.
13. Load levels per store (`memory`, `character`); the pack's is its highest; the sysop can
    cap it.
14. Packs may use each other's stores and tables by declaring the dependency and the access
    (`read` or `write`); the install grants it and the sysop can limit it.

**2026-12-17:**

15. A pack asks for a space with `[data] db_support = true`, with optional `username`
    (default `{pack}_db_user`) and `schema_name` (default `{pack}`), used on PostgreSQL only.
16. Two sections, `[data]` and `[db]`.
17. A PostgreSQL collision stops the install and nothing is made; once resolved,
    `silvermere scripts db init <pack>` sets the space up.
18. `silvermere scripts install` makes the space.
19. `username` is a no-login role. Silvermere's user is a member with `INHERIT` and reads and
    writes every pack's space directly; pack writes run under `SET LOCAL ROLE`.
    **Restrictions are one way: packs are restricted, silvermere is not**, and tools connect
    as silvermere's user.
20. The SQLite space is a file in a data folder that mirrors the packs folder, so `scripts
    update` and `scripts remove` never touch it. Backups include it.
21. `[db] echo` copies silvermere's content tables, opt-in per table, default none, with
    `"all"` for every content table. Columns and types only: no foreign keys, no `id`
    sequences. Account, character and live-state tables can't be copied.
22. Echo copies start empty and the pack fills them, rebuilt at start or kept.
23. Beyond the echo, a pack's space is its own, and its responsibility.
24. Pack SQL names the schema on every table, always, and finds silvermere's schema itself.
    Using the database correctly is the pack's job; silvermere's database use doesn't change.
25. Silvermere never queries the packs' spaces: pack content joins the world in memory.
26. Silvermere schema changes aren't handled ahead of time; we follow upstream if it ever
    changes. Sysops running packs accept the risk.
27. Room and map numbers for pack rooms are given out at start, and the tables rewritten as
    upstream does. Packs keep run-time changes in tables of their own.
28. Tools see `arena-spawn` lairs without pack tables (part 9).
29. Low impact on silvermere is the rule for every choice: Lua and hooks, not changes to
    silvermere's code paths.
30. **The name is "pack tables"**, not "mod tables" or "module DB": "mod" means Nightmare
    Redux `.mdb` mods. The book says so explicitly.
31. **PostgreSQL first, SQLite second**, in every part.
32. **mod-tables.md is deleted**; what still stands is in this doc.
33. **`silvermere scripts db init <pack>`** sets a space up after a collision. Any other
    database commands for packs go under `scripts db` too.
34. **The data folder is `data/packs/<pack>/`.**
35. **Silvermere schema and migration problems wait until there is one.** Nothing is
    designed for them ahead of time, the echo's content-table list included; we'll know the
    shape of a problem when it's in front of us.
36. **Tools see `arena-spawn` lairs through `commons.spawns.list()`** (part 9): commons keeps
    each room's spawn spec and returns them, and smt reads them after the definition pass.
    Silvermere doesn't change.
