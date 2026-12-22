"""How far the Bull walks to a random room of a neighbouring section (../corn_maze.md, section 7)."""
import random,collections
import grow as maze
R=random.Random(1);d=[];used=[];lairok=0
for s in range(400):
    x=maze.build(s);adj=collections.defaultdict(list)
    for e in list(x['edge'])+[frozenset(e) for e in x['sec']]:
        a,b=e;adj[a].append(b);adj[b].append(a)
    heart=maze.Q[x['heart']][1]
    rooms=collections.defaultdict(list)
    for c,q in x['owner'].items():
        if c!=heart: rooms[q].append(c)
    lairok+= len(x['ends'])>=9
    for _ in range(20):
        q=R.choice(list(rooms));t=R.choice([b if a==q else a for a,b in maze.NB if q in(a,b)])
        s0=R.choice(rooms[q]);g=R.choice(rooms[t]);D={s0:0};o=collections.deque([s0])
        while o:
            c=o.popleft()
            for n in adj[c]:
                if n not in D and n!=heart: D[n]=D[c]+1;o.append(n)
        d.append(D[g])
d.sort();print('walk min',d[0],'med',d[len(d)//2],'95%',d[-len(d)//20],'max',d[-1],'lairs fit',lairok/400)
