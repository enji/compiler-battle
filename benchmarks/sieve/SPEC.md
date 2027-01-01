# Benchmark: `sieve`

## Problem

Count the primes less than or equal to `N = 50,000,000` using the Sieve of
Eratosthenes over a byte flag array.

```text
N = 50,000,000
```

Print the prime count to stdout followed by a single newline.

## Expected stdout

```text
3001134
```

The exact expected bytes are in `expected.txt`.

## Rules

- Use the naive Sieve of Eratosthenes implementation matching the reference
  algorithm only (a byte/flag array marking multiples; no segmented sieve, no
  wheel factorization, no precomputed answer).
- No manual multithreading, SIMD intrinsics, inline assembly, FFI offloading,
  or hardcoded answers.
- Print only the final count to stdout.
