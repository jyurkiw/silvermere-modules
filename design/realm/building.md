# What every zone is held to

## Names and numbers

| Pack | Road | genindex | Follower groups |
|---|---|---|---|
| `red_valley` | `southeast_road` | 1000-1999 | 1100-1199 |
| `west_wood` | `west_road` | 2000-2999 | 1200-1299 |
| `sallow_mere` | `east_road` | 3000-3999 | 1300-1399 |
| `royal_city` | `northeast_road` | 4000-4999 | 1400-1499 |
| `high_fells` | `northwest_road` | 5000-5999 | 1500-1599 |
| `winter_march` | `pass_road` | 6000-6999 | 1600-1699 |

- **Spawning:** monsters that rooms make by themselves are `montype = 'Group13'`, which no stock monster or room uses, with a `genindex` of the zone's own. A room's `minlevel` and `maxlevel` are the band of genindex it
  makes, not levels. Give each kind or each family its own number: wolves 2100, alphas 2101, and a room with 2100-2101 makes both. A room needs `maxmonsters` too, or it makes nothing.
- **Monsters only a script or a den makes** have genindex 0 and `montype` `'NPC'` for people and `'Lair'` for the rest.
- **`group`** is the engine's word for a leader and followers. Followers copy the leader's `maxfollow`.
- **Records** are named in the pack, and never by number. The map is the pack's name.

## The files

```
zones/<pack>/
  pack.toml            depends on commons, old_trade_road, quest_tracker, realm (and events, debugger, if it uses them)
  zone.lua             return realm.zone{ ... }
  monsters/<folder>/   the bosses, the people and who comes with an event: a JSON file each
  items/, spells/, shops/, trainers/   a JSON file each
  answers.lua          what a person's JSON file runs when they're asked (systems/realm/README.md)
  areas/*.lua          one drawing or a few to a file, up to 800 rooms a file. Every file loads by itself
  story/*.lua          quests and givers: loaded after areas, whose rooms they name
  events/*.lua         world events
  README.md, debug.md
  design/story.md, sub_zones.md, monsters.md, items.md, quests.md, events.md, map.md
  tests/zone.rs, quests.rs, events.rs   listed in tests/packs.rs
monsters/<pack>_monsters/
  monsters/, items/, spells/   the zone's ordinary monsters with what they drop and cast, for any zone to use. It names nothing of the zone's
```

Files load in path order, a pack's JSON before its Lua, and a `sm.require` runs what's needed sooner.

## Every zone has

- **3 to 10 sub-zones,** each with its own look, its own kinds, a lair to work, somebody or something worth finding, and a stretch of the band. Harder outward.
- **A main story** from a person near the entrance, through every sub-zone, 8 or more quests long, with side quests off it.
- **At least two world events,** through [events](../../systems/events).
- **Lairs:** at least a third of the hunting rooms, a `rooms.lair { type = 'budget' }` with a `most` of 2 or 3, which has more in it for a party ([design/lairs](../lairs/README.md)). A den only where a place needs one: it costs a hook. What a monster's scripts or lasting spells do, tell `lairs.worth` or `lairs.spell`.
- **A boss at the end of each large sub-zone,** and one for the zone, for a party. The better the reward, the more people it takes. Bosses have mechanics that show in the text.
- **Items:** gear for warriors, mages, priests and thieves through the band, from monsters, bosses, quests and a shop or two. Power and price as in [numbers.md](numbers.md). No quest item is sold.
- **A healer and a place to rest** (`Protected`) near the entrance, and somewhere to sell.
- **Its hand-overs** from [README.md](README.md): its mark, its letter from the undelivered post, and what its people say to somebody with a neighbour's mark.

## Checked by

- **`Zones::load(&["<pack>"])`** loads a zone and what it depends on, in the server's order.
- `Zones::check` in [systems/realm/tests/zones.rs](../../systems/realm/tests/zones.rs): every way leads back, no room out of reach, every monster and item somewhere, and text that fits.
- **Every quest walked** from its giver to its pay, in a test, and the main story in one go.
- **Every event** started, won and lost.
- **The balance tool,** [tools/balance](../../tools/balance): each kind and boss against a warrior and a mage at the low, middle and top of its stretch, alone and in the numbers its lair has, and party fights for what's meant for parties. The results go in the
  zone's `design/monsters.md`, the bad ones too, with what each is meant for.
- **Variety:** at least one description in three different, over the zone.

## What the server allows

Measured on a synthetic zone of up to 9,600 rooms, over the stock world:

| | |
|---|---|
| **Loading** | 9,600 rooms add about 1 second in all to a start. Six zones of 1,000 are nothing to worry about |
| **A file** | 10 million instructions as it loads: 800 rooms fit. More has not been tried |
| **The very first start** | each new name is given its number then, and that's slow: about 15 seconds for the Red Valley and Highcrown together, and more with more zones. The numbers are kept in `ids.lock`, so it's the once. A test pays it every time it loads a zone |
| **Numbers** | a server has 10,000 for messages and 10,000 for texts, over all its packs. An attack takes three messages, and an ASK answer a text |
| **A hook** | 100,000 instructions for most, 10,000 for those in a blow, 1 million for a room's tick and events |
| **Monsters acting** | 300 are kept in the engine's active list at once, near players. Lairs elsewhere hold still, as stock's 3,100 do |
| **A room** | 15 monsters |
| **Stores** | the quest tracker's PostgreSQL tables. No zone has tables of its own |
