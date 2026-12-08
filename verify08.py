"""Independent checks for Day 08; puzzle inputs remain local."""
from pathlib import Path
from math import isqrt
from random import Random


def character(seed, p):
    while p > len(seed):
        q = p - len(seed)
        n = (1 + isqrt(8*q - 7)) // 2
        p = 2*n + n*(n-1)//2 - q
    return seed[p-1]


def password(seed, start, length):
    return ''.join(character(seed, p) for p in range(start, start+length))


def expand(seed, end):
    n = 1
    while len(seed) < end:
        seed += seed[n-1:2*n-1][::-1]
        n += 1
    return seed


def interval(seed, start, length):
    """Independent reference: binary-search block ends and map intervals."""
    s = len(seed)
    def end(n):
        return s + n*(n+1)//2
    def extract(a, b):
        pieces = []
        while a <= b:
            if a <= s:
                last = min(b, s)
                pieces.append(seed[a-1:last])
            else:
                lo, hi = 0, 1
                while end(hi) < a:
                    hi *= 2
                while hi-lo > 1:
                    mid = (lo+hi)//2
                    if end(mid) < a:
                        lo = mid
                    else:
                        hi = mid
                last = min(b, end(hi))
                # Destination block ends with the first source character.
                left = hi + end(hi) - last
                right = hi + end(hi) - a
                pieces.append(extract(left, right)[::-1])
            a = last+1
        return ''.join(pieces)
    return extract(start, start+length-1)


def main():
    offset = 10**14
    assert password('abcde', 60, 8) == interval('abcde', 60, 8) == 'dceacbed'
    assert password('abcde', offset+60, 8) == interval('abcde', offset+60, 8) == 'edebcaac'
    rng = Random(202608)
    count = 0
    for _ in range(100):
        seed = ''.join(rng.choice('abcdefghijklmnopqrstuvwxyz') for _ in range(rng.randint(2,24)))
        text = expand(seed, rng.randint(100,3000))
        assert password(seed, 1, len(text)) == interval(seed, 1, len(text)) == text
        count += len(text)
    for _ in range(1000):
        seed = ''.join(rng.choice('abcdef') for _ in range(rng.randint(2,24)))
        p = rng.randint(1, 10**18)
        length = rng.randint(1,64)
        assert password(seed, p, length) == interval(seed, p, length)
    path = Path(__file__).with_name('main08.txt')
    seed, start, length = [line.split(':',1)[1].strip() for line in path.read_text().splitlines()]
    start, length = int(start), int(length)
    p1 = password(seed,start,length)
    p2 = password(seed,start+offset,length)
    assert p1 == expand(seed,start+length-1)[start-1:start+length-1] == interval(seed,start,length)
    assert p2 == interval(seed,start+offset,length)
    print(f'100 expanded seeds: {count:,} characters; 1,000 large intervals: passed')
    print(f'Part 1: {p1}\nPart 2: {p2}')

if __name__ == '__main__':
    main()
