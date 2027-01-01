# Benchmark: `spectral_norm`

## Problem

The classic CLBG `spectral-norm` kernel with `N = 2000` and 10 iterations of
the `A^T A` application, using floating-point arithmetic.

```text
N = 2000, 10 iterations
eval_a(i, j) = 1 / (((i + j) * (i + j + 1)) / 2 + i + 1)
```

Print `sqrt(vBv / vv)` to stdout with 9 fractional digits followed by a single
newline.

## Expected stdout

```text
1.274224152
```

The exact expected bytes are in `expected.txt`.

## Rules

- Use the naive reference kernel matching the same algorithm and data
  structures only (no BLAS/FFI offloading, no precomputed answer).
- No manual multithreading, SIMD intrinsics, inline assembly, FFI offloading,
  or hardcoded answers.
- Print only the final formatted result to stdout.
