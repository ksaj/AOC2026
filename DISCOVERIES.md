# The Advent Library — Discoveries

Advent of Code 2026 · Common Lisp / CLISP · Days 01–08

This is the mathematical and creative record of the experiment. CHANGELOG.md records integration, revisions and tests; this document records the ideas worth remembering and presenting at Christmas. Original day prefixes are permanent. The final code may be refactored without erasing the historical approaches.

## 01 — Counting without sorting

**Challenge:** Multiply the three most frequent IDs, then the three least frequent IDs.

**Conventional approach:** Count frequencies in a hash table and sort all distinct IDs by count.

**Discovery:** I chose a three-slot leaderboard. Insert each candidate into the first slot it beats, then carry the displaced candidate onward with `rotatef`. The leaderboard invariant is that its occupied slots contain the best three entries seen so far, in comparator order. A strict comparator leaves equal scores in their encounter order; the puzzle input has no tie straddling either selection boundary.

```lisp
(rotatef d01-entry (aref d01-top d01-i))
```

With a fixed three-slot board, the ranking pass is O(k) rather than O(k log k), where k is the number of distinct IDs. Counting still takes expected O(n) and the frequency table takes O(k) space. Streaming avoids storing all n IDs. The `#'>` / `#'<` comparator changes direction without duplicating the algorithm. Both parts use the same frequency table.

**Library:** `d01-frequencies`, `d01-top-three-product`.

**Recorded answers:** 82169685 / 201179790.

**Christmas exhibit:** Animate one candidate displacing others in the three-slot board. Contrast sorting every entry with retaining only the three that matter.

## 02 — The journey that never needed to happen

**Challenge:** Move forward to the next specified rainbow colour; then reorder instructions greedily to maximize each individual move.

**Conventional approach:** Calculate each forward distance with modulo arithmetic; for Part 2 maintain remaining colour counts and choose each next move greedily.

**Discovery A: telescoping distances.** Assign positions 0 through 5 to `roygbv`. For a transition from p to q, the positive forward distance equals q - p + 6 if q <= p, and q - p otherwise. Summing cancels all intermediate positions. Starting at red (0), the distance is simply 6 times the number of non-increasing transitions plus the final position.

```lisp
count (<= d02-next d02-previous) into d02-wraps
```

Actual input: 1,078 instructions, 661 wraps, final green (3). Hence 6 × 661 + 3 = 3969.

**Discovery B: eliminate the greedy rearrangement.** Equal-colour moves travel 6, so each colour is exhausted before the next colour is chosen. The chosen blocks follow `rvbgyo`, omitting absent colours. Relative to 6 per instruction, the losses at colour changes telescope to the backward distance from the initial red to the final colour. The final colour is the first present in `oygbvr`. Its forward distance from red is the only adjustment required to 6(n-1), for a nonempty program. A red-only program uses a final adjustment of 6; an empty program travels zero.

Actual input: r=227, o=203, y=278, g=219, b=0, v=151. Final orange means 6 × 1077 + 1 = 6463. No rearrangement, frequency table or movement simulation is needed for Part 2. Worst-case search remains O(n), but it can terminate after finding an early orange in an already loaded string.

**Library:** `d02-distance` graduated unchanged. `d02-rearranged-distance` remains daily code and reuses it.

**Recorded answers:** 3969 / 6463.

**Christmas exhibit:** Display the conventional greedy solver next to the shortcut; illustrate the disappearing intermediate terms and the final five-unit loss.

## 03 — A forest inside an integer

**Challenge:** Count axis-aligned squares whose four corners contain trees, then count squares at any rotation.

**Conventional approach:** Enumerate four-corner placements, or enumerate tree pairs as candidate edges, rotate the edge by 90 degrees, and look up the other corners. In the latter method, divide detections by four because each square has four edges.

**Discovery A: row bitboards.** I represent a row as a nonnegative integer whose bit x indicates a tree in column x. For rows separated by d, their intersection C marks shared tree columns. `logcount(logand(C, ash(C,-d)))` counts every pair of common trees separated horizontally by d, hence every square between these two rows.

**Discovery B: whole-forest bitboard.** I pack all rows into one bignum with stride S = twice the occupied column width, leaving zero padding between rows. A square has perpendicular equal-length side vectors (a,b) and (-b,a). Their bit offsets are u = a+bS and v = aS-b. The two successive intersections locate all four corners:

```lisp
(logand d03-forest (ash d03-forest (- d03-u)))
;; Then intersect the resulting pair mask with its shifted copy.
(logcount (logand d03-pair (ash d03-pair (- d03-v))))
```

The canonical orientation a>0, b>=0 counts each square once. Its bounding box spans a+b in both dimensions, so restrict a+b to less than the smaller occupied width and height. Padding prevents false matches from row wrap. b=0 distinguishes aligned squares. Common Lisp's arbitrary-precision integers make the same bitwise operations usable across an entire 141-column forest. `values` returns the aligned and total counts together while preserving the original primary result.

For a 141 × 141 grid, the bitboard loop considers 9,870 canonical side vectors, each operating across the grid. This is not a measured speedup: bignum operations themselves cost time proportional to operand size.

**Library:** `d03-row-mask`, `d03-count-squares`.

**Recorded answers:** 392 / 1976 (1584 rotated only).

**Christmas exhibit:** Transition from one integer per row to one integer for the forest. Show perpendicular shifts and population counts.

## 04 — The forest algorithm becomes a barcode algorithm

**Challenge:** Find the shortest repeating instruction sequence consistent with known barcode colours and wildcard `?` positions. Part 2 removes the document's newlines and treats all lines as one barcode.

**Conventional approach:** Try periods p in increasing order; assign every known colour to its index modulo p and reject if two different colours occupy the same residue class. A full-length period always works for a nonempty barcode. No requirement that p divide the overall length: the final repetition may be truncated.

**Discovery A: conflicting separations.** For known unequal colours at positions i and j, a period p is impossible exactly when p divides the separation |i-j|. Conversely, if no such conflicting pair occupies the same residue class, each residue can be assigned a consistent colour (arbitrary when unknown). Therefore detecting conflicts and ruling out their divisors is both necessary and sufficient.

For `o??v???y`, the conflicting separations are 3, 4, 7. Their divisors eliminate 1, 2, 3, 4, 7, so the answer is 5.

**Discovery B: bitwise conflict detection.** Build six masks C (one for each known colour) and K, their union. K XOR C marks all known positions of other colours. For a positive gap d, a nonzero intersection of C with (K XOR C) shifted right by d proves a conflict. Store the conflicting gap lengths as bits in another integer. The first p having no set bit at p, 2p, 3p, ... is the answer.

```lisp
(logtest d04-mask
         (ash (logxor d04-known d04-mask) (- d04-gap)))
```

Unknown positions are excluded from K. Unlike an ordinary exact-string period search, wildcard matches are not transitive; the explicit residue-class conflict criterion avoids that trap. The algorithm never constructs a repaired barcode. Its gap scan may do quadratic bit work on long dense strings; no universal speedup is claimed.

**Discovery C: first cross-day reuse.** I generalized `d03-row-mask` with optional `d04-character`, defaulting to `#\#`. The name and original one-argument behaviour remain unchanged. The new argument records its own creation day. Forest geometry detects matching positions; barcode mathematics detects incompatible positions. Both rely on the same representation and shift/intersection idea.

**Discovery D: Part 2 needs no new solver.** The exact same `d04-minimum-period` operates on a whole document once the lines are joined. Read once, sum periods of individual lines for Part 1, then concatenate using the Lisp FORMAT iteration directive for Part 2:

```lisp
(format nil "~{~a~}" d04-lines)
```

**Library:** `d04-minimum-period` graduates unchanged; `d03-row-mask` reused across days.

**Recorded answers:** Part 1 = 7924; Part 2 = 1872. The input contains 4,038 barcodes joining to 20,000 characters (6,573 known colour positions). Python residue-class reference and packed conflict-mask implementations agree on every individual period and the combined minimum period. Native CLISP checks for Days 01–05 passed.

**Christmas exhibit:** Animate the elimination of invalid periods and show the dependency arrow from Day 03 to Day 04. Contrast the two domains and their shared bitmask abstraction.

## Library genealogy through Day 04

| Function | Origin | Used by |
|---|---|---|
| `d01-frequencies` | 01 | 01, both parts |
| `d01-top-three-product` | 01 | 01, both parts |
| `d02-distance` | 02 | 02, both parts (Part 2 indirectly) |
| `d03-row-mask` | 03 | 03, 04 (through d04-minimum-period) |
| `d03-count-squares` | 03 | 03, both parts |
| `d04-minimum-period` | 04 | 04, both parts |

Six library functions; first cross-day reuse established. Preserve the original function names; document all later generalizations and check direct and indirect callers.

## Presentation and verification rules

- Keep the original approach or a clearly labeled reference version alongside the final elegant implementation in the historical record.
- Explain the invariant or identity that makes each hack correct; distinguish operation counts from measured performance.
- Include a day selector, The Advent Library view, dependency history, and a subtle festive source-code aesthetic in the final presentation. Save the tree-shaped surprise for the finale.
- Record actual test evidence separately from inspection and expected outputs; never claim native CLISP execution unless it happened.

## 05 — The microwave becomes an integer

**Challenge:** Sum distinct reachable display values after up to three button presses, then all reachable values with a four-digit limit.

**Conventional reference:** Enumerate every button sequence of length 0–3 for Part 1 and deduplicate the results. For Part 2, maintain a set and a queue of unexplored states until exhausted.

**Discovery A: discard history.** Button effects depend only on the current display value. If two paths arrive at the same state, their possible futures are identical; the shorter path has at least as many remaining presses. Breadth-first layers therefore need only newly discovered states. For Part 2, a rejected overflow is a self-loop, which cannot discover a new state.

**Discovery B: make the reachable set a bignum.** I represent the set as a single integer. Bit n represents value n, so the starting state {0} is encoded as 1, not 0. Let S be the seen mask, F the current frontier, and T the union of destination bits for valid transitions from F. Next frontier = T AND NOT S; seen = S OR next frontier. Once the frontier vanishes, the reachable set is closed under every permitted button. Every discovered vertex is reachable, and induction on path length shows no reachable vertex can be missing at closure. Since Part 2 has at most 10,000 states, termination is guaranteed.

**Discovery C: visit only occupied bits.** For a positive mask x, x AND (-x) isolates its least significant set bit; x AND (x-1) clears that bit. The bit index is INTEGER-LENGTH of the isolated power of two minus one. This enumerates the set without checking every candidate bit. It is an established bit trick, not a claim of invention. Bignum operations have nonconstant cost; I have not benchmarked against hash tables or bit vectors.

**Discovery D: buttons as functions.** I parse each label once into a lexical closure. Octal is particularly amusing: format the number in base eight, then deliberately parse those digits as decimal. Digit substitutions currently support the single-digit replacements in the supplied input and sample.

**Library:** Five new functions: d05-button, d05-buttons, d05-bit-indices, d05-reachable, d05-mask-sum. Both daily wrappers share the solver. Eleven library functions in total. No direct cross-day function reuse today; the conceptual reuse is the integer representation itself.

**Answers:** 21665 / 40020712. Part 1 has 81 distinct values; Part 2 has 8545, leaving 1455 unreachable. New states by depth 0–13: 1, 3, 13, 64, 314, 917, 1900, 2440, 1808, 784, 234, 55, 10, 2. Python reference and equivalent packed algorithms agree on complete sets for sample and actual input. Native CLISP checks passed.

**Christmas exhibit:** Forest, barcode, microwave: three very different stories, one general way to think about an integer. Show a frontier growing, then shrinking to zero. Contrast the bit-index sum with LOGCOUNT: the required result is the sum of the represented values, not the number of set bits or the numerical value of the mask. The next discovery may suggest more reuse; don't force it in advance.


## 06 — Peel the airfield like an onion

**Part 1:** Find the middle of a square grid from unordered undirected edges, without reconstructing its layout.

**Invariant:** In an induced square grid of odd width greater than one, all and only the interior vertices have four neighbours. Removing the boundary simultaneously leaves a square of width two less with the same centre. After (n-1)/2 rounds, one vertex remains. Do not mutate the survivor set while computing its next generation.

**Representation:** One integer per adjacency set, and one integer for all surviving lights. Bit positions are the actual light IDs, including the nonconsecutive ID 2026. The survival test is exactly LOGCOUNT(LOGAND(neighbours, survivors)) = 4. No coordinates, orientation or graph embedding required.

**Direct reuse:** `d05-bit-indices`, originally built for the microwave, enumerates the live lights and extracts the answer. Unlike the conceptual reuse on Day 05, this is actual cross-day function reuse. No existing function changes. New Day 06 functions stay local until Part 2 reveals what should graduate.

**Independent reference:** Find the four degree-two corners, run a breadth-first search from each, and find the unique vertex with equal distances to all corners. In grid coordinates, equality of distances to corners on opposite ends of either axis forces the midpoint of that axis. The actual 41 x 41 grid has centre 1555, at distance 40 from all four corners; twenty peeling rounds reach it. Example and 120 randomly relabelled test grids also pass both Python implementations. Native CLISP checks for Days 01–05 passed; Day 06 remains unconfirmed.

**Christmas exhibit:** First a forest, then a barcode, then a microwave, now an airfield. The set-bit iterator crosses domains just as the row mask did on Day 04. Let the reader see the outer layers vanish; this is a new instance of questioning the task rather than merely optimizing it. Peeling is not asserted faster than BFS; the bignum costs and repeated passes matter.


### Part 2 — Two distances become a coordinate

The Elves finally ask for coordinates, but not the entire embedding. A square grid has Manhattan graph distances. Set adjacent corners A=(0,0) and B=(L,0), where L=n-1. For any vertex (x,y), u=x+y and v=L-x+y. Thus x=(u-v+L)/2 and y=(u+v-L)/2. The first wave also identifies an adjacent corner because its distance from A is L (the opposite corner is 2L). Only corner and anchor/target distances are recorded, although a wave may traverse most of the graph. No claim of asymptotic speedup.

**A microwave returns to the airfield.** Day 05 used a bitmask of seen states and one of newly discovered states. Day 06 uses the same recurrence: OR the adjacency masks of the current frontier, subtract seen bits with LOGANDC2, add the new frontier to seen. The first frontier containing an ID is its shortest-path layer. Day 05's `d05-bit-indices` is reused unchanged. This is direct function reuse and conceptual reuse of the search algorithm, not a claim that `d05-reachable` itself is called by Day 06. A potential general traversal abstraction may be worth extracting if subsequent problems call for it; no premature abstraction today.

**Complex numbers as geometry:** treat (x,y) as z=x+iy. Every permitted square-grid orientation is z -> s*f(z)+t, with s in {1,-1,i,-i} and f either identity or conjugation. Two anchors determine s=(Z2-Z1)/f(z2-z1) and t=Z1-s*f(z1); check s and the third anchor. The algorithm asserts a unique solution, as the puzzle promises. Common Lisp uses exact rational complex arithmetic here. The actual relative coordinates of IDs 1, 2, 3, 2026 are (4,13), (33,31), (9,4), (24,30); the transform is z -> i*z+60+26i, yielding (30,50). The sample returns (12,22). I initially included an erroneous conjugation in the description; the correct transform is the rotation stated above.

**Verification:** independent full embedding and packed-distance Python equivalent agree on sample, actual, and 110 random odd grids with random orientations. Prior ten numerical baselines also reproduced using Python. Native Lisp tests pending for Day 06. Original Part 1 snapshot preserved, shared parser and centre functions moved unchanged to the library; 13 functions total. New Part 2 distance/orientation functions remain local.

**Christmas exhibit:** juxtapose the shrinking onion and expanding wavefronts. The same integer-set idea can represent a frontier of cook times, a set of live lights, or a distance wave. Then introduce the second coordinate trick, complex arithmetic, only when the story needs orientation. The grid has not been physically untangled, even in Part 2.

## 07 — The Elf has a Lisp program in his hat

**Part 1:** Find SHOVEL from absolute positions, offsets and exact midpoints, ignoring irrelevant instructions. Actual input has multiple rules for some names, but none in the target's dependency tree. Keep all rules rather than silently overwriting them. Unrelated cycles, duplicate rules or missing definitions need not be solved. Relevant multiple rules or cycles are explicitly rejected by the Part 1 implementation.

**The trick: stop calculating intermediate coordinates.** A location is a complex affine expression in fixed anchors. Start at SHOVEL with coefficient 1. An offset adds its weighted value to the global displacement and passes the same weight to its reference. A midpoint passes half the weight to each parent. An absolute location accumulates the incoming weight in a coefficient table. Inductively, each replacement preserves the value of the weighted expression; the weights of the fixed anchors sum to 1. This yields a single weighted sum and displacement. The rational halves are exact, no floats. The example reduces to `(2F + E + A - 165 - 41i)/4`, giving 10185,13797. Actual input reduces 775 rules to 139 relevant rules, 39 weighted absolute anchors and a displacement of -7199/128 + (12549/128)i. Answer 12663,19080. Common denominator 1024. All three independent Python calculations agree; native Lisp pending.

**Christmas narrative:** Day 06 refused to untangle the grid. Day 07 refuses to calculate the locations along the route. The complex numbers that oriented an airfield now do arithmetic on a dependency tree. Yesterday they simplified geometry; today they simplify symbolic algebra. This is conceptual reuse, not a new cross-day function call. The parser holds the whole manual, but the algorithm only follows SHOVEL's dependencies. Do not imply that the method invents affine algebra or that symbolic flattening is always faster than memoized evaluation. Save the duplicated instructions complication for Part 2 if it matters.

### Part 2 — The instruction manual is not a program after all

The word X is a genuine algebraic unknown: it never appears as the subject of an instruction. Many other names also lack definitions, and several names have multiple definitions. Part 1's single-definition assumption was deliberately limited to the shovel's dependency cone; it is not valid for the entire manual.

The pivotal observation is two rules describing HFMTW: halfway between RDJ and CM, and halfway between X and CM. Subtract the resulting equations to obtain X=RDJ, irrespective of HFMTW or CM. This is a concrete example of information residing in the relationship between statements, rather than in any single statement.

Encode each absolute position as A=c, each relative position as A-B=c, and each midpoint as 2A-B-C=0. Every variable is a complex location, every coefficient rational, and every right-hand side an exact complex number. The same row operation simultaneously solves both coordinate dimensions. No matrices of floating-point approximations and no arbitrary assignments to free variables.

**Target-preserving sparse elimination:** choose a short nonzero row; if it contains only the target, divide its right-hand side by the coefficient and stop. Otherwise choose a different variable v with nonzero pivot coefficient. Subtract an appropriate multiple of the pivot row from each other row containing v, and discard the pivot equation. The remaining equations are exactly the projection of the original solution set onto the remaining variables: any solution of the remaining rows extends to the discarded v by the pivot equation. By induction an isolated X has the same value in all original solutions. No back-substitution is needed. This is standard Gaussian elimination applied to a single requested variable, not a claim of invention. Prefer the smallest row to limit fill-in, but do not promise it is optimal. On the actual input the deterministic Python equivalent uses 766 pivots, all with at most two nonzero coefficients. The solver may stop before checking all residual constraints; the independent full RREF verifies consistency for this input.

Actual result X=17132+18989i. Full independent exact rational RREF: 775 independent equations, 865 variables, 90 free parameters, consistent; the target row contains only X. This distinction matters: the whole system is underdetermined, but the requested location is uniquely determined. Tests: exact Python sparse elimination and SymPy RREF agree on actual and 100 generated cancellation examples; coupled midpoints and repeated/self-referential terms also tested. Native CLISP still pending.

**Christmas narrative:** Canadian Gaussian Elimination: I needed to locate a barrel, not everyone else. I politely eliminated the other unknowns and went about my business. Sorry for the algebra. The Elf's hat has evolved from an apparent Lisp program into a little algebra textbook. First, refuse to calculate the intermediate locations needed for the shovel; then refuse to assign locations to all the unknowns needed to describe the barrel. Day 06 used complex numbers to orient a grid, Day 07 uses them to collapse a dependency expression and solve two systems with one set of row operations. This is conceptual reuse. The five Day 07 functions shared between the two wrappers graduate to the library; the new elimination functions remain local. Preserve the distinction between solving one question and solving everything described by the input.

## 08 — The string that never existed

**Challenge:** Extract a password from a seed extended by reversed substrings at successive steps.

**Conventional approach:** Materialize successive strings until the requested interval exists, then take the substring.

**Discovery:** I chose to trace the ancestry of a character instead. After step n the length is s+T(n), where T(n)=n(n+1)/2. For q=p-s>0 the unique generating step satisfies T(n-1)<q<=T(n). Inverting the triangular boundary with exact integer arithmetic gives n=floor((1+isqrt(8q-7))/2). The appended block is a reversal of positions n through 2n-1, so its q-T(n-1)-th character comes from position 2n+T(n-1)-q. This is strictly earlier for valid seeds (length at least two), so iteration terminates at an original seed character. No expanded string is necessary.

The sample's position 60 traces to 10, then 4, hence `d`. The actual position 1290 traces to 95, 17, 5, hence `h`. The requested 16-character password is `hbcqvrhdnhbnvrhb`. A conventional expansion would reach 1,334 characters after 51 steps. The backward method stores the seed and output rather than the expanded string; the position falls to O(sqrt(p)) on each sufficiently large step. No measured speed advantage is claimed.

**Library:** I kept the two new functions in `main08.lisp` until a second use emerges. Eighteen library functions remain unchanged.

**Christmas narrative:** I eventually returned to the instructions, largely out of curiosity. Apparently the string was supposed to exist.

**Verification:** Python literal expansion and backward indexing agree on the example, actual input and 171,861 characters across 100 random seeds. Native CLISP execution remains unconfirmed.


### Part 2 — The hundred-trillion-character absence

The starting position increases by 100,000,000,000,000. I changed the argument, not the algorithm. The sample at 100000000000060 yields `edebcaac`. The actual password at 100000000001290 is `cqvvnbhdncqhrvnb`. Its first character traces through positions 100000000001290, 26533170, 13378, 324, 34, 9, 1, giving `c`. The hypothetical completed string contains 100000012392324 characters after 14142136 steps, roughly 100 TB even at one byte per character. No such allocation is necessary. Each inverse step reduces a large position to O(sqrt(p)); hence the number of iterations grows as O(log log p) for fixed seed length, excluding arbitrary-precision arithmetic costs. The password calculation repeats this independently for each requested character.

**Independent verification:** I used binary search on triangular block endpoints and mapped contiguous intervals back to source intervals, reversing each returned fragment. This reference does not use the closed-form inverse or the character-by-character loop. Both agree on the actual answers, sample passwords, 100 random literal expansions and 1,000 large random intervals. Native CLISP testing remains unconfirmed. Python is the responsible adult, albeit increasingly concerned about the absence of the string it was asked to verify.

**Library:** the two backward-index functions graduate and a shared input parser is added; 21 functions total. No earlier definitions change. The standalone Part 1 is retained with a conservative LOOP syntax correction. No claim of measured runtime advantage.

**Christmas narrative:** Part 1 appeared to invite a small and straightforward allocation. Part 2 made that allocation rather less straightforward. Fortunately I had neglected to create it in the first place. A hundred trillion additional characters required precisely one additional argument adjustment.
