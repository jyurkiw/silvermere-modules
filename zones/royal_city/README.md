# Highcrown

A zone for levels 26 to 34, at the end of the northeast road out of Fourways. The road stops at a gate with no handle on it, and nobody stands there to explain. It's the royal capital, and it's shut.

Twenty-two years ago King Aldric sent Marshal Ash north with four thousand men, and a few nights later the gate was closed behind them. The city has been told that there's a plague outside, or a war, or the sea, by whom you ask. Bread
comes on Thursdays. Nobody under twenty-two has seen a field, and somebody lives well on all of it.

1,874 rooms inside the walls and 369 under them, in ten wards, eleven quests of the main story and twenty-two others, eleven bosses with tricks of their own, the Chancellor last, and two world events. The Royal Academy trains
any class from 26 to 50.

```sh
silvermere scripts install jyurkiw/silvermere-modules:zones/royal_city
```

It starts with **Porter Quill,** in the gatehouse, once you've found the way in: ASK QUILL POST. The first thing to find is one room back along the road.

| | |
|---|---|
| [design/story.md](design/story.md) | what happened, who knows what, and the way in |
| [design/sub_zones.md](design/sub_zones.md) | the ten wards, where it's safe, the short cuts, and the services |
| [design/map.md](design/map.md) | every map |
| [design/quests.md](design/quests.md) | the quests, the king's last errand, and the letters for the other zones |
| [design/monsters.md](design/monsters.md) | what lives here, what the bosses do, and what was measured |
| [design/items.md](design/items.md) | 77 things to wear or wield, and the rest |
| [design/events.md](design/events.md) | the bread riot, and the night the bells ring |
| [debug.md](debug.md) | the debugger's feeds and commands |

These give everything away. Whoever wants to play it shouldn't read them.

## Where things are

| | |
|---|---|
| `zone.lua`, `city.lua` | the zone, and its rooms with no name by their place on the map |
| `areas/` | the rooms, drawn as text in JSON, a folder to a ward, and one each for what's over or under it |
| `monsters/` | the bosses, the people, and who only comes with an event: a JSON file each. |
| [`royal_city_monsters`](../../monsters/royal_city_monsters) | a pack of its own: the zone's ordinary monsters, with what they drop and cast, for other zones to use too |
| `items/`, `spells/`, `shops/`, `trainers/` | what's worn, what's carried, the monsters' spells, the shops, where to train: a JSON file each. `items/reading.lua` is what READ shows. |
| `story/` | the way in, and the quests, a file to a ward; `bosses.lua`, the bosses' tricks |
| `answers.lua` | what a person's JSON file `run`s when they're asked, and which file of `story/` has it |
| `events/` | the two events, and what they pay |
| `tests/` | run with `cargo test --test packs royal_city` |

Needs `commons`, `debugger`, `events`, `old_trade_road`, `quest_tracker` and `realm`. No other zone of the realm is needed. Quill has a letter for somebody in each one that's installed, and the king's last errand is only given where the
Winter March is there to take it to.
