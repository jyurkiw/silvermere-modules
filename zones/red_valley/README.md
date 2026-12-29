# The Red Valley

A zone for levels 10 to 16, off the end of Fourways' southeast road: 592 rooms in six sub-zones, behind a landslide that somebody made. Needs `commons`, `events`, `old_trade_road`, `quest_tracker` and `realm`, and nothing in the database.

```sh
silvermere scripts install jyurkiw/silvermere-modules:zones/red_valley
```

It starts with **Tam Corrie,** the diggers' foreman, who wants his props looked after. ASK CORRIE WORK. Aldous Pell, in the wizard's tower at Fourways, trains anybody to level 11 who brings back the three silver stars he lost here. ASK PELL STARS.

| Read | For |
|---|---|
| [design/story.md](design/story.md) | what happened, who knows which bit of it, and what they have wrong |
| [design/sub_zones.md](design/sub_zones.md) | the six sub-zones and the way through them |
| [design/quests.md](design/quests.md) | every quest and what it pays |
| [design/monsters.md](design/monsters.md) | every monster and boss, and how they fought when they were measured |
| [design/items.md](design/items.md) | the gear, the shops and the story's things |
| [design/events.md](design/events.md) | the fall in the cutting, and the supper |
| [debug.md](debug.md) | starting the events by hand |

## Where things are, for whoever builds the next one

| Folder | Has |
|---|---|
| `areas/` | the rooms, a file for each sub-zone, drawn as text. `common.lua` has the ways a room is filled: wander, lair, den, somebody's home |
| `monsters/` | the bosses, the people, and who only comes with an event: a JSON file each. `tells.lua` is a boss that shows what it's about to do, and the word that gets out of its way |
| [`red_valley_monsters`](../../monsters/red_valley_monsters) | a pack of its own: the zone's ordinary monsters, with what they drop and cast, for other zones to use too |
| `items/`, `spells/`, `shops/`, `trainers/` | what's worn, what's carried, the monsters' spells, the shops, where to train: a JSON file each. |
| `story/` | `main.lua` and `side.lua`, the quests; `stars.lua`, Pell's; `papers.lua`, what can be READ; `words.lua`, a command that works in one room |
| `answers.lua` | what a person's JSON file `run`s when they're asked, and which file of `story/` has it |
| `events/` | the two world events |
| `tests/` | the check, every quest from the asking to the pay, both events won and lost, every boss's word |

Every file starts by saying what it's for.

| Setting | |
|---|---|
| `slide_minutes_min`, `slide_minutes_max` | minutes between two falls in the cutting: 100 to 200 |
| `supper_minutes_min`, `supper_minutes_max` | and between two suppers: 150 to 300 |
