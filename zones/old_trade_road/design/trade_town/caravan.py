"""The trade caravan with no players, simulated (../trade_town.md, section 4).

    python caravan.py [journeys]

A room holds 15 monsters, so each wagon goes with its own merchants and guards, a room behind the one ahead.
A journey is met so many times, more on a bad day than a good one. Each time a pack comes out at every wagon
at once: the horde's war bands on the northern half of the road, the tribes' fighters on the southern. They
fight till one side is gone. Everyone hits somebody of the other side at random, but a guard steps in front of
three blows in four meant for a wagon or a merchant. Players help one wagon, and then the next.
"""
import random
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent.parent / 'goatpath'))
import balance as b  # noqa: E402

PROTECT = 75             # percent of the blows at a wagon or a merchant that a guard takes instead
CARAVAN = {
    'guard': dict(hp=300, ac=35, dr=3, at=[(100, 75, 5, 18, 500, '')]),
    # a crossbow, or a mage's bolt: the same damage here
    'merchant': dict(hp=80, ac=20, dr=1, at=[(100, 65, 6, 20, 1000, '')]),
    'wagon': dict(hp=400, ac=10, dr=4, at=[]),
}
# the stock gnolls and hobgoblin; attacks: percent, accuracy, min, max, energy
HORDE = {
    'gnoll scout': dict(hp=100, ac=40, dr=2, at=[(70, 70, 4, 15, 500, ''), (30, 70, 8, 30, 1000, '')]),
    'gnoll axeman': dict(hp=130, ac=45, dr=3, at=[(70, 75, 8, 24, 1000, ''), (10, 65, 16, 48, 1000, ''),
                                                (20, 60, 6, 20, 333, '')]),
    'hobgoblin': dict(hp=190, ac=48, dr=4, at=[(75, 85, 6, 24, 1000, ''), (25, 75, 9, 36, 1000, '')]),
}
HELP = (20, 45)          # my guess at a round from a player of level 15 to 20, misses and all
NORTH = [(HORDE, k) for k in ['gnoll scout'] * 4 + ['gnoll axeman'] * 3 + ['hobgoblin']] + [
    (b.PATH, k) for k in ['orc warrior'] * 4 + ['orc berserker'] * 2]
SOUTH = [(b.PATH, k) for k in ['goblin warrior'] * 4 + ['half-orc mercenary'] * 3 + ['orc sentry'] * 2
         + ['orc warrior'] * 3 + ['orc berserker', 'goblin shaman', 'orc mage', 'orc priest']]


def meet(us, them, players):
    """A round. Whether the wagon and what came at it are both still there."""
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
            if side is them and t['n'] != 'guard':
                guards = [g for g in live if g and g['n'] == 'guard']
                if guards and b.R.randrange(100) < PROTECT:
                    t = b.R.choice(guards)
            t['cur'] -= b.turn(m, t['ac'], t['dr'])
    for _ in range(players):
        live = [t for t in them if t['cur'] > 0]
        if live:
            b.R.choice(live)['cur'] -= b.R.randint(*HELP)
    us[:] = [u for u in us if u['cur'] > 0]
    them[:] = [t for t in them if t['cur'] > 0]
    return bool(them) and any(u['n'] == 'wagon' for u in us)


def arrived(us):
    return {'wagon', 'merchant'} <= {u['n'] for u in us}


def journey(places, pack, players=0):
    """`places` and `pack` are (least, most): how often it's met, and how many come at each wagon. How many
    wagons set out, how many got there with a merchant, and the guards left. `players` each do HELP a round
    and are there to be hit; they never fall."""
    wagons = 3 if b.R.random() < 0.7 else 4
    line = [[b.mk(CARAVAN, k) for k, n in (('wagon', 1), ('merchant', b.R.randint(1, 2)),
                                          ('guard', b.R.randint(2, 3))) for _ in range(n)] for _ in range(wagons)]
    times = b.R.randint(*places)
    for i in range(times):
        kinds = NORTH if i < times / 2 else SOUTH
        fights = [[us, [b.mk(*b.R.choice(kinds)) for _ in range(b.R.randint(*pack))]] for us in line if arrived(us)]
        while fights:
            fights = [f for j, f in enumerate(fights) if meet(f[0], f[1], players if j == 0 else 0)]
    return wagons, sum(arrived(us) for us in line), sum(u['n'] == 'guard' for us in line for u in us)


if __name__ == '__main__':
    runs = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    plans = [((4, 9), (3, 5))] if len(sys.argv) < 3 else eval(sys.argv[2])
    print('met     pack    players  none in  some in  all in  wagons lost  four of four')
    for places, pack in plans:
        for players in (0, 1, 2, 4, 6):
            r = [journey(places, pack, players) for _ in range(runs)]
            none, every = sum(x[1] == 0 for x in r), sum(x[1] == x[0] for x in r)
            four = [x for x in r if x[0] == 4]
            print(f'{places!s:7} {pack!s:7} {players:5}  {none / runs:7.0%}  {(runs - none - every) / runs:7.0%}'
                  f' {every / runs:7.0%}  {1 - sum(x[1] for x in r) / sum(x[0] for x in r):10.0%}'
                  f'  {sum(x[1] == 4 for x in four) / max(1, len(four)):11.0%}')
