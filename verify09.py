"""Independent explicit-cell constraint propagation and explicit-edge circuit deduction for Day 09."""
from collections import deque
from pathlib import Path

SHAPES = dict(zip('|-F7LJ', (5, 10, 6, 12, 3, 9)))
COST = dict(zip(SHAPES, (2, 3, 5, 7, 11, 13)))
DIRECTIONS = ((0,-1), (1,0), (0,1), (-1,0))

def repair(rows):
    h,w = len(rows),len(rows[0])
    domains = {(x,y): set(SHAPES.values()) if c == '.' else {SHAPES[c]}
               for y,row in enumerate(rows) for x,c in enumerate(row) if c != '#'}
    queue = deque(domains)
    pending = set(queue)
    while queue:
        pos = queue.popleft(); pending.remove(pos)
        x,y = pos
        old = domains[pos]
        new = old.copy()
        for d,(dx,dy) in enumerate(DIRECTIONS):
            other = domains.get((x+dx,y+dy), {0})
            allowed = {bool(s & (1 << ((d+2)%4))) for s in other}
            new = {s for s in new if bool(s & (1 << d)) in allowed}
        if not new:
            raise ValueError(f'Inconsistent board at {pos}')
        if new != old:
            domains[pos] = new
            for dx,dy in DIRECTIONS:
                neighbor = x+dx,y+dy
                if neighbor in domains and neighbor not in pending:
                    queue.append(neighbor); pending.add(neighbor)
    names = {v:k for k,v in SHAPES.items()}
    return [''.join('#' if (x,y) not in domains else names[next(iter(domains[x,y]))]
                    if len(domains[x,y]) == 1 else '.' for x in range(w)) for y in range(h)]

def print_time(rows):
    return sum(COST.get(c,0)*(1+y+1000*x) for y,row in enumerate(rows) for x,c in enumerate(row))

EXAMPLES = [
    ('...#..\n......\nF...F.\nL..7..\n......\n...#..', 'F-7#F7\nL.....\nF..JF.\nL..7..\nF.....\nL-J#LJ',290521),
    ('F-7\n|#|\nL-J','F-7\n|#|\nL-J',50104),
    ('..........\n.|.F..|...\n..|....-..\n...L.F-..J\nL...#...-.\n.....-...|\n..7#L..|..\n|.........\n..||..-.-.\n..........', 'F7F-.....7\n|||F..|L..\n..||FJL-..\n...LJF-..J\nL..7#L..-7\nF..JF-.F7|\n|F7#L..|||\n|||F...JLJ\n||||..---7\nLJLJL----J',1853455)]

# Part Two: independently represent each undirected edge by a status:
# absent (0), required (1), or undecided (2). No packed masks or union-find.
def complete(rows):
    vertices = {(x,y) for y,row in enumerate(rows) for x,c in enumerate(row) if c != '#'}
    incident = {v: [] for v in vertices}
    edges = {}
    for x,y in sorted(vertices):
        a = (x,y)
        for d in (1,2):
            dx,dy = DIRECTIONS[d]; b = (x+dx,y+dy)
            if b not in vertices:
                continue
            edge = (a,b)
            clues = [bool(SHAPES[c] & (1 << k)) for c,k in
                     ((rows[y][x],d),(rows[b[1]][b[0]],(d+2)%4)) if c != '.']
            if len(set(clues)) > 1:
                raise ValueError('Conflicting fixed traces')
            edges[edge] = int(clues[0]) if clues else 2
            incident[a].append(edge); incident[b].append(edge)
    # Reject fixed clues pointing into a wall.
    for x,y in vertices:
        c = rows[y][x]
        if c != '.':
            for d,(dx,dy) in enumerate(DIRECTIONS):
                if SHAPES[c] & (1 << d) and (x+dx,y+dy) not in vertices:
                    raise ValueError('Trace points outside the board')
    while True:
        queue = deque(vertices)
        queued = set(vertices)
        while queue:
            v = queue.popleft(); queued.remove(v)
            forced = sum(edges[e] == 1 for e in incident[v])
            optional = [e for e in incident[v] if edges[e] == 2]
            if not forced <= 2 <= forced+len(optional):
                raise ValueError('Impossible degree')
            if forced == 2 or forced+len(optional) == 2:
                for e in optional:
                    edges[e] = int(forced != 2)
                    other = e[1] if e[0] == v else e[0]
                    if other not in queued:
                        queue.append(other); queued.add(other)
        # Traverse required paths explicitly, assigning each a component label.
        component = {}; sizes = []
        for v in vertices:
            if v in component:
                continue
            label = len(sizes); component[v] = label; stack = [v]; count = 0
            edge_count = 0
            while stack:
                a = stack.pop(); count += 1
                for e in incident[a]:
                    if edges[e] != 1:
                        continue
                    edge_count += 1
                    b = e[1] if e[0] == a else e[0]
                    if b not in component:
                        component[b] = label; stack.append(b)
            if edge_count == 2*count and count != len(vertices):
                raise ValueError('Premature cycle')
            sizes.append(count)
        removed = 0
        for (a,b),status in edges.items():
            if status == 2 and component[a] == component[b] and sizes[component[a]] < len(vertices):
                edges[a,b] = 0; removed += 1
        if not removed:
            if 2 in edges.values() or len(sizes) != 1:
                raise ValueError('Deduction stalled')
            break
    result = [list(row) for row in rows]
    names = {value:key for key,value in SHAPES.items()}
    for x,y in vertices:
        mask = 0
        for e in incident[x,y]:
            if edges[e] == 1:
                b = e[1] if e[0] == (x,y) else e[0]
                mask |= 1 << DIRECTIONS.index((b[0]-x,b[1]-y))
        result[y][x] = names[mask]
    return [''.join(row) for row in result]

# Verify the completed board directly, without either deduction algorithm.
def check_circuit(source, result):
    assert len(source) == len(result) and all(len(a)==len(b) for a,b in zip(source,result))
    traces = set()
    for y,row in enumerate(result):
        for x,c in enumerate(row):
            clue = source[y][x]
            assert clue == '.' or clue == c
            if clue == '.':
                assert c in SHAPES
            if c != '#':
                assert c in SHAPES
                traces.add((x,y))
    adjacency = {}
    for x,y in traces:
        neighbors = []
        for d,(dx,dy) in enumerate(DIRECTIONS):
            if SHAPES[result[y][x]] & (1 << d):
                b = (x+dx,y+dy)
                assert b in traces
                assert SHAPES[result[b[1]][b[0]]] & (1 << ((d+2)%4))
                neighbors.append(b)
        assert len(neighbors)==2
        adjacency[x,y] = neighbors
    start = next(iter(traces)); visited = {start}; stack = [start]
    while stack:
        for b in adjacency[stack.pop()]:
            if b not in visited:
                visited.add(b); stack.append(b)
    assert visited == traces

FULL_EXAMPLES = [
    ('F-7#F7\nL7|FJ|\nFJLJFJ\nL7F7L7\nFJ|L7|\nL-J#LJ',662985),
    ('F-7\n|#|\nL-J',50104),
    ('F7F-7F7F-7\n|||FJ||L7|\n||||FJL-J|\n|LJLJF---J\nL--7#L---7\nF--JF-7F7|\n|F7#L7||||\n|||F7|LJLJ\n|||||L---7\nLJLJL----J',2663193)]

if __name__ == '__main__':
    for (source, expected, cost), (full, full_cost) in zip(EXAMPLES,FULL_EXAMPLES):
        rows = source.splitlines()
        result = repair(rows)
        assert result == expected.splitlines(), result
        assert print_time(result) == cost
        finished = complete(rows)
        assert finished == full.splitlines(), finished
        assert print_time(finished) == full_cost
        check_circuit(rows,finished)
    rows = Path(__file__).with_name('main09.txt').read_text().splitlines()
    result = repair(rows)
    finished = complete(rows)
    check_circuit(rows,finished)
    print('Part 1:', print_time(result))
    print('Part 2:', print_time(finished))
