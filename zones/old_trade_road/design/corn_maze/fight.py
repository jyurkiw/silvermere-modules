"""Fights in the corn maze, simulated (../corn_maze.md, section 11).

The hit, critical and damage rules are silvermere-lua's (silvermere-rules, combat/attack.rs). The
characters in P are guesses at level 12 in ordinary gear.

    python fight.py       about 15 seconds
"""
import random,statistics as st
R=random.Random(5)
def hit(av,dv): 
    p=av*av//140; c=5 if p==0 else 100-dv*dv//p
    return R.randint(1,99)<max(10,min(99,c))
def blow(av,mi,ma,dv,dr,crit=0):
    if not hit(av,dv): return 0
    if R.randrange(100)<crit: mi,ma=ma*2,ma*4
    return max(0,R.randint(mi,ma)-dr)
# name: hp ac dr regen [(pct cumulative,acc,min,max,energy)] crit spell(pct,min,max) every(n,min,max,dot,rounds)
M=dict(
 bandit=dict(hp=55,ac=20,dr=1,xp=125,at=[(100,75,3,12,500)]),
 leader=dict(hp=100,ac=40,dr=2,xp=275,at=[(100,80,4,18,1000)]),
 wbandit=dict(hp=60,ac=20,dr=1,xp=125,at=[(100,70,3,12,1000)],guard='bandit'),
 leo=dict(hp=240,ac=35,dr=2,xp=10000,at=[(60,90,4,20,333),(100,90,16,80,333)]),
 tribesman=dict(hp=45,ac=14,dr=1,xp=75,at=[(80,35,2,9,350),(100,25,1,5,200)]),
 huntsman=dict(hp=65,ac=25,dr=1,xp=150,at=[(75,75,3,13,500),(100,70,5,11,450)]),
 rustler=dict(hp=90,ac=32,dr=2,xp=225,at=[(70,85,5,16,450),(100,80,7,20,600)]),
 warlock=dict(hp=60,ac=20,dr=1,xp=175,at=[(100,70,3,12,1000)],sp=(10,16,32),guard='tribesman'),
 scarecrow=dict(hp=200,ac=10,dr=0,xp=450,crit=25,at=[(60,75,3,9,300),(100,75,4,10,600)]),
 shaman=dict(hp=240,ac=30,dr=2,xp=3000,at=[(100,85,5,14,500)],sp=(35,7,13),ev=(5,10,16,3,5)),
)
# the bulls' attacks, in percent of the time added up, as the monsters' above
BULL=dict(hp=800,ac=20,dr=1,at=[(30,120,6,26,350),(70,130,25,85,800),(100,110,5,20,250)])
BULL_TODAY=dict(hp=275,ac=35,dr=6,at=[(20,110,4,22,350),(70,60,40,120,800),(100,90,4,18,200)])
OLD_BULL=dict(hp=240,ac=45,dr=2,at=[(40,140,4,16,350),(80,170,12,70,800),(100,110,4,12,200)])
def mk(n,d=None): d=dict(d or M[n]); d.update(n=n,cur=d['hp'],age=0); return d
P=lambda:[dict(n='warrior',hp=120,av=78,dv=45,dr=4,b=2.5,mi=7,ma=20),dict(n='ranger',hp=100,av=68,dv=35,dr=2,b=2.5,mi=6,ma=16),dict(n='priest',hp=65,av=45,dv=28,dr=1,b=0,heal=(12,28)),dict(n='mage',hp=52,av=0,dv=18,dr=0,b=0,bolt=(16,36))]
def mturn(m,tg):
    e=1000;tot=0
    while e>0:
        r=R.randrange(100); a=next(x for x in m['at'] if x[0]>r)
        if a[4]>e: break
        e-=a[4]; tot+=blow(a[1],a[2],a[3],tg['dv'],tg['dr'],m.get('crit',0))
    if 'sp' in m and R.randrange(100)<m['sp'][0]: tot+=R.randint(*m['sp'][1:])
    return tot
def fight(mons,party=None,limit=60,scare=0,stop=None):
    ps=party or P(); 
    for p in ps: p['cur']=p.get('cur',p['hp'])
    taken=0;arr=0
    for rd in range(1,limit+1):
        live=[p for p in ps if p['cur']>0]
        for p in live:
            al=[m for m in mons if m['cur']>0]
            if not al: break
            if p.get('heal'):
                q=min(live,key=lambda x:x['cur']/x['hp']); q['cur']=min(q['hp'],q['cur']+R.randint(*p['heal']))
                continue
            t=al[0]
            if 'guard' in t: t=next((m for m in al if m['n']==t['guard']),t)
            if p.get('bolt'): t['cur']-=R.randint(*p['bolt'])
            else:
                for _ in range(int(p['b'])+(R.random()<p['b']%1)): t['cur']-=blow(p['av'],p['mi'],p['ma'],t['ac'],t['dr'])
        for m in mons:
            live=[p for p in ps if p['cur']>0]
            if m['cur']<=0 or not live: continue
            t=R.choice(live); d=mturn(m,t); m['age']+=1
            if 'ev' in m and m['age']%m['ev'][0]==1: d+=R.randint(*m['ev'][1:3])+m['ev'][3]*m['ev'][4]
            t['cur']-=d; taken+=d
        if scare and R.random()<scare and not any(m['n']=='scarecrow' and m['cur']>0 for m in mons): mons.append(mk('scarecrow'));arr+=1
        if not any(p['cur']>0 for p in ps): return 'wipe',rd,taken,ps,arr
        if not any(m['cur']>0 for m in mons): return 'win',rd,taken,ps,arr
        if stop and rd>=stop: return 'fled',rd,taken,ps,arr
    return 'long',rd,taken,ps,arr
def run(label,f,n=1500,**k):
    r=[fight(f(),**k) for _ in range(n)]
    print(f"{label:34} win {sum(x[0]=='win' for x in r)/n:4.0%} rounds {st.mean(x[1] for x in r):5.1f} dmg taken/rd {st.mean(x[2]/x[1] for x in r):5.1f} total {st.mean(x[2] for x in r):4.0f} deaths {st.mean(sum(p['cur']<=0 for p in x[3]) for x in r):.2f}"+(f" scarecrows {st.mean(x[4] for x in r):.2f}" if k.get('scare') else ''))
def one(label,m,dv=35,dr=2,n=20000): print(f"{label:12} hits/rd on AC{dv}: {st.mean(mturn(m,dict(dv=dv,dr=dr)) for _ in range(n)):5.1f}  worst {max(mturn(m,dict(dv=dv,dr=dr)) for _ in range(n))}")

def bull(b,size=4,rest=.5,n=800):
    """He runs after 5 to 9 rounds and gets 25 back; the party gets back `rest` of its hit points."""
    out=[]
    for _ in range(n):
        m=mk('bull',b); ps=(P()+[dict(n='rogue',hp=80,av=66,dv=30,dr=1,b=3,mi=5,ma=13)])[:size]; runs=rounds=0
        while True:
            x=fight([m],ps,stop=R.randint(5,9)); rounds+=x[1]
            if x[0]!='fled': out.append((x[0]=='win',runs,rounds,sum(p['cur']<=0 for p in ps))); break
            runs+=1; m['cur']=min(m['hp'],m['cur']+25)
            for p in ps:
                if p['cur']>0: p['cur']=min(p['hp'],p['cur']+rest*p['hp'])
    a=lambda i:st.mean(o[i] for o in out)
    print(f"  party of {size}: win {a(0):4.0%} runs {a(1):.1f} (never {sum(o[1]==0 for o in out)/n:.0%}) rounds {a(2):.1f} deaths {a(3):.2f}")
if __name__=='__main__':
    print('Damage a round, misses counted')
    for n in M: one(n,mk(n),n=8000)
    for n,b in (('the Bull',BULL),('Bull today',BULL_TODAY),('Old Bull',OLD_BULL)):
        for dv in (15,35,45): one(n,mk('b',b),dv,n=8000)
    print('Fights, four characters')
    g=lambda *a:(lambda:[mk(x) for x in a])
    run('leader, warlock, 3 bandits',g('leader','wbandit','bandit','bandit','bandit'))
    run('camp with scarecrows',g('warlock','tribesman','huntsman','rustler'),scare=.05)
    run('scarecrow',g('scarecrow'))
    run('goblin war-shaman and his three',g('shaman','huntsman','huntsman','rustler'))
    run('Leo and 3 bandits',g('leo','bandit','bandit','bandit'))
    print('The Bull today'); bull(BULL_TODAY)
    print('The Bull, proposed')
    for s in (3,4,5): bull(BULL,s)
