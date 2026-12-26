# What each class is worth to a script

**Status: approved. Step 1, one party on one loop, is built** (`balance walk`).

Nobody plays purely by hand any more. A client walks a loop, fights what's there, rests when it's hurt, and does it for hours. So a class is worth what it earns **an hour, on a loop, played by a script**, and that's the number its experience value should follow.

The first run ([results.md](results.md)) asked how hard a single fight a class can win. That stays, as a check. This asks how fast it levels.

## The test

A character walks a real loop in the real engine for hours of game time, with no one at the keys.

- **The loops:** MudPlay comes with 194 for the stock game, from 2 to 647 steps. The tool reads them from a MudPlay folder on your machine; none are copied into this repository.
- **The rooms are the real ones,** with their real lairs and respawn times, so an empty lap costs time, and a class that kills faster than a loop refills gains nothing from it.
- **What's measured:** experience an hour, deaths, time spent fighting, walking and resting, and laps.
- **For each class and level:** the loop that earns it most in a night, and the average of its best five, so one lucky loop doesn't decide it.
- **Same characters as before:** every class, every even level, shop gear, the same races.
- **Gold too,** the coins a loop drops, since that's what holds a low level back. Of the rest only a short list of common things worth carrying is picked up and sold (`sells` in `defaults.toml`).
- **No bosses.** On a busy realm they're always dead or camped, and the good chests are on somebody's timer. So a monster there's only one of is never there (`bosses` in `defaults.toml`).

## Money

The first run let everybody buy any one thing up to a price for their level, which put full plate on a level 10 Warrior and gave casters their spells for nothing. Now each has **so much gold for gear and spells together**, at what the shops really ask: the item's cost, the shop's markup and the buyer's Charm, by the game's own sum.

- **Alone,** a character has what it earned itself.
- **A party has one pot,** and more a head.
- **It's spent as a player spends it,** what matters most for everybody first: spells that hurt and heal, with one good blessing and one to hinder a crowd; then armour for the body and legs, which stops the most; then a weapon; then all the rest. Of each there's one price limit for the whole party, as high as what's left allows, so whoever is content with cheap leather leaves the money to the one in plate.
- **Every spell on the way is paid for,** those outgrown too.
- **Only what's really on sale:** no shop without a room, and nothing a shop never gets in again.

How much there is comes from the loops themselves: the experience a level takes, times the coins a place pays for it. A party leaves Newhaven with little; the slums pay about 12 gold for 1,000 experience till they're empty at 6; most places after them pay 2 to 4, some nothing. The figures in `defaults.toml` are on the low side on purpose.

## The script

It plays as MudPlay does with its settings as they come, but for running:

| | |
|---|---|
| Rest | below 60% hit points or 30% mana, until 95% |
| Run | never: everybody fights until they drop. `run_below = 20` turns MudPlay's own setting on |
| Heal | in a fight below 70%, a bigger one below 40% |
| Keep lasting spells up | while mana is above 70% |
| Sneak | between rooms, if the class can |
| Attack | an area spell for several monsters, then the best single one, then the weapon |

**Two settings are chosen for each class** by trying them: what it attacks with, and the most monsters it will take on in one room. A script's owner would set those. Everything else is the same for everybody.

**Mana, in a party.** This is how somebody who plays such a party does it:

- The party stops for a **healer's** mana, and nobody else's.
- **Poison** is cured between fights by whoever has a spell for it. Nobody can rest while poisoned, so without one a poisonous place is far worse than it looks.
- **A mage strikes by hand** and saves its mana for blessings and for area spells at four or more. When its mana is within a tick of full, it throws a bolt: the tick would be lost.
- **A druid** heals and fights with spells, both, so its party stops a lot. It's better off alone.
- **Blessings go on whoever they help,** as far as the mana that comes back pays for them.

It matters: at level 12 on the first loop, a party whose mage throws all it has and is waited for earns a third less.

Alone, everybody waits for their own mana.

**Coins are heavy,** three of them as much as one of anything else, and over two thirds of what they can carry a party walks slowly. So whoever has most room picks them up, and when everybody is just under a heavy load they go to the bank (`bank_at` in defaults.toml). It takes them as long as the way there and back is at their own pace, by ways anybody can go. What they might meet on it is left out.

**Who drops can be helped up.** At 0 hit points a character lies there bleeding until somebody types `aid`, and then gains 1 every 30 seconds; a heal cast on it by name lands too. So whoever is beside it aids it, whoever can heal by name does, the party stays till it's up, and the leader invites it again, all as MudPlay does. When the leader drops the night is over: its client forgets the party.

**The leader waits for whoever is held or knocked flat,** as a follower's client asks it to: the game puts a follower who can't move off the party's list. If it happens as the leader sets off, it goes back a room and invites them again, for two minutes at the most.

**Some monsters are skipped.** The gigantic black ooze takes 40 off every blow and heals faster than a party hurts it, so a script that attacks it stands there all night. Nobody attacks what's on the `skip` list, nor rests or casts beside it: they walk on. It's MudPlay's own list.

**Nobody runs.** MudPlay would, below 20%, but what runs from a party has to be fetched, and fetching by script is flaky, so people turn it off. That's also how the first test was fought.

**Fighters carry a shield** and a one-handed weapon where they can (`shield` in [defaults.toml](../defaults.toml)), as people play them. It matters: on the first loop a Warrior alone lasts the night 0 times in 30 at level 8 and 25 in 30 at level 11, and somebody who runs it says a lone character manages it from 11 or 12. With the hardest-hitting two-hander, and running, it looked possible at 8.

## When it goes wrong

**Nothing recovers by itself.** Clients are poor at putting a run right once something has failed, and it's the player who does it. So the test gives the script no help it wouldn't have:

- **A run is a night:** eight hours. A character who dies or hangs up is out until morning, and earns nothing for the hours that are left.
- **Alone, that's the end of the run.** One death at two in the morning costs six hours, so a loop that pays well and kills now and then is priced by what it does to a night.
- **In a party, a follower who falls or hangs up is lost to the party.** Nobody goes back for them, nobody invites them again, and the rest carry on short of a member.

Resting, and then going on with the loop, is ordinary play that a client does manage, so that stays.

## Stealth

A stealth class's value is set by the way scripts reliably play it:

1. **Plain:** no sneaking.
2. **Backstab first:** sneak from room to room, open each fight with a backstab, and finish it.

Both are tried, and the better at each level is kept. The stab may be made with its own weapon, changed for the usual one afterwards, as MudPlay does. The first run used one weapon for both.

**In a party the leader sets the pace.** Followers who sneak try again for as long as the leader is still walking, and somebody seen coming in gets no backstab. So a leader slowed by weight (over two thirds of what they can carry) gives them more tries: about 40% to 60% more backstabs a lap on the first loop. `slow = true` loads the leader to just past that line.

It still didn't pay there. Three stealth classes with a slow leader earned about 15% less in a night, and lost no fewer people; one Thief in a party of five made no clear difference. Time spent walking earns nothing. So gear leaves room for rope and coins, and going slowly is only ever tried on purpose. Harder loops may answer differently.

**Hit and run is a side test, and never sets a value.** That's to backstab, step out, sneak back in and do it again. Scripts have an option for it, but it's very flaky outside the Newhaven arena, and in a party it's far harder and seldom of use. A class priced for it would be priced for something most of its players can't do.

So it's run once for each stealth class, alone, and shown on a line of its own. In the engine it goes without a hitch, so what it shows is **the most it could be worth**, not what a script would get.

## Parties

Built after the solo run, on the same loops and script. A party fights **tougher monsters** than any of its members would alone, so it's sent on harder loops, and its best ones are found the same way.

**The leader is the party's weak point.** Followers walk in a moment after the leader. In that moment there's nobody else to attack, and a monster that has gone for somebody tends to stay on them. So the leader takes the first of it, often from several monsters at once. This is in the engine already, and the test keeps it: followers really follow, and nobody is put in the room together.

- **When the leader goes, the run is over.** A leader who dies or hangs up ends it. A follower who does is left behind, and the rest go on without them, weaker from then on.
- **What's measured** is the experience each member earned in the night, not only the party's: somebody who drops at two in the morning earns nothing after it. Also how often the leader lasted, and how many followers were left.
- **Who leads is part of the test.** Each party is led by each of its members in turn. The usual leader is a heavy armour class that needs a lot of experience, such as a Paladin. It stays up longest, so it's the one whose night isn't cut short, and it needs that most. The test shows how much of a high experience value that makes up for, in nights to the next level for each member.
- **The morning after counts, on a line of its own.** Somebody has to go and fetch those who fell, by hand, for it can't be scripted. So for each night the report says how many there were to fetch, how far away, and whether the leader could win the fights on the way alone. It isn't turned into experience an hour, for that would be putting a price on a person's morning. A party that earns a little less and has nobody to fetch may well be the better one, and the report puts the two side by side.
- **Nobody hits and runs.** Stepping out splits the party, and whoever is left gets everything's attention. Stealth classes open with a backstab as the party walks in, and then fight.
- **What a class is worth to a party:** the same party with that class in one place, against the others that could fill it. Each class is tried as leader and as follower, for a class can be poor at one and very good at the other.

That may move the heavy armour classes up again: alone, armour's lead has nearly gone by level 50, but alone nobody has to stand in front.

**The party for comparing classes is three:** Warrior, Cleric and Warlock. Alone, in twos and in threes is how most people play; five takes a lot of organizing. One of the three is swapped for the class under test, in the place it would take: Witchunter, Paladin or Ranger for the Warrior; Priest, Missionary or Druid for the Cleric; and for the Warlock every other default class, the Druid again among them ([parties/classes.toml](../parties/classes.toml)).

## Fair value

**The value that makes a class level as fast as the middle class.** It's worked out at each level, and overall from 10 to 50, with margins.

- **An hour is an hour of the night,** those after a death included. So there's no line to draw between safe loops and others: a dangerous one costs what it costs.
- **Strength is a check.** Where it says something very different, the report says so and nobody should change a value before knowing why.
- **Mages, Priests and Druids** are still marked **party basis** until there's a test for parties.

## What it can't say

- **What a careful person does by hand.** [handplay.md](handplay.md) says how to test that.
- **How a party splits its experience and gear** between people who want different things.
- **Bosses, and gear no shop sells.**
- **Other players on the same loop.**

## Building it

Each step ends with something to look at:

1. **One character, one loop.** The Warrior on a loop you know. Check: the lap, the rests and the experience an hour look like what you'd see at the keys.
2. **The whole script, on every core.** Check: the same answer on 1 thread and on 16.
3. **Stealth:** backstab first, and then hit and run as a side test.
4. **The full run and its report.** Its length is measured in step 2: walking real rooms is slower than a fight in the ring. If a full run won't fit in a night, each class tries every loop briefly and only its best dozen at length.
5. **Parties.** Check first that a leader is attacked more than the followers, as at the keys.
