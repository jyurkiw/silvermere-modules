"""The corn maze's generator, a prototype (../corn_maze.md, section 4).

    python grow.py [n]    grow 1,500 mazes, print what they measure, and draw maze n (7)
"""
import random,heapq,collections,time,sys
N=20; D=[(0,1),(0,-1),(1,0),(-1,0)]
Q={'SW':((1,1),(9,9)),'SE':((18,1),(10,9)),'NW':((1,18),(9,10)),'NE':((18,18),(10,10))}
NB=[('NW','NE'),('NE','SE'),('SE','SW'),('SW','NW')]
CENT={v[1] for v in Q.values()}
def over(q,c):
    x,y=c; ox=max(0,x-9) if 'W' in q else max(0,10-x); oy=max(0,y-9) if 'S' in q else max(0,10-y); return ox+oy
def ok(q,c,used,goal): return 1<=c[0]<=18 and 1<=c[1]<=18 and c not in used and over(q,c)<=2 and (c==goal or c not in CENT)
def astar(R,q,s,g,used,cost):
    h=lambda c:abs(c[0]-g[0])+abs(c[1]-g[1]); o=[(h(s),0,s)]; came={s:None}; G={s:0}
    while o:
        _,d,c=heapq.heappop(o)
        if c==g:
            p=[]
            while c!=s: p.append(c); c=came[c]
            return p[::-1]
        if d>G[c]: continue
        for a,b in D:
            n=(c[0]+a,c[1]+b)
            if ok(q,n,used,g):
                nd=d+1+cost[n]+4*over(q,n)
                if nd<G.get(n,1e9): G[n]=nd; came[n]=c; heapq.heappush(o,(nd+h(n),nd,n))
def main(R,q,taken,lo,hi):
    s,g=Q[q]
    for _ in range(200):
        cost=collections.defaultdict(lambda:R.randint(0,3)); path=[s]; used=set(taken)|{s}
        while path[-1]!=g and len(path)<=hi:
            for _ in range(R.randint(2,5)):                       # the drunk leg
                c=path[-1]; o=[(c[0]+a,c[1]+b) for a,b in D]; o=[n for n in o if ok(q,n,used,None)]
                if not o: break
                w=[1/(1+3*over(q,n)) for n in o]; n=R.choices(o,w)[0]; path.append(n); used.add(n)
            leg=astar(R,q,path[-1],g,used,cost)                   # the sober leg
            if not leg: break
            for n in leg[:R.randint(2,5)]: path.append(n); used.add(n)
            if path[-1]==g: break
        if path[-1]==g and lo<=len(path)<=hi: return path
def build(seed,lo=24,hi=40):
    R=random.Random(seed)
    for att in range(1,60):
        owner={};edge=set();ends=[];mains={};nb={}
        for q in R.sample(list(Q),4):
            p=main(R,q,owner,lo,hi)
            if not p: break
            mains[q]=p
            for c in p: owner[c]=q
            edge|={frozenset(e) for e in zip(p,p[1:])}
        if len(mains)<4: continue
        for q in Q:
            want=R.randint(4,5);nb[q]=0
            for _ in range(80):
                if nb[q]==want: break
                b=[R.choice(mains[q][2:-2])]; L=R.randint(3,9)
                while len(b)<=L:
                    o=[(b[-1][0]+a,b[-1][1]+k) for a,k in D]; o=[n for n in o if ok(q,n,set(owner)|set(b),None)]
                    if not o: break
                    b.append(R.choice(o))
                if len(b)>=4:
                    nb[q]+=1; ends.append(b[-1]); edge|={frozenset(e) for e in zip(b,b[1:])}
                    for c in b[1:]: owner[c]=q
        if min(nb.values())<3: continue
        sec={}
        for c,q in owner.items():
            for d in ((0,1),(1,0)):
                n=(c[0]+d[0],c[1]+d[1])
                if n in owner and owner[n]!=q and not {c,n}&CENT and not {c,n}&{v[0] for v in Q.values()}: sec.setdefault(frozenset((q,owner[n])),[]).append((c,n))
        if any(frozenset(p) not in sec for p in NB): continue
        chosen=[]
        for p in NB:
            l=sec[frozenset(p)]; k=[e for e in l if R.random()<.25] or [R.choice(l)]; chosen+=k[:4]
        return dict(att=att,owner=owner,edge=edge,mains=mains,nb=nb,ends=ends,sec=chosen,heart=R.choice(list(Q)))
if __name__=='__main__':
    n=1500;t=time.time();r=[build(i) for i in range(n)]
    print('fail',r.count(None),'ms',1000*(time.time()-t)/n); r=[x for x in r if x]
    def st(n,l): l=sorted(l);print(n,'min',l[0],'5%',l[len(l)//20],'med',l[len(l)//2],'95%',l[-len(l)//20],'max',l[-1])
    st('attempts',[x['att'] for x in r]);st('main path',[len(p) for x in r for p in x['mains'].values()]);st('rooms',[len(x['owner']) for x in r])
    print('branches',collections.Counter(v for x in r for v in x['nb'].values()));st('secrets',[len(x['sec']) for x in r]);st('dead ends',[len(x['ends']) for x in r])
    x=r[int(sys.argv[1]) if len(sys.argv)>1 else 7]
    m={**{c:'.' for c in x['owner']}}; 
    for q,p in x['mains'].items():
        for c in p: m[c]='#'
        m[p[0]]='E'
    for q in Q: m[Q[q][1]]='o'
    m[Q[x['heart']][1]]='H'
    S={frozenset(e) for e in x['sec']}
    ring={(a,b) for a in range(N) for b in range(N) if a in(0,N-1) or b in(0,N-1)}
    con=lambda a,b:a in ring and b in ring
    for y in range(N-1,-1,-1):
        print('    '+''.join((m.get((a,y),'+' if (a,y) in ring else ' '))+('-' if frozenset(((a,y),(a+1,y))) in x['edge'] or con((a,y),(a+1,y)) and y in(0,19) else '~' if frozenset(((a,y),(a+1,y))) in S else ' ') for a in range(N)).rstrip())
        print('    '+''.join(('|' if frozenset(((a,y),(a,y-1))) in x['edge'] or con((a,y),(a,y-1)) and a in(0,19) else '~' if frozenset(((a,y),(a,y-1))) in S else ' ')+' ' for a in range(N)).rstrip())
    print(x['heart'],x['nb'],len(x['owner']),len(x['sec']),[len(p) for p in x['mains'].values()])
