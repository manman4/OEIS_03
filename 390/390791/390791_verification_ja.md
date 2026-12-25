# A390791 の検証マップ

[数学的証明](390791_method_ja.md) · [Lean の実行方法](A390791Lean/README.md) · [English](390791_verification.md)

## グラフをどう表すか

数学的証明では各道の両端をたどる。Lean では同じ接続関係を、選択した辺を横切らない頂点集合で記録する。これにより、途中の閉路と最終的な連結性を同じ条件で扱える。

列の添字は右端を0とし、左に行くほど大きくなる。列を右に追加すると既存の添字は1ずつ増える。各列は、サイクルの4辺と右への4辺をそれぞれ選ぶ二つのマスクで表す。最も右の列では、右へのマスクを行3の補助辺だけに固定する。`edgeEncoding` は、この固定によって自由に選べる辺が増減しないことを示す。

`Hamiltonian` は、格子の全頂点で次数条件を満たし、始点を含まず選択辺を横切らない頂点集合が空集合しかないことを要求する。これは連結な全域辺集合によるハミルトン路の定義である。頂点列としての道との間の変換を別途実装する必要はない。

## 部分グラフの接続関係

始点を含まない非空の頂点集合で、選択辺の両端が常に同じ側にあるものを考える。切断面に出る辺のうち、この集合に属する頂点から出る行を記録したものが `Mark` である。

- $`A_i`$ ではこのような非空集合は存在しない。
- $`B_{ij}`$ では、始点から切り離された道の両端に対応する2行が唯一のマークになる。
- 空マスクがマークになれば、すでに外部とつながる手段のない非空成分がある。以後の列をすべて集合の外に置けば同じ分離が残る。

`mark_push` は、新しい列の頂点集合を左側の集合と貼り合わせられるための必要十分条件を示す。`exhaustive` は、入力16状態、列内の16マスク、右への16マスクの全4096通りについて `Contract` をカーネルで検証する。次数に違反する場合は遷移を拒否し、次数を満たす場合は分離の証拠または次状態の正確なマークを検証する。

## 証明の対応

| 対象 | Lean モジュール | 主な定義・定理 |
|---|---|---|
| グラフ、次数、カット、個数 | [Definitions](A390791Lean/A390791Lean/Definitions.lean) | `Drawing`、`degrees`、`Cut`、`Hamiltonian`、`a` |
| 補助辺と元の条件の同値性 | [Hamiltonian](A390791Lean/A390791Lean/Hamiltonian.lean) | `degree_iff`、`cut_iff`、`padding` |
| 右に1列追加 | [Frontier](A390791Lean/A390791Lean/Frontier.lean) | `valid_push`、`closed_push`、`boundary_push` |
| 連結性と分離の保存 | [Connectivity](A390791Lean/A390791Lean/Connectivity.lean) | `mark_push`、`dead_push`、`path_iff` |
| 局所条件から全体の状態へ | [Transitions](A390791Lean/A390791Lean/Transitions.lean) | `Live`、`Contract`、`extend` |
| 全遷移の検査と列数に関する帰納法 | [Enumeration](A390791Lean/A390791Lean/Enumeration.lean) | `exhaustive`、`invariant`、`accepted` |
| 反転による集約と偶奇の交替 | [Symmetry](A390791Lean/A390791Lean/Symmetry.lean) | `advance_odd`、`advance_even` |
| 2列分の作用 | [Transfer](A390791Lean/A390791Lean/Transfer.lean) | `product_PQ`、`double_step`、`dual`、`dist` |
| グラフの個数と行列の成分 | [Counting](A390791Lean/A390791Lean/Counting.lean) | `sum_outgoing`、`total_succ`、`counts`、`path_count` |
| 和と差の2系統 | [Reduction](A390791Lean/A390791Lean/Reduction.lean) | `symmetric`、`antisymmetric`、`S_rec`、`D_rec`、`split_count` |
| 形式的べき級数 | [GeneratingFunction](A390791Lean/A390791Lean/GeneratingFunction.lean) | `series_S`、`series_D`、`shifted`、`rational_identity`、`gf_fraction` |
| 初期値と漸化式 | [Recurrence](A390791Lean/A390791Lean/Recurrence.lean) | `initial`、`recurrence` |
| 主定理と表現の補足 | [Main](A390791Lean/A390791Lean/Main.lean) | `generating_function`、`edgeEncoding`、`outgoing_unique`、`live_width` |
| 公理監査 | [AxiomAudit](A390791Lean/A390791Lean/AxiomAudit.lean) | `#print axioms` |

## 行列と添字

行列は5成分のベクトルへの作用として定義する。`advance` は終端の重みを1列前に引き戻す。各組に共通な任意の重みについて、全状態を展開して $`P,Q`$ の作用と一致することを示す。同じ遷移先を与える異なる辺選択は別々に加算する。`dist k` は $`T^k`$ の第1行であり、$`2n+2`$ 列の答えは `dist (n+1)` の第2成分である。

`shifted` は $`2X A(X)=S(X)-D(X)`$ を係数ごとに証明する。$`X`$ 倍の単射性を使って添字を調整し、最後に定数項が1である分母の逆元を使う。

## 検算の範囲

[Python の独立検算](390791_proof.py) は、連結成分を直接併合する方法で遷移を作り、[既存の201項](b390791.txt) と照合する。主定理はすべての $`n\ge 0`$ に対して成り立ち、Python や既存データの正しさを仮定しない。Python、Graphillion、PARI/GP 自体の実装検証は対象外である。
