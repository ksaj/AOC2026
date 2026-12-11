#!/usr/bin/env python3
"""Independent Day 11 checker using cumulative counts on integer intervals."""
from bisect import bisect_right
from pathlib import Path
import random
import re


def parse(text):
    result = []
    for line in text.splitlines():
        if not line.strip():
            continue
        m = re.fullmatch(r'acc = (?:acc \+ (-?\d+)|(-?\d+) - acc)(?: if acc ([<>]) (-?\d+))?', line.strip())
        assert m, line
        plus, minus, op, threshold = m.groups()
        result.append((1 if plus is not None else -1, int(plus if plus is not None else minus), op, int(threshold or 0)))
    return result


def run(program, x):
    for sign, offset, op, threshold in program:
        if op is None or (x < threshold if op == '<' else x > threshold):
            x = sign*x + offset
    return x


def count(program, target, stats=False):
    # Every ancestor satisfies |x| <= |target| + sum |offset|.
    bound = abs(target) + sum(abs(b) for _, b, _, _ in program)
    total = 2*bound + 1
    # Cumulative mass is piecewise linear. At each breakpoint store F(k-1)
    # and the density from k onward. This is not an interval-event sweep.
    knots = [-bound, bound+1]
    masses = [0, total]
    slopes = [1, 0]
    peak = 1
    for sign, b, op, t in program:
        def cdf(x):
            j = bisect_right(knots, x)-1
            return 0 if j < 0 else masses[j]+(x-knots[j]+1)*slopes[j]
        def new_cdf(x):
            if op == '<':
                v = cdf(t-1)
                untouched = max(0, cdf(x)-v)
                moved = cdf(min(t-1,x-b)) if sign == 1 else v-cdf(min(t-1,b-x-1))
            elif op == '>':
                v = cdf(t)
                untouched = cdf(min(x,t))
                moved = max(0,cdf(x-b)-v) if sign == 1 else total-cdf(max(t,b-x-1))
            else:
                untouched = 0
                moved = cdf(x-b) if sign == 1 else total-cdf(b-x-1)
            return untouched+moved
        candidates = set(knots)
        if op: candidates.add(t if op == '<' else t+1)
        # Include both original and transformed breakpoints (also the guard).
        candidates |= {k+b if sign == 1 else b-k+1 for k in candidates}
        new_knots, new_masses, new_slopes = [], [], []
        previous = 0
        for k in sorted(candidates):
            m = new_cdf(k-1)
            slope = new_cdf(k)-m
            assert slope >= 0
            if slope != previous:
                new_knots.append(k); new_masses.append(m); new_slopes.append(slope)
                previous = slope
        assert previous == 0 and new_masses[-1] == total
        knots, masses, slopes = new_knots, new_masses, new_slopes
        peak = max(peak, sum(s != 0 for s in slopes))
    j = bisect_right(knots,target)-1
    answer = slopes[j] if j >= 0 else 0
    return (answer, peak, sum(s != 0 for s in slopes)) if stats else answer


EXAMPLE = '''acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359'''


def main():
    example = parse(EXAMPLE)
    assert run(example,2026) == 3545
    assert count(example,2026) == 40
    rng = random.Random(202611)
    for _ in range(1000):
        program = [(rng.choice([-1,1]),rng.randint(-10,10),rng.choice([None,'<','>']),rng.randint(-20,20)) for _ in range(rng.randint(0,15))]
        target = rng.randint(-20,20)
        bound = abs(target)+sum(abs(b) for _,b,_,_ in program)
        assert count(program,target) == sum(run(program,x)==target for x in range(-bound,bound+1))
    print('Example and 1,000 randomized brute-force comparisons passed.')
    program = parse(Path(__file__).with_name('main11.txt').read_text())
    print('Part 1:', run(program,2026))
    answer, peak, final = count(program,2026,True)
    print('Part 2:',answer)
    print('Peak/final nonzero intervals:',peak,final)

if __name__ == '__main__':
    main()
