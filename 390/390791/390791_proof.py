"""Independent component-based check of A390791. Only the standard library is needed.

Run with python3 -B 390791_proof.py. No Lean theorem depends on this script.
Rows are numbered 1..4. State (i, 0) is A_i, and (i, j) is B_ij.
"""
from collections import Counter
from itertools import product
from pathlib import Path

ROWS = {1, 2, 3, 4}
CYCLE = ((1, 2), (2, 3), (3, 4), (4, 1))
EVEN = (((1, 0),), ((3, 0),), ((1, 2), (1, 4)), ((3, 2), (3, 4)), ((2, 4), (4, 2)))
ODD = (((2, 0), (4, 0)), ((1, 3),), ((3, 1),), ((2, 1), (4, 1)), ((2, 3), (4, 3)))


def transitions(state):
    i, j = state
    incoming = ROWS - {j} if j else {i}
    for bits in product((0, 1), repeat=4):
        chosen = [e for e, bit in zip(CYCLE, bits) if bit]
        degree = {r: int(r in incoming) + sum(r in e for e in chosen) for r in ROWS}
        if any(d not in (1, 2) for d in degree.values()):
            continue
        outgoing = {r for r in ROWS if degree[r] == 1}
        # Contract the earlier paths to edges. Label 0 is the source.
        edges = [(0, i)]
        if j:
            edges.append(tuple(sorted(incoming - {i})))
        component = [{x} for x in range(5)]
        for u, v in edges + chosen:
            if component[u] == component[v]:
                break
            merged = component[u] | component[v]
            for x in merged:
                component[x] = merged
        else:
            root, = outgoing & component[0]
            if len(outgoing) == 1:
                yield root, 0
            else:
                missing, = ROWS - outgoing
                yield root, missing


def matrix(source, target, moves):
    result = []
    for group in source:
        rows = set()
        for s in group:
            row = tuple(sum(moves[s][t] for t in part) for part in target)
            if sum(row) != sum(moves[s].values()):
                raise ValueError(f"unexpected transition from {s}")
            rows.add(row)
        if len(rows) != 1:
            raise ValueError(f"reflection mismatch for {group}")
        result.append(rows.pop())
    return result


def main():
    moves = {s: Counter(transitions(s)) for g in EVEN + ODD for s in g}
    p = matrix(EVEN, ODD, moves)
    q = matrix(ODD, EVEN, moves)
    transfer = [tuple(sum(x*y for x, y in zip(row, col)) for col in zip(*q)) for row in p]
    print("P =", p)
    print("Q =", q)
    print("T =", transfer)

    data = Path(__file__).with_name("b390791.txt").read_text(encoding="utf-8")
    table = [tuple(map(int, line.split())) for line in data.splitlines()
             if line.strip() and not line.lstrip().startswith("#")]
    if len(table) != 201:
        raise ValueError("expected n = 0..200")
    weights = Counter({(1, 0): 1})
    v = (1, 0, 0, 0, 0)
    values = []
    for n, (index, expected) in enumerate(table):
        for _ in range(2):
            new = Counter()
            for s, count in weights.items():
                for t, mult in moves[s].items():
                    new[t] += count * mult
            weights = new
        v = tuple(sum(x*y for x, y in zip(v, col)) for col in zip(*transfer))
        values.append(weights[3, 0])
        coeff = sum(c * values[n-j] for j, c in enumerate((1, -21, 26, -44, 8)) if j <= n)
        if index != n or not expected == v[1] == values[-1]:
            raise ValueError(f"count mismatch at n = {n}")
        if coeff != ((6, -26, -4)[n] if n < 3 else 0):
            raise ValueError(f"coefficient mismatch at n = {n}")
    print("Verified all 201 entries, n = 0..200.")


if __name__ == "__main__":
    main()
