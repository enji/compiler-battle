# Benchmark: `fannkuch_redux`

## Problem

The classic CLBG `fannkuch-redux` permutation flip kernel for `N = 10`.

```text
N = 10
```

Print the alternating checksum and the maximum flip count to stdout:

```text
73196
Pfannkuchen(10) = 38
```

The exact expected bytes are in `expected.txt` (each line terminated by a
single newline).

## Rules

- Use the naive permutation-scanning implementation matching the reference
  algorithm only (no precomputed answer, no symmetry shortcut).
- No manual multithreading, SIMD intrinsics, inline assembly, FFI offloading,
  or hardcoded answers.
- Print only these two lines to stdout.
