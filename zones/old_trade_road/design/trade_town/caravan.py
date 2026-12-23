"""The trade caravan with no players, simulated (../trade_town.md, section 5).

    python caravan.py [runs]

The road is a line of rooms, 0 the town's gate to 66 the Western Gate; past that, in the city, nothing
attacks it. A room is a step. What it meets comes out at it: a pack at so many places, drawn anew
each journey. They fight till one side is gone, everyone hitting somebody of the other side at random.
"""
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / 'goatpath'))
import balance as b  # noqa: E402

CARAVAN = {
    'guard': dict(hp=300, ac=35, dr=3, at=[(100, 75, 5, 18, 500, '')]),
    'merchant': dict(hp=80, ac=20, dr=1, at=[(100, 45, 2, 8, 1000, '')]),
    'wagon': dict(hp=400, ac=10, dr=4, at=[]),
}
HELP = (12, 30)          # my guess at a level 12's round, misses and all
KINDS = (['goblin warrior'] * 4 + ['half-orc mercenary'] * 3 + ['orc sentry'] * 2 + ['orc warrior'] * 3
         + ['orc berserker', 'goblin shaman', 'orc mage', 'orc priest'])


def journey(places, least, most, players=0):
    """How many wagons set out, how many got there with a merchant, and the guards left. `players` each do
    HELP a round and are there to be hit; they never fall."""
    us = []
    wagons = b.R.randint(3, 4)
    for w in range(wagons):
        for kind, n in (('wagon', 1), ('merchant', b.R.randint(1, 2)), ('guard', b.R.randint(2, 3))):
            us += [dict(b.mk(CARAVAN, kind), wagon=w) for _ in range(n)]
    for _ in range(places):
        them = [b.mk(b.PATH, b.R.choice(KINDS)) for _ in range(b.R.randint(least, most))]
        while them and any(u['n'] == 'wagon' for u in us):
            for side, foes in ((them, us), (us, them)):
                for m in side:
                    live = [f for f in foes if f['cur'] > 0]
                    if side is them:
                        live = live + [None] * players
                    if m['cur'] <= 0 or not live or m['n'] == 'wagon':
                        continue
                    t = b.R.choice(live)
                    if t is None:
                        continue
                    t['cur'] -= b.turn(m, t['ac'], t['dr'])
            for _ in range(players):
                live = [t for t in them if t['cur'] > 0]
                if live:
                    b.R.choice(live)['cur'] -= b.R.randint(*HELP)
            them = [t for t in them if t['cur'] > 0]
            us = [u for u in us if u['cur'] > 0]
    in_ = sum(any(u['wagon'] == w and u['n'] == 'wagon' for u in us)
              and any(u['wagon'] == w and u['n'] == 'merchant' for u in us) for w in range(wagons))
    return wagons, in_, sum(u['n'] == 'guard' for u in us)


if __name__ == '__main__':
    runs = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    print('places  pack  players  wagons lost  none in  all in   guards left')
    for places, least, most in ((6, 9, 11), (7, 8, 10), (8, 8, 10)):
        for players in (0, 1, 2, 4, 6):
            r = [journey(places, least, most, players) for _ in range(runs)]
            out, in_ = sum(x[0] for x in r), sum(x[1] for x in r)
            print(f'{places:4}   {least:2}-{most:<2} {players:5}  {1 - in_ / out:8.0%}  {sum(x[1] == 0 for x in r) / runs:8.0%}'
                  f' {sum(x[1] == x[0] for x in r) / runs:7.0%}  {sum(x[2] for x in r) / runs:8.1f}')
