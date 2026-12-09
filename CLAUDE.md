# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

Shared Common Lisp utilities for the user's programming-challenge solutions: Advent of Code (`~/Developer/AoC/Lisp/aoc-cl`, system `aoc`) and Everybody Codes (`~/Developer/EveryBodyCodes/Lisp/everybody.codes`, system `ec`). Each contest loads this library instead of keeping its own copy. The user is learning Common Lisp by solving puzzles: the utilities are theirs to grow, so don't pre-emptively build out utilities or macros unless asked.

Only code that isn't tied to one contest belongs here. Contest-specific code stays in the contest's repository, e.g. reading puzzle input (each contest names its input files differently), AoC's `solve-day` (it prints two parts, while EC quests have three, each with its own input), and the Intcode and Assembunny interpreters.

## Layout

An ASDF `:package-inferred-system` named `challenge-utilities` (`challenge-utilities.asd`). Each file defines exactly one package whose name matches its path relative to the repo root:

- `NAME.lisp` → package `challenge-utilities/NAME`: one package per group of utilities:
  - `grid.lisp`: `make-grid` (a 2D array indexed row then column, so cells are read and set with `aref`), `make-grid-xy` (the same, sized and initialised by X and Y, with the cell at X, Y being `(aref grid y x)`), `lines-to-grid` (a row for each string in a sequence and a column for each character, optionally converting each character with a function), `grid-rows`, `grid-cols`, `copy-grid` (a new grid with the same values, which are shared rather than copied), `neighbours` (the in-bounds `(row . col)` cells up, down, left and right, optionally with the diagonals), `cell-neighbours` (the same for a `(row . col)` cell), `neighbourhood` (a struct of a cell's `value` and the values of its `up`, `down`, `left`, `right`, `top-left`, `top-right`, `bottom-left` and `bottom-right` neighbours, NIL outside the grid, and `diagonals-p`, true if the diagonals were looked at; `equalp` neighbourhoods can key an `equalp` hash table), `grid-neighbourhood` (the `neighbourhood` of a cell, optionally with the diagonals, with a `:default`, NIL unless given, for neighbours outside the grid), `cell-neighbourhood` (the same for a `(row . col)` cell), `map-neighbourhoods` (a new grid with each cell the result of calling a function with that cell's `neighbourhood` of values in the old grid), `grid=` (two grids are the same size with each pair of cells satisfying a `:test`, `#'eql` by default), `cell-value` (the value at a `(row . col)` cell; `setf`-able), `cells-matching` (the `(row . col)` cells whose value satisfies a predicate, in row order), `print-grid` (draws each cell with a function returning a character)
  - `lists.lisp`: `transpose`, `flip` (reverses each row), `rotate-right` (a quarter turn clockwise), `grid-symmetries` (the four rotations and four flipped rotations of a list of rows), `digits` (a list of the digits in a string, with NIL for any other character), `digits-to-number` (the number whose decimal digits are a list of digits; signals a `type-error` on anything that isn't a number), `number-to-digits` (the reverse: a list of the decimal digits of a non-negative integer, most significant first, with 0 giving `(0)`; signals a `type-error` on anything else), `ncycle` (makes a list circular in place), `last1` (the last element of a list, rather than its last cons), `multi-intersection` (the items common to every list in a list of lists, with a `:test`, `#'eql` by default; NIL for no lists), `frequencies` (a hash table of how many times each item occurs in a list, with a `:test` for the hash table, `#'eql` by default), `frequency-alist` (the same as an alist of `(item . count)`, in no particular order)
  - `matrix.lisp`: `rref` (reduces an augmented matrix, a 2D array whose last column is the right-hand side of a system of linear equations, to reduced row echelon form in place, and returns the list of pivot columns; integer entries stay exact as rationals)
  - `point-2d.lisp`: `make-point-2d` (a point on an unbounded 2D grid as a complex number, X the real part and Y the imaginary part; a point with Y = 0 is a plain number), `point-2d=`, `point-2d/=`, `manhattan-2d` (the Manhattan distance between two points, or from the origin), `move-point-2d` (one step in a direction `:n`, `:s`, `:e` or `:w`, with `:n` adding 1 to Y), `move-point-2d-xy` (moves by X and Y), `step-gradient-2d` (the smallest whole-number step from one point towards another, as a complex number; 0 for the same point), `move-point-2d-step` (adds a step to a point)
  - `queue.lisp`: `make-queue` (a FIFO queue as a cons of the list's head and its last cell), `enqueue` (adds an item at the back and returns the queue), `dequeue` (removes and returns the front item, or NIL when empty), `queue-empty-p`
  - `rect-2d.lisp`: `make-rect-from-points` (the rectangle with two `point-2d` points as opposite corners, in either order), `r2-x1`, `r2-x2`, `r2-y1`, `r2-y2` (its bounds, with `x1` ≤ `x2` and `y1` ≤ `y2`), `rect-corners` (the bounds as a list `(x1 x2 y1 y2)`), `rect-area` (the number of cells it covers, including its edges, so a single point has an area of 1)
  - `numbers.lisp`: `composite-p` (T for a whole number greater than 1 that has a divisor other than 1 and itself), `triangle` (the Nth triangular number: the sum of the whole numbers from 1 to N)
  - `comparison.lisp`: `compare` (a generic three-way comparison returning -1, 0 or 1, with methods for reals, strings and characters), `nif` (a macro that evaluates an expression once and picks one of three forms by whether it is positive, zero or negative), `nif-compare` (the same, picking by `compare` of two values: the first form when the first value is greater)
  - `count-letters.lisp`: `count-letters` (a struct of a–z counts), `counts-alist`, `most-frequent-char`, `least-frequent-char`
  - `functions.lisp`: `fixpoint` (calls a function on a value, then on each result, until a result satisfies a `:test`, `#'equal` by default, with the value it came from; returns that value and the number of calls that changed it; stops after `:max-steps` changes, a million by default or NIL for no limit, returning NIL for the count if it hadn't settled)
  - `md5.lisp`: `find-md5-prefix`, `md5-hex` (the hex hash of a key followed by a number), `stretched-md5-hex` (the same, re-hashed a number of rounds)
  - `screen.lisp`: `make-screen` (a struct of 0/1 pixels, indexed row then column), `pixel` (`setf`-able), `turn-on`, `get-row`, `set-row`, `get-col`, `set-col`, `count-pixels`; prints as a picture
  - `sqlite.lisp`: `query` (runs an SxQL statement against an SQLite database and returns its rows as lists)
- `all.lisp` → package `challenge-utilities/all`, nicknamed `challenge-utilities` and `c-utils`: re-exports every utilities package via `:use-reexport`. The system `challenge-utilities` depends on it, so a contest's `(:use-reexport :challenge-utilities)` loads and re-exports everything. When adding a utilities package, add it to the `:use-reexport` list and to the list above. Exported names must be unique across all utilities packages, or the re-export fails with a name conflict. `all` also `:import-from`s commonly used libraries (`cl-ppcre`, `alexandria`) so loading the library loads them.
- Don't name a utilities file `all` or `test`: those names are taken.

`c-utils` is for the REPL only. In a `defpackage` clause, ASDF turns the package name into a system name to find the dependency, and there is no `c-utils` system, so write `:challenge-utilities` or `:challenge-utilities/NAME`.

Dependencies are inferred from `defpackage`: `(:use ...)` and `(:import-from ...)` clauses name the packages and systems a file depends on. An empty `(:import-from :cl-ppcre)` still declares the dependency. Don't use `:local-nicknames` in `defpackage`: the ASDF bundled with this SBCL (3.3.1) can't parse it in a package-inferred system, and loading fails with a `CASE-FAILURE`.

Conventions:
- Don't add top-level `(declaim (optimize ...))`: in a system it proclaims globally for the whole image. Use a local `(declare (optimize ...))` instead.
- Use `uiop` for file I/O.

## Tests

FiveAM, in a separate `test/` tree so loading the library doesn't depend on it. `challenge-utilities/test` is defined explicitly in `challenge-utilities.asd` (so it can carry the `:perform`). The root suite `:challenge-utilities` is in `test/suite.lisp`. Run everything with `(asdf:test-system "challenge-utilities")`. Both contests depend on this library, so run the tests after every change.

To run one package's suite, e.g. `rect-2d`, load the tests with `(asdf:load-system "challenge-utilities/test")`, then `(fiveam:run! 'challenge-utilities/test/rect-2d::rect-2d)`. The suite's name is a symbol in the test package, so it needs the package prefix unless you're `in-package` there. A single test runs the same way, by its name.

To add tests for a utilities package, e.g. `lists.lisp`:
- Create `test/lists.lisp` with package `challenge-utilities/test/lists`: `(:use :cl :fiveam :challenge-utilities)` and `(:import-from :challenge-utilities/test/suite)`. Then `(def-suite lists :in :challenge-utilities)` and `(in-suite lists)`. Using `:challenge-utilities` rather than the individual package also checks that the functions are re-exported.
- Add `"challenge-utilities/test/lists"` to the `:depends-on` of `challenge-utilities/test` in `challenge-utilities.asd`.
- Tests mustn't depend on puzzle inputs, which aren't in any repository. Worked examples from puzzle descriptions make good test cases.

## Workflow

There's no build or lint tooling (tests are above). Development is interactive:

- SBCL with Quicklisp (`~/.quicklisp`). The repo is in `~/Developer/Lisp/`, which `~/.sbclrc` adds to `ql:*local-project-directories*`, so there's no symlink.
- The repo is public on GitHub at https://github.com/Abizern/challenge-utilities. Renaming or removing an export breaks any contest code that uses it, so check both contests when doing either.
- After the exports change, quickload the contest system (`aoc` or `ec`) in the running image, not `challenge-utilities`. Quickloading the library updates its own exports, but a contest's re-export package isn't re-evaluated, so a new export still looks undefined in the day packages. Quickloading the contest rebuilds the library and then the contest packages that depend on it. If the new name was typed in a contest package before reloading, that package already has its own symbol with the name, so `unintern` it there or restart Lisp.
