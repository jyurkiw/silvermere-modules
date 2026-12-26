# Testing balance by hand

The balance tool measures play by a script, because that's how the game is played now. This is for anybody who wants to know how the classes compare when a person plays them well. It says what was done and how to do the same by hand, so the two can be laid side by side.

## What the tool did

1. **Characters:** every stock class. Halfling if it has stealth, Human if it has spells, Half-Orc otherwise. Every even level from 2 to 50. Shop gear only, nothing limited or cursed, within a purse: 1,000 gold a piece at level 10, 4,000 at 15, 15,000 at 20, 60,000 at 30, 250,000 from 40.
2. **Opponents:** every ordinary lair. No bosses (anything that takes an hour or more to return) and nobody it's evil to attack.
3. **Fights:** alone, starting whole, to a death or a win.
4. **Strength:** the hardest lair won 75% of the time. **Time:** experience an hour, rests included, in the best-paying lairs won at least 95% of the time.
5. **Fair value:** the experience value that would put a class level with the middle class.

The whole method is in [power.md](power.md), and what it found in [results.md](results.md).

## What it left out, that a person adds

- Hiding again and again for more backstabs, and stepping out of a fight to rest.
- Potions, scrolls and the right weapon for the monster.
- Choosing a spell for the moment, and when not to cast.
- Picking the fight: pulling one monster away, or walking past.

Simple classes lose least by all this, so **a handplay pass will probably raise stealth classes and casters** against the Warrior. That's a guess to test, not a result.

## Doing it by hand

A whole pass is too much for a person. This much is enough to be worth something:

1. **Take four classes:** the Warrior, to compare with, and three you doubt.
2. **Take levels 10, 20, 30 and 40.** `balance hero` lists the gear, stats and spells the tool used for every class. Make the same character on a test server.
3. **Take six lairs a level:** two easy, two even and two hard for that level. `balance lairs` lists them in order of danger. Every class fights the same six.
4. **Fight each ten times,** starting whole. Play as well as you can, and the same way each time.
5. **Write down** the class, level, lair, won or lost or ran, seconds of fighting, seconds of resting, and experience.
6. **Change nothing halfway.** If you find a better way to play a class, start that class again.

That's 960 fights, about as many as are bearable. Ten fights only tell big differences apart: 9 wins against 5 means something, and 7 against 5 doesn't. Add up a class's six lairs before comparing.

## Laying them side by side

- **Compare with the Warrior in the same pass,** never your number with the tool's. You and it play differently, but you play every class.
- **If a class gains on the Warrior by hand,** its value may suit scripts and still be unfair to people. That's a choice about who the value is for, not a mistake in either test.
- **Say who played.** Two people's passes differ, and a second player's is worth more than a longer one by the first.
