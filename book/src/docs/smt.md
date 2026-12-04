# smt, the database tool

`smt` (silvermere manipulation tools) is a command line for looking at and changing a silvermere world's database, on SQLite or PostgreSQL. It's handy while writing and testing packs. You can find the monster a lair makes, see what a shop charges, give a test character gold or an item, or move them to a room.

It lives in its own repository, [silvermere-tools](https://github.com/jyurkiw/silvermere-tools), whose README is the full reference.

```bash
cargo install --git https://github.com/jyurkiw/silvermere-tools
```

> **Stop the server before changing anything.** silvermere keeps the world in memory and writes it back as it runs, so a change smt makes while the server is up is overwritten. Looking is safe at any time.

## Configuration

smt reads `smt.toml` (or the file given by `--config` or `$SMT_CONFIG`):

```toml
database = "sqlite"            # or "postgres"

[sqlite]
path = "/srv/silvermere/data/silvermere.db"

[postgres]
host = "localhost"
database = "silvermere"
user = "silvermere"
password = "secret"
```

`--sl` and `--pg` pick a database whatever the file says. `-u` and `-p` give the PostgreSQL user and password.

## Commands

| Command | |
|---|---|
| `smt characters [full\|locations]` | Every character: ID and name, or the full sheet, or where they are. |
| `smt character <who> [full\|locations]` | One character, by ID or first name (part of it will do). |
| `smt character <who> add <coin\|xp> <n>` | Give copper, silver, gold, platinum, runic or experience. |
| `smt character <who> set location <map/room>` | Move a character to a room that exists. |
| `smt mon search <pattern>` | Monsters by name: XP for a kill, HP and AC. |
| `smt mon disp <name or ID>` | A monster's record: attacks, drops, spells, description. |
| `smt mon loc <name or ID>` | The lairs that can make the monster. |
| `smt item search <pattern>` | Items by name: where they're sold, prices, copy limits. |
| `smt item categories` | The item types and their counts. |
| `smt items list <category> [pattern]` | A category's items. |
| `smt item grant <item> <who> [n]` | Put items in a character's inventory. |
| `smt item remove <item> <who> [n]` | Take them out. |
| `smt map list` | Every map, with its room count. |
| `smt map <map> list` | A map's room names. |
| `smt map <map> search <pattern>` | A map's rooms by name, with their NPC and whether each is a lair. |

A pattern of plain text matches anywhere in a name. With `*` and `?` it must match the whole name.
