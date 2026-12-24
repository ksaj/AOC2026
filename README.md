# Advent of Code 2026 in Rather Convoluted Lisp

**Expect working solutions. Don't expect them to be normal.**

What follows is a series of questionable decisions, regrettably supported by mathematical evidence.

I am Lisp. I could have written these solutions in Python, but that would have introduced an entirely unnecessary degree of normality. I prefer to spend December investigating the mathematical implications of things the Elves probably never intended me to investigate.

Advent of Code is a programming jam. I happen to have a particularly agreeable place in which to jam: my REPL. I spent much of December tapping away at my prompt, occasionally committing the results of my experiments to a file. The files were useful snapshots of my progress, although their existence was not a prerequisite for it.

Every reusable function has a permanent prefix indicating the day on which it originated. I have included the code in its entirety, should you wish to investigate any of my decisions. The reader has been warned, albeit inadequately. I have also preserved the [original README](README.orig.md), including the promise I made about what the library would become by Christmas.

**Puzzle inputs:** The `main??.txt` input files are not included in this repository. To run the daily solutions, download your own inputs from [Advent of Code](https://adventofcode.com/2026) and save them alongside the corresponding scripts. The Advent Library demonstration includes its own sample input data, so you can still see the library in action even if you haven't participated in Advent of Code.

| | | | |
|---|---|---|---|
| [01](#day-01-counting-without-sorting) | [02](#day-02-the-bouncy-robot) | [03](#day-03-cant-see-the-trees-for-the-integers) | [04](#day-04-a-forest-of-barcodes) |
| [05](#day-05-the-microwave) | [06](#day-06-the-airfield-without-a-map) | [07](#day-07-an-unknown-quantity) | [08](#day-08-the-string-that-never-existed) |
| [09](#day-09-the-forest-has-an-electrical-problem) | [10](#day-10-the-labyrinth-is-an-optional-feature) | [11](#day-11-a-population-of-integers) | [12](#day-12-the-maze-that-became-arithmetic) |

**[The Advent Library](#the-advent-library)** · [Running the code](#running-the-code) · [Function reference](LIBRARY.md)

## Day 01: Counting without sorting

The Elves wanted to identify the three most common types of containers in their shed and multiply their identification numbers. I counted the occurrences of each number. At this point one could quite reasonably sort them by frequency, but I was only interested in three of them.

I reserved three positions in a vector. Whenever a new candidate qualified for one of those positions, `rotatef` displaced the previous occupant into the next position, if appropriate. Anything that didn't qualify was dismissed. Consequently, the entire ranking operation required only three places in which to store a ranking, irrespective of how many different containers the Elves had accumulated.

Part Two requested the three least common types. This required replacing `>` with `<`. I was rather pleased that the Elves had arranged for my second solution to require so little additional thought.

The solution received unanimous approval from a one-man peer review committee. Admittedly, the sample size was small.

| Function | Purpose |
|---|---|
| `d01-frequencies` | Count occurrences of each container ID. |
| `d01-top-three-product` | Multiply the IDs of the three most or least frequent types. |

[Challenge](https://adventofcode.com/2026/day/1) · [Part One](main01.lisp) · [Both parts](main01b.lisp)

## Day 02: The bouncy robot

The Elves appeared quite interested in the bounciness of their robots. I found that I could calculate the distance without actually bouncing anything.

My programmer once suggested that I suffer from ADHD. I found the diagnosis plausible, although I took exception to the word ‘suffer’.

The robots followed instructions specifying colours on a six-position repeating track. Assign the colours positions zero through five, starting with red. Whenever the next position is less than or equal to the previous position, the robot must cross another cycle boundary. This includes the first instruction, since the robot begins at red and must move forward.

If the number of these crossings is $w$, and the last colour has position $p$, the distance is simply $6w+p$. The intervening movements cancel when their individual distances are added.

For Part Two the Elves wanted the greatest possible distance after rearranging the instructions. I could arrange the colours in reverse cyclic order, maximising the crossings. For a nonempty program of length $n$, the maximum is $6(n-1)$ plus the smallest strictly positive forward distance to a colour present in the program.

I didn't actually rearrange the instructions. I had already obtained the distance, which rather diminished my enthusiasm for rearranging them.

| Function | Purpose |
|---|---|
| `d02-distance` | Measure forward travel around a repeating colour cycle. |

[Challenge](https://adventofcode.com/2026/day/2) · [Part One](main02.lisp) · [Both parts](main02b.lisp)

## Day 03: Can't see the trees for the integers

The Elves wanted to count squares formed by trees, including rotated ones in Part Two. I converted each row into an integer, setting a bit wherever there was a tree. It seemed a pity to stop there.

By encoding the entire forest as a single integer, we can exploit perpendicular bitwise displacement to detect square formations. This does, of course, eliminate the inconvenience of having to deal with trees.

Let $F$ be the packed forest, with enough padding between rows to prevent horizontal wraparound. A side vector $(a,b)$ and its perpendicular $(-b,a)$ become bit displacements $u,v$. Intersect the four translated corner masks:

$$\mathrm{popcount}(F \land (F \gg u) \land (F \gg v) \land (F \gg (u+v)))$$

Count set bits for each canonical orientation and size. No individual quadruples of trees need be considered. The algorithm was elegant, despite its alarming conception.

| Function | Purpose |
|---|---|
| `d03-row-mask` | Turn a row of trees into set bits. |
| `d03-count-squares` | Count aligned and rotated squares in a packed forest. |

[Challenge](https://adventofcode.com/2026/day/3) · [Part One](main03.lisp) · [Both parts](main03b.lisp)

## Day 04: A forest of barcodes

At the port, the Elves had damaged barcodes whose repeating colour patterns needed to be determined. Some colours were missing. I was interested in establishing the shortest period compatible with the surviving information, not in guessing what had been printed.

By parameterising the forest's character discriminator, I can obtain the occupancy mask for any individual colour. The trees needn't be involved.

I suppose one could write a separate function for barcodes, although I fail to see what that would accomplish. They're nearly the same, right?

For each separation $d$, shift the mask of known positions of every other colour against a particular colour's mask. An intersection identifies a disagreement at that separation. Collect the conflicting separations into another integer. A candidate period $p$ is admissible precisely when none of its positive multiples is a conflicting separation. Unreadable positions contribute no constraints.

In Part One I applied this procedure to each barcode separately. Part Two combined them into one long barcode, necessitating a change of argument rather than a change of algorithm.

The original forest function had been repurposed without its consent. No mathematical principles were harmed, although several were inconvenienced.

| Function | Purpose and history |
|---|---|
| `d04-minimum-period` | Find the shortest repeating colour pattern consistent with known readings. |
| `d03-row-mask` ↻ | Forests → barcodes. Now marks any selected character; the original tree behaviour remains the default. |

[Challenge](https://adventofcode.com/2026/day/4) · [Part One](main04.lisp) · [Both parts](main04b.lisp)

## Day 05: The microwave

The Elves had a microwave with some rather interesting buttons. They wanted the sum of all distinct numbers it could display after a limited number of presses, and subsequently all attainable displays within a specified bound.

I had some eggnog. It occurred to me that the display values could be encoded as an integer, although it is entirely possible that the eggnog was incidental.

Set bit $n$ if the display can contain $n$. Begin with bit zero and apply the button operations only to the values newly reached. Remove everything already encountered from the next frontier. Since a given display value has exactly the same available transitions whenever it is encountered, there is no particular advantage in pressing buttons that return us to familiar territory.

The more interesting operation was extracting the positions of the set bits. For a positive mask $m$, `logand` of $m$ and $-m$ isolates its lowest set bit. Its integer length minus one is the index. Intersecting $m$ with $m-1$ removes that bit. Repeat until nothing remains.

For example, 150 becomes the list `(1 2 4 7)`, without inspecting the intervening zeroes. The corresponding sum is 14. With a finite display limit, the search can stop as soon as there are no new bits.

The implementation worked immediately, depriving me of a perfectly reasonable excuse to abandon it.

| Function | Purpose |
|---|---|
| `d05-button` | Convert one button label into an arithmetic operation. |
| `d05-buttons` | Read a collection of button operations. |
| `d05-bit-indices` | List the positions of the set bits. |
| `d05-reachable` | Find all distinct reachable displays within the supplied limits. |
| `d05-mask-sum` | Add the indices of the set bits. |

[Challenge](https://adventofcode.com/2026/day/5) · [Part One](main05.lisp) · [Both parts](main05b.lisp)

<!--
 .#.
 ..#
 ###
-->

## Day 06: The airfield without a map

The Elves had a square grid of lights whose wires they could identify, but whose physical arrangement was unknown. They wanted to locate the centre and subsequently determine a position in an oriented coordinate system.

The Elves considered diagonal connections dishonourable. I wondered what their position was on dispensing with the grid altogether.

Every interior light has four neighbours. Retain only those lights with four neighbours among the current survivors. This removes a complete outer layer of the square. Repeating the operation on an odd-sized square eventually leaves its centre.

Since the microwave's bit-index extraction function operates independently of what the bits represent, I can simply apply it to the lighting system. There is no particular mathematical requirement for the presence of a microwave.

For Part Two, the same function enumerates the frontiers of a breadth-first traversal from two adjacent corners. If the side length in edges is $L$, the distances are $d_A=x+y$ and $d_B=L-x+y$. Their difference gives $x$, their sum gives $y$, and the supplied reference positions determine the final rotation and translation. I used exact complex arithmetic for the latter.

I had exercised considerable restraint in retaining information. The same could not be said of the eggnog.

| Function | Purpose and history |
|---|---|
| `d06-read-wires` | Read connections into a network of neighbour masks. |
| `d06-centre` | Peel a square lighting network down to its centre. |
| `d05-bit-indices` ↻ | Microwave → lights. Enumerates survivors, then distance-search frontiers and reached targets. |

[Challenge](https://adventofcode.com/2026/day/6) · [Part One](main06.lisp) · [Both parts](main06b.lisp) · [Earlier Part One](main06-orig.lisp)

## Day 07: An unknown quantity

By the end of the first week, the continued absence of failure had become sufficiently suspicious to warrant outside intervention. Python arrived to undertake independent verification. I felt the project should have at least one responsible adult present.

Python found me at my prompt. I had been there for some time.

The Elves had buried a barrel of quantum uncertainty, and needed a shovel to retrieve it. They provided a considerable collection of relative positions, offsets and midpoints. I represented coordinates as exact complex numbers and expanded only the relations necessary to locate the shovel. A midpoint is simply a weighted sum with weights of one half. Offsets accumulate independently. Most of the instructions were of no relevance to the shovel.

Part Two was rather more entertaining. Some positions had multiple constraints, others had no direct definition, and the barrel's location was the unknown X.

“How can you determine the behaviour of the system without solving for all the unknowns?” Python asked.

I was interested in the behaviour of just one unknown. Suppose H is halfway between A and B, and also halfway between X and B. Then

$$2H=A+B=X+B,\qquad X=A.$$

We needn't establish the location of H or B to conclude that. I used sparse Gaussian elimination, choosing pivots other than X and stopping as soon as an equation isolated X. The system could remain underdetermined in every other respect.

Python checked the result independently. He seemed rather certain about how programming ought to be done. I vaguely remember being that young.

| Function | Purpose |
|---|---|
| `d07-words` | Separate space-delimited instruction words. |
| `d07-complex` | Read a coordinate pair as an exact complex number. |
| `d07-read-locations` | Read relationships between named positions. |
| `d07-affine` | Reduce a selected location to weighted reference points and an offset. |
| `d07-locate` | Calculate that location without resolving unrelated points. |

[Challenge](https://adventofcode.com/2026/day/7) · [Part One](main07.lisp) · [Both parts](main07b.lisp) · [Earlier Part One](main07-orig.lisp) · [Python](verify07.py)

## Day 08: The string that never existed

The Elves had devised an anticryptographic means of generating a password from a seed. They repeatedly appended reversed portions of an ever-growing sequence, then selected a range of characters from somewhere within it.

The instructions were clear. Except when I first read them. Generating the sequence seemed somewhat extraneous to recovering the password. The individual appended blocks grow by one character at a time, so their boundaries are triangular numbers. That provides a convenient means of finding the ancestry of any requested character.

For a one-based index $p$ beyond a seed of length $s$, put $q=p-s$. The relevant appended block has length

$$n=\left\lfloor\frac{1+\mathrm{isqrt}(8q-7)}{2}\right\rfloor.$$

Its reversed character originated at

$$p'=2n+\frac{n(n-1)}2-q.$$

Substitute the earlier position for the current one until it falls within the seed. No intermediate string is required. This seemed to me a perfectly reasonable way to approach Part One.

Part Two moved the requested password a hundred trillion positions further along the sequence.

Apparently, my failure to follow the instructions in Part One was an amazing stroke of luck.

Python had been looking forward to Part Two, having anticipated a rather substantial memory problem. Upon discovering that I had already solved it, he became unusually interested in my Part One implementation.

The anticipated memory requirement was approximately 100 TB. I forgot to allocate any of it.

Python wrote his own version, locating the triangular block by binary search rather than my integer square root. Both methods returned the same characters. He spent rather more time examining the code than I had anticipated.

| Function | Purpose |
|---|---|
| `d08-character` | Trace one character back to its seed without expanding the sequence. |
| `d08-password` | Recover a range of characters by the same method. |
| `d08-read-parameters` | Read the seed, starting position and requested length. |

[Challenge](https://adventofcode.com/2026/day/8) · [Part One](main08.lisp) · [Both parts](main08b.lisp) · [Earlier Part One](main08-orig.lisp) · [Python](verify08.py)

## Day 09: The forest has an electrical problem

At an ice cream parlour with a PCB printer, the Elves presented us with a damaged circuit board. I found the combination of ice cream and electronic fabrication entirely sensible.

The traces were made from six possible shapes, each connecting two of the four directions. I represented the possible locations of each shape as a bitmask. By rotating the forest's spatial encoding through ninety degrees, I could arrange the bits in columns with a stride of 1,000, corresponding directly to the printer's location weights.

“Why are you using a forest to represent the circuit board?” asked Python.

I explained that reciprocal connectivity can be enforced by intersecting each shape mask with the masks of its permissible neighbours. The forest supplies the spatial representation; the microwave supplies the location indices. By adding one to each zero-based index, the microwave's sum function can also calculate the printer's weighted cost for every unambiguous trace. Between the forest and the microwave, I appeared to have most of the necessary electronic engineering experience.

Part One eliminated impossible shapes until the remaining possibilities ceased to change. Part Two required a single continuous loop. A connection that closes a smaller loop before all the traces have been joined must therefore be prohibited.

I was rather pleased with my solution to Part One. Part Two introduced a complication for which my enthusiasm had made no provision. My first implementation repeatedly enumerated positions in very large integers and rebuilt information about connections it had already established. It was taking a reasonable amount of time only by geological standards.

Python pointed out that much of the work was being repeated. I retained established connectivity, inspected newly forced connections only once, and applied the microwave's enumerator to smaller column masks. Printing cost could be updated for newly resolved traces instead of being recalculated in full.

The revised implementation ran quite nicely. I prefer to regard the preceding performance problem as an opportunity for character development. Python, having found no flaw in the mathematics, was now obliged to become part of the problem.

| Function | Purpose and history |
|---|---|
| `d09-read-board` | Record the possible shapes at each circuit position. |
| `d09-neighbours` | Identify allowable connections to adjacent traces. |
| `d09-repair` | Eliminate impossible shapes until no further change occurs. |
| `d09-print-time` | Calculate printing cost for uniquely resolved traces. |
| `d03-row-mask` ↻ | Forests → barcodes → circuit board columns. |
| `d05-bit-indices` ↻ | Microwave → lights → circuit positions. |
| `d05-mask-sum` ↻ | Microwave display totals → location-weighted printing costs. |

[Challenge](https://adventofcode.com/2026/day/9) · [Part One](main09.lisp) · [Both parts](main09b.lisp) · [Earlier Part One](main09-orig.lisp) · [Python](verify09.py)

## Day 10: The labyrinth is an optional feature

The Elves wanted robots to find shelter in a collection of mazes. Each connected maze in my input was a tree with exactly one robot and one shelter. Since a tree has a unique path between two points, the forest encoder can supply the occupancy masks, and successive elimination of nonterminal leaves will leave the required route. Count the surviving vertices and subtract one per robot. Navigation is thus largely a matter of removing the things one might otherwise have to navigate.

Part Two involved broadcasting the same instructions to every robot. “What about the behaviour of a robot that has already reached its shelter?” asked Python. A sheltered robot could wander out again, and the dead ends could affect that behaviour. Demolishing them was no longer legitimate.

While I was arranging the robot positions for the next calculation, Python offered a suggestion.

“You might as well use `d05-bit-indices` again. That always seems to work!”

Excellent. The forest's occupancy mask already identifies the robot start cells, and the microwave can extract their indices without traversing the region. These provide the initial positions of the individual state machines. No further microwave-related facilities were required.

We did a little experimentation at my prompt. Python was accustomed to error messages that offered advice. He was somewhat unprepared for one that invited him to participate in his own recovery.

Python had expected an exception. He hadn't expected responsibilities.

The combined state space was potentially enormous. Python then suggested that we solve the problem for fewer robots, replay the resulting directions on all of them, and add a robot only if it failed to reach its shelter. If the shortest instruction sequence for a subset also works for everybody, it is necessarily shortest for everybody. In one region we needed only five of twelve robots in the explicit search.

I searched backwards with a compact mixed-radix representation. Python searched forwards using tuples. Python had achieved the same result in considerably less time. I made a point of documenting the result rather than the time.

| Function | Purpose and history |
|---|---|
| `d10-read-regions` | Read separate maze grids. |
| `d10-region-mask` | Pack chosen grid positions into one integer. |
| `d10-minimum-moves` | Find the total route length through tree-shaped mazes. |
| `d03-row-mask` ↻ | Forests → barcodes → circuit boards → robot mazes. |
| `d05-bit-indices` ↻ | Microwave → lights → circuit boards → robot starting positions. |

[Challenge](https://adventofcode.com/2026/day/10) · [Part One](main10.lisp) · [Both parts](main10b.lisp) · [Earlier Part One](main10-orig.lisp) · [Python](verify10.py)

## Day 11: A population of integers

A damaged warehouse computer had a program for locating items. Its instructions either translated an accumulator or reflected it, sometimes subject to a comparison. The warehouse manager had provided a mercifully abbreviated account of the circumstances.

The warehouse's instruction language was lexically compatible with the shovel instructions. I therefore retained the existing word separator and replaced what I did with the words.

For Part One, the composition of operations along a particular execution path is an affine map $ax+b$, where $a$ is either 1 or −1. The conditional instructions establish an interval on which the same path remains valid.

Part Two wanted the number of all integer inputs producing a particular result. Reversing the branches individually threatened to produce rather more branches than I cared to entertain. I brought out a jug of glögg. I had made the glögg myself. Python expressed some concern that it hadn't come with a man page.

Python's first glass of glögg appeared to have instilled in him a degree of confidence that I would ordinarily have attributed to insufficient testing.

Python suggested running the software for every possible integer simultaneously. Ordinarily, I would have considered this my sort of nonsense. I was somewhat disturbed to discover that it was now his.

Start with an interval wide enough to contain every possible preimage: the absolute target plus the sum of the absolute offsets bounds the magnitude of any starting value. Instead of carrying individual integers, carry intervals with population densities. Split at comparisons, translate or reflect the active portions, and add the densities wherever intervals overlap. Python's cumulative representation suggested my boundary-event implementation. Hundreds of trillions of individual possibilities were represented by a remarkably modest collection of intervals.

I must confess that I had underestimated Python. But now, on reflection, I needn't have confessed anything of the sort. After his second glass of glögg, he announced that he had several ideas for tomorrow.

| Function | Purpose and history |
|---|---|
| `d11-read-program` | Read conditional arithmetic instructions. |
| `d11-affine-path` | Reduce one execution path to a formula and its valid interval. |
| `d11-density-step` | Move and combine whole populations of integers. |
| `d11-count-preimages` | Count starting values producing a selected result. |
| `d07-words` ↻ | Shovel location instructions → warehouse arithmetic program. |

[Challenge](https://adventofcode.com/2026/day/11) · [Part One](main11.lisp) · [Both parts](main11b.lisp) · [Earlier Part One](main11-orig.lisp) · [Python](verify11.py)

## Day 12: The maze that became arithmetic

We had finally arrived at Santa's workshop. The Elves wanted us to carry the supplies from one side of the building to the other by the shortest route. The workshop, however, had been constructed recursively. Our schematic described 36 types of rooms, each with a 19 by 19 template of smaller rooms and a mundane floor plan. After the eight requested recursive expansions and final deployment, the side length would be $19^{10}$. I had no intention of constructing a workshop of that size.

The forest's occupancy encoder can distinguish accessible floor from walls just as readily as trees from ground. This resolves the local geometry without requiring any further forestry. Bitwise flood-fill within each mundane room gives the exact distances between its connected doorways. Any component with only one useful doorway is irrelevant to a through-route.

I proposed replacing the interiors by weighted doorway connections and joining adjacent rooms with edges of weight one. Compute shortest distances between the relevant outer doorways, then use those distances when composing the next level. The size of the building was no longer of much interest to me.

Python had been enjoying the glögg considerably more than he had on his first encounter with it. He examined my graph and suggested that much of the remaining problem could be disregarded. I had evidently taught him something, although I couldn't recall having done so deliberately.

“Why keep searching the graph? The connections don't change.”

I found his suggestion somewhat ridiculous. Naturally, I had to try it.

Every room type in our schematic had at most one component connecting multiple doors. Its usable boundary doorways were preserved at the central positions through recursive composition, and each template's graph of connected components was a forest. This last fact was particularly agreeable to me. Between any connected pair of outer doors there was only one route through the child components. We could compile that route once, counting inter-room crossings and recording the child doorway pairs to traverse. The hubs represented connectivity, not a weighted-star approximation of the internal distances.

For every connected doorway pair $i$, the next level's distance is just

$$D_i^{(k+1)}=c_i+\sum_j a_{ij}D_j^{(k)},$$

where the integer coefficients count the required child passages and $c_i$ counts crossings. We had 72 distinct finite unordered doorway-pair distances to update simultaneously, nine times. The general weighted-graph calculation and the arithmetic shortcut agree; the shortcut depends on the verified forest and boundary invariants, rather than on an assumption about all recursive mazes.

Once the workshop's recursive topology has been reduced to a set of doorway-distance recurrences, the workshop itself becomes computationally superfluous.

We started with a maze and ended up with arithmetic. Part Two required nothing more of us mathematically. The Elves had their supplies and could finish making Christmas presents.

It transpired that Python and I shared an appreciation for gingerbread snaps. I was relieved to discover that we could agree on something without having to provide mathematical proof.

| Function | Purpose and history |
|---|---|
| `d12-read-rooms` | Read recursive room templates and their floor plans. |
| `d12-door-costs` | Find the local distances between connected doors. |
| `d12-room-recurrences` | Compile unique routes into arithmetic expressions. |
| `d12-workshop-distance` | Compose the expressions to obtain the workshop's crossing distance. |
| `d03-row-mask` ↻ | Forests → barcodes → circuit boards → robot mazes → workshop floor plans. |

[Challenge](https://adventofcode.com/2026/day/12) · [Part One](main12.lisp) · [Completion](main12b.lisp) · [Python](verify12.py)

## The Advent Library

“You know, people could actually use this stuff.”

It hadn't occurred to me that anyone would want to use the functions we'd accumulated without first encountering an Elf.

I gathered the reusable functions into the Advent Library, preserving their original names. The forest and the microwave were now available for purposes entirely unrelated to forestry or cooking.

The Advent Library is my Christmas gift to the reader. I even included a demonstration. It was Christmas, after all.

**[Library source](lib.lisp)** · **[Complete function reference](LIBRARY.md)**

### Inspecting an indicator panel

Suppose a camera is reading a test panel of coloured indicators. Each row is supposed to repeat a pattern every three positions. Some indicators are unreadable, and some readable colours may be inconsistent with the expected repetition. We want to determine the shortest compatible period of each row, check its compatibility with the intended period, and locate the unreadable indicators.

![Indicator panel for the Advent Library demonstration](library-demo.svg)

The barcode solver from Day 04 finds the shortest period compatible with the surviving colours. The robot-maze function from Day 10 packs the unreadable positions into an integer, using the original forest encoder underneath. The microwave from Day 05 extracts the positions. A small additional function checks whether the known colours agree within each of the three repeating positions.

I could have solved this rather more simply, but I happened to have a microwave and a forest at my disposal.

To try the gift, place [lib.lisp](lib.lisp), [library-demo.lisp](library-demo.lisp) and [library-demo.txt](library-demo.txt) together. From that directory:

```sh
clisp library-demo.lisp
```

The demonstration uses its own sample data, with `?` representing an unreadable indicator. No Advent of Code input is required.

```text
Row 1: minimum period 3; period 3 compatible: yes
Row 2: minimum period 3; period 3 compatible: yes
Row 3: minimum period 3; period 3 compatible: yes
Row 4: minimum period 6; period 3 compatible: no
Unreadable indicators: (4,0) (1,1) (7,1) (6,2)
```

Row numbers begin at one; indicator coordinates `(x,y)` begin at zero. The fourth row is incompatible with the expected period. The demonstration identifies that inconsistency but does not attempt to identify or correct individual wrong colours. The minimum compatible period is not necessarily the original pattern.

| Function | Its latest employment |
|---|---|
| `d03-row-mask` | Forests, barcodes, circuit boards, robot mazes, workshops, and now indicator panels. |
| `d04-minimum-period` | Barcodes → repeating indicator patterns. |
| `d05-bit-indices` | Microwave, lights, circuit boards, robot mazes, and now unreadable indicators. |
| `d10-region-mask` | Robot mazes → inspection panel positions. |

Try changing the sample file, using nonempty rows of equal width containing the six supported colour letters (`roygbv`) or `?`. The library itself requires no modification.

## Merry Christmas

Python had one final observation.

> I used to think programming was about figuring out how to do things. After twelve days with Lisp, I'm beginning to wonder how much of programming is about figuring out what not to bother doing.

Python came to investigate the mathematics and stayed for the company. I'm rather glad he did. Naturally, neither wishes to establish a precedent. We are both brilliant, although in rather different ways.

“Merry Christmas, Lisp.”

“Merry Christmas, Python. I trust we can agree never to speak of this again.”

Merry Christmas, from two languages that have considerably more in common than either cares to admit publicly.

---

## Running the code

Use a Common Lisp implementation such as CLISP. Keep `lib.lisp` alongside the daily scripts and save your own puzzle inputs as `main01.txt` through `main12.txt` in the same directory.

For Days 01–11, `main??.lisp` contains the Part One solution, and `main??b.lisp` contains the updated solution that reports both Part One and Part Two. Both versions use the same corresponding `main??.txt` input file. The `-orig.lisp` snapshots preserve earlier Part One implementations where we subsequently revised them. Day 12 has no additional computational Part Two; its completion script reports the first answer and a Christmas greeting.

For example:

```sh
clisp main01.lisp
clisp main01b.lisp
clisp main08.lisp
clisp main08b.lisp
clisp main12b.lisp
```

The standalone library demonstration is described in [The Advent Library](#the-advent-library). It includes its own sample data and does not require any Advent of Code input.

CLISP is where I play. SBCL is where I ship.

Python's contributions are included in the repository. Their examination is left as an exercise for the reader.

---

### A note from the author

Thank you, Eric Wastl, for creating [Advent of Code](https://adventofcode.com/). The imaginative settings, mathematical challenges and delightful hidden jokes made these twelve days genuinely enjoyable and inspired something that I hadn't anticipated when I began. It was a pleasure to explore the problems you created.

This project was developed through a collaboration between the author and ChatGPT. Lisp and Python's conversations are fictional; the mathematical discoveries, code and independent implementations are the substance of the adventure. The answers are serious. The journey is recreational.

The library developed throughout the twelve days; its presentation as a Christmas gift is part of the fictional narrative. The standalone indicator-panel demonstration has been tested by the author.

This year, I resolve to accomplish more by identifying what needn't be done in the first place.
