# The farm's fights in rough numbers (farm.md, "How hard it is"): python fight.py, a few seconds.
#
# The hit chance and the energy are the game's; the characters are guesses at plain ones of their level, with no
# healing, spells or followers. So it's for comparing fights, not for telling who wins a real one.
import random,statistics as st
R=random.Random(7)
def hit(av,dv):
    p=av*av//140; c=5 if p==0 else 100-dv*dv//p
    return R.randint(1,99)<max(10,min(99,c))
def P8(): # guesses at level 8, a warrior alone
    return dict(hp=92,av=66,dv=36,dr=3,b=2.2,mi=6,ma=17)
def P8b(): return dict(hp=75,av=60,dv=28,dr=2,b=2.3,mi=5,ma=14)
def P5(): return dict(hp=60,av=55,dv=28,dr=2,b=2,mi=4,ma=13)
def P12(): return dict(hp=120,av=78,dv=45,dr=4,b=2.5,mi=7,ma=20)
def swing(p,ac,dr):
    n=int(p['b'])+(R.random()<p['b']%1)
    return sum(max(0,R.randint(p['mi'],p['ma'])-dr) for _ in range(n) if hit(p['av'],ac))
def fight(party,mons,limit=200,scene=None):
    ps=[dict(p,cur=p['hp']) for p in party]; ms=[dict(m,cur=m['hp'],en=m.get('energy',1000)) for m in mons]; rd=0
    while rd<limit:
        rd+=1
        for p in ps:
            if p['cur']<=0: continue
            al=[m for m in ms if m['cur']>0]
            if not al: break
            al[0]['cur']-=swing(p,al[0]['ac'],al[0]['dr'])
            if al[0]['cur']<=0 and al[0].get('then'):
                n=al[0]['then']; ms.append(dict(n,cur=n['hp'],en=0,busy=1))
        if not any(m['cur']>0 for m in ms): return True,rd,sum(p['cur']<=0 for p in ps),min(p['cur']/p['hp'] for p in ps)
        for m in ms:
            if m['cur']<=0: continue
            if m.get('busy'): m['busy']=0; continue
            live=[p for p in ps if p['cur']>0]
            if not live: return False,rd,len(ps),0
            t=R.choice(live)
            m['en']=m['en']+1000 if m['en']<1000 else 1000
            while True:
                r=R.randrange(100); a=next(x for x in m['at'] if x[0]>r)
                if a[4]>m['en']: break
                m['en']-=a[4]
                if hit(a[1],t['dv']): t['cur']-=max(0,R.randint(a[2],a[3])-t['dr'])
            s=m.get('sp')
            if s and R.randrange(100)<s[0] and R.randrange(100)<s[1]: t['cur']-=R.randint(s[2],s[3])
        if not any(p['cur']>0 for p in ps): return False,rd,len(ps),0
    return False,rd,0,0
def run(l,ps,ms,n=3000,**k):
    r=[fight([p() for p in ps],ms,**k) for _ in range(n)]
    w=[x for x in r if x[0]]
    print(f"{l:46} win {len(w)/n:4.0%} rounds {st.mean(x[1] for x in r):4.1f} deaths {st.mean(x[2] for x in r):.2f} hp left {st.mean(x[3] for x in w) if w else 0:.0%}")
toad=dict(hp=60,ac=20,dr=1,at=[(100,55,4,12,500)])
war=lambda pct,chance:dict(hp=100,ac=22,dr=1,at=[(100,55,4,12,500)],sp=(pct,chance,25,45),then=toad)
for n,p in (('warrior 8',[P8]),('frail 8',[P8b]),('warrior 5',[P5]),('two at 5',[P5,P5]),('warrior 12',[P12])): run('warlock and toad: '+n,p,[war(45,15)])
blood=dict(hp=50,ac=5,dr=0,at=[(100,35,2,8,500)])
great=dict(hp=200,ac=5,dr=0,at=[(100,45,20,45,1000)])
for n,p in (('warrior8',[P8]),('two at 5',[P5,P5]),('warrior12',[P12]),('two at 8',[P8,P8b])):
    run('4 bloods: '+n,p,[blood]*4); run('greater in 6: '+n,p,[great],limit=6); run('greater, no limit: '+n,p,[great])
rav=dict(hp=110,ac=5,dr=0,at=[(100,130,2,5,300)]); crow=dict(hp=180,ac=8,dr=0,at=[(100,140,3,8,300)])
horse=dict(hp=62,ac=10,dr=0,at=[(40,55,4,13,500),(75,50,3,10,400),(100,45,6,18,900)])
skel=dict(hp=43,ac=8,dr=0,at=[(100,45,3,11,666)]); zom=dict(hp=62,ac=5,dr=3,at=[(100,35,4,14,1000)]); dog=dict(hp=46,ac=0,dr=0,at=[(100,35,2,8,500)])
for n,p in (('two at 5',[P5,P5]),('warrior8',[P8])):
    run('ravens: '+n,p,[rav]); run('horse: '+n,p,[horse]); run('skeleton: '+n,p,[skel]); run('bedroom: '+n,p,[zom,dog,dog])
run('crows: warrior12',[P12],[crow]); run('scarecrow+crows: 3 at 12',[P12]*3,[dict(hp=200,ac=10,dr=0,at=[(60,75,3,9,300),(100,75,4,10,600)]),crow])
