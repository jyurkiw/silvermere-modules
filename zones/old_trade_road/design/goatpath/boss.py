"""The way to the raid's boss, and the boss, simulated (../raid.md, section 2).

Every fight starts with a fresh party: warrior, ranger, priest, mage, and then more warriors and
rangers. Mana isn't counted, so a real party does worse the longer it goes on.

    python boss.py [runs]
"""
import random
import statistics as st
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import balance as b  # noqa: E402

GUARDS = (['goblin warrior'] * 4 + ['half-orc mercenary'] * 3 + ['orc warrior'] * 3
          + ['orc berserker'] * 2 + ['goblin shaman', 'orc mage', 'orc priest'])
RUNT = dict(hp=25, ac=10, dr=0, at=[(100, 45, 2, 8, 1000, '')])
BOSS = dict(hp=1500, ac=35, dr=3, at=[(80, 85, 5, 18, 500, ''), (20, 80, 10, 28, 500, '')])
SUMMON_EVERY = 5


def party(n):
    ps = b.party(4)
    return ps[:n] + [dict(b.party(2)[i % 2]) for i in range(n - 4)]


def boss_fight(ps, hp):
    mons = [dict(b.mk({'boss': dict(BOSS, hp=hp)}, 'boss'))]
    rounds = 0
    while mons and any(p['cur'] > 0 for p in ps) and rounds < 300:
        rounds += 1
        if rounds % SUMMON_EVERY == 0:
            mons.insert(0, b.mk({'runt': RUNT}, 'runt'))
        for p in ps:
            al = [m for m in mons if m['cur'] > 0]
            if p['cur'] <= 0 or not al:
                continue
            if 'heal' in p:
                q = min((x for x in ps if x['cur'] > 0), key=lambda x: x['cur'] / x['hp'])
                q['cur'] = min(q['hp'], q['cur'] + b.R.randint(*p['heal']))
            elif 'bolt' in p:
                al[0]['cur'] -= b.R.randint(*p['bolt'])
            else:
                for _ in range(int(p['b']) + (b.R.random() < p['b'] % 1)):
                    if b.hits(p['av'], al[0]['ac']):
                        al[0]['cur'] -= max(0, b.R.randint(p['mi'], p['ma']) - al[0]['dr'])
        if mons[-1]['cur'] <= 0:
            return True, rounds, sum(p['cur'] <= 0 for p in ps)
        mons = [m for m in mons if m['cur'] > 0]
        for m in mons:
            live = [p for p in ps if p['cur'] > 0]
            if live:
                t = b.R.choice(live)
                t['cur'] -= b.turn(m, t['dv'], t['dr'])
    return False, rounds, sum(p['cur'] <= 0 for p in ps)


def climb(size, k, rest, chasers=4, hp=1500):
    """Three garrison rooms with a chasing group after each, then the boss. Between fights everyone alive
    gets back `rest` of their hit points. Where it ended: 0 to 2 a room, 3 the boss, 4 won; and the dead."""
    ps = party(size)

    def beaten(n):
        won = b.fight([b.mk(b.PATH, b.R.choice(GUARDS)) for _ in range(n)], ps)[0]
        for p in ps:
            if p['cur'] > 0:
                p['cur'] = min(p['hp'], p['cur'] + int(rest * p['hp']))
        return won

    for room in range(3):
        if not beaten(k) or not beaten(chasers):
            return room, size
    won, _, dead = boss_fight(ps, hp)
    return (4 if won else 3), dead


if __name__ == '__main__':
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 500
    for size in (4, 6):
        for k in (4, 6, 8, 10):
            r = [b.fight([b.mk(b.PATH, b.R.choice(GUARDS)) for _ in range(k)], party(size)) for _ in range(n)]
            print(f"{size} players, a room of {k:2}: wins {st.mean(x[0] for x in r):4.0%}, {st.mean(x[1] for x in r):4.1f} rounds,"
                  f" {st.mean(x[2] for x in r):4.0f} lost, {st.mean(x[3] for x in r):.1f} deaths")
        for hp in (1000, 1500, 2000):
            r = [boss_fight(party(size), hp) for _ in range(n)]
            print(f"{size} players, the boss at {hp}: wins {st.mean(x[0] for x in r):4.0%}, {st.mean(x[1] for x in r):4.1f} rounds,"
                  f" {st.mean(x[2] for x in r):.1f} deaths")
    print('The whole climb: three rooms, a chasing group after each, the boss')
    for size in (4, 6):
        for k in (6, 7, 8):
            for rest in (0.1, 0.25, 0.5):
                r = [climb(size, k, rest) for _ in range(n)]
                won = [x for x in r if x[0] == 4]
                print(f"  {size} players, rooms of {k}, {rest:4.0%} back between fights: {len(won) / n:4.0%} kill him"
                      + (f", with {st.mean(x[1] for x in won):.1f} dead" if won else '')
                      + f"; {sum(x[0] < 3 for x in r) / n:4.0%} never reach him")
