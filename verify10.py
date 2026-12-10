"""Independent tuple-state forward search and direct maze distances."""
from collections import deque
from math import prod
from pathlib import Path
import sys

DIRECTIONS = ((1, 0), (-1, 0), (0, 1), (0, -1))


def parse(text):
    for block in text.strip().split('\n\n'):
        rows = block.splitlines()
        assert all(len(row) == len(rows[0]) for row in rows)
        cells = {(x, y): c for y, row in enumerate(rows)
                 for x, c in enumerate(row) if c != '#'}
        assert all(c in '.@S' for c in cells.values())
        machines = []
        covered = set()
        starts = sorted((p for p, c in cells.items() if c == '@'),
                        key=lambda p: (p[1], p[0]))
        for p in starts:
            assert p not in covered
            positions = [p]
            index = {p: 0}
            transitions = []
            for x, y in positions:
                moves = []
                for dx, dy in DIRECTIONS:
                    target = (x + dx, y + dy)
                    target = target if target in cells else (x, y)
                    if target not in index:
                        index[target] = len(positions)
                        positions.append(target)
                    moves.append(index[target])
                transitions.append(moves)
            assert not (covered & index.keys())
            covered.update(index)
            goals = [i for i, p in enumerate(positions) if cells[p] == 'S']
            assert len(goals) == 1
            assert sum(cells[p] == '@' for p in positions) == 1
            # Part 1's tree assumption is checked, not presumed.
            assert sum(i != j for i, moves in enumerate(transitions)
                       for j in moves) == 2 * (len(positions) - 1)
            goal = goals[0]
            distances = [-1] * len(positions)
            distances[goal] = 0
            queue = [goal]
            for i in queue:
                for j in transitions[i]:
                    if distances[j] < 0:
                        distances[j] = distances[i] + 1
                        queue.append(j)
            machines.append((transitions, goal, distances))
        assert covered == set(cells)
        yield machines


def shortest_word(machines):
    """Ordinary forward BFS; tuples rather than packed integer states."""
    start = (0,) * len(machines)
    goal = tuple(m[1] for m in machines)
    queue = deque([start])
    previous = {start: None}
    transitions = [m[0] for m in machines]
    while queue:
        state = queue.popleft()
        if state == goal:
            word = []
            while previous[state] is not None:
                state, direction = previous[state]
                word.append(direction)
            return word[::-1]
        for direction in range(4):
            target = tuple(t[p][direction] for t, p in zip(transitions, state))
            if target not in previous:
                previous[target] = state, direction
                queue.append(target)
    raise ValueError('No common broadcast')


def broadcast(machines):
    subset = [max(range(len(machines)), key=lambda i: machines[i][2][0])]
    while True:
        word = shortest_word([machines[i] for i in subset])
        failures = []
        for i, (transitions, goal, distances) in enumerate(machines):
            position = 0
            for direction in word:
                position = transitions[position][direction]
            if position != goal:
                failures.append((distances[position], i))
        if not failures:
            return len(word), subset, ''.join('RLDU'[d] for d in word)
        subset.append(max(failures)[1])


def solve(text):
    first, second = [], []
    for i, machines in enumerate(parse(text), 1):
        a = sum(m[2][0] for m in machines)
        b, subset, word = broadcast(machines)
        first.append(a)
        second.append(b)
        print(f'Region {i}: {a}, {b}; certificate robots: '
              f'{[j + 1 for j in subset]}; broadcast: {word}')
    return prod(first), prod(second)


if __name__ == '__main__':
    path = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name('main10.txt')
    a, b = solve(path.read_text())
    print(f'Part 1: {a}\nPart 2: {b}')
