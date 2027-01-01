# Benchmark: `nqueen`

## Problem

Count the number of solutions to the classic N-Queens problem for `N = 14`
using bitmask backtracking (no symmetry reduction).

```text
N = 14
```

Print the solution count to stdout followed by a single newline.

## Expected stdout

```text
365596
```

The exact expected bytes are in `expected.txt`.

## Rules

- Use the naive bitmask backtracking implementation matching the reference
  algorithm only (no symmetry halving, no memoization, no precomputed or
  closed-form answer).
- No manual multithreading, SIMD intrinsics, inline assembly, FFI offloading,
  or hardcoded answers.
- Print only the final count to stdout.
