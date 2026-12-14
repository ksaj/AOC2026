"""Independent weighted boundary graph solver; never expands the workshop."""
from collections import deque, defaultdict
from pathlib import Path
from heapq import heappush, heappop
import re, sys


def read_rooms(text):
    rooms = {}
    for name, body in re.findall(r'Room "(.)":\s*(.*?)(?=Room "|\Z)', text, re.S):
        a, b = body.strip().split('\n\n')
        rooms[name] = (a.splitlines(), b.splitlines())
    return rooms


def distances(graph, start):
    dist = {start: 0}
    queue = [(0, start)]
    while queue:
        d, u = heappop(queue)
        if d != dist[u]:
            continue
        for v, w in graph[u]:
            nd = d+w
            if nd < dist.get(v, float('inf')):
                dist[v] = nd
                heappush(queue, (nd, v))
    return dist


def boundary(graph, side):
    ports = [p for p in graph if min(*p, side-1-p[0], side-1-p[1]) == 0]
    result = {}
    for p in ports:
        d = distances(graph, p)
        pairs = {q:d[q] for q in ports if q != p and q in d}
        if pairs:
            result[p] = pairs
    return result


def mundane(grid):
    graph = defaultdict(list)
    n = len(grid)
    for y, row in enumerate(grid):
        for x, c in enumerate(row):
            if c == '.':
                graph[y,x] = [((a,b),1) for a,b in ((y-1,x),(y+1,x),(y,x-1),(y,x+1))
                              if 0 <= a < n and 0 <= b < n and grid[a][b] == '.']
    return boundary(graph,n)


def compose(template, old, side):
    graph = defaultdict(list)
    for y,row in enumerate(template):
        for x,c in enumerate(row):
            for (a,b), dest in old[c].items():
                u = (y*side+a,x*side+b)
                graph[u].extend(((y*side+i,x*side+j),w) for (i,j),w in dest.items())
    for y,x in list(graph):
        # Only edges crossing between child squares, not walls inside them.
        for dy,dx in ((1,0),(0,1)):
            v = y+dy,x+dx
            if (y//side,x//side) != (v[0]//side,v[1]//side) and v in graph:
                graph[y,x].append((v,1)); graph[v].append(((y,x),1))
    return boundary(graph,side*len(template))


def solve(rooms, expansions=8, verbose=False):
    side = len(rooms['T'][1])
    tables = {k:mundane(b) for k,(a,b) in rooms.items()}
    for level in range(expansions+2):
        if verbose:
            print(level,side,sum(map(len,tables.values())),sum(len(d) for t in tables.values() for d in t.values())//2)
        if level == expansions+1:
            break
        tables = {k:compose(a,tables,side) for k,(a,b) in rooms.items()}
        side *= len(rooms['T'][0])
    return min(d for (y,x), ds in tables['T'].items() if x==0 for (a,b),d in ds.items() if b==side-1)

if __name__ == '__main__':
    path = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).with_name('main12.txt')
    print('Part 1:',solve(read_rooms(path.read_text()),verbose='--verbose' in sys.argv))
    print('Part 2: No additional computation.')
