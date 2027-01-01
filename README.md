# compiler-battle

Rust / OCaml / Gobln のコンパイラ性能を比較するためのベンチマークリポジトリです。
基準実装（Rust・OCaml・Gobln）を公開し、SNS などからチャレンジャーが挑戦しやすいよう
誰でもエントリー（PR / Issue）を提出できる構成にしています。

## ベンチマーク一覧

| 名前 | 概要 | 期待出力 | アルゴリズムの要点 |
| --- | --- | --- | --- |
| `fib` | 単純再帰で `fib(40)` を計算 | `102334155` | メモ化・DP・行列累乗なしの naive 再帰 |
| `nqueen` | `N = 14` の N-Queens 解数をビットマスク探索で数える | `365596` | 対称性削減なしのバックトラッキング |
| `sieve` | `N = 50,000,000` 以下の素数をエラトステネスの篩で数える | `3001134` | バイト配列のフラグで倍数を消す naive 篩 |
| `spectral_norm` | `N = 2000` で `A^T A` を 10 回適用（CLBG ベンチマーク） | `1.274224152` | 浮動小数点の素直なカーネル実装 |
| `fannkuch_redux` | `N = 10` のパンケーキ反転（CLBG ベンチマーク） | `73196` / `Pfannkuchen(10) = 38` | 順列走査と反転回数の素直な実装 |

各ベンチマークの詳細（問題文・期待出力・ルール）は
`benchmarks/<name>/SPEC.md` にあります。

## コンパイルコマンドと最適化オプション

| 言語 | コンパイルコマンド | 最適化の備考 |
| --- | --- | --- |
| Rust | `rustc -C opt-level=3 <src> -o <out>` | `-O3` 相当。既定の target/codegen |
| OCaml | `ocamlopt <src> -o <out>` | ネイティブコードコンパイラ。既定は non-flambda、`-O2` なし |
| Gobln | `gob build --target native <src> -o <out>` | 既定 `OptLevel::O2` の LLVM バックエンド（gobln 固定 ref `v0.1.3`） |

CI の Job Summary にも同じ内容（Compiler Options）が出力されます。

## ベンチマーク規約

- 測定はすべて同一の `ubuntu-24.04` GitHub Actions ジョブ内で行う。
- タイマーは `hyperfine --warmup 3` を使用する。絶対時間はあくまで参考値として扱う。
- 測定対象はコンパイル済みバイナリの実行時間（プロセス起動から終了まで）であり、
  コンパイル時間は含めない。
- 出力は `benchmarks/<name>/expected.txt` と完全に一致しなければならない。
- 参照実装と同じ素直なアルゴリズム・データ構造であること
  （`benchmarks/fib/` ではメモ化・DP・行列累乗・閉形式などを使わない naive な再帰のみ）。
- 最適化はコンパイラの標準的なリリース用フラグまで許可する
  （例: `rustc -C opt-level=3`、`ocamlopt`、`gob build --target native`）。
- 手動のマルチスレッド化、SIMD intrinsics、インラインアセンブリ、FFI による処理の
  外部委譲、結果のハードコード・事前計算は禁止。
- ソースコードは公開・検証可能なものに限る。ビルドとベンチマークを合わせて
  10 分以内に完了すること。

## チャレンジャーの提出物

1. 公開リポジトリの URL（固定するタグまたはコミットハッシュ付き）
2. Linux x86_64 向けのビルド方法 / Release ダウンロード手順
3. ベンチマーク実装のソースファイル

## リポジトリ構成

```text
.github/workflows/benchmark.yml   # GitHub Actions ワークフロー
benchmarks/
  fib/                            # 各ベンチマークは同じ構成
    SPEC.md                       # 問題文・期待出力・ルール
    expected.txt                  # 期待される stdout（trailing newline 必須）
    rust.rs                       # Rust 実装
    ocaml.ml                      # OCaml 実装
    gobln.gob                     # Gobln 実装
  nqueen/
  sieve/
  spectral_norm/
  fannkuch_redux/
run_bench.sh                      # ビルド済みバイナリの検証と hyperfine 実行
README.md
```

### ローカルでの実行

`build/<name>/` に実行ファイルを配置してからスクリプトを実行します。

```sh
bash -n run_bench.sh

# 全ベンチマークをビルド
for bench in fib nqueen sieve spectral_norm fannkuch_redux; do
  mkdir -p "build/${bench}"
  rustc -C opt-level=3 "benchmarks/${bench}/rust.rs" -o "build/${bench}/rust"
  cp "benchmarks/${bench}/ocaml.ml" "build/${bench}/ocaml.ml"
  ocamlopt -o "build/${bench}/ocaml" "build/${bench}/ocaml.ml"
  gob build --target native "benchmarks/${bench}/gobln.gob" -o "build/${bench}/gobln"
done

# 全ベンチマークを実行（既定動作）
./run_bench.sh all

# 単一ベンチマークを実行
./run_bench.sh fib
./run_bench.sh nqueen
```

`run_bench.sh` は引数にベンチマーク名を取るか `all`（省略時も `all`）を取り、
ベンチマークごとに各バイナリの stdout を `benchmarks/<name>/expected.txt` と
`diff -u` で検証し、不一致があれば即座に失敗します。検証後に `hyperfine` を

```sh
hyperfine --warmup 3 --runs 10 --export-markdown "build/<name>/result.md" --export-json "build/<name>/result.json"
```

の条件で実行し、ベンチマークごとの `build/<name>/result.md` と `build/<name>/result.json` を出力します。
コマンド名は `"Rust (rustc -C opt-level=3)"`、`"OCaml (ocamlopt)"`、`"Gobln (gob --target native)"` です。
