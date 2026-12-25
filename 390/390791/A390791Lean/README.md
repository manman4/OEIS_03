# A390791Lean

[数学的証明](../390791_method_ja.md) · [検証マップ](../390791_verification_ja.md) · [Proof](../390791_method.md) · [Verification map](../390791_verification.md)

[OEIS A390791](https://oeis.org/A390791) の予想母関数を、$`C_4 \square P_{2n+2}`$ の指定された二頂点を結ぶハミルトン路の個数から証明する。Lean と Mathlib はともに 4.27.0 に固定している。

## 検証方法

このディレクトリで次を実行する。初回は Lake が依存パッケージを取得するため、ネットワーク接続が必要になる場合がある。

```sh
lake build &&
lake env lean A390791Lean/AxiomAudit.lean
```

`A390791Lean.lean` は `Main.lean` を通じて証明全体を読み込む。公理監査は別に実行する。主定理の依存公理は `propext`、`Classical.choice`、`Quot.sound` である。

## 主定理

[Main.lean](A390791Lean/Main.lean) の名前空間 `A390791` で、次を証明する。

```lean
theorem generating_function :
    (PowerSeries.mk (fun n => (a n : ℚ))) =
      2*(3 - 13*X - 2*X^2) * (1 - 21*X + 26*X^2 - 44*X^3 + 8*X^4)⁻¹
```

`a n` は [Definitions.lean](A390791Lean/Definitions.lean) で、端点の次数が1、他の頂点の次数が2である連結全域部分グラフの個数として定義する。連結性は、始点を含まず選択辺を横切らない頂点集合が空集合に限られることとして表す。両端が指定されているので、各辺集合に対応する始点から終点への道は一意である。

- `accepted` がグラフの条件と最終状態の同値性を証明する。
- `path_count` がこの個数と転送行列の $`n+1`$ 乗の第1行第2列を結ぶ。
- `rational_identity` は分母を掛けた形の等式、`generating_function` は有理数係数の形式的べき級数での等式を与える。
- `initial` と `recurrence` は初期4項と全ての自然数に対する漸化式を与える。減算には整数を使う。

## 独立検算

```sh
python3 -B ../390791_proof.py
```

Python の標準ライブラリだけを使い、連結成分を追跡して1列分の遷移を再構成する。16状態の計算、5状態の計算、既存の `b390791.txt` の201項、母関数に分母を掛けた係数を照合する。Lean の定理はこのプログラム、b-file、外部の有限検査結果のいずれも仮定しない。
