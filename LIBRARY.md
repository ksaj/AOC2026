# The Advent Library: function reference

[Return to the story](README.md) · [Source](lib.lisp) · [Standalone demonstration](library-demo.lisp)

The library contains 36 functions. The day prefix identifies the origin of a function, not a restriction on where it can be used. Load `lib.lisp` in Common Lisp to use these functions independently of the daily scripts. No external package is required by the library itself.

The names below link to their original chapters. Signatures use short descriptive argument names for readability; the source preserves the day-of-origin names. Optional arguments are shown with `&optional`. Unless specified otherwise, bit positions and coordinates are zero-based. Masks are nonnegative integers; a set bit represents an occupied position or a member of a set. Streams are already-open input streams, not filenames. Where a function returns multiple Lisp values, these are listed in their actual order.

Some functions are deliberately specific to the original challenge's input grammar or mathematical structure. They can be useful in other contexts that obey the same contract, but should not be treated as unrestricted general-purpose solvers.

## [Day 01](README.md#day-01-counting-without-sorting): Counting and ranking

| Function and arguments | Result, constraints and applications |
|---|---|
| `d01-frequencies (input)` | Hash table from IDs to occurrence counts. Reads Lisp objects until EOF or `nil`; use numeric IDs for the ranking helper. Useful for histograms and inventory summaries. |
| `d01-top-three-product (counts &optional better)` | Product of the **IDs** of three entries ranked by count, not the counts themselves. `better` defaults to `#'>`; use `#'<` for least frequent. Requires at least three distinct numeric IDs. Ties have no defined secondary ordering. |

```lisp
(with-input-from-string (d01-example "2 2 3 3 3 5 7")
  (let ((d01-counts (d01-frequencies d01-example)))
    (gethash 3 d01-counts))) ; => 3
```

## [Day 02](README.md#day-02-the-bouncy-robot): Cyclic movement

| Function and arguments | Result, constraints and applications |
|---|---|
| `d02-distance (program)` | Number of forward steps on the six-position cycle `roygbv`, starting at `r`. Repeating the current colour requires a full lap. Input is a string containing only those characters; empty input returns zero. Useful for cyclic selectors and scheduled sequences. |

```lisp
(d02-distance "vvvvvv") ; => 35
```

## [Day 03](README.md#day-03-cant-see-the-trees-for-the-integers): Spatial bitmasks

| Function and arguments | Result, constraints and applications |
|---|---|
| `d03-row-mask (row &optional character)` | Nonnegative integer with bit `x` set when character `x` of the string equals the selected character, default `#\#`. Generalised on Day 04. Useful for grid occupancy, binary image rows, missing readings and discrete feature masks. |
| `d03-count-squares (rows)` | Two values: count of axis-aligned squares, then total including rotated squares. `rows` is a vector of nonnegative row masks with a common coordinate system. Counts squares with four occupied corners, irrespective of their interiors. Useful for discrete geometry and image-feature inspection. |

```lisp
(d03-row-mask "#..#") ; => 9
(d03-count-squares #(3 3)) ; => 1, 1 (two values)
```

The row encoder is reused for barcodes (04), PCB columns (09), robot mazes (10), room floors (12) and the demonstration panel.

## [Day 04](README.md#day-04-a-forest-of-barcodes): Incomplete periodic patterns

| Function and arguments | Result, constraints and applications |
|---|---|
| `d04-minimum-period (barcode)` | Smallest positive period compatible with known colours in a string. Recognised characters are `roygbv`; other characters impose no constraint. A period is compatible if all known positions sharing a residue modulo the period agree. Empty/all-unknown data return 1. Useful for inspecting incomplete repeated patterns; compatibility does not establish unique reconstruction. |

```lisp
(d04-minimum-period "rgbr?brgb") ; => 3
```

## [Day 05](README.md#day-05-the-microwave): State exploration and sparse sets

| Function and arguments | Result, constraints and applications |
|---|---|
| `d05-button (label)` | Unary integer function for a microwave label: decimal digits append digits, `*N` multiplies, `/N` floor-divides, `a->b` substitutes a decimal digit, `oct` reinterprets an octal rendering as decimal digits, and `bksp` removes the last decimal digit. Use valid labels, nonnegative inputs and positive divisors. |
| `d05-buttons (input)` | List of unary operations parsed from bracketed button labels in a stream, e.g. `[5] [*2]`. |
| `d05-bit-indices (mask)` | Ascending list of indices of set bits in a nonnegative integer. Zero returns an empty list. Iterates once per set bit; arithmetic on large integers still has a size-dependent cost. Useful for sparse sets and packed occupancy grids. |
| `d05-reachable (buttons &optional presses limit)` | Mask of every distinct nonnegative integer reachable from zero in at most `presses` operations, discarding results above `limit`. `nil` means no bound on that argument. Use unary operations producing nonnegative integers and a finite reachable state space or finite press count; an unbounded infinite closure will not terminate. Zero is included. Useful for bounded state exploration. |
| `d05-mask-sum (mask)` | Sum of the zero-based indices of set bits, **not** their represented powers of two. Useful for summing occupied positions or linear position weights. |

```lisp
(d05-bit-indices 150) ; => (1 2 4 7)
(d05-mask-sum 150)    ; => 14
(d05-bit-indices
 (d05-reachable (list (d05-button "2")) 2 99)) ; => (0 2 22)
```

The enumerator is reused for lighting networks (06), circuit repair (09), robot starts (10) and panel inspection. The sum helper is also reused for circuit printing costs (09).

## [Day 06](README.md#day-06-the-airfield-without-a-map): Grid topology

| Function and arguments | Result, constraints and applications |
|---|---|
| `d06-read-wires (input)` | Hash table mapping nonnegative integer vertex IDs to masks of adjacent vertices. Lines such as `1-2,3` describe undirected edges. Useful for compact adjacency representation. |
| `d06-centre (wires)` | ID of the centre vertex of a complete odd-sided square orthogonal grid. Repeatedly retains vertices of degree four in the surviving graph. Requires the original grid topology; not a generic graph-centre algorithm. |

## [Day 07](README.md#day-07-an-unknown-quantity): Exact location dependencies

| Function and arguments | Result, constraints and applications |
|---|---|
| `d07-words (line)` | List of substrings separated by literal spaces. Repeated spaces produce empty tokens; tabs are not separators. A small parser helper reused by Day 11. |
| `d07-complex (pair)` | Exact number representing an integer coordinate pair such as `"3,-2"`, with x as the real part and y as the imaginary part. |
| `d07-read-locations (input)` | Hash table of names to lists of relations: `NAME is at x,y`, `NAME is between A and B`, or `NAME is x,y from A`. Rules are represented as `(:at coordinate)`, `(:between A B)` or `(:from offset A)`. |
| `d07-affine (rules target)` | Two values: hash table of weights for fixed reference names and accumulated complex offset. Every dependency reached must have exactly one definition and be acyclic. Useful for weighted spatial constraints and dependency reduction. |
| `d07-locate (rules &optional target)` | Exact coordinate of the selected target (default `"SHOVEL"`), calculated by evaluating the weights and offset. Same restrictions as `d07-affine`. General sparse elimination for the multiply constrained Part Two system is in `main07b.lisp`, not this library function. |

```lisp
(d07-complex "3,-2") ; => #C(3 -2)
(with-input-from-string (d07-example
                         (format nil "A is at 0,0~%B is at 4,2~%P is between A and B~%"))
  (d07-locate (d07-read-locations d07-example) "P")) ; => #C(2 1)
```

## [Day 08](README.md#day-08-the-string-that-never-existed): Recursive random access

| Function and arguments | Result, constraints and applications |
|---|---|
| `d08-character (seed position)` | Character at a positive one-based position in the Day 08 recursive reversed-prefix sequence. Requires a nonempty seed and the original sequence rule. Uses inverse indexing, not materialisation. |
| `d08-password (seed start length)` | String of `length` consecutive characters from the same sequence at one-based `start`. Requires nonnegative length and a valid positive starting position. |
| `d08-read-parameters (input)` | Three values: seed string, starting index and length, read from the original three fixed-prefix parameter lines. This is a puzzle-format parser. |

```lisp
(d08-password "abcde" 60 8) ; => "dceacbed"
```

## [Day 09](README.md#day-09-the-forest-has-an-electrical-problem): Constraint propagation

The domain representation is a vector of six integer masks ordered `| - F 7 L J`. Bit `1000*x+y` denotes a board position. A position can initially occur in several masks. Directions are numbered north, east, south, west from 0 to 3. The board mask is the union of the six masks.

| Function and arguments | Result, constraints and applications |
|---|---|
| `d09-read-board (input)` | Six-mask domain vector from a nonempty rectangular board of fewer than 1,000 rows. `#` is an obstruction, `.` is a damaged trace, and the six trace characters are known shapes. |
| `d09-neighbours (domains board direction)` | Two masks: positions where a neighbour permits a reciprocal connection, and positions where it permits no connection. Missing neighbours permit only no connection. Uses the fixed direction and stride conventions above. |
| `d09-repair (domains)` | Refined domain vector at the fixed point of local reciprocal connection constraints. Asserts if a board position loses all possibilities. May leave ambiguous positions and smaller loops; it does not enforce a global single-loop constraint. That extension is in `main09b.lisp`. |
| `d09-print-time (domains)` | Weighted sum for uniquely determined trace positions, using the original shape multipliers 2, 3, 5, 7, 11, 13 and location weight `1000*x+y+1`. Ambiguous positions are excluded. |

These functions demonstrate packed constraint propagation for a particular tile system; the general principle can be applied to other mutually constrained grids with different encodings.

## [Day 10](README.md#day-10-the-labyrinth-is-an-optional-feature): Grid packing and tree paths

| Function and arguments | Result, constraints and applications |
|---|---|
| `d10-read-regions (input)` | List of regions, each a list of row strings. Blank lines separate regions; repeated separators are ignored. |
| `d10-region-mask (rows character stride)` | Packed integer marking the selected character in a list of rows. Bit index is `stride*y+x`. Use a stride at least as wide as the longest row; use padding when shifting horizontally. Useful for inspecting rectangular grids. |
| `d10-minimum-moves (rows)` | Total shortest-path length for independent robot-to-shelter routes. `@` is a robot, `S` a shelter, `.` traversable floor; other characters are blocked. Requires a rectangular grid with tree-shaped traversable components, each containing exactly one robot and one shelter. Does not solve general cyclic mazes or shared broadcast instructions. |

```lisp
(d10-region-mask '("?." ".?") #\? 3) ; => 17
(d10-minimum-moves '("@.S")) ; => 2
```

## [Day 11](README.md#day-11-a-population-of-integers): Conditional arithmetic and inverse counting

An instruction is `(sign offset guard threshold)`: if its guard passes, map `x` to `sign*x+offset`; otherwise leave `x` unchanged. Sign is +1 or −1, offsets and thresholds are integers, and guards are `nil` (unconditional), `:lt` or `:gt` (strict comparisons).

| Function and arguments | Result, constraints and applications |
|---|---|
| `d11-read-program (input)` | List of instructions parsed from `acc = acc + N` or `acc = N - acc`, optionally followed by `if acc < T` or `if acc > T`. Requires the original single-space grammar. |
| `d11-affine-path (program start)` | Five values: final value at `start`, affine coefficient `a`, offset `b`, inclusive lower and upper input bounds on which the same branches apply. `nil` bounds indicate no finite limit in that direction. Useful for analysing a particular execution path without floating-point error. |
| `d11-density-step (intervals instruction)` | Sorted disjoint inclusive intervals `(low high weight)` after applying an instruction to an integer population. Each weight is the number of originals represented at each integer in its interval. Splits at the guard, transforms active portions, and adds overlapping weights. Use finite integer endpoints and nonnegative population weights. |
| `d11-count-preimages (program target)` | Exact number of integer starting values that finish at `target`. Uses a finite bound on possible preimages and weighted intervals, not individual enumeration. Requires the ±1 affine operations and guard conventions above. Useful for counting outcomes of conditional translations and reflections. |

```lisp
(d11-affine-path '((1 5 nil 0)) 10) ; => 15, 1, 5, NIL, NIL
(d11-count-preimages '((-1 0 :lt 0)) 3) ; => 2 (inputs -3 and 3)
```

## [Day 12](README.md#day-12-the-maze-that-became-arithmetic): Hierarchical routing

Rooms are indexed by case-sensitive character names. Each room value is a cons of its recursive template vector and mundane grid vector. Both are odd-sided square arrays of strings. Mundane grids have four centrally positioned boundary doors and use `.` for accessible floor. Door numbers are north, east, south, west (0–3). Door-cost tables have dimensions 4×4; `nil` represents a disconnected or identical pair.

| Function and arguments | Result, constraints and applications |
|---|---|
| `d12-read-rooms (input)` | Hash table of room names to recursive template/floor-plan pairs, read from `Room "X":` sections with two square diagrams. |
| `d12-door-costs (grid)` | Symmetric 4×4 array of shortest distances between distinct connected central doors. Uses bitwise flood-fill. Requires at most one component connecting multiple doors; all four door positions must be accessible. |
| `d12-room-recurrences (template costs own)` | 4×4 table of route expressions `(crossings . ((room entry exit) ...))`, or `nil`. `costs` maps child room names to doorway-cost arrays; `own` is the parent's mundane cost table. Verifies that the contracted child-component graph is a forest, that useful outer connections occur at the central door positions, and that central connectivity matches `own`. |
| `d12-workshop-distance (rooms &optional expansions root)` | Exact minimum west-to-east crossing distance for the qualifying recursive structure. Defaults to eight recursive expansions after the root's initial recursive deployment, and root `#\T`. Applies the compiled expressions `expansions+1` times. Assumes the fixed boundary/connectivity invariants checked by the helpers; rejects structures outside that model. Not an unrestricted hierarchical pathfinder. |

These algorithms illustrate how a repeated hierarchical routing problem can become arithmetic when connectivity is stable and inter-component paths are unique. The independent Day 12 verifier uses weighted graph composition rather than requiring the forest recurrence shortcut.

---

The [standalone demonstration](library-demo.lisp) combines Days 03, 04, 05 and 10 using original [sample data](library-demo.txt). The library is unchanged from the final challenge archive. Its function reference describes the code as implemented, rather than promising generalisations it does not yet support.
