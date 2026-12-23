# Monsters from scratch: the orc thief

This tutorial builds a new kind of monster, an orc thief, from nothing but Lua. By the end it:
- spawns where you put it, or on its own in the rooms of its group;
- fights with two attacks of its own, in its own words;
- has a random name, an arrival line and a death line;
- answers players who ASK it about things;
- carries a dagger and a few coins, and drops them when it dies;
- gives experience like any stock monster.

You'll use:

- `sm.define.monster`, and `sm.id.monster` for its number
- `sm.define.message` for its attack, arrival and death lines
- `sm.define.text` for its names and its ASK answers
- `sm.room.spawn`, and the room fields that spawn monsters on their own

> **This tutorial writes everything out in full, on purpose.** Every message, text block and field is defined by hand, so you can see the base structure a monster is made of and what each piece does. Real packs don't build monsters this way: [section 13](#13-the-same-thief-with-commons) builds the same orc thief in one call with commons' `monsters.build_monster`, which writes the messages and text blocks for you. Read this far to understand them; use section 13 to make monsters.

The finished pack is in [section 12](#12-the-whole-pack). It needs silvermere-lua's monster definitions (its `scripts/define-monster` stack, PRs 69 to 73). The field-by-field reference is silvermere-lua's [`docs/scripting.md`](https://github.com/jyurkiw/silvermere-lua/blob/main/docs/scripting.md#new-monsters). This chapter explains what each field does in play.

## 1. The smallest monster

```lua
sm.define.monster{ id = 'orc_thief', name = 'orc thief', level = 4, maxhp = 38 }
```

That is a whole monster. Only `id`, `name`, `level` and `maxhp` are required:

- **`id`** names it inside your pack. The first time the pack loads, the name gets a monster number, from 9000 up, and `scripts/ids.lock` keeps it: `monster thieves:orc_thief = 9000`. Commit `ids.lock` with the pack, as for every other record.
- **`name`** is what players see, 1 to 29 characters. Write it in lower case, as the stock monsters are: the game capitalises it at the start of a line ("Orc thief stabs you...") and leaves it alone inside one ("You swing at orc thief!").
- **`level`** is 1 to 1000. **`maxhp`** is its hit points, 1 to 32767. It spawns at full health.
- **Everything else has a default.** The monster is `It`, `Neutral` and of type `Lair`. Without attacks it has none, and it gives no experience until you give it `exp`.

`sm.id.monster('orc_thief')` gives the number anywhere in your scripts, before or after the definition. Spawn it from a hook with:

```lua
local m = sm.room.spawn(map, room, { monster = sm.id.monster('orc_thief') })
```

`sm.room.spawn` keeps to the room's rules: it returns `nil` when the room is full (its `maxmonsters`).

## 2. The numbers of a fight

```lua
level = 4, exp = 30, maxhp = 38, hpregen = 2,
energy = 1000, ac = 12, dr = 2, bsdefense = 10,
```

- **Experience** for killing it is `exp` × `level`: 30 × 4 = 120 here. The killer's party splits it as for any monster.
- **`hpregen`** is the hit points it gets back on each slow tick, up to its `maxhp`.
- **`ac`** is its defence: what a player's accuracy has to beat. **`dr`** takes damage off each blow. A small `dr` stops weak blows completely. With `dr = 2` a bare-handed level 5 player mostly gets "hits, but glances off its armour".
- **`bsdefense`** (0 to 255) is its guard against backstab. A backstab is defended with the average of half the `ac` and twice the `bsdefense`.
- **`energy`** is what it gets to spend each combat round, 1000 by default. Each blow costs its attack's `energy` (section 3), at least 200 and at most the whole pool. It strikes until the pool can't pay for the next blow, never more than 6 times a round. With `energy = 1000` and attacks that cost 300 and 200, the thief strikes 3 times most rounds.

## 3. Attacks

```lua
attacks = {
  { pct = 80, accuracy = 25, min = 2, max = 6, energy = 300,
    hitmsg = sm.id.message('thief_stab'),
    defmsg = sm.id.message('thief_turned'), missmsg = sm.id.message('thief_missed') },
  { pct = 20, accuracy = 15, min = 1, max = 3, energy = 200,
    hitmsg = sm.id.message('thief_kick'),
    defmsg = sm.id.message('thief_turned'), missmsg = sm.id.message('thief_missed') },
},
```

- **Choosing an attack:** each blow picks one attack, by its `pct`. Here 80% of blows are stabs and 20% are kicks. The `pct` values must add up to 100, and a monster has at most 5 attacks.
- **`accuracy`** is that attack's chance to hit. It is set against the player's defence, as a player's weapon accuracy is against `ac`.
- **`min`, `max`** are its damage. The player's armour takes its share off.
- **`energy`** (required) is the blow's cost from the monster's `energy`. Cheap attacks mean more blows a round.

**The words.** Each attack names three messages: `hitmsg` for a hit, `defmsg` for a blow that does no damage, and `missmsg` for a dodge or a miss. Attacks can share a message, as the stab and the kick share `defmsg` and `missmsg` here.

> **A monster without a `weapon` must give every attack all three.** The game's built-in combat lines take their verb from the monster's weapon. With no weapon, a hit would read "Orc thief  you for 1 damage!", with the verb missing. So the server refuses such an attack at start, naming the message it lacks:
>
> ```text
> sm.define.monster attack 2: a monster without a `weapon` needs `hitmsg`, `defmsg` and `missmsg` on each attack, and this one has no `defmsg`: the game's own combat lines take their verb from the weapon
> ```
>
> A monster with a `weapon` may leave any of them out and get the game's wording.

The hit:

```lua
sm.define.message{ id = 'thief_stab',
  texts = { '%s stabs you for %d damage!', '%s stabs %s for %s damage!', '' } }
```

- **The first text** goes to the player who is hit: `%s` is the monster's name, `%d` the damage.
- **The second** goes to everyone else in the room: the monster, the player and the damage.
- **The third** is left empty (`''`): a hit message doesn't use it.

The blows that don't hurt. These two messages share the work, so each text is labelled:

```lua
sm.define.message{ id = 'thief_turned', texts = {
  '%s lunges at you, but your armour turns the blow.',   -- no damage, to the player
  '%s lunges at %s%s, but the blow turns.',              -- no damage, to the room
  '%s lunges at you, but you dodge!' } }                 -- a dodge, to the player
sm.define.message{ id = 'thief_missed', texts = {
  '%s lunges at %s%s, who dodges.',                      -- a dodge, to the room
  '%s lunges at you and misses.',                        -- a miss, to the player
  '%s lunges at %s%s and misses.' } }                    -- a miss, to the room
```

- **`%s%s` before the player:** these texts get the weapon's verb as their second value, and the thief has no weapon, so that `%s` prints nothing. The next `%s` prints the player's name. Write the action yourself ("lunges at").
<details>
<summary>What each <code>%s</code> in these lines gets</summary>

Take the thief's no-damage line to the room, against a player named Gorin:

```text
'%s lunges at %s%s, but the blow turns.'
```

The game hands that text four values, and each `%s` takes the next:

| `%s` | Value | For the thief |
|---|---|---|
| 1st | the monster | Orc thief |
| 2nd | the verb | nothing: it has no weapon |
| 3rd | the player | Gorin |
| (none) | "his", "her" or "its" | not used by this text |

So the room sees:

```text
Orc thief lunges at Gorin, but the blow turns.
```

The empty `%s` holds the verb's place. Leave it out and every value after it moves up one: the player's name lands on the pronoun's spot and the blank on the player's, giving "Orc thief lunges at , but the blow turns."

The fourth value is there if you want it:

```lua
'%s lunges at %s%s, but the blow glances off %s armour.'
-- Orc thief lunges at Gorin, but the blow glances off his armour.
```

Every line a blow that doesn't hurt can show, with its values in order:

| The line | Its values |
|---|---|
| `defmsg` text 1: armour, to the player | monster, verb |
| `defmsg` text 2: armour, to the room | monster, verb, player, "his/her/its" |
| `defmsg` text 3: dodge, to the player | monster, verb, weapon |
| `missmsg` text 1: dodge, to the room | monster, verb, player, weapon, "he/she/it" |
| `missmsg` text 2: miss, to the player | monster, verb, weapon |
| `missmsg` text 3: miss, to the room | monster, verb, player, weapon |

- **The verb** comes from the monster's `weapon` item: its miss message's text 2 in the player's lines and in the armour line to the room, its text 3 in the other room lines. A weapon with no miss message lends its hit message's texts instead. The **weapon** value is the item's name.
- **Without a `weapon`** both are empty, which is why the thief's room lines start `%s lunges at %s%s`: the action is written out, and the empty verb is passed over.
- **Past the last value** each line has `*` values, so a `%s` too many prints `*`.

</details>

- **The others in the room** see these lines only if their message level is High (the `messages` setting). The player attacked always sees theirs, and everyone sees a hit.

<details>
<summary>Why every message has three texts, and what the <code>%s</code> are</summary>

A message is the game's own record type: it always holds exactly three texts, and `texts` must give all three. Each place that uses a message reads only the texts it needs and ignores the rest, so an unused text is written as `''`. This chapter uses messages four ways:

| Used as | Text 1 | Text 2 | Text 3 |
|---|---|---|---|
| an attack's `hitmsg` | to the player hit | to the room | not used |
| an attack's `defmsg`, `missmsg` | see the next note | | |
| `arrivemsg` | to the room | not used | not used |
| `deathmsg` | not used | not used | to the room |

**Filling in the blanks.** The game hands each text a fixed list of values, and each `%s` or `%d` takes the next one, in order. You can't skip one: to show the third value, the text needs two `%s` before it. A `%s` past the end of the list prints `*`, so don't write more than a line gets. For a hit:

| Text | Values, in order | Example |
|---|---|---|
| 1, to the player | monster, damage | `'%s stabs you for %d damage!'` |
| 2, to the room | monster, player, damage | `'%s stabs %s for %s damage!'` |

The game capitalises the first letter of a combat line, so `%s` at the start shows "Orc thief".

</details>

<details>
<summary><code>defmsg</code> and <code>missmsg</code>: which text is shown when</summary>

A blow that doesn't hurt ends one of three ways. The game takes the lines for each from these two messages:

| The blow | To the player | To the room |
|---|---|---|
| armour turns it aside (no damage) | `defmsg` text 1 | `defmsg` text 2 |
| the player dodges | `defmsg` text 3 | `missmsg` text 1 |
| a miss | `missmsg` text 2 | `missmsg` text 3 |

- **A dodge needs both messages.** For a monster with a `weapon` that leaves either out, the game uses its own dodge lines.
- **The values** each of these texts gets, and where the verb comes from, are in the note above ("What each `%s` in these lines gets").

</details>

One round of the thief, against a player who can take it:

```text
Orc thief stabs you for 3 damage!
Orc thief stabs you for 6 damage!
Orc thief kicks you in the shin for 2 damage!
```

Only `kind = 'normal'` attacks are supported for now. Spell and rob attacks are refused with a clear error.

## 4. What it carries

```lua
items = { { item = 1, pct = 50, uses = 0 } },
cash = { copper = 40, silver = 6 },
```

- **`items`:** up to 10. Each is rolled against its own `pct` when the monster spawns, so this thief has the item half the time. `item` is a world item's number, or one your scripts define (`sm.id.item('...')`). `uses` is the charges it has.
- **`cash`:** the most of each coin it carries (`copper`, `silver`, `gold`, `platinum`, `runic`). Each spawn rolls from 0 to that many of each.
- **When it dies** everything it carries falls to the floor.
- **`weapon`** names the item it fights with, and **`wornitem`** an item whose abilities it has. Neither is dropped when it dies: put the item in `items` too if it should be.

## 5. How it looks

```lua
desc = [[A wiry orc in a patched leather jerkin. Its eyes never leave your purse,
  and its hand never leaves its dagger.]],
gender = 'it', alignment = 'chaotic evil',
```

- **`desc`** is one paragraph, as a room's is. It's broken into lines of up to 70 characters, and a monster has 4 lines. LOOK joins the lines up again and wraps them to the player's screen.
  - **Write it as a Lua long string**, `[[ ... ]]`, as here. Its line breaks and the indent after them count as single spaces, so the script's lines needn't match the monster's. Don't build it from pieces with `..`: Lua joins those with nothing between them ("purse,and").
  - **A list of lines**, `desc = { 'A wiry orc', 'with a dagger.' }`, is kept as written, one entry a line. The game puts a space between lines when it joins them, so don't end them with one.
- **`gender`:** `It`, `He` or `She`, in any case.
- **`alignment`:** `Good`, `Evil`, `Chaotic Evil`, `Neutral`, `Lawful Good`, `Neutral Evil` or `Lawful Evil`. Two things depend on it:
  - **Following.** A `Neutral`, `Good` or `Lawful Good` monster always follows a player who attacks it. Any other follows only by its `followpct`.
  - **Its alignment group** (good, neutral or evil) decides which "defence against good or evil" abilities count when it is fought.

## 6. Where it lives

A monster's `montype` decides how it moves and where the game spawns it. The thief roams:

```lua
montype = 'Wanderer', genindex = 4, followpct = 40,
```

**Moving.** A monster only walks into rooms whose `mongroup` is its type's number:

| `montype` | number | moves |
|---|---|---|
| `Lair` (the default), `NPC` | 0, 2 | never wanders |
| `Wanderer`, `Living`, `Random` | 1, 3, 4 | wanders its group's rooms |
| `Group1` to `Group30` | 6 to 35 | wanders its group's rooms |
| `Guard` | 5 | patrols: its group's rooms, and rooms flagged Patrol |
| `Arena`, `Angel`, `Quest` | 36, 37, 38 | Arena: its rooms; Angel and Quest: special rules |

A wanderer that isn't fighting takes a step with a chance of `(100 - followpct) / 2` percent on each medium tick: 30% for the thief. At most 3 monsters wander in each tick across the whole world.

**`followpct`** is also its chance, in a fight, to take up the chase: once following, it goes after the player who leaves the room (see `alignment` above).

**Spawning on its own.** A room spawns a random monster from the monsters whose `montype` number is the room's `mongroup`:

```lua
sm.define.room{ id = 'thieves_alley', map = M.MAP, name = 'A Narrow Alley',
  mongroup = 1, minlevel = 3, maxlevel = 5, maxmonsters = 2, regendelay = 5 }
```

> **`minlevel` and `maxlevel` are compared with the monster's `genindex`, not its `level`.** The thief has `genindex = 4`, so this alley can spawn it. An alley with `minlevel = 5` never does, whatever the thief's `level`. A monster left at `genindex = 0` only spawns in rooms with no `minlevel`. Give your monster a `genindex` close to its `level`, unless you want it in other rooms' spawns.

- **The pick:** when several monsters fit the room, the game takes the first on its list and lets each later one replace it with a 30% chance. That's why the stock world keeps few monsters in one group and range.
- **`maxlevel = 0`:** the room spawns nothing on its own.
- **`specmon` and `genmonster`:** a room can name one monster instead. `specmon = M.THIEF` is the room's own monster: one at a time, brought back when a player walks in. A `Lair` room with `genmonster` fills up with that monster when a player walks in and no other player is there.

**How many at once.** `maxalive` caps how many are alive in the world at once (0, the default, means no cap). With `maxalive = 1` the monster is unique. After a kill it stays dead for `regenhrs` hours, give or take an eighth. `regenhrs` does nothing for any other `maxalive`.

> A pack's monster isn't in the database. Its count of how many are alive and its last kill time start fresh each time the server starts. So a unique monster killed just before a restart is back after it.

## 7. Its own words

Four fields name records your scripts define. Each can name a record defined before or after the monster, or a stock one.

### Random names

```lua
sm.define.text{ id = 'thief_names', text = 'B:sly\nB:scarred\nN:' }
namelist = sm.id.text('thief_names'),
```

A name list is a text block, one name a line:

| Line | Gives |
|---|---|
| `B:sly` | the word **before** its name: `sly orc thief` |
| `A:the bold` | the words **after** it: `orc thief the bold` |
| `F:Grukk` | a **full** name in its place: `Grukk` |
| `N:` | its **normal** name |

Each spawn walks the lines from the top. It takes each one in turn, and stops there with a 1-in-10 chance. So the first line comes up 10% of the time, the second 9%, and the last line takes everything left: here a plain "orc thief" 81% of the time. Put the common name last and the rare ones first.

### Arriving

```lua
sm.define.message{ id = 'thief_arrives',
  texts = { '%s slinks in from %s, one hand on a dagger.', '', '' } }
arrivemsg = sm.id.message('thief_arrives'),
```

The first text is shown to the room when it walks in or spawns. The second and third are left empty (`''`): an arrival message doesn't use them.

<details>
<summary>What the two empty texts are</summary>

A message always has three texts (see [the note in section 3](#3-attacks)). An arrival reads only text 1, so texts 2 and 3 can hold anything: `''` keeps it clear that they're unused. A stock message that a monster uses as its `arrivemsg` may have other texts there for other uses. They're ignored here too.

</details>


```text
sly orc thief slinks in from the north, one hand on a dagger.
```

> **The order of the two `%s` depends on whether it has a `namelist`.** With one, as here, they are its name, then where it came from ("the north", or "nowhere" when it spawns). Without one, they are where it came from, then its name: `'From %s, %s slinks in.'`. The stock game works this way, and it is kept as it is.

### Dying

```lua
sm.define.message{ id = 'thief_dies',
  texts = { '', '', 'The orc thief crumples, and coins spill from its purse.' } }
deathmsg = sm.id.message('thief_dies'),
```

Everyone in the room sees the **third** text when it dies. The first two are left empty (`''`): a death message doesn't use them.

<details>
<summary>Why the third text, and not the first</summary>

A message always has three texts (see [the note in section 3](#3-attacks)). The stock game's death messages put their room line in text 3, and silvermere reads it from the same place, so stock monsters keep working. Texts 1 and 2 are never shown for a death and can stay `''`. Nothing in the third text is filled in: it has no `%s` values, so name the monster in the words themselves.

</details>

### Talking

GREET and ASK read the monster's `talktext`, a text block of `KEYWORD:textnumber` lines. Its `link` is the block the monster answers a GREET with:

```lua
sm.define.text{ id = 'thief_greeting', text = 'The orc thief grins. "Lost, are we?"' }
sm.define.text{ id = 'thief_purse', text = '"Mine. All of it. Earned honest."' }
sm.define.text{ id = 'thief_gate', text = '"The guards sleep after the second bell."' }
sm.define.text{ id = 'thief_talk', link = sm.id.text('thief_greeting'),
  text = 'PURSE:' .. sm.id.text('thief_purse') .. '\n'
      .. 'GATE:' .. sm.id.text('thief_gate') }
talktext = sm.id.text('thief_talk'),
```

```text
> greet thief
The orc thief grins. "Lost, are we?"
> ask thief about his purse
"Mine. All of it. Earned honest."
> ask thief weather
orc thief has nothing to tell you!
```

- **Matching:** the keywords are matched anywhere in the question, in any case, in the order of the lines, and the first that matches answers. Put long keywords before short ones they contain.
- **No `link`:** a GREET gets "doesn't understand". **No `talktext`:** everything gets "has nothing to tell you!".
- **Answers that act:** an answer block's own `link` is run as an action block after it's shown, as in the stock quest-givers. Leave it out for answers that only talk.

## 8. Magic and the rest

- **`magicres`:** its resistance to spells cast at it, and to being knocked down by a smash.
- **`charmlvl`, `charmres`:** a caster below `charmlvl` can't charm it at all, and `charmres` is its resistance to charm and enslave spells.
- **`friendly_spells = true`:** players can heal and bless it, as they can another player: `cast mend soldier`. For guards and soldiers on the players' side. It can still be fought.
- **`undead = true`:** spells that only hurt the undead (Kill Dead) affect it.
- **`abilities`:** up to 10, written as for classes: `{ { name = 'Dodge', value = 10 } }`.
- **`tags`:** `tags = { 'thief' }` is accepted and kept, as for items, but hooks have no `has_tag` for monsters yet. Until they do, keep a list of your monster numbers in the pack (`M.THIEF`).

**Spells.** A monster casts from a list after its combat rounds (`spells`), on a hit
(`hitspell` on an attack), as it spawns (`createspell`) and as it dies (`deathspell`). Spells
only monsters use belong to the Monster school, `magic = 'Mon-0'`. All of it, with a pack's own
poison, is in [Monsters that cast](monster-spells.md). A boss whose spell moves from player to player is in
[A boss with a mechanic](war-shaman.md).

**Groups.** Monsters of one group move together behind a leader, as stock ones do:

```lua
sm.define.monster{ id = 'orc_boss', ..., group = 100, grouprole = 'Leader', maxfollow = 4 }
sm.define.monster{ id = 'orc_thief', ..., group = 100, grouprole = 'Follower', maxfollow = 4 }
```

- **`grouprole`:** `Solo` (the default), `Leader`, `Follower` or `Stationary` (never wanders).
  A leader or follower needs a `group`.
- **`group`** is the number a leader and its followers share. Stock monsters use 0 to 27, so
  give yours 100 and up, or stock monsters of that group join your leader.
- **In play:** a follower waits where it is while a leader of its group is in the room; a
  leader that wanders takes followers of its group in its room along, up to `maxfollow`.
- **Followers only follow from the leader's room,** so spawn them together: a lair that spawns
  both, or an `arena-spawn` lair's list.

<details><summary>Why the follower has a <code>maxfollow</code> too</summary>

As in the original game, once the first follower has moved, the limit is read from **that
follower's** `maxfollow`, not the leader's. Most stock followers have 0, so a stock leader
mostly takes one follower along. Give your followers the leader's `maxfollow` and the whole
group moves together.

</details>

**Not supported yet.** A definition that gives one of these is refused with an error naming the
field, so nothing is silently dropped: random-event text (`randtext`) and `change` (changing a
stock monster).

## 9. When a definition is wrong

Every field is checked when the server starts, and a bad one stops the start with the pack, the field and what's wrong:

```text
sm.define.monster: the attacks' `pct` add up to 90; they must add up to 100
sm.define.monster: talktext = 4444: no such text block
sm.define.monster: `followpct` is 0 to 100, not 140
sm.define.monster attack 2: `energy` is 1 to 32767, not 0
```

A name that `sm.id` gave but no script defines (a typo, as `sm.id.message('thief_stabb')`) fails too: `sm.id.message("thief_stabb") names a message no script defines`.

## 10. Testing it

A test world gets the pack the way [Testing a pack](../docs/testing.md) shows. Then the test spawns the thief and plays:

```rust
const SCRIPT: &str = include_str!("../thieves.lua");

#[test]
fn the_thief_answers_about_its_purse() {
    let mut w = world_with(SCRIPT);
    let id = druid(&mut w, "Ayla", 5);
    spawn_thief(&mut w);          // fires the pack's `spawn_thief` hook
    let said = run(&mut w, id, "ask thief about his purse");
    assert_eq!(said, ["\"Mine. All of it. Earned honest.\""]);
    lua::stop();
}
```

Things worth a test of their own:

- **The kill:** set its hit points low, fight it, and check the experience line ("You gain 120 experience.") and what lands on the floor. Give the test player a weapon: bare hands rarely get through `dr`.
- **Its blows:** a round of the monster's (`attack_monster_user`) with its energy full, and the lines the player is told.
- **Spawning:** a room with your `mongroup`, `minlevel` and `maxlevel` spawns it, and one just outside its `genindex` doesn't.
- **Random rolls:** names, items and coins are random. Pin them with a list of one line, a `pct` of 100, or check a share over many spawns.

## 11. Trying it

Install the pack and restart the server (see [Packs](../docs/packs.md)). Then either:
- give a room of yours the thief as its `specmon`, or a `mongroup` and level range that fits it, and walk in;
- or fire the pack's `spawn_thief` hook from another pack, or from a command of your own.

**Removing the pack** removes the monster kind at the next start. A room that still names it as `specmon` or `genmonster` then stops the start with an error, so remove or change those rooms with it.

## 12. The whole pack

`thieves/thieves.lua`:

```lua
-- thieves.lua: the orc thief, a monster made from scratch

local M = {}

-- its words ---------------------------------------------------------------

-- the three texts: to the player, to the room, not used (section 3)
sm.define.message{ id = 'thief_stab',
  texts = { '%s stabs you for %d damage!', '%s stabs %s for %s damage!', '' } }
sm.define.message{ id = 'thief_kick',
  texts = { '%s kicks you in the shin for %d damage!', '%s kicks %s for %s damage!', '' } }
-- the blows that don't hurt, shared by both attacks (section 3)
sm.define.message{ id = 'thief_turned', texts = {
  '%s lunges at you, but your armour turns the blow.',   -- no damage, to the player
  '%s lunges at %s%s, but the blow turns.',              -- no damage, to the room
  '%s lunges at you, but you dodge!' } }                 -- a dodge, to the player
sm.define.message{ id = 'thief_missed', texts = {
  '%s lunges at %s%s, who dodges.',                      -- a dodge, to the room
  '%s lunges at you and misses.',                        -- a miss, to the player
  '%s lunges at %s%s and misses.' } }                    -- a miss, to the room
-- an arrival reads only text 1; a death only text 3 (section 7)
sm.define.message{ id = 'thief_arrives',
  texts = { '%s slinks in from %s, one hand on a dagger.', '', '' } }
sm.define.message{ id = 'thief_dies',
  texts = { '', '', 'The orc thief crumples, and coins spill from its purse.' } }

sm.define.text{ id = 'thief_names', text = 'B:sly\nB:scarred\nN:' }
sm.define.text{ id = 'thief_greeting', text = 'The orc thief grins. "Lost, are we?"' }
sm.define.text{ id = 'thief_purse', text = '"Mine. All of it. Earned honest."' }
sm.define.text{ id = 'thief_gate', text = '"The guards sleep after the second bell."' }
sm.define.text{ id = 'thief_talk', link = sm.id.text('thief_greeting'),
  text = 'PURSE:' .. sm.id.text('thief_purse') .. '\n'
      .. 'GATE:' .. sm.id.text('thief_gate') }

-- the monster -------------------------------------------------------------

M.THIEF = sm.id.monster('orc_thief')

sm.define.monster{ id = 'orc_thief', name = 'orc thief',
  desc = [[A wiry orc in a patched leather jerkin. Its eyes never leave your purse,
    and its hand never leaves its dagger.]],
  gender = 'it', alignment = 'chaotic evil',
  level = 4, exp = 30, maxhp = 38, hpregen = 2,
  energy = 1000, ac = 12, dr = 2, bsdefense = 10,
  montype = 'Wanderer', genindex = 4, followpct = 40,
  attacks = {
    { pct = 80, accuracy = 25, min = 2, max = 6, energy = 300,
      hitmsg = sm.id.message('thief_stab'),
      defmsg = sm.id.message('thief_turned'), missmsg = sm.id.message('thief_missed') },
    { pct = 20, accuracy = 15, min = 1, max = 3, energy = 200,
      hitmsg = sm.id.message('thief_kick'),
      defmsg = sm.id.message('thief_turned'), missmsg = sm.id.message('thief_missed') },
  },
  items = { { item = 1, pct = 50, uses = 0 } },
  cash = { copper = 40, silver = 6 },
  arrivemsg = sm.id.message('thief_arrives'),
  deathmsg = sm.id.message('thief_dies'),
  talktext = sm.id.text('thief_talk'),
  namelist = sm.id.text('thief_names') }

-- a spawn on demand, for testing and for other packs ----------------------

function M.spawn(map, room)
  local m = sm.room.spawn(map, room, { monster = M.THIEF })
  return m and m.id or false
end
sm.on('spawn_thief', M.spawn)

return M
```

Item 1 stands in for a dagger: use your world's dagger, or one your pack defines with `sm.define.item`.

## 13. The same thief, with commons

Sections 1 to 12 spell everything out to show the structure. A pack does the same with commons' monster builder: one call defines the monster, and writes and defines each message and text block it names. Only what's particular to this monster is written by hand.

`thieves/pack.toml` lists commons:

```toml
depends = [
  { name = "commons", source = "jyurkiw/silvermere-modules:systems/commons" },
]
```

`thieves/thieves.lua`:

```lua
-- thieves.lua: the orc thief, built with commons.monsters

local M = {}
local monsters = sm.require('packs.commons.commons').at_least(1).monsters

-- the kick's hit line says where it lands, so it keeps a message of its own
sm.define.message{ id = 'thief_kick',
  texts = { '%s kicks you in the shin for %d damage!', '%s kicks %s for %s damage!', '' } }

M.THIEF = monsters.build_monster {
  pack = 'thieves',
  id = 'orc_thief', name = 'orc thief',
  desc = [[A wiry orc in a patched leather jerkin. Its eyes never leave your purse,
    and its hand never leaves its dagger.]],
  gender = 'it', alignment = 'chaotic evil',
  level = 4, exp = 30, maxhp = 38, hpregen = 2,
  energy = 1000, ac = 12, dr = 2, bsdefense = 10,
  montype = 'Wanderer', genindex = 4, followpct = 40,
  attacks = {
    { name = 'stab', verb = 'stabs', miss_verb = 'lunges at',
      pct = 80, accuracy = 25, min = 2, max = 6, energy = 300 },
    { name = 'kick', verb = 'kicks', miss_verb = 'lunges at', hitmsg = sm.id.message('thief_kick'),
      pct = 20, accuracy = 15, min = 1, max = 3, energy = 200 },
  },
  items = { { item = 1, pct = 50, uses = 0 } },
  cash = { copper = 40, silver = 6 },
  arrive = '%s slinks in from %s, one hand on a dagger.',
  death = 'The orc thief crumples, and coins spill from its purse.',
  names = { before = { 'sly', 'scarred' }, keep = true },
  greeting = 'The orc thief grins. "Lost, are we?"',
  answers = {
    { 'PURSE', '"Mine. All of it. Earned honest."' },
    { 'GATE', '"The guards sleep after the second bell."' },
  },
}

function M.spawn(map, room)
  local m = sm.room.spawn(map, room, { monster = M.THIEF })
  return m and m.id or false
end
sm.on('spawn_thief', M.spawn)

return M
```

What the builder does with each part:

- **`pack`** is your pack's name, and required. The server names a record after the pack whose file calls `sm.define`, and here that file is commons, so the builder writes each name in full (`thieves:orc_thief`) to keep the records yours. `sm.id.monster('orc_thief')` in your own files still finds it.
- **Fields it doesn't know** (`level`, `ac`, `items`, `cash` and the rest of sections 2 to 8) go to `sm.define.monster` as they are.
- **`attacks`:** an attack with a `verb` gets its hit, turned and missed messages written from it, laid out as section 3 describes: "Orc thief *stabs* you for 3 damage!", "Orc thief *lunges at* you and misses!". `miss_verb` is the action for the blows that don't hurt; without it, `verb` is used. Any of `hitmsg`, `defmsg` and `missmsg` the attack gives itself is kept, as the kick's hit line is here, and the builder writes only the others.
- **`arrive`** goes in an arrival message's first text, and **`death`** in a death message's third (section 7). You write only the line.
- **`names`:** `before`, `after` and `replace` lists become the `B:`, `A:` and `F:` lines, and `keep = true` ends the list with `N:` (section 7, "Random names").
- **`greeting`** and **`answers`** become the talk block: the greeting is its `link`, and each answer a text block with a `KEYWORD:textnumber` line, in the order given (section 7, "Talking").
- **It returns** the monster's number, here kept in `M.THIEF`.

Two things come out differently from section 12:

- **The wording of the blows that don't hurt** is the builder's own ("..., but your armor turns the blow!", "..., who dodges!"). For lines of your own, give the attack its `defmsg` and `missmsg`, as the kick gives its `hitmsg`.
- **Each attack has its own messages**, named after it (`thieves:orc_thief_stab`, `thieves:orc_thief_stab_turned`, ...), where section 12's two attacks share `thief_turned` and `thief_missed`.

The builder's fields are listed in the [commons README](https://github.com/jyurkiw/silvermere-modules/tree/main/systems/commons#commonsmonsters). Under a plain Lua, the [mock_sm](https://github.com/jyurkiw/silvermere-modules/tree/main/tools/mock_sm) stand-in prints what the call defines, for checking it without a server.
