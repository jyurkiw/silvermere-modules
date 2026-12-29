# The High Fells

A zone for levels 33 to 42, off the end of Fourways' northwest road: 717 rooms, past a gorge with no bridge. Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`, and nothing in the database.

```sh
silvermere scripts install jyurkiw/silvermere-modules:zones/high_fells
```

It starts with **Dagna Deepdelve,** at a winch on a shelf under the lip. ASK DAGNA WORK.

| Read | For |
|---|---|
| [design/story.md](design/story.md) | what happened, who knows which bit of it, and what they have wrong |
| [design/sub_zones.md](design/sub_zones.md) | the ten sub-zones and the ways round them |
| [design/map.md](design/map.md) | the maps |
| [design/quests.md](design/quests.md) | every quest and what it pays |
| [design/monsters.md](design/monsters.md) | every monster and boss, the bosses' tricks, and how they fought when they were measured |
| [design/items.md](design/items.md) | the gear and the story's things |
| [design/events.md](design/events.md) | the lifting, the storm and the flight |
| [debug.md](debug.md) | starting the events by hand |

These give everything away. Whoever wants to play it shouldn't read them.

## Where things are

| Folder | Has |
|---|---|
| `areas/` | the rooms, a file for each part, drawn as text |
| `fells.lua` | the ways a room is filled, and which edge joins which |
| `monsters/` | the bosses, the people, and who only comes with an event: a JSON file each. |
| [`high_fells_monsters`](../../monsters/high_fells_monsters) | a pack of its own: the zone's ordinary monsters, with what they drop and cast, for other zones to use too |
| `items/`, `spells/`, `shops/` | what's worn, what's carried, the monsters' spells, the shops: a JSON file each. `items/reading.lua` is what READ shows. |
| `story/` | `main.lua` and `side.lua`, the quests; `crossing.lua`, the gorge; `stones.lua`, the bridge's; `bosses.lua`, the tricks; `answers.lua`, what's said of other zones |
| `answers.lua` | what a person's JSON file `run`s when they're asked, and which file of `story/` has it |
| `events/` | the three world events |
| `tests/` | the check, every quest from the asking to the pay, every trick and its answer, the events won and lost |

| Setting | |
|---|---|
| `lifting_minutes_min`, `lifting_minutes_max` | minutes between two raids on the pens: 120 to 240 |
| `storm_minutes_min`, `storm_minutes_max` | between two storms: 150 to 300 |
| `flight_minutes_min`, `flight_minutes_max` | between two flights: 200 to 420 |
