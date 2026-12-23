"""The raid on Silvermere with no players, simulated (../raid.md, section 9).

The route is a line of rooms: 0 the raiders' camp, 22 to 25 the road's bridge, 39 the Western Gate,
56 to 62 Bridge Street, 71 the bank. A step is 15 seconds: a room walked, or 3 rounds of fighting.

    python raid.py [runs]
"""
import random
import statistics as st
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import balance as b  # noqa: E402

BRIDGE, GATE, SHERIFF, BANK = 24, 39, 62, 71
HOURS2 = 480                      # steps
GROUP_EVERY, GROUP, RAIDERS_MAX = 8, 6, 48
WATCH_EVERY, WATCH, WATCH_MAX = 12, 3, 12
SOLDIERS_EVERY, SOLDIERS_MAX = 20, 8
POSTS = {44: 1, 49: 1, 56: 2, 62: 2, 63: 1, 64: 1, 65: 1, 67: 1, 68: 1}   # city guards on the route
POST_BACK = 20                    # steps until a post is filled again
RAIDERS = (['goblin warrior'] * 4 + ['half-orc mercenary'] * 3 + ['orc sentry'] * 2 + ['orc warrior'] * 3
           + ['orc berserker', 'goblin shaman', 'orc mage', 'orc priest'])
SOLDIER = dict(hp=46, ac=15, dr=1, at=[(80, 50, 2, 12, 750, ''), (20, 40, 3, 18, 1000, '')])
OURS = {
    'watchman': SOLDIER, 'soldier': SOLDIER,
    'city guard': dict(hp=100, ac=35, dr=3, at=[(100, 75, 5, 18, 500, '')]),
    'runner': dict(hp=30, ac=10, dr=0, at=[(100, 30, 1, 4, 1000, '')]),
    'bodyguard': dict(hp=20, ac=15, dr=1, at=[(100, 50, 2, 10, 1000, '')]),
    'sheriff': dict(hp=500, ac=50, dr=5, at=[(100, 95, 10, 30, 333, '')]),
    'mayor': dict(hp=250, ac=35, dr=1, at=[(100, 75, 6, 20, 500, '')]),
}


def new(kinds, n, pos, **k):
    return dict(b.mk(kinds, n), pos=pos, **k)


def battle(orcs, ours):
    for _ in range(3):
        for side, foes in ((orcs, ours), (ours, orcs)):
            for m in side:
                live = [f for f in foes if f['cur'] > 0]
                if m['cur'] <= 0 or not live:
                    continue
                t = next((f for f in live if f['n'] == 'runner'), None) or b.R.choice(live)
                t['cur'] -= b.turn(m, t['ac'], t['dr'])


def raid(aid=None, limit=HOURS2, sheriff=None):
    """The step both fell at, or None; and whether the runner got through. `aid`: the step help was sent for."""
    orcs, ours, post_at, runner_fate, first_bank = [], [], {}, None, None
    for at, n in POSTS.items():
        ours += [new(OURS, 'city guard', at, post=at) for _ in range(n)]
    chiefs = [new(OURS, 'sheriff', BANK), new(OURS, 'mayor', BANK)]
    if sheriff:
        chiefs[0]['cur'] = sheriff
    runner = [new(OURS, n, SHERIFF, walks=-1) for n in ('runner', 'bodyguard', 'bodyguard')]
    ours += chiefs + runner
    peak = 0
    for step in range(limit):
        if step % GROUP_EVERY == 0 and len(orcs) + GROUP <= RAIDERS_MAX:
            orcs += [new(b.PATH, b.R.choice(RAIDERS), 0) for _ in range(GROUP)]
        if step % WATCH_EVERY == 0 and sum(o['n'] == 'watchman' for o in ours) + WATCH <= WATCH_MAX:
            ours += [new(OURS, 'watchman', SHERIFF, walks=-1, stop=BRIDGE) for _ in range(WATCH)]
        if aid is not None and step >= aid and (step - aid) % SOLDIERS_EVERY == 0:
            have = sum(o['n'] == 'soldier' for o in ours)
            # 16 rooms from the camp: they reach the bridge 16 steps after they set out
            ours += [new(OURS, 'soldier', BRIDGE, due=step + 16) for _ in range(SOLDIERS_MAX - have)]
        for at, n in POSTS.items():
            if not any(o.get('post') == at for o in ours) and not any(o['pos'] == at for o in orcs):
                post_at.setdefault(at, step + POST_BACK)
                if step >= post_at[at]:
                    ours += [new(OURS, 'city guard', at, post=at) for _ in range(n)]
                    del post_at[at]
        rooms = {}
        for o in ours:
            if o.get('due', 0) <= step:
                rooms.setdefault(o['pos'], ([], []))[1].append(o)
        for o in orcs:
            rooms.setdefault(o['pos'], ([], []))[0].append(o)
        held = set()
        for at, (theirs, mine) in rooms.items():
            if theirs and mine:
                battle(theirs, mine)
                held.add(at)
        orcs = [o for o in orcs if o['cur'] > 0]
        ours = [o for o in ours if o['cur'] > 0]
        peak = max(peak, len(orcs) + len(ours))
        orc_at = {o['pos'] for o in orcs}
        for o in orcs:
            if o['pos'] not in held and o['pos'] < BANK:
                o['pos'] += 1
                if first_bank is None and o['pos'] == BANK:
                    first_bank = step
        for o in ours:
            # two walking towards each other meet, not pass
            if o.get('walks') and o['pos'] not in held and o['pos'] not in orc_at and o['pos'] > o.get('stop', 6):
                o['pos'] += o['walks']
        if runner_fate is None:
            r = [o for o in ours if o['n'] == 'runner']
            if not r:
                runner_fate = False
            elif r[0]['pos'] <= 21:
                runner_fate = True
                ours = [o for o in ours if o['n'] not in ('runner', 'bodyguard')]
        if not any(c['cur'] > 0 for c in chiefs):
            return step, runner_fate, peak, first_bank
    return None, runner_fate, peak, first_bank


def show(label, n, **k):
    r = [raid(**k) for _ in range(n)]
    fell = [x[0] / 4 for x in r if x[0] is not None]
    bank = [x[3] / 4 for x in r if x[3] is not None]
    print(f"{label:28} both dead {len(fell) / n:4.0%}" + (f" after {st.median(fell):3.0f} min" if fell else ' ' * 14)
          + (f"; first at the bank {st.median(bank):3.0f} min" if bank else '; never at the bank')
          + f"; runner through {sum(bool(x[1]) for x in r) / n:4.0%}; most at once {max(x[2] for x in r)}")


if __name__ == '__main__':
    runs = int(sys.argv[1]) if len(sys.argv) > 1 else 400
    show('nobody helps', runs)
    for m in (10, 30, 60):
        show(f'the camp helps from {m} min', runs, aid=m * 4)
