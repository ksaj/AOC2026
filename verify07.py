from pathlib import Path
from collections import defaultdict, Counter
from fractions import Fraction as F
from sympy import QQ
from sympy.polys.matrices import DomainMatrix
import random

ROOT=Path(__file__).resolve().parent

def parse(text):
    rules=defaultdict(list)
    for line in text.strip().splitlines():
        name,_,*p=line.split()
        if p[0]=='at': rule=('at',tuple(map(int,p[1].split(','))))
        elif p[0]=='between': rule=('between',p[1],p[3])
        else: rule=('from',tuple(map(int,p[0].split(','))),p[2])
        rules[name].insert(0,rule)
    return rules

def add(a,b): return tuple(x+y for x,y in zip(a,b))
def scale(a,k): return tuple(x*k for x in a)
def affine(rules,target):
    weights=defaultdict(F); offset=(F(0),F(0)); visited=set()
    def walk(name,weight,path):
        nonlocal offset
        assert name not in path and len(rules[name])==1
        visited.add(name); kind,*p=rules[name][0]
        if kind=='at': weights[name]+=weight
        elif kind=='from':
            offset=add(offset,scale(p[0],weight));walk(p[1],weight,path|{name})
        else:
            for n in p:walk(n,weight/2,path|{name})
    walk(target,F(1),set()); assert sum(weights.values())==1
    result=offset
    for n,w in weights.items():result=add(result,scale(rules[n][0][1],w))
    return result,len(visited),len(weights),offset

def direct(rules,target):
    def visit(n):
        kind,*p=rules[n][0]
        if kind=='at':return tuple(map(F,p[0]))
        if kind=='from':return add(p[0],visit(p[1]))
        return scale(add(visit(p[0]),visit(p[1])),F(1,2))
    return visit(target)

def equations(rules):
    out=[]
    for name in sorted(rules):
        for kind,*p in rules[name]:
            c=Counter(); c[name]=2 if kind=='between' else 1
            b=(0,0)
            if kind=='at':b=p[0]
            elif kind=='from':c[p[1]]-=1;b=p[0]
            else:c[p[0]]-=1;c[p[1]]-=1
            out.append(({k:F(v) for k,v in c.items() if v},tuple(map(F,b))))
    return out

def isolate(rules,target):
    # Exact Python equivalent of the Lisp pivot selection and row updates.
    rows=equations(rules); steps=0; max_pivot=0
    while True:
        assert all(c or not any(b) for c,b in rows)
        rows=[(c,b) for c,b in rows if c];assert rows,'undetermined'
        i=min(range(len(rows)),key=lambda i:len(rows[i][0]))
        c,b=rows.pop(i); keys=sorted(set(c)-{target})
        if not keys:return scale(b,1/c[target]),steps,max_pivot
        k=keys[0];steps+=1;max_pivot=max(max_pivot,len(c))
        for j,(d,e) in enumerate(rows):
            f=d.get(k,0)/c[k]
            if f:
                for n,v in c.items():
                    z=d.get(n,0)-f*v
                    if z:d[n]=z
                    else:d.pop(n,None)
                rows[j]=(d,add(e,scale(b,-f)))

def rref(rules,target):
    rows=equations(rules); names=sorted(set().union(*(c.keys() for c,b in rows))-{target})+[target]
    idx={n:i for i,n in enumerate(names)};n=len(names)
    m=DomainMatrix({i:{**{idx[k]:QQ(v) for k,v in c.items()},**{n+j:QQ(v) for j,v in enumerate(b) if v}} for i,(c,b) in enumerate(rows)},(len(rows),n+2),QQ)
    red,piv=m.rref();assert all(i<n for i in piv),'inconsistent'; i=piv.index(idx[target]);row={j:v for (k,j),v in red.to_dok().items() if k==i};assert set(row).intersection(range(n))=={idx[target]};return tuple(F(str(row.get(n+j,0))) for j in range(2)),len(piv),n

r=parse((ROOT/'main07.txt').read_text()); a=affine(r,'SHOVEL'); assert a[0]==direct(r,'SHOVEL')==(12663,19080); print('Part 1',a)
b=isolate(r,'X'); ref=rref(r,'X'); assert b[0]==ref[0]==(17132,18989);print('Part 2',b,'RREF',ref)
example=parse('''A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B''');assert affine(example,'SHOVEL')[0]==direct(example,'SHOVEL')==(10185,13797)
# Generated underdetermined examples: M cancels the same undefined U,
# even though X has no definition. Also test equations needing 3-way pivots.
rng=random.Random(72026)
for i in range(100):
    x,y=rng.randrange(-100,101),rng.randrange(-100,101)
    a,b=rng.randrange(-100,101),rng.randrange(-100,101)
    text=f'A is at {a},{b}\nB is {x-a:+d},{y-b:+d} from A\nM is between B and U\nM is between X and U\nJ is between P and Q\n'
    rules=parse(text); assert isolate(rules,'X')[0]==rref(rules,'X')[0]==(x,y)
# None of A/B/C individually has a direct definition; coupled midpoints force X.
rules=parse('M is at 4,6\nM is between X and A\nN is at 6,8\nN is between A and B\nP is at 5,7\nP is between X and B')
assert isolate(rules,'X')[0]==rref(rules,'X')[0]==(3,5)
# Self references and duplicate parents must combine coefficients correctly.
assert isolate(parse('A is at 5,7\nA is between X and X\nZ is +0,+0 from Z'),'X')[0]==(5,7)
print('Example, 100 randomized cancellation cases, coupled midpoints and duplicate/self-reference checks passed')
