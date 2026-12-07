# The Advent Library

## Day 01, Part 2

- Graduated `d01-top-three-product` from `main01.lisp` into `lib.lisp`, retaining its original name. It now accepts a frequency table instead of a stream, and an optional comparison function (default `>`).
- Extracted `d01-frequencies` into `lib.lisp` so both puzzle parts share one frequency table.
- Updated the only existing caller in `main01.lisp`; both parts now use the shared leaderboard.
- Regression: Part 1 = 82169685; Part 2 = 201179790. Both sample and actual results checked independently and via a Python equivalent of the leaderboard. Native CLISP execution of the refactored files remains pending.

## Day 02, Part 2

- Graduated `d02-distance` into `lib.lisp` without changing its name, body or signature. Both parts now use it.
- Introduced `d02-rearranged-distance` in `main02.lisp`. The greedy route is distance-equivalent to N-1 red instructions followed by its final colour; no sorting or frequency table is needed.
- Existing Day 01 functions and callers unchanged. Rechecked actual input frequencies and Day 01 numerical answers.
- Regression: Day 01 = 82169685 / 201179790; Day 02 = 3969 / 6463. All four Part 2 examples and 55,987 exhaustive programs of length 0 through 6 checked with Python against literal greedy simulation. Native CLISP execution of new files remains pending.

## Day 03, Part 1

- Added `main03.lisp` and `main03.txt`. Input: 141 x 141 grid, 1,545 trees. Removed Markdown fences only.
- Introduced `d03-row-mask` and `d03-count-squares` in `main03.lisp`; neither graduated yet. No existing library code or callers changed.
- Mathematical hack: encode each row as a nonnegative bignum bitmask; for each pair of rows separated by d, intersect their masks, intersect the result with itself shifted right by d, and popcount. This counts each axis-aligned square once without individual corner searches.
- Reference: enumerate every top-left position and positive side length; check all four corners. Both methods agree for all 10 examples, all 65,536 possible 4 x 4 forests, and actual input (392). These checks were executed using Python equivalents, not native Lisp.
- Regression: recalculated Day 01 = 82169685 / 201179790 and Day 02 = 3969 / 6463 from existing input files; all four match. Day 01 and Day 02 Part 1 previously confirmed by local CLISP and website acceptance; Part 2 website acceptance not explicitly recorded.
- Native CLISP not installed in this environment. Local execution and website acceptance of Day 03 Part 1 remain pending.
- Christmas presentation: show row intersection, shift and population count; compare against conventional four-corner search.

## Day 03, Part 2

- Results: Part 1 = 392 axis-aligned squares; Part 2 = 1976 total squares, including 1584 non-axis-aligned squares. Part 2 site acceptance and updated local CLISP output are not yet confirmed.
- Graduated `d03-row-mask` unchanged from `main03.lisp` into `lib.lisp`. Graduated and generalized `d03-count-squares`, retaining the original name, argument list and primary return value. The secondary return value is now the total including rotations. Updated `main03.lisp`, the sole caller, to bind both values and print both answers. No Day 01 or Day 02 function or source changed.
- Mathematical hack: pack the entire grid into one nonnegative bignum, with stride twice the occupied column width. For each integer side vector (a,b), a > 0, b >= 0, a+b <= min(width,height)-1, encode the perpendicular pair as u=a+b*stride and v=a*stride-b. Form pair=forest & (forest >> u), then popcount(pair & (pair >> v)). Padding prevents row-boundary aliasing. Each square has exactly one canonical top vertex (top-left for axis-aligned squares); b=0 identifies axis-aligned squares. Both answers are accumulated in one traversal. Empty borders can be ignored when computing the occupied column width.
- Reference: enumerate unordered pairs of trees as potential edges, rotate their displacement in both directions by 90 degrees, check the two other corners, and divide by four (one detection per edge). This independent Python reference and the packed-board equivalent agree on the actual input, all 8 Part 2 examples, all 65,536 possible 4x4 grids, and 500 seeded random rectangular grids.
- Regression performed in Python on existing input files: Day 01 = 82169685 / 201179790; Day 02 = 3969 / 6463; Day 03 = 392 / 1976. Existing Day 01 and Day 02 source files and pre-existing library definitions unchanged. Native CLISP executable not found here; full native execution remains pending on the user's machine. No claim of native execution or timing benchmark.
- Christmas presentation: retain Part 1 row-mask algorithm as an earlier implementation and compare it with the whole-forest bitboard. Show how a single two-stage shift-and-intersect generalization replaces individual edge searches and returns both answers.
- Integration troubleshooting: user reported `undefined function D03-ROW-MASK`. Inspected distributed `lib.lisp` and `main03.lisp`; both Day 03 definitions are present in the library, and the daily script loads the sibling library before calling them. Likely local stale library; advised replacing it. Recalculated all six expected answers from the distributed inputs using Python. Local CLISP verification remains pending.

## Day 04, Part 1

- Day 03 integration: user confirmed the updated library worked in local CLISP after replacing the stale copy.
- First cross-day reuse: generalized `d03-row-mask` with optional `d04-character` (default `#\\#`); existing name and default semantics preserved. Checked the original Day 03 caller and every forest row. `main03.lisp` needs no edits. Day 04 calls the same function once for each colour.
- Added `d04-minimum-period` to `main04.lisp`; remains a graduation candidate. Build a bitmask of distances separating unequal known colours using shift/intersection (`logtest`, `ash`) and `logxor` to exclude the current colour. A candidate period is legal exactly when no positive multiple of it is a conflicting distance. Unknown cells are absent from every colour mask. Return the first legal period. No repaired barcode or printer program needs to be constructed.
- Reference: try periods in increasing order and assign known colours to residue classes modulo the candidate period; reject if a residue class contains two different colours.
- Executed Python-equivalent tests: all six sample barcodes (3, 2, 5, 4, 1, 1; total 16), all 137,256 nonempty strings of length 1 through 6 over the six colours and wildcard, plus 5,000 seeded random strings of length 1 through 100, all agreed with the reference. All 141 Day 03 row masks unchanged under the default character.
- Recalculated prior inputs: Day 01 = 82169685 / 201179790; Day 02 = 3969 / 6463; Day 03 = 392 / 1976. No other library definitions or prior daily source files changed. Native CLISP is not installed here; native regression execution is not claimed.
- Day 04 actual input was pasted inline in chat, not present as a mounted file; no actual-input numerical result claimed. Save the complete list as `main04.txt` and run `clisp main04.lisp` to calculate it. Website acceptance pending.
- Christmas presentation: cross-day generalization of a forest bitmask to barcode colour masks; matching geometry becomes detecting incompatible periods in strings.

## Day 04, Part 2

- Graduated `d04-minimum-period` from `main04.lisp` to `lib.lisp` unchanged, preserving its signature, name and body. All previous library definitions remain unchanged; all earlier daily files remain unchanged.
- Refactored the only daily caller, `main04.lisp`: read the original input into a list of nonempty lines once. Part 1 sums each line's minimum period via `reduce` with `:key`; Part 2 uses `(format nil "~{~a~}" d04-lines)` to remove line boundaries and calls the exact same function on the entire barcode. No repaired string or printer instructions are constructed.
- Cross-day reuse continues: `d04-minimum-period` calls Day 03's generalized `d03-row-mask` for each colour. Library now has six functions.
- Actual tests executed using Python equivalents against the independent residue-class reference: six Part 1 examples (sum 16), Part 2 example joined to 70 characters (minimum period 16; sum of individual-line periods 31), all 19,607 nonempty barcodes of lengths 1 through 5 over seven symbols, 1,000 seeded random barcodes of length 1 through 150, and a seeded synthetic 20,000-character barcode (minimum period 20,000 in both implementations). The synthetic case is not the actual puzzle input.
- Recomputed earlier numerical regression results from mounted inputs: Day 01 = 82169685 / 201179790; Day 02 = 3969 / 6463; Day 03 = 392 / 1976. Native CLISP unavailable here, so no native execution claimed.
- Actual Day 04 input is present only as a prior inline chat paste, not a mounted `main04.txt`; actual numerical answers cannot be verified programmatically here. User should keep the complete original input unchanged and run `clisp main04.lisp`. Part 2 prompt implies progress past Part 1; no numerical local output or explicit acceptance recorded yet.
- Christmas presentation: the same conflict-bitmask algorithm handles individual short barcodes and a single giant one; highlight zero algorithm changes, cross-day reuse and the FORMAT concatenation idiom.

## Day 04 — Completion and discoveries record

- User reports Day 04 succeeded. Exact numerical answers and actual input file are not available here; leave the numerical baseline open until supplied.
- Added `DISCOVERIES.md`, a cumulative companion recording mathematical invariants, conventional alternatives, clever implementations, cross-day provenance, complexity limitations and Christmas presentation ideas for Days 01–04.
- This documentation pass recalculated all six Day 01–03 answers from the mounted inputs using Python: 82169685 / 201179790; 3969 / 6463; 392 / 1976. No Lisp source changes or native execution in this pass; neither CLISP nor SBCL was found.

## Day 05, Parts 1 and 2

- Added `main05.lisp` (Part 1), `main05b.lisp` (both parts), and local `main05.txt`. Both puzzle parts were supplied before the Lisp files were produced; the Part 1 wrapper is not a claimed earlier historical implementation.
- Results: Part 1 = 21665 (81 values); Part 2 = 40020712 (8545 values, 1455 unreachable). Site acceptance and native CLISP output are not yet confirmed.
- New library functions: `d05-button`, `d05-buttons`, `d05-bit-indices`, `d05-reachable`, `d05-mask-sum`. The two daily wrappers share these definitions. All six existing definitions are byte-for-byte unchanged. No earlier daily source was modified.
- Parse each button into a closure once. Store a set of display values as an integer whose bit n represents display value n. Generate one breadth-first frontier at a time, remove previously seen states with LOGANDC2, accumulate with LOGIOR. Iterate over set bits using x AND -x and x AND (x-1). Part 1 stops after three waves without imposing a screen limit; Part 2 rejects results over 9999 and stops at the empty frontier. Ignoring an overflowing button is equivalent to its specified self-loop for reachability.
- This is conceptual reuse of the bignum representation from Days 03–04, not a direct reuse of their functions. The digit-replacement parser currently supports single-digit replacements, as in the sample and actual input; do not claim support for unspecified multi-digit substitution semantics.
- Verification: Python exhaustive enumeration of button sequences for Part 1, independent set/queue traversal for Part 2, and Python equivalents of the Lisp closures and bitset frontier agreed on the entire reachable sets for both the sample and actual input. Sample = 4268 / 35332647; actual = 21665 / 40020712. Actual Part 2 last new states appear at depth 13. No performance benchmark.
- Earlier numerical regressions recomputed from mounted inputs: Day 01 = 82169685 / 201179790; Day 02 = 3969 / 6463; Day 03 = 392 / 1976. Day 04 input still unavailable, and exact answers still unrecorded. CLISP and SBCL executables not available; native execution remains pending. Static parentheses balance checked; this is not a Lisp compile or run.
- Christmas narrative: first the forest, then the barcode, now the microwave. The common abstraction has evolved from spatial occupancy to colour/gap masks to a set of graph vertices. Preserve the distinction between conceptual and source-code reuse.

## Day 05 — Day 04 numerical baseline recovered

- User supplied the actual `main04.txt`: 4,038 nonempty barcodes, 20,000 joined characters, 6,573 known colour positions.
- Independently executed a Python residue-class compatibility reference and a Python equivalent of `d04-minimum-period` (including the `d03-row-mask` representation). Both agree on every individual barcode and on the joined barcode. Part 1 = 7924; Part 2 = 1872.
- Individual minimum-period counts for periods 1–8: 2293, 619, 565, 277, 175, 61, 35, 13.
- This supersedes earlier notes that the actual Day 04 input and numerical baseline were unavailable. User previously reported both parts successful; exact native CLISP output and site acceptance of these numerical values have not been separately documented. Neither CLISP nor SBCL is installed here.
- No Lisp source changes in this verification pass. Other days were not rerun in this pass.

## Day 06, Part 1

- User confirmed all Days 01–05 native CLISP checks on their own machine. This supersedes the earlier pending local verification notes; separate website acceptance records are not inferred.
- Added `main06.lisp` and local `main06.txt` (Markdown fence removed). Actual graph: 1,681 lights, 3,280 undirected wires, 41 x 41 grid; IDs 1 through 1680 plus 2026. The IDs need not be consecutive.
- Answer: 1555. Twenty simultaneous boundary removals leave one light. Independent breadth-first distances from all four original corners are 40 at the unique centre.
- New daily functions: `d06-read-wires` and `d06-centre`; remain in the daily file pending Part 2. No library definition or earlier daily file changed. Direct cross-day reuse: `d06-centre` calls `d05-bit-indices` to enumerate survivors and recover the final ID. Library remains at eleven functions.
- Python tests actually executed: supplied example (6), actual input (1555), 120 seeded randomly relabelled square grids (ten each, odd widths 1 through 23), comparing bitmask peeling with independent corner-distance BFS and known centres. All passed. Lisp source parentheses checked statically; neither CLISP nor SBCL is available here. No full earlier-day regression rerun in this pass because library is unchanged.
- Christmas narrative: a microwave's reachable-state enumerator now helps peel an airfield like an onion. Simultaneous removal is essential. Part 1 requires no coordinate reconstruction. No claim of performance superiority.


## Day 06, Part 2

- Expected answers: Part 1 = 1555; Part 2 = 30,50. Example Part 2 = 12,22 for light 7. Native CLISP and site acceptance for Day 06 remain pending.
- Graduate `d06-read-wires` and `d06-centre` into `lib.lisp` unchanged, for shared use by both daily wrappers. All eleven Day 01–05 library definitions are preserved byte-for-byte. Library now contains thirteen functions. `main06.lisp` remains a Part 1-only entry point, with its exact original source retained as `main06-orig.lisp`. New `main06b.lisp` prints both answers; its new `d06-distances` and `d06-locate` remain local until genuine later reuse emerges. Both Part 1 and Part 2 use the same input file. No earlier daily source or README changes.
- `d06-distances` adapts the microwave's seen/frontier bitmask method to a graph of wires. It directly reuses `d05-bit-indices`, as does `d06-centre`. Instead of returning all reachable states, it records only distances to requested IDs and stops once they have been found. Choose corner A as the lowest-ID corner (51), and corner B as the lowest-ID corner at distance n-1 (1280). Side length in wire units is 40. Distances from A/B to IDs 1, 2, 3, 2026 respectively: (17,49), (64,38), (13,35), (54,46). The relative coordinates are (4,13), (33,31), (9,4), (24,30).
- Orientation: use exact Common Lisp complex arithmetic. Test the identity and conjugation as the two reflection choices; derive the rotation factor from anchors 1 and 2, require it to be one of 1, -1, i, -i, and check anchor 3. Actual transform is z -> i*z + 60 + 26i, or (x,y) -> (60-y,26+x). The earlier conversational graphic/first formula mistakenly showed conjugation and an incorrect coordinate; the corrected formula and code are consistent with all anchors. No full coordinate embedding in the solver.
- Executed Python packed-frontier equivalent and independent full grid reconstruction (boundary walks and shared-neighbour square completion, followed by all eight signed axis permutations) on the supplied example, actual input, and 110 seeded randomly relabelled odd grids (width 3 through 23), with randomized rotations, reflections, translations and noncollinear anchors. Both algorithms agree with the known positions; peeling also confirms the centres. Python equivalents reproduced all ten numerical answers for Days 01–05 from mounted inputs. This is numerical regression evidence, not execution of the Lisp scripts. Checked Lisp parentheses and unchanged prefix of the library; neither CLISP nor SBCL is installed here. User's earlier local CLISP confirmation covers Days 01–05 before this update, not the new code.
- Christmas narrative: yesterday we expanded microwave states; today we expand distance waves through wires. Part 1 peels the grid inward; Part 2 sends waves outward. The two corner distances are effectively a coordinate system, and complex arithmetic removes explicit rotation/reflection enumeration. No claim of algorithmic novelty or measured speed advantage.

## Day 07, Part 1

- Added `main07.lisp` and local `main07.txt` (outer Markdown fences removed). Expected Part 1 output: `12663,19080`.
- Actual input contains 775 rules for 590 names; 169 names have two rules and eight have three. All 139 names reachable through SHOVEL's dependencies have exactly one rule. Preserve all definitions in the parser; assert a unique definition only when traversed, and reject cycles on the active dependency path. This is a deliberate Part 1 restriction, not a solution to general simultaneous equations or competing definitions. Use string names to avoid Lisp symbols such as T and reader/package issues.
- New functions local to Day 07: `d07-words`, `d07-complex`, `d07-read-locations`, `d07-affine`, `d07-locate`. Complex rational arithmetic conceptually reused from Day 06, not a call to a Day 06 function. Library unchanged at 13 functions; earlier sources and README unchanged. No full earlier-day regression rerun.
- Affine reduction: propagate a weight of 1 backwards from SHOVEL; an offset contributes weight times the offset to a global displacement; a midpoint splits weight exactly in half; an absolute location accumulates weight by name. Evaluate the resulting weighted sum only after the traversal. Actual: 139 visits to 139 distinct names, 39 anchor locations, 636 ignored rules, sum of anchor weights 1, offset -7199/128 + (12549/128)i. Common denominator 1024 for all weights and displacement. No intermediate position is evaluated by the affine traversal. Shared dependencies, if present, can be visited repeatedly; no claim of a general performance improvement.
- Tests executed here: Python recursive coordinate evaluator, independent forward saturation over the complete rule set, and Python weighted symbolic reduction all agree on actual answer. Forward saturation determines 226 of 590 names, leaving 364 unresolved; all rules whose inputs became known are consistent in that run. Example also checked by exact arithmetic and randomized DAG tests (see test results). Static Lisp parentheses checked; CLISP/SBCL absent here. Day 06 local native results and website acceptance are not newly confirmed; Day 07 native execution pending.

## Day 07, Part 2

- Expected answers: Part 1 = 12663,19080; Part 2 = 17132,18989. Same input for both parts. Native CLISP execution and site acceptance for Day 07 remain unconfirmed.
- Preserve the prepared standalone Part 1 source byte-for-byte as `main07-orig.lisp`. Move its five definitions (`d07-words`, `d07-complex`, `d07-read-locations`, `d07-affine`, `d07-locate`) unchanged to `lib.lisp`; Part 1 wrapper loads the library, and Part 2 wrapper prints both answers. All thirteen previous library definitions preserved byte-for-byte; library now eighteen functions. New `d07-equations` and `d07-isolate` remain local to `main07b.lisp`. No earlier source changes. README unchanged.
- Part 2 exposes the significance of duplicate definitions and undefined names: parse every instruction as a linear equality, retaining all coefficients, with exact complex right-hand sides. There are 775 equations over 865 variables, including 275 names without a left-hand-side definition. The system is consistent and its coefficient rank is 775, leaving 90 free variables, yet X is uniquely determined. The first illuminating cancellation is HFMTW=(RDJ+CM)/2=(X+CM)/2, hence X=RDJ, without calculating HFMTW or CM.
- Sparse target-preserving elimination: select a row with the fewest nonzero coefficients; eliminate a non-target variable from all other rows and discard the pivot row. Stop when a row contains only X. Rows are sparse hash tables; arithmetic is exact. Zero coefficients are removed. A consistent input is assumed (as independently checked here); the early-return solver is not a general global consistency checker. Actual Python equivalent takes 766 pivots, each with at most two nonzero coefficients, before isolating X. No back-substitution, no complete assignment, no separate x/y elimination. No performance benchmark or claim of algorithmic novelty.
- Tests executed in this pass: exact Python equivalent of Part 1 affine reduction and independent direct evaluation, actual and supplied example; exact Python equivalent of Part 2 sparse elimination and independent SymPy rational RREF of the augmented system agree on actual input. RREF explicitly establishes X uniqueness and consistency. 100 seeded randomized cancellation cases also agree, plus a coupled midpoint system, repeated-parent and self-reference cases. Re-executed Day 06 verification script: all twelve earlier numerical answers reproduced in Python; 110 randomized Day 06 grids pass. Lisp source static parentheses check passed. Neither CLISP nor SBCL is installed here. Python test harness included privately as `verify07.py`; it requires SymPy for the independent reference. User should run `clisp main07.lisp` and `clisp main07b.lisp` and compare outputs.
- Christmas narrative: the Elf's hat contained not a sequential program but a set of equations. Part 1 discards unnecessary instructions and flattens coordinates to a weighted sum; Part 2 cancels unknown locations that cannot all be determined even in principle. Do not confuse the 90 free variables with 90 necessarily wholly undetermined named locations.
