# A397205Lean

[397205_01.cpp](../397205_01.cpp) で使う数学的な帰着を Lean 4 で検証する。対象は、集合 `{1,...,n}` の部分集合 S, T のうち、順序対 (s,t) から積 st への写像が単射となるものについての `|S| * |T|` の最大値である。

## ビルド

このディレクトリで実行する。Lean と Mathlib は v4.27.0。

```sh
lake exe cache get \
  Mathlib.Data.Finset.Powerset \
  Mathlib.Data.Finset.Prod \
  Mathlib.Data.Finset.Max \
  Mathlib.Data.Finset.Lattice.Fold \
  Mathlib.Data.List.Nodup \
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
- `Search` の定理 `A397205Lean.reduced_maximum` は、2 ≤ n ≤ 97 について、共通素数と左右の向きを固定し、群ごとの衝突検査を課した候補にも最大値を達成するものがあることを示す。
- `FortyNine`、`Bridge`、`Seven` で49を追加する際の内部衝突の必要十分条件、98で規則を延長できない例、外側の群でも現れ得る比を扱う。
- `Candidates` と `Frontier` は49の配置による利得、上界による打ち切り、左右の個数に基づいて代表を選ぶ手順の補題を含む。
- `Words`、`Pop`、`Witness` は64ビットずつの計数、最小元を取り除く走査、範囲検査と積の重複検査を扱う。範囲と重複の検査に合格した証人の評価値は下界になる。
- `Submasks` と `Options` で左右が交わらない配置の列挙と、各群で許容される配置の抽出を示す。
- `Capacity`、`Chunks`、`Skipped` は中心部分の要素数と訪問数の上限、先行する位置を8ビットずつ参照する表、スキップによる上界を扱う。
- `Allocation`、`Profiles`、`Rows`、`Stages`、`Saved`、`Budget` は単独の素数の配分と、禁止情報を一部だけ使う緩和問題の表を扱う。到達値の実現性と最大性、添字の範囲、各群の処理直前に保存する表の意味を示す。
- `Index`、`Relaxation`、`Storage` は上界表の連続した添字、未決定の元と49の配置による上界、16ビットへの変換を扱う。
- `Keys` と `Incumbent` はキーの単射性、暫定最大値と証人の更新、上界による打ち切りを扱う。
- `Products` では7の倍数の群の係数積の記録と、他の群との照合用に作る表を扱う。
- `Features` と `Profile` は比の表を前提に、同じ側と異なる側の比を4種類のビットにまとめる処理を示す。
- `Levels` と `Reuse` は通常群の係数範囲の包含関係、禁止情報の絞り込み、同じ段階でキャッシュを再利用できる条件を扱う。
- `Slots`、`Sizes`、`Lookup` は既約比の列挙順、表のサイズ、各倍数の組に対応するビットを扱う。`Extra`、`ExtraBits`、`Absent` では、通常の表にない中心部分の同側比と、群間の検査で省ける比を区別する。
- `Low` と `Early` は低位の比と早期処理の対象を扱う。`Projection`、`FullPath`、`StageBounds` は実際の経路を緩和問題の表へ写し、候補の評価値を上から抑える。
- `Lanes`、`Mixed`、`Joining`、`JoinTest` では、素因数で分離できる2群を結合するときの積の衝突を、4方向の比の検査に帰着する。`Branch49`、`Visible`、`Inside49` は49の配置と、通常群で参照される比を扱う。
- `Compress`、`Tail`、`TailKey` は、後続群の候補を左右の要素数で絞る再帰と、禁止情報を絞ったキャッシュの再利用を扱う。
- `Collect`、`TailPass`、`Realize`、`FinishMove`、`Combine`、`Schedule`、`ExactTail` では、通常群と末尾の単独素数を実際に結合する。`Tail.complete` は各許容配置に対して左右のサイズがともに元以上の代表が残ることを示す。
- `Generate`、`Prefix`、`Decompose`、`Divide`、`Reassemble`、`NoSeven` で、候補生成と元の集合との対応を示す。`Tail.no_seven` は n < 49 で、通常群のマスクが各素数の倍数全体を表すとき、中心部分を固定した正規化済みの任意の配置に対し、両側の要素数で劣らない許容な結合を得る。
- `NewRatio`、`VisitBits`、`VisitTest`、`Delta`、`Update`、`VisitLinks` は、中心部分に1個の元を追加したときの比と衝突検査を扱う。
- `Register`、`VisitState`、`VisitBound`、`Track`、`Choices`、`Prune`、`Walk` は、中心部分の走査で元を左に置く、右に置く、使わないという選択を追跡し、対称性と上界による枝刈りを正当化する。
- `Seen`、`Cached`、`LinkPath`、`Complete`、`CombineEarly` は、後続群の再帰探索での上界、再訪判定、末尾の候補への接続を扱う。
- `Crossing`、`MixedUnion`、`BridgeRows`、`Add49`、`Hidden`、`Forbidden`、`Observable` は、中心部分と7の倍数をまたぐ比や、49の追加で生じる比のうち、通常群の選択に影響するものを特定する。
- `Residual`、`RealPath`、`Separate`、`Split`、`Permission`、`Route`、`Extend` は、任意の正規化済みの解から後続群の選択を復元し、中心部分の枝刈りに用いる上界を適用できることを示す。
- `Guard`、`Prices`、`Finish`、`Connect` は、固定した中心部分からの評価を扱う。49 ≤ n ≤ 76 では通常群の処理後に49の置き場所を決められる。77 ≤ n ≤ 97 では先に49の配置を決めて禁止情報を更新する。
- [Guard.lean](A397205Lean/Guard.lean) の `placement_iff` は、中心部分と7の群を合わせた左右の集合がすでに積の相異性を満たすとき、積マスクの検査と、その範囲内で49を追加できることの同値性を左右それぞれについて示す。外側の群との衝突は別途検査する。
- [TableStorage.lean](A397205Lean/TableStorage.lean) は、各群の選択肢から作った整列済みの行について、群の互いに素な分割から左右それぞれの個数を抑える。`bound_short`、`shortlist_short`、`early_short` は、n ≤ 97 で上界表と候補表の値を16ビット符号なし整数に変換しても値が変わらないことを示す。49の配置決定後は、決定済みの集合に含めて数える。

## 外部計算との境界

[Certificate.lean](A397205Lean/Certificate.lean) で、有限計算と最大値の関係をまとめる。以下の定理は `A397205Lean.SearchProof` 名前空間にある。

- `upper_of_evaluation` は、縮約した探索の評価記録 `Evaluation n best` から `a n ≤ best` を導く。記録には表の構成条件、根からの分岐と打ち切りの比較、末端での候補評価が含まれる。
- `exact_value` は、n = 1 の直接計算、または 2 ≤ n ≤ 97 の探索評価と証人の検査から `a n = best` を導く。証人について左右の要素数の積、元の範囲、全ての積が相異なることを検査する。
- `sequence` は、上限が97以下で各項の `Checked` が成り立つとき、1から上限までの値を順に並べた列が定義による列と一致することを示す。

各 n の探索と証人検査は C++ が行う。Lean のビルドでは各 n の評価記録を生成・照合しない。数値だけを収めた b-file からは `Checked` を導けない。C++ の実行、並列処理、ファイルへの書き込みは形式検証の範囲外である。
