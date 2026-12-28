# A397205Lean

[397205_01.cpp](../397205_01.cpp) で使う数学的な帰着を Lean 4 で検証する。対象は、集合 `{1,...,n}` の部分集合 S, T のうち、順序対 (s,t) から積 st への写像が単射となるものについての `|S| * |T|` の最大値である。

## ビルド

このディレクトリで実行する。Lean と Mathlib は v4.27.0。

```sh
lake exe cache get \
  Mathlib.Data.Finset.Powerset \
  Mathlib.Data.Finset.Prod \
  Mathlib.Data.Finset.Max \
  Mathlib.Order.Interval.Finset.Nat \
  Mathlib.Data.Nat.Prime.Basic \
  Mathlib.Data.Nat.GCD.Basic \
  Mathlib.Tactic.Linarith \
  Mathlib.Tactic.Ring &&
lake build +A397205Lean.AxiomAudit
```

依存関係の準備後は `lake build` で証明をビルドできる。公理依存も確認する場合は `lake build +A397205Lean.AxiomAudit` を使う。

## 証明の範囲

- `Definitions` と `Bounds` で最大値の達成、単調性、上下界と未使用の元を考慮した上界を示す。
- `Normalize`、`Singles`、`Representatives` で n/2 より大きい素数を共通元に固定し、残りの大きな素数の配分と左右の対称性を扱う。
- `Flags`、`Masks`、`Core` では、比の4方向、128ビット上の禁止フラグの変換、分子の大きい比を省略する条件を示す。
- `Partition` は試し割りによる素数の列挙、倍数の除去、7の倍数の分割と77・91の所属を扱う。
- `Groups` と `Collisions` で同じ積を与える2組の因子の所属群が順序を除いて一致することを示す。`Ratios` と `Reduced` は衝突の比による表現と既約比を扱う。
- `Search` の定理 `A397205Lean.reduced_maximum`は、2 ≤ n ≤ 97 について、共通素数と左右の向きを固定し、群ごとの衝突検査を課した候補にも最大値を達成するものがあることを示す。
- `FortyNine`、`Bridge`、`Seven` で49を追加する際の内部衝突の必要十分条件、98で規則を延長できない例、外側の群でも現れ得る比を扱う。
- `Candidates` と `Frontier` は49の配置による利得、上界による打ち切り、左右の個数に基づいて代表を選ぶ手順の補題を含む。

## 外部計算との境界

有限探索と具体的な積の検査は C++ が行う。現段階ではビット表現、動的計画法、上界表、キャッシュを含む探索全体と上記の帰着との接続は未完了である。C++ が出力した各項の最大性や、並列処理・ファイル出力を含む実装全体の正しさは保証していない。
