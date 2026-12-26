# balance

Fights in silvermere's real engine, without a server or a client: how a warrior, a mage or a party of a level does against a pack's monsters, or the stock game's. It's how the zones past Fourways are balanced
([design/realm/numbers.md](../../design/realm/numbers.md)).

It reads **your own** stock database, read only, and copies the packs to a temporary folder. It writes nothing else. No stock data is in this repository, so it isn't part of the repository's tests or CI: it's a crate of its own.

```sh
cd tools/balance && cargo build            # some minutes, the first time
export SILVERMERE_DB=C:/path/to/silvermere.db

balance hero  --levels 10,20                         # who fights: what they wear, and the spells they use
balance fight --pack red_valley --levels 10,13,16 --monster mud_eel --monster 'mud_eel*3' --monster 'reeve+mud_eel*2'
balance fight --pack red_valley --levels 14 --party warrior+mage+priest --monster dame_vail
balance fight --levels 10 --monster 224 --trials 1 --watch      # and what the first of them sees
balance spells --levels 30                           # what each class spends on scrolls by a level
balance stock --levels 20                            # every monster a stock lair makes, alone
balance load  --pack red_valley,west_wood            # how long a start takes, rooms, monsters alive
```

(`cargo run --` does for `balance`. `--repo` names another checkout. `--trials` is 20 when left out, `--travel` the seconds between two fights.)

A line is: the monster, level and party (W, M, P), how many fights were won, how long a won one took, the hit points it cost, the rest it took to get back to 85% (and 75% of the mana), what it pays, and experience an hour for each.

## What each class is worth

Every class at every even level against every ordinary lair of the stock game, on every core ([design/power.md](design/power.md)):

```sh
cargo build --release
balance check                      # the same fights on 1 thread and on all must go the same way
balance power --quick --out quick  # five levels and fewer fights: about three minutes
balance power                      # all of it: some hours. Stopped, the same command goes on
balance report                     # results/report.html, and results/summary.md
balance lairs                      # the opponents, easiest first
```

The first full run: [design/results.md](design/results.md). What's next, classes as scripts play them: [design/scripted.md](design/scripted.md). Doing it by hand: [design/handplay.md](design/handplay.md). `--threads` leaves some cores for you. `results/` stays on your machine: it names stock monsters.

## Who fights

Any class, made from its own record: `--party warrior`, `--party 'mage+priest'`.

- **Race:** Halfling for a class with stealth, Human for one with spells, and Half-Orc for the rest ([defaults.toml](defaults.toml)).
- **Stats** go up level by level, and are never taken back. Hit points are half of what each level could have given.
- **Gear:** in each place, what makes the best fighter of what stock shops sell, that isn't limited or cursed, that their class and level may use, they can pay for along with their spells ([money](design/scripted.md#money)) and leaves them light enough to fight.
- **Spells:** those there's a scroll of, or a Kai class's powers. Lasting ones are up when the fight starts.
- **In a fight:** a class with stealth hides once and backstabs, anybody heals when under half (in a party, whoever is under 70%), and a caster throws the most damage it can afford.
- The first to fall ends the fight, as lost. Nobody runs, drinks or steps out to rest, so a careful player does better.

## A night on a loop

```sh
export MUDPLAY=C:/path/to/MudPlay
balance walk parties/classes.toml          # every default class in a party of three
balance walk --loop "Caverns Under Black House" --party warrior+cleric --levels 7 --nights 1
```

Eight hours of a MudPlay loop in the real rooms, played as a script plays it: laps, experience, gold, and who was lost when. Parties are files, and comparing them is what they're for: [parties/README.md](parties/README.md). A single night prints what happens as it goes.

What the tests take for granted (money at a level, race, stats, when to rest) is in [defaults.toml](defaults.toml). Some of it is a guess, and marked: correct it there.

## Keeping it right

Its `Cargo.toml` names the commit of silvermere-lua the repository's `Cargo.lock` has. Change both together.
