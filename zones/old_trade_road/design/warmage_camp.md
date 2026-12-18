# The hidden warmage camp, the cane toad, and Old Forde (design)

A hidden camp of royal army mages off the Old Trade Road, reached by GO TRAIL; a new road monster
with a poisoned bite; random spawns along the road; and Old Forde, a warlock who sells the
warlock weapon enchants from a pack of his own. Room numbers are the road's as of #87 (the
bridge at 14 to 16).

The camp's NPCs give the quests that make the road an alternative to the graveyard
trainer for level 10 to 11: see [section 10](#10-quests).

There's no command exit tutorial yet. The camp's GO TRAIL is the first command exit in the
road, so it gets the tutorial section (8).

## Status

- **Built:** the trail and camp, GO TRAIL, room 6's hint, READ MAP (with commons' tell-only
  commands), Captain Janus and the tired priest, the giant cane toad (no poison), room 12's
  lair, the road's random spawns, and the tutorial section.
- **Later:** the toad's poison (E4); Old Forde's pack (E1 to E3), with the silver athame he
  drops; and his quest to help warlocks and war mages get an athame without killing him.
- **Where it is:** `warmage_camp.lua`, a file of its own that `old_trade_road.lua` calls after the
  road. The toad and the road's random spawns are in the road's main file.
- **The open questions** below are answered:
  - **The trail:** GO TRAIL is the first SW, then 3 trail rooms.
  - **Not a safe room.** An evil character may kill Janus, the priest and, later, Old Forde.
    They're no great prize: each drops modest treasure.
  - **Level 10 difficulty:** Janus is the stock guard captain's fight and experience (700), the
    priest a little past the stock priest's (400).
  - **Spawning:** one random spawn a room, 10 minutes apart, without the dogs.
  - **The river** is the Silver River.
- **Treasure:** Janus carries up to 10 silver and 5 gold, and a 1% chance of the stock fine
  broadsword (#295), as the guard captain has; the priest up to 3 silver and 4 gold, and a 20%
  chance of a minor healing potion (#223). Old Forde, when he comes, gets a purse too, and
  something a little more special: a chance of the silver athame (section 5).

## 1. The map

```
  room 6 (the road)
     |  GO TRAIL  (a command exit in room 6's southwest slot, not listed)
  hidden_trail_1 --SW--> hidden_trail_2 --W--> hidden_trail_3 --W--> camp_entrance
                                                                    /       \
                                                    command_tent (W)    medical_tent (S)
```

- **GO TRAIL** is `rb.command_exit{ words = { 'go trail', 'enter trail', 'walk trail' }, ... }` in
  room 6's southwest slot. Room 6 uses southeast (back to 5) and north (on to 7), so
  southwest is free.
- **The trail:** after GO TRAIL, the player goes SW, W, then W into the camp: GO TRAIL is the first
  SW of "SW SW W", and the last W leads into the camp. See open question 1.
- **The way back** from `hidden_trail_1` to room 6 is a plain northeast exit. It's listed, so
  leaving the camp is easy, and finding it is the hard part.
- **The hint:** room 6 gets an addendum, as `[2]` and `[4]` have: *"A narrow game trail, almost
  lost in the weeds, leads off to the southwest."* The path's addendum list has no `[6]` yet.
- **Spawning:** the trail and the camp spawn nothing but their NPCs.

### Room drafts

Descriptions are one paragraph, second person, plain, like MajorMUD's own.

**Hidden Game Trail** (3 rooms, a path with its own blueprint):
> You are on a narrow game trail, so overgrown with weeds and brambles that you can barely make
> out the ground beneath your feet. The trees press in close on either side. You can feel the
> wards crackling in the air as you walk.

The exits sentence comes from the blueprint, as on the road.

**Hidden Warmage Camp** (the entrance):
> You stand at the edge of a hidden encampment, tucked into a hollow beneath the trees. A
> handful of patched canvas tents huddle around a smouldering cookfire, and robed figures move
> quietly between them. A large tent marked with a red cross stands to the south, while a
> smaller, ramshackle tent leans to the west.

**Medical Tent:**
> This large canvas tent reeks of blood, sweat and bitter herbs. Rows of cots line the walls,
> each holding an injured mage, warlock or war mage; some groan softly, while others lie
> terribly still. A handful of priests move between them, changing bandages and murmuring
> prayers, their faces grey with exhaustion.

**Command Tent:**
> This cramped tent was obviously erected in haste: its canvas sags, and one of its poles leans
> at an alarming angle. A small, flat rock serves as a table in its center, and a map of the
> old road is spread out across it, weighed down at the corners with stones.

**READ MAP**, a room command of the command tent:
> The map shows the Old Trade Road winding west from Silvermere. Neat marks in the corner show a
> detachment of the royal army encamped to the northwest, across the Silver River. Further down
> the road, a big red X has been drawn over the old bridge.

(I wrote "Silver River", the name the bridge and JUMP already use. Your note says "silvermere
river". See open question 6.)

## 2. The NPCs

All three are friendly: Lawful Good, `montype = 'NPC'`, `genindex = 0` (so no stock room spawns
them) and `followpct = 0`. Each is spawned in its room as the bridge's engineer is, by an
arena-spawn lair with `always = { npc }`, `min = 1, max = 1` and a `regendelay` (10 minutes
to start with). They can be attacked, and attacking a Lawful Good monster adds 10 evil points,
as with the bridge guards. They're a level above the road's monsters (open question 3).

Their talk uses `build_monster`'s `greeting` and `answers`. ASK matches a keyword anywhere in the
question, so `ask janus about the black horse` finds `HORSE`.

### Captain Janus (command tent)

| Asked | Says |
|---|---|
| GREET | Captain Janus looks up from the map and nods curtly. "Citizen. If you found us, the wards need work. Ask what you came to ask. ENEMIES, if you've any sense." |
| ENEMIES | "Orcs and goblins. Several tribes, united. They've taken up arms against the capital and its outlying cities, under a banner with a black HORSE." |
| HORSE | "We don't know what the black horse signifies," Janus says flatly. "We do know we've met far greater DANGER out here than we were sent to expect." |
| DANGER | Janus's jaw tightens. "An orc leader. Rides a manticore." He shakes his head. "Don't ask me how. Manticores eat anyone brave enough to try to ride them." |

### The tired priest (medical tent)

| Asked | Says |
|---|---|
| GREET | The tired priest looks up tiredly, as if you just woke him up. "Hm? If you're not bleeding, keep out of the way. And if you've a cut that burns, it may be POISON." |
| POISON | The priest rubs his eyes. "Some of the goblins have taken to WRANGLING giant poisonous toads, and coating their weapons with the venom. Half the men on these cots have it in their blood." |
| WRANGLING | "Cane toads, big as a dog. Don't ask me how they catch them. Just don't let one bite you." (optional: you put WRANGLING in capitals, so I gave it an answer) |

### Old Forde (camp entrance, from his own pack; section 5)

| Asked | Says |
|---|---|
| GREET | Old Forde squints up at you from an upturned crate. "Felt my wards on the way in, did you? Put 'em up myself. Best ENCHANTER around, I am, whatever they tell you." |
| ENCHANTER | "Helped my old master invent most of the weapon enchantment SPELLS the battle mage corps uses," Forde says, puffing up a little. "Not that anyone remembers." |
| SPELLS | Forde rubs a thumb against two fingers. "Might be willing to part with a few of 'em, if you're willing to help fund an old man's retirement." |

His description: *A scruffy old warlock in a threadbare robe, its hem singed in a dozen places.
His beard is stained with pipe smoke, and his eyes are still sharp.*

## 3. The giant cane toad

On par with an orc sentry (level 1, 35 exp, 46 hp, AC 15, DR 1, MR 40, 1000 energy). The
toad is slow and hits hard.

| Field | Value |
|---|---|
| level, exp, maxhp, hpregen | 1, 35, 46, 4 |
| ac, dr, magicres | 15, 1, 40 |
| alignment, montype, genindex | neutral, Wanderer, 4 (the goblin's band) |
| energy | 1000 |
| bite | 100%, accuracy 45, 6 to 16, energy 1000: one bite a round, where the sentry's blows cost 750 |
| poison | later (below): 20% of bites that land, 7 to 10 damage, 1 a combat round |

- **The poison needs the server** (issue E4). Monster definitions refuse spell attacks, and a
  script can't hurt or poison a player: there's `p:heal` but no `p:damage`. The stock way is an
  attack's `hitspell`: a spell cast on a hit, as stock poisons are (e.g. 'bee poison', #365).
  - **With E4:** the toad's bite gets `hitspell = cane_toad_poison`, a spell defined `like` a
    stock hit poison, with its value and duration tuned for 7 to 10 damage.
  - **Rate and chance:** whether stock poison deals 1 a round, and whether a hit spell can go off
    20% of the time, is checked in E4.
  - **Real poison:** cure poison and poison resistance then work on it as on any other.
- **For now the toad has no poison.** It's left for later, with E4. Everything else about the toad goes in now.
- **Room 12** gets a lair of one: `path_spawn_list[12] = rb.lair{ group = 'Wanderer',
  genmonster = M.GIANT_CANE_TOAD, maxmonsters = 1, regendelay = 2 }`.

## 4. Random spawns along the road

Every road room is a Wanderer room, mongroup 1. No stock room uses group 1, so a monster with
`montype = 'Wanderer'` spawns only in rooms whose group is Wanderer: the road's rooms and the
gate.

- **The road's own band:** the path's `spawn = rb.spawn_group{ group = 'Wanderer', minlevel = 4,
  maxlevel = 4, maxmonsters = 1, regendelay = 10 }`. Rooms then spawn monsters of genindex 4:
  the goblin tribesman (already genindex 4) and the toad. `maxmonsters = 1` and a 10-minute
  delay keep the chance low. Both monsters wander, so they spread out further.
- **Not on the bridge:** the bridge ends get `spawn = rb.spawn_group{ group = 'Wanderer' }` with no
  band, so wanderers can cross them but none spawn there. The middle keeps its squad (its band is
  0/0).
- **Not in the camp or on the trail:** no `spawn` at all, so there's no group and no wanderers.
- **The lairs keep their own monsters:** each lair room (2, 4, 8, 10, 12, 20, 22) spawns only
  its `genmonster`.
- **The gate's arena-spawn** sets its band to 0/0, so no random spawns there.
- **The cicada** is `montype = 'Living'` (group 3), so it doesn't join the random spawns. Its file
  has `folowpct = 45`. That looks like a typo for `followpct`; check whether `build_monster`
  drops it without an error.

## 5. Old Forde's pack

- **Where it goes:** `zones/old_forde_weapon_enchant_vendor`, named
  `old_forde_weapon_enchant_vendor` (a pack's name is its folder's: no dashes).
- **What it needs:** `depends = ["old_trade_road", "warlock_weapon_enchants"]`.

| It does | How | Works today? |
|---|---|---|
| Defines Old Forde (monster, talk) | `build_monster` | yes |
| Defines the silver athame, and Forde carries it | `sm.define.item{ like = 64, ... }`, his `items` | yes |
| A shop selling all six enchant scrolls | `sm.define.shop{ id = 'old_forde', like = Aiken, items = { ...six scrolls } }`, as `grizzled_warlock.lua` does | yes |
| Makes the camp entrance his shop, and spawns him there | `sm.define.room{ change = camp_entrance, room_type = 'Shop', shopnum = ..., desc = ... }` | **no: E1** (a change may only name a stock room) |
| Takes the scrolls out of the Blue Tower (174) and the aged titan (75) | a shop change that removes items | **no: E2** (a shop change only adds) |
| Puts the Arena Entrance (1/203) back to stock: Normal, no shop, its stock text and flags | `sm.define.room{ change = { map = 1, room = 203 }, ... }` after the enchant pack's own change | **no: E3** (packs load by name, so `old_forde...` loads before `warlock_weapon_enchants` and its change is overwritten) |
| Keeps Newhaven's flametongue | nothing to do | yes |

### The silver athame: Old Forde's drop

A warlock's ritual blade, drawn out to a sword's length: the longsword is to the athame what the
broadsword is to the fine broadsword. It's a new item, defined in Old Forde's pack
(`sm.define.item` takes all of it today):

| | longsword (#64) | silver athame | broadsword (#65) | fine broadsword (#295) |
|---|---|---|---|---|
| Damage | 3–12 | **3–13** | 3–13 | 3–14 |
| Speed | 1350 | 1350 | 1500 | 1500 |
| Weight | 90 | **80** | 100 | 90 |
| Strength | 45 | 45 | 50 | 50 |
| Level | 1 | **20** | 2 | 20 |
| Cost | 12 silver | **240 silver** | 13 silver | 250 silver |
| Abilities | BackstabAv -10 | BackstabAv -10, **HitMagical 1, Spellcasting +2** | BackstabAv -15 | BackstabAv -15, Quality 1 |

```lua
sm.define.item{
    id = 'silver_athame', like = 64, name = 'silver athame',
    desc = [[A long, double-edged blade of bright silver, its hilt wound with black cord and
      its fuller etched with tiny warding runes. It hums faintly in your hand.]],
    level = 20, mindmg = 3, maxdmg = 13, weight = 80, cost = 240,
    abilities = { { name = 'BackstabAv', value = -10 }, { name = 'HitMagical', value = 1 },
                  { name = 'Spellcasting', value = 2 } },
}
```

- **Forde carries it** at a 1% chance, the guard captain's for the fine broadsword: he isn't
  tough enough to earn a better drop. He has a purse like Janus's too.
- **Not in a shop.** For now, killing Forde is the only way to get one.
- **Later, a quest** (not built yet): Old Forde helps warlocks, and war mages if that pack is
  installed, make or earn a silver athame of their own. That way they don't have to kill him
  and turn evil for it. It'll be designed with his pack, and may want the athame `limit`ed or
  given a quest-only twin.

- **Who sells what, after:** Newhaven has flametongue, and Forde has all six. Shining Strike and
  Shock Strike, sold only by the grizzled warlock now, are then sold only by Forde.
- **Without the pack:** the camp entrance is a plain room with no Forde. The grizzled warlock and
  the other shops stay as they are.

## 6. Server work: silvermere-lua issues

- **E1. Change a room a pack defines.** Filed as [silvermere-lua#86](https://github.com/jyurkiw/silvermere-lua/issues/86). Let `sm.define.room{ change = { map, room } }` name a room
  defined by a pack this one depends on, as it names a stock room, with changes applied in load
  order. Forde's shop room needs it.
- **E2. Remove items from a shop.** Filed as [silvermere-lua#87](https://github.com/jyurkiw/silvermere-lua/issues/87). `sm.define.shop{ change = n, remove = { items } }`, applied in
  load order. Moving the enchants to Forde needs it.
- **E3. Load packs in dependency order.** Filed as [silvermere-lua#88](https://github.com/jyurkiw/silvermere-lua/issues/88). A pack's `depends` load before it (by name among the
  rest), so its changes go over theirs. E1, E2 and the 1/203 revert all need it.
- **E4. Hit spells on defined monsters.** Filed as [silvermere-lua#89](https://github.com/jyurkiw/silvermere-lua/issues/89). Accept `hitspell` on an attack in `sm.define.monster`
  (a spell number or `sm.id` name). Confirm that stock poison deals its damage a round at a
  time, and that a hit spell's chance can be 20% (if not, add a chance field). The toad's
  poison needs it.

## 7. Commons work

- **A room command that only tells:** `commands = { read = { ways = { map = { text = '...' } } } }`.
  A way with `text` and no `to` tells the player the text, and the room an optional line. READ
  MAP needs it. Small, and in commons.
- Everything else uses what's there: `rb.command_exit`, paths, side rooms, `rb.lair` arena-spawns
  with `always`, and `build_monster`'s talk.

## 8. Tutorial

A new section of the Old Trade Road tutorial: **"A way off the road: GO TRAIL"**.
- **Longhand:** a Text exit with two `sm.define.message`s (the words, and the three lines on the
  way through), as the Darkwood's GO PATH (1/1398) has.
- **With commons:** `rb.command_exit`, with the addendum as the hint.
- **READ MAP:** a command that only tells.
- **The camp's NPCs** go in the friendly monsters section, beside the bridge squad: friendly
  talkers, `greeting` and `answers`, and keywords leading to keywords.

## 9. Build order (one PR each, stacked)

1. **The trail and the camp:** rooms, GO TRAIL, room 6's hint, the tutorial section. No server
   work.
2. **READ MAP:** commons' tell-only command, and the command tent's map.
3. **Janus and the priest:** their monster files and talk, and the camp spawns.
4. **The toad and random spawns:** the toad (no poison), room 12's lair, the road's band,
   and no spawns on the bridge ends.

Later:
- **The toad's poison,** after E4.
- **Old Forde's pack,** after E1 to E3, with the silver athame.
- **Old Forde's quest** for the athame, for warlocks and war mages, after his pack.

The first four are on top of #87, since its room numbers are the ones used here.

## 10. Quests

Pack work: these use only what [quest support](../../../systems/quests/design/quests.md)
gives (the `quest_tracker` pack, `commons.quests`, and E5 for the trainer).

### Captain Janus: the road to level 11

- **A series.** Janus sends the player on several legs; the reward for the whole series is
  **level 11**, the road's alternative to the graveyard's tomb quests. After 11 the player
  trains at the stock trainers (the High Level Trainer for 12-20) or at a trainer in the
  royal army's camp across the river (not built yet).
- **Only leg 1 is designed now.** The other legs and the series' end come later.

**Leg 1: the orc hole.**

- **Given by** Janus, on a keyword that follows from his talk (proposed: `ask janus orcs`,
  or a new `DUTY` / `WORK` answer after DANGER). His lua clause starts the tracker quest.
- **The objective:** a kill count at the orc hole, through the tracker: `kind = 'kill'`,
  `where` = the orc hole, counted as "Orcs slain at the orc hole: n/N".
- **Hand in:** back to Janus; when the tracker says done, he marks the leg finished and
  sends the player on to leg 2 (when it exists).

**How level 11 is granted** (for the series' end, to design with it): a level-11 trainer
for every class (`sm.define.trainer`, E5, `trainclass` every class, levels 11-11),
somewhere in the camp, gated so only a player who finished the series can use it: an
Ability exit, `before_enter`, or TRAIN refusing with "You haven't progressed far enough to
use this trainer." This is also what gives pack classes a way to 11 at all.

### Captain Janus: the black horse emblem bounty (built)

A standing bounty beside the series, in `janus_emblems.lua`. Every orc and goblin raider wears
the black horse the tribes march under (Janus's HORSE answer) on an iron emblem.

- **The drop:** 10% of kills of a monster the orc hole spawned, wherever it dies. The hole
  spawns stock monsters, the slums' orcs among them, so the drop goes by `m.spawn_room` (the
  room a monster was generated in), not by kind: a slum orc killed in the slums never drops
  one.
- **The quest:** ASK JANUS EMBLEMS takes it (a tracker quest with no objectives, never
  finished, so QUESTS keeps listing it). Its data counts the emblems turned in.
- **The turn-in:** TURN IN EMBLEMS in the command tent, with Janus there, takes every emblem
  the player carries and pays 10 silver (a gold crown) each, in one go. Turning in takes the
  bounty too, for a player who never asked.
- **Engine calls it uses:** `p:take`, `p:give{ gold = n }` and `m.spawn_room` (silvermere-lua#115).

### Old Forde: the test quests (built)

`forde_test_quest.lua`, for trying the quest tracker on a server:

1. **The dogs:** ASK FORDE TEST, kill two wild dogs, ASK FORDE DOGS. Pays 5 gold, the stock
   dagger (#68) and 250 experience.
2. **The goblin**, offered only once the dogs are done: ASK FORDE GOBLIN, kill a goblin
   tribesman (the road's or the orc hole's), ASK FORDE GOBLIN again. Pays 50 gold and 2500
   experience.

### Old Forde: the silver athame

- **Gather parts** from enemies, mostly monster drops, and bring them to Forde, who forges a
  silver athame. The classic shape: `commons.quests.hand_in` checks and takes the parts, and
  gives the athame.
- **Built after his pack** (section 5), which waits on E1 to E3.
- **To design with his pack:** which parts, from which monsters, and at what drop chance;
  whether the tracker counts parts (`carry` objectives) so the player sees progress.

### Open questions (quests)

1. **Leg 1's target:** any monster killed in the orc hole, or only some kinds from its list
   (wild dog, orc rogue, dark goblin archer, orc sentry, half-orc sentry, goblin tribesman)?
2. **Leg 1's count:** how many? (10 proposed.)
3. **Leg 1's own reward,** if any, beyond moving the series on (experience, coin, an item)?
4. **Old Forde's quest:** for warlocks and war mages only, or anyone?

## Open questions

1. **The trail's shape.** Is it GO TRAIL into the first trail room, then SW, W, W into the camp
   (as above)? Or GO TRAIL, then SW, SW, W along it, then W into the camp (4 trail rooms)?
2. **Is the camp a safe room** (`Protected`: no fighting)? The NPCs are attackable otherwise.
3. **NPC strength:** how hard should Janus, the priest and Forde be to kill? I'd make them well
   above the road (level 10 or so) so a low-level evil character can't farm them.
4. **The road's random spawn rate:** 1 a room and 10 minutes is a guess. Should the dogs
   (stock monster 50, genindex 5) join the random spawns too?
5. **Pack name:** `old_forde_weapon_enchant_vendor` (spelled "vendor"), in `zones/`?
6. **The river's name:** "Silver River" (the bridge's) or "Silvermere river"?
