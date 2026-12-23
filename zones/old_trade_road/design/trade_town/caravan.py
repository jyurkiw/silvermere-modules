"""The trade caravan with no players, simulated (../trade_town.md, section 4).

    python caravan.py [journeys]

A room holds 15 monsters, so each wagon goes with its own merchants and guards, a room behind the one ahead.
A journey is met several times. Each time a pack comes out at every wagon at once, bigger for a caravan of four:
the horde's war bands on the northern half of the road, the tribes' fighters on the southern. They fight till one
side is gone. Everyone hits somebody of the other side at random, but a guard steps in front of three blows in
four meant for a wagon or a merchant. Players help one wagon, and then the next.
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
# my guess at a player's round, misses and all: the damage, and what a healer among them gives one guard or
# merchant instead. Every third player heals.
HELP = {20: ((20, 45), (20, 40)), 35: ((50, 100), (50, 90)), 50: ((100, 180), (90, 150))}
NORTH = [(HORDE, k) for k in ['gnoll scout'] * 4 + ['gnoll axeman'] * 3 + ['hobgoblin']] + [
    (b.PATH, k) for k in ['orc warrior'] * 4 + ['orc berserker'] * 2]
SOUTH = [(b.PATH, k) for k in ['goblin warrior'] * 4 + ['half-orc mercenary'] * 3 + ['orc sentry'] * 2
         + ['orc warrior'] * 3 + ['orc berserker', 'goblin shaman', 'orc mage', 'orc priest']]


PLAN = {3: ((4, 7), (3, 5)), 4: ((6, 8), (6, 8))}


def heal(us, much):
    hurt = [u for u in us if u['cur'] < u['hp'] and u['n'] != 'wagon']
    if hurt:
        # a merchant first, then the worst off
        u = min(hurt, key=lambda u: (u['n'] != 'merchant', u['cur'] / u['hp']))
        u['cur'] = min(u['hp'], u['cur'] + b.R.randint(*much))
    return bool(hurt)


def meet(us, them, players, level):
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
    us[:] = [u for u in us if u['cur'] > 0]
    for i in range(players):
        if i % 3 == 2 and heal(us, HELP[level][1]):
            continue
        live = [t for t in them if t['cur'] > 0]
        if live:
            b.R.choice(live)['cur'] -= b.R.randint(*HELP[level][0])
    us[:] = [u for u in us if u['cur'] > 0]
    them[:] = [t for t in them if t['cur'] > 0]
    return bool(them) and any(u['n'] == 'wagon' for u in us)


def arrived(us):
    return {'wagon', 'merchant'} <= {u['n'] for u in us}


def journey(plan, players=0, level=20, wagons=None):
    """`plan` has (places, pack) for a caravan of three and of four, each (least, most): how often it's met, and
    how many come at each wagon. A caravan of four is a better prize, and more come for it. How many
    wagons set out, how many got there with a merchant, and whether it was four with all eight merchants.
    The players are there to be hit; they never fall. On the way to the next place a healer tends whoever's hurt."""
    wagons = wagons or (3 if b.R.random() < 0.7 else 4)
    places, pack = plan[wagons]
    line = [[b.mk(CARAVAN, k) for k, n in (('wagon', 1), ('merchant', 2 if wagons == 4 else b.R.randint(1, 2)),
                                          ('guard', b.R.randint(2, 3))) for _ in range(n)] for _ in range(wagons)]
    times = b.R.randint(*places)
    for i in range(times):
        kinds = NORTH if i < times / 2 else SOUTH
        fights = [[us, [b.mk(*b.R.choice(kinds)) for _ in range(b.R.randint(*pack))]] for us in line if arrived(us)]
        while fights:
            fights = [f for j, f in enumerate(fights) if meet(f[0], f[1], players if j == 0 else 0, level)]
        # a dozen heals between one place and the next
        for _ in range(12 * (players // 3)):
            heal([u for us in line for u in us], HELP[level][1])
    return wagons, sum(arrived(us) for us in line), (
        wagons == 4 and all(arrived(us) and sum(u['n'] == 'merchant' for u in us) == 2 for us in line))


if __name__ == '__main__':
    runs = int(sys.argv[1]) if len(sys.argv) > 1 else 300
    plan = eval(sys.argv[2]) if len(sys.argv) > 2 else PLAN
    print(plan)
    print('players  level | of three: none in  all in | of four: none in  all 4 and 8 merchants')
    for players, level in ((0, 20), (1, 20), (3, 20), (6, 20), (3, 35), (6, 35), (6, 50), (10, 50)):
        three = [journey(plan, players, level, 3) for _ in range(runs)]
        four = [journey(plan, players, level, 4) for _ in range(runs)]
        print(f'{players:7} {level:6} | {sum(x[1] == 0 for x in three) / runs:17.0%} {sum(x[1] == 3 for x in three) / runs:7.0%}'
              f' | {sum(x[1] == 0 for x in four) / runs:16.0%} {sum(x[2] for x in four) / runs:12.0%}')
