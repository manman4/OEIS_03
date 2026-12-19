# A306646 の素数による整除性

[A306646](https://oeis.org/A306646) を、第 $`k`$ 列（$`k \ge 1`$）の母関数が

```math
\frac{k+1-x^k}{1-x^k-x^{k+1}}
```

である配列 $`A(n,k)`$ とする。

## 定理

$`p`$ が素数、$`k \ge 2`$ ならば

```math
p \mid A(p,k).
```

## 証明

A306646 には、$`n \gt 0`$ に対して次の公式がある。

```math
A(n,k) = \sum_{j=1}^{\lfloor n/k\rfloor} \frac{n\binom{j}{n-kj}}{j}.
```

$`n=p`$ として $`p`$ を和の外に出すと、

```math
A(p,k) = p\sum_{j=1}^{\lfloor p/k\rfloor} \frac{\binom{j}{p-kj}}{j}.
```

$`k \ge 2`$ なので、和に現れるすべての $`j`$ は

```math
1 \le j \le \lfloor p/k\rfloor \le \lfloor p/2\rfloor \lt p
```

を満たす。したがって各分母 $`j`$ は法 $`p`$ で可逆である。右辺の和は
$`p`$ 進整数であり、その外側に因子 $`p`$ があるから

```math
A(p,k) \equiv 0 \pmod p.
```

$`p \lt k`$ の場合は和が空で $`A(p,k)=0`$ となるため、この場合にも結論は成立する。

一方、$`k=1`$ では $`1\le j\lt p`$ の各項に同じ議論が適用できる。
最後の $`j=p`$ の項は外側の因子 $`p`$ を含めて $`p\binom{p}{0}/p=1`$ なので、
$`A(p,1)\equiv 1\pmod p`$ となる。したがって仮定 $`k\ge 2`$ は必要である。
