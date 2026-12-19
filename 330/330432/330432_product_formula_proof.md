# A330432 の積公式の証明

## 1. 定義と結論

$`[n] = \{1,2,\ldots,n\}`$ とする。A330432 は、$`[n]`$ の置換

```math
\sigma=(\sigma(1),\sigma(2),\ldots,\sigma(n))
```

で

```math
k\sigma(k)\geq n\qquad(1\leq k\leq n)
```

を満たすものの個数 $`a(n)`$ である。

結論は

```math
\boxed{\displaystyle a(0)=1,\qquad a(n)=\prod_{k=1}^{n} \bigl(n-k+2-\lceil\frac{n}{k}\rceil\bigr) \quad(n\geq1)}
```

である。以下、この公式を定義から証明する。

## 2. 各位置で許される値

$`n \geq 1`$ を固定する。位置 $`k`$ における条件は

```math
k\sigma(k)\geq n
```

である。ここで $`k \geq 1`$ だから $`k`$ は正であり、
両辺を $`k`$ で割ると

```math
\sigma(k)\geq\frac{n}{k}
```

を得る。さらに $`\sigma(k)`$ は整数なので、これは

```math
\sigma(k)\geq\lceil\frac{n}{k}\rceil
```

と同値である。

そこで、位置 $`k`$ で許される値の集合を

```math
A_k=\bigl[\lceil\frac{n}{k}\rceil,n\bigr]\cap\mathbb{Z}
```

と定める。このとき

```math
|A_k|=n-\lceil\frac{n}{k}\rceil+1.
```

したがって、求める置換は

```math
\sigma(k)\in A_k\qquad(1\leq k\leq n)
```

を満たす置換にほかならない。

## 3. 許容集合は入れ子になる

$`k`$ が増加すると $`n/k`$ は減少するので、

```math
\lceil\frac{n}{k+1}\rceil \leq \lceil\frac{n}{k}\rceil.
```

よって

```math
A_1\subseteq A_2\subseteq\cdots\subseteq A_n.
```

この入れ子構造が積公式の本質である。

## 4. 位置を順番に埋める

位置 $`1,2,\ldots,n`$ をこの順に埋める。

位置 $`k`$ を埋める直前に、位置 $`1,\ldots,k-1`$ には相異なる
$`k-1`$ 個の値がすでに入っているとする。各 $`i \lt k`$ について

```math
\sigma(i)\in A_i\subseteq A_k
```

だから、使用済みの $`k-1`$ 個の値はすべて $`A_k`$ に属している。

したがって、位置 $`k`$ で選べる未使用の値の個数は、どの有効な
部分置換から出発したかによらず

```math
|A_k|-(k-1)
```

である。$`|A_k|`$ を代入すると

```math
\begin{aligned} |A_k|-(k-1) &=n-\lceil\frac{n}{k}\rceil+1-(k-1)\\ &=n-k+2-\lceil\frac{n}{k}\rceil. \end{aligned}
```

従って乗法原理により、すべての位置を埋める方法の総数は

```math
\prod_{k=1}^{n} \bigl(n-k+2-\lceil\frac{n}{k}\rceil\bigr)
```

である。

この構成では各位置に許容集合から値を選び、同じ値を二度選ばない。
$`n`$ 個の位置を埋め終わると $`[n]`$ の
$`n`$ 個の値をすべてちょうど一度使っているので、
得られる列は確かに $`[n]`$ の置換である。
逆に、条件を満たす置換は位置を順に読むことでこの構成から一意に
得られる。

したがって過不足も重複もなく、積公式が証明された。

## 5. 各因子が正であること

$`1\leq k\leq n`$ とする。
$`A_k`$ は少なくとも

```math
[n-k+1,n]\cap\mathbb{Z}
```

を含む。実際、この集合の最小値 $`n-k+1`$ について

```math
\begin{aligned} k(n-k+1)-n &=kn-k^2+k-n\\ &=(k-1)(n-k)\\ &\geq0 \end{aligned}
```

だからである。従って $`|A_k| \geq k`$ であり、

```math
|A_k|-(k-1)\geq1.
```

よって積のすべての因子は正整数である。$`k\leq n`$ でもあるので、
Lean で各因子を自然数の引き算で計算しても、整数の引き算で計算しても同じ値になる。

また、各位置 $`k`$ に $`n-k+1`$ を置く逆順置換

```math
(n,n-1,\ldots,1)
```

も条件を満たす。

## 6. 両端の値

以下では $`n\geq1`$ とする。

### $`\sigma(1) = n`$

位置 1 では

```math
\sigma(1)\geq\lceil\frac{n}{1}\rceil=n.
```

一方 $`\sigma(1) \leq n`$ なので、

```math
\boxed{\sigma(1)=n}.
```

これは $`A_1 = \{n\}`$ と同じことである。

### $`\sigma(n) = 1`$

値 1 を位置 $`k`$ に置けるための条件は

```math
k\cdot1\geq n.
```

$`1\leq k\leq n`$ の範囲では、これは
$`k = n`$ の場合にのみ成立する。
置換は値 1 を必ず一度使うので、

```math
\boxed{\sigma(n)=1}.
```

従って、OEIS のコメントにある $`\sigma(1)=n`$ と $`\sigma(n)=1`$ はともに定義から従う。

## 7. $`n = 0`$ と OFFSET

$`n = 0`$ の場合、空集合の置換は空置換ただ一つであり、
条件の添字範囲も空である。従って

```math
a(0)=1.
```

積公式の右辺も空積を 1 と定めれば $`n = 0`$ にそのまま
拡張できる。よって A330432 の OFFSET 0 と初項
$`a(0) = 1`$ は整合している。

$`n = 1`$ では因子は

```math
1-1+2-\lceil\frac{1}{1}\rceil=1
```

であり、$`a(1) = 1`$ となる。

## 8. $`n=5`$ の例

各位置で残る選択肢数は

```math
\begin{array}{c|c|c|c} k & \lceil 5/k\rceil & |A_k| & |A_k|-(k-1)\\ \hline 1 & 5 & 1 & 1\\ 2 & 3 & 3 & 2\\ 3 & 2 & 4 & 2\\ 4 & 2 & 4 & 1\\ 5 & 1 & 5 & 1 \end{array}
```

なので

```math
a(5)=1\cdot2\cdot2\cdot1\cdot1=4.
```

これは A330432 の値 $`a(5)=4`$ と一致する。

## 9. 実装との対応

`330432_01.c` では、各 $`k`$ に対し、整数除算の商と余りから $`\lceil n/k\rceil`$ を求める。

```c
const int quotient = n / k;
const int ceiling = quotient + (n % k != 0 ? 1 : 0);
const int factor = n - k + 2 - ceiling;
```

積の初期値を 1 とし、各因子を順に掛ける。積を求めるための乗算は $`n`$ 回で、
置換を列挙する必要はない。積が機械整数の範囲を超えても厳密に保持できるよう、
基数 $`10^9`$ の可変長非負整数を使っている。

## 10. 結論

A330432 の定義を満たす置換の個数は、許容集合の入れ子構造により

```math
\boxed{\displaystyle a(0)=1,\qquad a(n)=\prod_{k=1}^{n} \bigl(n-k+2-\lceil\frac{n}{k}\rceil\bigr) \quad(n\geq1)}
```

で厳密に与えられる。

[Lean による証明と検証方法](A330432Lean/README.md) · [OEIS A330432](https://oeis.org/A330432)
