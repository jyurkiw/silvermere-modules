# The Old Trade Road

A new zone west of Silvermere. Room 1/47, the Intersection of Westwall St. & Crown St., becomes the city's Western Gate. Its west exit leads onto a new map: the Old Trade Road.
- **The road:** it runs west and north over the Silver River.
- **The bridge:** a royal army squad guards it while an engineer studies the repairs.
- **The encampment:** the road ends at the barricaded gate of a royal military encampment.
- **The bandit hole:** a branch west of the encampment gate leads to a hole where goblin and orc bandits gather.

Everything is defined in Lua, the monsters included. The pack is `old_trade_road`.

## The map

The new map is **map 18**. The rooms are numbered from 1 in the order you walk them. G is the Western Gate (1/47).

**Map key:**
- `{14-16}` is the Western Bridge.
- `<19>` is the path towards the Ruined Farmstead.
- `<28>` is the Royal Military Encampment Gate.
- `(33)` is the bandit hole.
- `C` means a cicada lair
- `D` means a wild dog lair
- `F` means a frog lair
- `G` means a goblin lair (two kinds of goblins: tribesman and hexer)

```
(33)
     \
      [32]
           \
            [31]--[30]--[29]--<28>
                               |
                              [27]
                               |
                              [26]
                               |
                              [25]
                                   \
                                    [24]--[23]--[22C]--[21]
                                                           \
                                                            [20C]
                                                             |
                                                            <19>
                                                             |
                                                            [18]
                                                             |
                                                            [17]
                                                             |
                                                            {16}
                                                             |
                                                            {15}
                                                             |
                                                            {14}
                                                             |
                                                            [13FG]
                                                             |
                                                            [12]
                                                                 \
                                                                  [11]--[10]
                                                                             \
                                                                              [09]
                                                                                   \
                                                                                    [08C]
                                                                                     |
                                                                                    [07]
                                                                                     |
                                                                                    [06]
                                                                                         \
                                                                                          [05]--[04D]--[03]--[02G]--[01]--[G]  >> Silvermere
```

**How the map was drawn:**
- **The script:** `tools/zonemap.py` lays the walk out on a grid and checks that no two rooms land on the same square.
- **The main road** is `W W W W W NW N N NW NW W NW N N N N N1 N N N NW W W W NW N N N2`.
- **The branch** is `W W W NW NW3`, from room 28.
- **On to the Broken Bridge** is `N N NW W NW W NW N N NW W NW NW`, from room 33 (`tools/zonemap.py` draws it too).
- **Every exit has a way back:** a room's west exit pairs with the next room's east exit, and so on.

### Open questions on the layout

1. **Where the branch starts:** the request says the branch leaves "the 6th room after N1", but that's room 23. Room 23's west exit is already the main road (to room 24), so the branch can't start there. The request writes the branch as "N2-W-W-W-NW-NW3", so it's drawn from the encampment gate (28) here. The north gate is barricaded, so that's where travellers turn. Is that right?
2. **"The western gate overwritten room should be added to map 1":** I've read this as "the Western Gate stays room 1/47 on map 1, and its west exit is the start of the new map". If you meant that the old intersection should come back as a new room on map 1 somewhere else, say where.
3. **Room names:** only four of the rooms have names. The plan names the other road rooms "The Old Trade Road", as the stock game repeats names along a road, with a handful of descriptions used in turn. Name any you want different.

## Rooms

### The Western Gate (1/47): a change to a stock room

- **Name:** Western Gate.
- **Description:**

  > Before you stands the Western Gates of Silvermere. Smaller than the Main gates across the city, they stand over ten feet high, and are made of three foot thick, steel-banded hardwood. A guard tower stands north of the gate, manned by a lone sentry. Westwall St. continues to the north and south, while Crown street angles off to the east.

- **Exits:** the stock north (46), south (48) and east (449) exits stay. The new west exit goes to the Old Trade Road (18/1).
- **Indenting:** the game already indents a description 4 spaces when it shows it. It joins the room's seven stored lines into one paragraph and wraps it at 79 columns. Scripts never indent.
- **What's new is wrapping:** a script can give `desc` as one paragraph, and the definition breaks it into lines of up to 70 characters. A description that won't fit in 7 lines is an error naming how long it is.

### The Old Trade Road (18/1-16, 18-27, 29-32)

Ordinary road rooms. Room 18/1 is "The Old Trade Road", and its east exit goes back through the Western Gate.

### The Western Bridge (18/12 to 18/14)

> This sturdy wooden bridge has seen better days, but a squad of royal army soldiers stand guard as a royal engineer studies the bridge, taking stock of what repairs are necessary.

- **JUMP EAST** lands the player in the Silver River at 1/2377 (40%) or 1/2378 (60%), and **JUMP WEST** at 1/2381 (60%) or 1/2370 (40%). It's the bridge's own command (`commands` in each of its rooms' specs), so it works anywhere on the bridge and nowhere else. The player, the bridge and the river room each get a line, and the player is moved as a teleport does (`sm.room.move`). Built.
- **Built so far:** the bridge is three rooms in the road's path (`path_room_list[12]` to `[14]`), between `trade_road_11` and `trade_road_15`: its south end, its middle and its north end. The ends are Wanderer rooms. The middle (18/13) has the squad of three: an arena-spawn lair, `always = { engineer }`, soldiers and archers at random, `min = 3`, `max = 3`, `per_round = 3`, `regendelay = 5`. It fills on the first round a player is in the middle of the bridge, the engineer first, and a kill holds the next spawn back 5 minutes. A dead engineer comes back first once there's room.
- **A lair of 3:** the room holds three monsters from the Royal Army Soldier, Royal Army Archer and Royal Army Engineer. One of the three is always an engineer.
  - **When it fills:** like a stock lair, the room fills when a player walks into it with no other player there.
  - **How:** an `after_enter` hook spawns an engineer if none is alive in the room, then soldiers and archers at random until there are 3.

### The Royal Military Encampment Gate (18/28)

Barricaded by the royal army while they build a long-term encampment. It has no exit north for now. One Royal Sentry stands here, as the room's own monster (`specmon`), so the room brings it back when a player walks in and it isn't alive.

### The bandit hole (18/33)

Goblin and orc bandits spawn here, with the same logic as the Newhaven arena.
- **Normal spawns:** while the room has more players than wild monsters, there's a 90% chance each round that a bandit spawns.
- **Bosses:** every 10–25 spawns (a new number is rolled after each boss), the spawn is a Bandit Boss or a Bandit Lasso instead, one or the other at even odds.
- **The count is kept** in `sm.saved_world`, so it carries on across restarts.

### On to the Broken Bridge (rooms 34 to 46)

Room 33 is a fork: the orc hole northwest, the old road north. It goes on for 13 rooms, worse and worse kept
(`areas/road_north.json`).
- **The crossing (36):** the old goatpath cuts over the road between goat skulls on poles
  (`areas/goatpath.json`, [goatpath.md](goatpath.md)).
- **Lookouts (38, 41 and 44):** one orc sentry or half-orc mercenary each, a den of 1, back 5 minutes after it's
  killed.
- **The gorge (46):** once the Broken Bridge, now the south end of the merchants' new one. No monsters. Over it the road
  goes on to Fourways ([trade_town.md](trade_town.md)).
- **Numbers:** these rooms are added after all the others, so a new server gives the older rooms the same numbers
  as before. They're `trade_road_34` to `trade_road_46` by name, whatever their numbers are.

## Monsters

Every monster is defined in the pack (`sm.define.monster`, below). None of them copies a stock record. The numbers match the stock slum orcs the request names.

| Monster | On par with | Hit points | AC / DR | Exp | Notes |
|---|---|---|---|---|---|
| Royal Army Soldier | orc sentry | 46 | 15 / 1 | 35 | longsword; leather and chainmail |
| Royal Army Archer | orc sentry | 46 | 15 / 1 | 35 | longbow: arrow lines, the soldier's numbers |
| Royal Army Engineer | orc rogue | 30 | 10 / 1 | 22 | a dagger and a mallet; answers ASK BRIDGE and REPAIRS |
| Royal Sentry | orc lieutenant | 55 | 20 / 2 | 55 | longsword; chainmail |
| Goblin Bandit | orc rogue | 30 | 10 / 1 | 22 | short blade |
| Orc Bandit | thug | 28 | 14 / 1 | 20 | club |
| Bandit Boss | orc lieutenant | 55 | 20 / 2 | 55 | cash: a bandit's, and 1 gold more half the time |
| Bandit Lasso | orc lieutenant | 55 | 20 / 2 | 55 | lasso, below |

- **Attacks:** each monster gets two weapon attacks with the reference monster's accuracy, damage and energy. The hit and miss lines are written for its weapon ("slashes at you with a longsword").
- **The royal army** (soldiers, archers, engineers and the sentry) are monster type Guard, with a Lawful Good alignment. The game's monster AI has a Guard with any alignment but Lawful Evil attack only outlaws: players with enough evil points. So they leave anyone who isn't evil alone, and fight back when attacked.
  - **They go after any outlaw, whatever their level:** evil in MajorMUD is a choice. What keeps them from splattering a low-level evil character is their strength: an orc sentry's, not a Silvermere town guard's.
  - **Genindex 0:** no stock Guard room's band starts below 1, so they spawn only where the road puts them.
- **The bandits** are Chaotic Evil and attack anyone, as the slum orcs do.
- **Cash:** each bandit carries a slum orc's coins. The Bandit Boss carries a bandit's, and the `monster_loot` hook drops 1 gold more half the time.
- **Lasso:** when the Bandit Lasso picks its first target, it throws its lasso.
  - **The roll:** 3 times in 4 it hits, and the player is rooted for 3 rounds. They can't move, and the game says why, as for a held player.
  - **A miss** gets a "misses" line for both the player and the room.
  - **Once per fight:** the lasso is thrown only when the monster first chooses its target, not at every target.

### Open questions on the monsters

4. **The archer's weapon:** answered: a bow, with the soldier's numbers and "fires an arrow into you" lines.
5. **The engineer:** built as the table has it: a Guard like the squad, as weak as an orc rogue, with a dagger and a mallet. It fights back when attacked.
6. **Killing the royal army:** should killing a Guard give evil points, the way an outlaw's killing does? The stock rule for Guards applies unless we change it.
7. **Drops:** should anything drop besides cash? For example the soldiers' longswords now and then, or a Bandit Lasso's lasso as an item.

## What the engine needs (silvermere-lua)

The pack needs four things the engine doesn't have yet. Each is a small PR of its own.

1. **New rooms and maps.**
   - **New rooms:** `sm.define.room{ id = 'trade_road_1', map = M.MAP, ... }` makes a new room.
   - **Names in the lock:** room and map names go into the id lock (`ids.lock`), like every other record. `sm.id.map('old_trade_road')` gives the new map its number the first time the pack is installed (here 18) and keeps it. `sm.id.room('trade_road_1')` does the same for a room's number on its map.
   - **The next free numbers:** `sm.map.next()` and `sm.map.next_room(map)` give the first free map number and the next free room number on a map. The lock uses them for a new name, and a script can read them while it loads.
   - **Why a lock:** computing "the next free map" afresh at every start would give the same number to two packs, or move a pack's map when another pack is installed. The lock keeps the numbers once they're given.
   - **Exits in a definition:**
     - **The form:** `exits = { west = 'trade_road_2', east = { map = 1, room = 47 } }`, on a new room or a change.
     - **Other maps:** an exit to a room on another map becomes a Map Change exit, which the movement code already handles when the room is there.
     - **Clearing:** `west = false` clears an exit.
     - **Exit types:** locked doors, keys, tolls and other exit types come with the exits PR in the room plan. This one covers plain exits.
   - **Wrapping:** `desc` can be one paragraph, wrapped to lines of up to 70 characters.
2. **Monster definitions.**
   - **The call:** `sm.define.monster{ id = ..., name = ..., ... }`, as a new monster, or `change` for a stock one.
   - **The fields:** `desc` (4 lines), `type`, `group`, `genindex`, `alignment`, `hp`, `ac`, `dr`, `exp`, `energy`, `followpct`, `magicres`, `weapon` and `worn` (item numbers or names), `attacks`, `cash`, `items` (drops with their chance) and `tags`.
   - **`attacks`:** up to five `{ name, accuracy, pct, min, max, energy, hit, miss }`. The hit and miss lines become messages of their own.
   - **`sm.id.monster`** names a monster for rooms (`specmon`, `genmonster`) and for `sm.room.spawn{ monster = ... }`.
3. **A monster's first target.** A `monster_engages` hook (monster, player) fires when a monster without a target picks one. The lasso is a hook on it.
4. **Rooting a player.** `p:hold(rounds)` holds a player in place, as a Hold spell does, for that many rounds. Moving is refused with the held line.

Room hooks (`sm.room.on`), `sm.room.spawn`, `sm.room.move` and script commands are already in silvermere-lua (#31 and #32).

**Pinned: the orc hole as a lair in MudPlay.** The orc hole and the bridge's middle are `arena-spawn` lairs, so their monster lists are declared, but the lists go to `commons.spawns` (a `tick` hook), not into the room's record. A MudPlay set built by `smt mudplay-set` reads room records, so it shows the road's basic lairs but not these two. The fix gets the list to the tools without pack tables: part 9 of [pack tables](../../../systems/pack_tables/design/pack_tables.md#9-tools-see-arena-spawn-lairs). (It replaces the earlier plan of a table written at server start.)

**Pinned: spawn lines for the road's lairs.** The wild dogs (stock monster 50) spawn in room 2, beside the cow carcass, and the goblin tribesman in room 4, hiding in the bushes. Each should arrive with a line that says so: the dogs eating the carcass, the goblin bursting out of the bushes. A spawn line is the monster kind's own today, and the stock wild dog's can't be changed, so it needs a `before_spawn` hook in silvermere-lua ([jyurkiw/silvermere-lua#79](https://github.com/jyurkiw/silvermere-lua/issues/79)), which is in (silvermere-lua #82), and then an `arrive` field on commons' `rooms.lair`, not built yet. Until then they arrive with their kinds' lines.

## Build order

1. **This design note,** and the map.
2. **The new rooms and maps PR** (engine, 1 above).
3. **The Western Gate and room 18/1** (this pack). Also tutorial pages:
   - new rooms, exits and descriptions, with a room changed as an overlay;
   - rooms that run on hooks, with the Newhaven arena as the example;
   - basic monsters, once 2 lands.
4. **The monster definitions PR** (engine, 2 above), and the monster tutorial.
5. **The rest of the road:** the bridge and its lair, the encampment gate and its sentry.
6. **The engage hook and `p:hold`** (engine, 3 and 4), then the bandit hole, the bosses and the lasso.

## Removing the pack

The pack's rooms, monsters and the Western Gate change all come from its definitions. With the pack gone, the next start has none of them: room 1/47 is the stock intersection again, and map 18 is gone.
- **Players on map 18:** players who logged off there wake in their alignment's respawn room, as the room plan says for every pack's rooms.
- **Items** on the pack's floors are deleted.
- **Uninstall at your own risk.**

## The hidden warmage camp

GO TRAIL from room 6, down a warded game trail, to a hidden camp of royal army mages, with
Captain Janus and a tired priest; the giant cane toad; and random spawns along the road. See
[warmage_camp.md](warmage_camp.md).

## The army's camp and the goatpath

Drafts, not built: the camp behind the gate at room 28 ([army_camp.md](army_camp.md)), and the way the raiders take
round it to the bridge ([goatpath.md](goatpath.md)), a place to level above 10. That one also takes the road 13 rooms
past the orc hole, to a gorge.

## Files

The rooms are JSON, in `areas/`, a file for each place: where each room is, its ways out, who lives in it. The road
is `road.json`, with the Western Gate, the Western Bridge and the orc hole. To add or move a room, change its place's
file, by hand or in the studio.

The corn maze is the exception. It grows anew from its own tables, so its rooms are made in Lua (`maze/`).

The Lua is for what a place *does*: `old_trade_road.lua` is the main file, and starts the rest. Monsters are a file
each under `monsters/`.
