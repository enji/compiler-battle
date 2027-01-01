#!/usr/bin/env bash
# Benchmark runner for compiler-battle.
#
# Usage: ./run_bench.sh [benchmark-name|all]
#
#   benchmark-name  run a single benchmark (e.g. ./run_bench.sh nqueen)
#   all             run every benchmark under benchmarks/ (default)
#
# Expects compiled binaries in build/<name>/ (rust, ocaml, gobln) and the
# exact expected stdout in benchmarks/<name>/expected.txt.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

TARGET="${1:-all}"

if [[ "$TARGET" == "all" ]]; then
  BENCH_NAMES=()
  for dir in benchmarks/*/; do
    name="$(basename "$dir")"
    [[ -d "$dir" ]] && BENCH_NAMES+=("$name")
  done
else
  BENCH_NAMES=("$TARGET")
fi

if [[ ${#BENCH_NAMES[@]} -eq 0 ]]; then
  echo "error: no benchmarks found under benchmarks/" >&2
  exit 1
fi

TMP_OUT="$(mktemp)"
trap 'rm -f "$TMP_OUT"' EXIT

verify_binary() {
  local bench="$1" label="$2" bin="$3" expected="$4"

  if [[ ! -x "$bin" ]]; then
    echo "error: missing executable for ${label}: ${bin}" >&2
    exit 1
  fi
  "$bin" > "$TMP_OUT"
  if ! diff -u "$expected" "$TMP_OUT"; then
    echo "error: stdout mismatch for ${bench}/${label} (${bin})" >&2
    exit 1
  fi
  echo "ok: ${bench}/${label} matches ${expected}"
}

run_benchmark() {
  local bench="$1"
  local build_dir="build/${bench}"
  local expected_file="benchmarks/${bench}/expected.txt"

  if [[ ! -d "benchmarks/${bench}" ]]; then
    echo "error: unknown benchmark: ${bench}" >&2
    exit 1
  fi
  if [[ ! -f "$expected_file" ]]; then
    echo "error: missing expected output file: ${expected_file}" >&2
    exit 1
  fi

  echo "==> Verifying stdout for benchmark '${bench}'"
  verify_binary "$bench" "rust"   "${build_dir}/rust"   "$expected_file"
  verify_binary "$bench" "ocaml"  "${build_dir}/ocaml"  "$expected_file"
  verify_binary "$bench" "gobln"  "${build_dir}/gobln"  "$expected_file"

  local result_md="${build_dir}/result.md"
  local result_json="${build_dir}/result.json"

  echo "==> Running hyperfine for '${bench}'"
  hyperfine \
    --warmup 3 \
    --runs 10 \
    --export-markdown "$result_md" \
    --export-json "$result_json" \
    --command-name "Rust (rustc -C opt-level=3)"  "${build_dir}/rust" \
    --command-name "OCaml (ocamlopt)"  "${build_dir}/ocaml" \
    --command-name "Gobln (gob --target native)"  "${build_dir}/gobln"

  echo "==> Wrote ${result_md} and ${result_json}"
}

for bench in "${BENCH_NAMES[@]}"; do
  run_benchmark "$bench"
done
