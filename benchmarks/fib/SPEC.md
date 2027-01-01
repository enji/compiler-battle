# Benchmark: `fib`

## Problem

Compute the 40th Fibonacci number with the naive recursive definition:

```text
fib(0) = 0
fib(1) = 1
fib(n) = fib(n - 1) + fib(n - 2)   (n >= 2)
```

Print `fib(40)` to stdout followed by a single newline.

## Expected stdout

```text
102334155
```

The exact expected bytes are in `expected.txt`.

## Rules

- Use the naive recursive implementation only (direct recursive calls, no
  memoization, no dynamic programming, no matrix exponentiation, no closed-form
  formulas, and no loop-based rewrites).
- Print only the final result to stdout.
