"""The goatpath's monsters against the black house's, simulated (../goatpath.md, section 4).

The hit rule is silvermere-lua's. Energy a monster has left carries over to its next round, as in the
engine. The characters are guesses at level 12 in ordinary gear.

    python balance.py
"""
import random
import statistics as st

R = random.Random(7)

# hp, ac, dr, attacks (percent, accuracy, min, max, energy, what), spell (percent, min, max)
HAMMER = (65, 4, 14)   # a stock spell attack: percent that go off, damage
HOUSE = {
    'dark cultist': dict(hp=50, ac=15, dr=0, at=[(85, 52, 2, 10, 500, ''), (15, 40, 3, 15, 500, '')]),
    'dark cleric': dict(hp=86, ac=30, dr=2, at=[(72, 50, 3, 16, 1000, ''), (28, 0, *HAMMER[1:], 1000, 'cast')]),
    'dark priest': dict(hp=75, ac=10, dr=1, at=[(35, 40, 3, 12, 1000, ''), (65, 0, *HAMMER[1:], 1000, 'cast')]),
    'dark paladin': dict(hp=90, ac=30, dr=3, at=[(75, 70, 3, 15, 750, ''), (15, 60, 5, 23, 1000, ''),
                                                 (10, 0, *HAMMER[1:], 1000, 'cast')]),
}
PATH = {
    'orc sentry': dict(hp=46, ac=15, dr=1, at=[(80, 50, 2, 12, 750, ''), (20, 40, 3, 18, 1000, '')]),
    'half-orc mercenary': dict(hp=60, ac=20, dr=1, at=[(100, 55, 3, 12, 600, '')]),
    'goblin warrior': dict(hp=60, ac=20, dr=1, at=[(80, 55, 2, 10, 500, ''), (20, 50, 3, 14, 500, '')]),
    'orc warrior': dict(hp=85, ac=30, dr=2, at=[(80, 72, 3, 15, 750, ''), (20, 68, 5, 20, 1000, '')]),
    'orc berserker': dict(hp=90, ac=30, dr=3, rage=10, at=[(80, 70, 2, 10, 500, ''), (20, 65, 4, 14, 500, '')]),
    'goblin stalker': dict(hp=70, ac=25, dr=1, stab=1.5, at=[(100, 70, 3, 11, 500, '')]),
    'goblin shaman': dict(hp=70, ac=15, dr=1, at=[(100, 40, 2, 8, 1000, '')], sp=(45, 4, 14)),
    'orc mage': dict(hp=65, ac=10, dr=0, at=[(100, 35, 2, 7, 1000, '')], sp=(50, 6, 18)),
    'orc priest': dict(hp=75, ac=10, dr=1, at=[(95, 40, 3, 12, 1000, ''), (5, 80, 3, 6, 1000, 'larva')],
                       sp=(40, 4, 14)),
}

LEADER = {'raid leader': dict(hp=250, ac=35, dr=3, at=[(70, 85, 4, 16, 500, ''), (30, 80, 8, 26, 500, '')])}
ALL = dict(PATH, **LEADER)
BANDS = (
    ('goblin warrior', 'goblin warrior', 'orc warrior', 'goblin stalker'),
    ('orc warrior', 'orc warrior', 'orc berserker', 'goblin warrior', 'goblin shaman'),
    ('raid leader', 'orc berserker', 'orc berserker', 'orc priest', 'orc mage'),
)


def mk(kinds, n):
    return dict(kinds[n], n=n, cur=kinds[n]['hp'], energy=1000, fresh=True)


def hits(av, dv):
    p = av * av // 140
    c = 5 if p == 0 else 100 - dv * dv // p
    return R.randint(1, 99) < max(10, min(99, c))


def larva():
    """Twelve rounds; it bites every 2 to 4 of them, for 5 to 7."""
    at, total = R.randint(2, 4), 0
    while at <= 12:
        total += R.randint(5, 7)
        at += R.randint(2, 4)
    return total


def turn(m, dv, dr):
    """A round's damage. A berserker with enough hit points may rage: 22 of his own for half as much again."""
    cost, dealt = 1.0, 0
    if m.get('rage') and m['cur'] > m['hp'] // 4 and R.randrange(100) < m['rage']:
        m['cur'] -= m['hp'] // 4
        cost = 2 / 3
    while True:
        r = R.randrange(100)
        for a in m['at']:
            r -= a[0]
            if r < 0:
                break
        e = int(a[4] * cost)
        if e > m['energy']:
            break
        m['energy'] -= e
        if a[5] == 'cast':
            dealt += R.randint(a[2], a[3]) if R.randrange(100) < HAMMER[0] else 0
        elif hits(a[1], dv):
            d = R.randint(a[2], a[3])
            if m.get('stab') and m['fresh']:
                d = int(d * m['stab'])
            d = max(0, d - dr)
            dealt += d + (larva() if a[5] == 'larva' and d else 0)
        m['fresh'] = False
        if e > m['energy']:
            break
    m['energy'] += 1000
    if 'sp' in m and R.randrange(100) < m['sp'][0]:
        dealt += R.randint(*m['sp'][1:])
    return dealt


def party(n):
    return [dict(p) for p in (
        dict(hp=120, cur=120, av=78, dv=45, dr=4, b=2.5, mi=7, ma=20),
        dict(hp=100, cur=100, av=68, dv=35, dr=2, b=2.5, mi=6, ma=16),
        dict(hp=65, cur=65, dv=28, dr=1, heal=(12, 28)),
        dict(hp=52, cur=52, dv=18, dr=0, bolt=(16, 36)))[:n]]


def fight(mons, ps):
    rounds = taken = 0
    while rounds < 80:
        rounds += 1
        for p in ps:
            al = [m for m in mons if m['cur'] > 0]
            if p['cur'] <= 0 or not al:
                continue
            if 'heal' in p:
                q = min((x for x in ps if x['cur'] > 0), key=lambda x: x['cur'] / x['hp'])
                q['cur'] = min(q['hp'], q['cur'] + R.randint(*p['heal']))
            elif 'bolt' in p:
                al[0]['cur'] -= R.randint(*p['bolt'])
            else:
                for _ in range(int(p['b']) + (R.random() < p['b'] % 1)):
                    if hits(p['av'], al[0]['ac']):
                        al[0]['cur'] -= max(0, R.randint(p['mi'], p['ma']) - al[0]['dr'])
        for m in mons:
            live = [p for p in ps if p['cur'] > 0]
            if m['cur'] > 0 and live:
                t = R.choice(live)
                d = turn(m, t['dv'], t['dr'])
                t['cur'] -= d
                taken += d
        if all(m['cur'] <= 0 for m in mons) or all(p['cur'] <= 0 for p in ps):
            break
    return all(m['cur'] <= 0 for m in mons) and any(p['cur'] > 0 for p in ps), rounds, taken, sum(p['cur'] <= 0 for p in ps)


def per_round(kinds, n, dv, dr, rounds=6, runs=4000):
    out = []
    for _ in range(runs):
        m = mk(kinds, n)
        out.append(sum(turn(m, dv, dr) for _ in range(rounds)) / rounds)
    return st.mean(out)


if __name__ == '__main__':
    for title, kinds in (('The black house', HOUSE), ('The goatpath', PATH)):
        print(title, '- damage a round on AC 28 / 45; one at a time against a lone warrior')
        for n in kinds:
            f = [fight([mk(kinds, n)], party(1)) for _ in range(3000)]
            print(f"  {n:19} {per_round(kinds, n, 28, 1):5.1f} {per_round(kinds, n, 45, 4):5.1f}"
                  f"   {st.mean(x[1] for x in f):4.1f} rounds, {st.mean(x[2] for x in f):3.0f} lost, wins {st.mean(x[0] for x in f):4.0%}")
    lair = list(PATH)
    for size in (1, 2, 4):
        print(f'{size} of the party against a lair')
        for title, kinds, names in (('black house', HOUSE, list(HOUSE)), ('goatpath', PATH, lair)):
            for k in (2, 3, 4):
                f = [fight([mk(kinds, R.choice(names)) for _ in range(k)], party(size)) for _ in range(2500)]
                print(f"  {title:12} {k}: wins {st.mean(x[0] for x in f):4.0%}, {st.mean(x[1] for x in f):4.1f} rounds,"
                      f" {st.mean(x[2] for x in f):3.0f} lost, {st.mean(x[3] for x in f):.2f} deaths")
    for size in (1, 2, 4):
        print(f'{size} of the party against a raiding band')
        for i, band in enumerate(BANDS):
            f = [fight([mk(ALL, n) for n in band], party(size)) for _ in range(2500)]
            print(f"  band {i + 1}: wins {st.mean(x[0] for x in f):4.0%}, {st.mean(x[1] for x in f):4.1f} rounds,"
                  f" {st.mean(x[2] for x in f):3.0f} lost, {st.mean(x[3] for x in f):.2f} deaths")
    b = [larva() for _ in range(50000)]
    print(f'larva: {st.mean(b):.0f} on average, {min(b)} to {max(b)}')
