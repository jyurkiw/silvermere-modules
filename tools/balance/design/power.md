# What is a class worth? (design)

**Status: approved, and steps 1 to 4 (the end of this page) are built.** Measuring showed the engine to be fast enough for something simpler than the search first planned: every class fights every lair. This page describes what was built.

The question is which classes' experience values are too high, and which are too low. To answer it, every class fights the stock game's lairs, alone, at every even level. How hard a lair it can beat is its **power**, and its power against what its levels cost says what its experience value should be.

The first thing to test is a hunch: that the Warrior, the cheapest class but one, is too cheap, because heavy armour is very strong and casters' defences don't keep up with it. The runs may say otherwise.

## The answer it gives

For each class, two suggested experience values beside the one it has:

| Value | The class would be... |
|---|---|
| **Fair by strength** | as strong as the middle stock class that has earned the same experience |
| **Fair by time** | as quick to level, hunting alone, as the middle stock class |

A class is called too cheap or too dear only when both say so.

The first is the main one. The second is there because a class may win hard fights but earn slowly, or the other way round. Where the two disagree, both are shown.

The middle stock class is the one that stays as it is: this says what each class is worth **next to the others**, not whether levels cost too much for everybody.

### An experience value isn't worth the same at every level

Experience needed grows by about a quarter a level up to 25, then by only 15%. So the same value costs more levels the higher you go. By the time a human Warrior (value 0) reaches the level on the left, with the same experience:

| Warrior | Halfling Thief (5) | Mage (40) | Warlock (85) | Cleric (120) | Halfling Ranger (175) |
|---|---|---|---|---|---|
| 10 | 9 | 9 | 8 | 8 | 7 |
| 20 | 19 | 18 | 17 | 16 | 16 |
| 30 | 29 | 27 | 25 | 24 | 23 |
| 40 | 39 | 37 | 35 | 34 | 32 |
| 50 | 49 | 47 | 45 | 44 | 42 |

(The value is the class's and the race's added together.) Two things follow:

- **A fair value is a curve too.** A class may be cheap at 10 and dear at 40. The report shows the fair value at each level, and one number for the whole climb.
- **Small errors in power are large errors in experience.** Being wrong by one level is being wrong by about a quarter of the experience at 20, and 15% at 40. So every fair value comes with its margin, and one whose margin takes in the value it has now is reported as fine.

## Who fights

**Every stock class, 1 to 15,** at levels 2, 4, 6 ... 50, alone.

| Class | Race | Stock classes |
|---|---|---|
| Has stealth | Halfling, the cheapest race with stealth | Missionary, Ninja, Thief, Bard, Gypsy, Ranger, Mystic |
| Has spells | Human | Paladin, Cleric, Priest, Warlock, Mage, Druid |
| Has no magic, or has Kai | Half-Orc | Warrior, Witchunter |

The first rule that fits is the one that counts: the Mystic has Kai, but stealth too, so it's a Halfling. A pack's class goes by the same rules, which makes the Kensei and the Sohei Half-Orcs. Human and Half-Orc add nothing to a class's experience value, and Halfling adds 25.

That's 15 builds at 25 levels: 375 points. Any other race can be asked for.

**Stats.** Each class starts from a hand-written order of milestones: strength for heavy armour, agility for criticals and stealth, the casting stat for casters, health for everybody. Points are spent level by level and never taken back, as in the game. Then the tool tries every order of the stats that matter to the class, at five levels, and keeps the one that wins most.

**Gear** is what stock shops sell, unlimited, that the class, level and strength allow, and that fits the level's purse (the purses `balance` has now). Armour comes in tiers as a character can wear and afford the next. Better gear is a later curve over this one.

**Spells** are the class's own, as its level gives them.

**No potions, no running away.** Everybody starts whole, with their lasting spells up: those of a minute or more that make them better, by the engine's own numbers.

### How they play

- **Basic:** one set of rules for any class. Open with a backstab if you can hide, heal when low, use the hardest attack there's mana for (an area spell when there's more than one to hit), and otherwise swing. It's built from the class's record, so a new class needs no new code. Which weapon, which attack, whether to cast, and which hindering spell to open with are each tried in fights, and kept if they win more. It knows which spells do nothing to the living or the dead, and which monsters resist fire.
- **Practised:** a short playbook in the class's own pack, for one that needs its powers used well. A class without one is measured with the basic rules, and marked so.

The stock classes are measured with the basic rules. A class whose play the rules get wrong is a fault in the rules, to mend before its number is believed.

## What they fight

**Every ordinary lair:** 2,946 rooms, but only 669 different mixes of monsters and lair size, so there are 669 opponents.

- **Bosses are left out:** any monster that takes an hour or more to come back.
- **Good folk are left out:** guards, rangers and others it's an evil act to attack. They never start a fight, and nobody levels on them.
- **A lair is filled for each fight as the game fills it,** its monsters picked at random from its band. So a mix turns up as often as players meet it.
- **All of a lair's monsters fight at once.**

### How hard a lair is

One monster's danger is how long it lasts times how hard it hits:

- **How long it lasts:** its hit points over what a reference fighter does to it a round, after its armour class and damage resistance.
- **How hard it hits:** the average damage of its attacks a round, each by its chance and its energy, spells included, with the odds of hitting the reference fighter.

They're multiplied, not averaged: a monster with twice the hit points and twice the damage is four times the trouble. For a group, each monster hits until its turn to die, so three alike are about six times as much trouble as one.

A **rating** counts doublings: one point more is twice the danger. It's only a first guess. After the stock classes have fought, each lair's rating is corrected by how they really did, the way chess ratings are, and the runs are scored again. What's left over is worth reading too: a lair that mages find harder than its rating and warriors easier says why.

## Finding a class's power

**Power is the rating of the lair a character beats 75% of the time.** For each class and level:

1. **Every lair, 50 fights.** All won or all lost settles it. Otherwise it fights 200, and where it wins 55 to 92%, 1,000.
2. **A curve** of wins against rating through all 669 gives the 75% point. One odd lair can't throw it, as it could a search.
3. **The margin** comes from doing the sums 200 times over with the lairs drawn afresh.

A fight ends with a death or a win. One where neither side has gained ground for three minutes isn't a win.

**Common lairs count for more in the time value, not in power.** Power asks how hard a fight a class can win, wherever it is. The time value asks how fast it levels: experience an hour, resting and 20 seconds' walk included, in the best-paying lairs it beats at least 95% of the time, taking as many as add up to 150 rooms. That way one rich lair doesn't decide it, and the easy ones nobody would bother with don't drag it down.

## Testing the hunch about armour

Three experiments, on the same lairs and seeds with one thing changed, and stats and tactics chosen again:

1. **The Warrior in lesser armour:** the Warlock's chain, and the Ninja's padded cloth. The drop in power is what heavy armour is worth.
2. **The Mage in plate,** and the Priest. If that closes the gap, the gap is armour. If it doesn't, it's hit points or damage.
3. **Defence by level,** with no fights: armour class and damage resistance for each class at each level, with every defence spell up. It shows whether the spells keep pace.

## On your machine

- **Everything runs locally, on every core.** Each thread has a world of its own.
- **The same answer every time.** A fight's seed comes from who fights what and which try it is, never from the thread, so 1 thread and 16 give the same numbers.
- **Speed:** thousands of fights a second on the Ryzen 7 9800X3D, since a fight's world has only the ring in it. The full run takes a few hours, and `--quick`, five levels and fewer fights, about three minutes.
- **It can be stopped and carried on.** Each result is saved as it's done, and the same command goes on from there.
- **Results stay on your machine.** They name stock monsters and their numbers, which this repository doesn't publish. Only the classes' own totals are committed.

The report is one page to open in a browser: each class's power by level, power by experience, the fair values with their margins, and the lairs that were hardest for each class.

## What it can't say

- **What a class is worth in a party.** Priests will look weak here, and so will Mages, who do much better in a group: they can save their mana for the big area spells. Both are marked **party basis** in the report, and their numbers aren't a reason to change them until there's a test for parties too.
- **What stealth is worth outside a fight:** getting past monsters, robbing and scouting.
- **What a clever player does.** The basic rules are plain, and plain rules flatter simple classes such as the Warrior. That matters for the very hunch being tested, so a result against casters should be checked with a playbook before anybody acts on it.

## Building it

Each step ends with something to look at:

1. **Any class, on every core.** Characters made from the class's record and the basic rules. Check: the Warrior, Mage and Priest come out as they do now, and 1 thread and 16 agree.
2. **Ratings and the search.** Check: the ranking looks right to you, easiest to hardest, before anything is built on it.
3. **The stock run and its report,** with the fair values.
4. **The armour experiments.**
5. **The pack classes,** with playbooks: Armsman, War Mage, Warden, Kensei and Sohei, which are built. The Necromancer, Smoke Binder and Warlord are only designs so far.

Later: parties, bosses in their own rooms, and better gear.
