# A306646 の素数可除性 — Lean 4 形式化

[A306646](https://oeis.org/A306646) の第 $`k`$ 列（$`k \ge 1`$）は、母関数

```math
\frac{k+1-x^k}{1-x^k-x^{k+1}}
```

の係数列です。このプロジェクトでは、OEIS に記載された有限和表示を定義として、次を Lean 4 と Mathlib で証明します。

```lean
theorem prime_dvd_a306646 {p k : ℕ}
    (hp : Nat.Prime p) (hk : 2 ≤ k) :
    p ∣ a306646 p k
```

つまり、$`p`$ が素数で $`k \ge 2`$ ならば、次が成り立ちます。

```math
p \mid A(p,k).
```

次の2つの補足も証明しています。

- `a306646_eq_zero_of_lt` は $`0 \lt n \lt k`$ ならば $`A(n,k)=0`$ となることを示します。素数 $`p \lt k`$ の場合も含みます。
- `a306646_one_mod_prime` は素数 $`p`$ について $`A(p,1)\equiv 1\pmod p`$ を示します。したがって主定理の条件 $`k \ge 2`$ は外せません。

## 形式化の範囲

`Definitions.lean` の `a306646` は、$`n \gt 0`$ に対する係数公式

```math
A(n,k) = \sum_{j=1}^{\lfloor n/k\rfloor} \frac{n\binom{j}{n-kj}}{j}
```

を自然数上で定義しています。`CoefficientFormula.lean` では、和の範囲内の各 $`j`$ について

```math
j\mid n\binom{j}{n-kj}
```

を証明しているため、Lean の自然数除算が切り捨てを起こしていないことも形式的に保証されます。

このプロジェクトが形式化するのは、上の有限和表示から素数可除性を導く部分です。母関数から有限和表示を導く代数計算そのものは形式化していません。

## ファイル

- `A306646Lean/Definitions.lean` — 係数公式による配列と各項の定義
- `A306646Lean/CoefficientFormula.lean` — 各項の完全除算と空和の場合の証明
- `A306646Lean/PrimeDivisibility.lean` — 素数可除性と第1列の剰余の証明
- `A306646Lean/Main.lean` — 公開定理の入口
- `A306646Lean/AxiomAudit.lean` — 使用公理の監査

すべてのプロジェクト内参照は相対パスなので、`A306646Lean` ディレクトリ全体を別の場所へ移動しても利用できます。

## 検証方法

Lean 4.27.0 と Mathlib 4.27.0 を使用します。

数列のディレクトリ `306/306646` から `cd A306646Lean` で `lakefile.toml` のあるディレクトリに移動します。初回は必要なキャッシュを取得します。

```sh
lake exe cache get \
  Mathlib.Algebra.BigOperators.Ring.Finset \
  Mathlib.Data.Nat.GCD.Basic \
  Mathlib.Data.Nat.Prime.Basic \
  Mathlib.Order.Interval.Finset.Nat
```

次のコマンドで証明をビルドし、5つの定理の公理依存を表示します。依存関係に変更がなければ、2回目以降はこのコマンドだけで検証できます。

```sh
lake build +A306646Lean.AxiomAudit
```

証明には `sorry` とカスタム公理を使用していません。公理監査には Lean/Mathlib が通常使用する `propext`、`Classical.choice`、`Quot.sound` が表示されます。
