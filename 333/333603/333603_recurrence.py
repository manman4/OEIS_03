"""Certify the A333603 recurrence with an integer transfer matrix."""
from argparse import ArgumentParser
from collections import defaultdict
from pathlib import Path

HEIGHT = 7
NORTH, SOUTH = HEIGHT, HEIGHT + 1
START = ((0, NORTH), (HEIGHT - 1, SOUTH))
FINISH = ((NORTH, SOUTH),)
LAG = (
    85, -1932, 20403, -116734, 386724, -815141,
    1251439, -1690670, 2681994, -4008954, 3390877, -1036420,
    -178842, 92790, 17732, -5972, 1728, 144,
)
REFERENCE = (
    1, 32, 1584, 88418, 4999752, 283163450, 16039767268,
    908585449166, 51467614908516, 2915428131919456,
    165146980589118258, 9354895388703582168, 529916244425510621368,
    30017569886372177468776, 1700371542421991554910438,
    96319035592388073867700014, 5456076149237165677047910650,
    309064213145305429006929208390,
)


def transitions(state):
    """Map each successor pairing to its number of vertical edge choices."""
    incoming = {v for pair in state for v in pair if v < HEIGHT}
    result = defaultdict(int)
    for mask in range(1 << (HEIGHT - 1)):
        vertical = [(r, r + 1) for r in range(HEIGHT - 1) if mask >> r & 1]
        degree = [int(r in incoming) for r in range(HEIGHT)]
        for u, v in vertical:
            degree[u] += 1
            degree[v] += 1
        if any(d not in (1, 2) for d in degree):
            continue
        parent = list(range(HEIGHT + 2))

        def root(u):
            while parent[u] != u:
                u = parent[u]
            return u

        # Each old pairing represents an existing path. A redundant union
        # would close a cycle in the processed part of the grid.
        for u, v in (*state, *vertical):
            p, q = root(u), root(v)
            if p == q:
                break
            parent[p] = q
        else:
            groups = defaultdict(list)
            for u in [r for r, d in enumerate(degree) if d == 1] + [NORTH, SOUTH]:
                groups[root(u)].append(u)
            if len(groups) != len({root(v) for v in range(HEIGHT + 2)}):
                raise RuntimeError("Component has no endpoint")
            if any(len(pair) != 2 for pair in groups.values()):
                raise RuntimeError("Component is not a path")
            successor = tuple(sorted(tuple(pair) for pair in groups.values()))
            result[successor] += 1
    return dict(result)


def reachable_states():
    """Close the state set under one-column transitions."""
    states = [START]
    where = {START: 0}
    rows = []
    for state in states:
        edges = []
        for successor, count in transitions(state).items():
            if successor not in where:
                where[successor] = len(states)
                states.append(successor)
            edges.append((where[successor], count))
        rows.append(edges)
    return rows, where[FINISH]


def advance(vector, rows):
    target = [0] * len(rows)
    for count, edges in zip(vector, rows):
        if count:
            for j, ways in edges:
                target[j] += ways * count
    return target


def advance_two(vector, rows):
    return advance(advance(vector, rows), rows)


def prove(rows, finish):
    unit = [1] + [0] * (len(rows) - 1)
    v = advance(unit, rows)
    vectors = [v]
    for _ in LAG:
        vectors.append(advance_two(vectors[-1], rows))
    residual = vectors[-1].copy()
    for lag, coeff in enumerate(LAG, 1):
        for i, value in enumerate(vectors[-1 - lag]):
            residual[i] -= coeff * value
    # The residual is P(M) applied to the starting row vector on the right.
    # Vanishing of the FINISH coordinate over this entire dimension
    # implies vanishing at every later step by Cayley-Hamilton.
    nonzero = sum(value != 0 for value in residual)
    for shift in range(len(rows)):
        if residual[finish] != 0:
            raise RuntimeError(f"Recurrence fails at n={len(LAG) + shift}")
        residual = advance_two(residual, rows)
    initial = [row[finish] for row in vectors[:-1]]
    return v, nonzero, initial


def direct_count(width):
    """Small grids only. Count walks by extending the current path."""
    height = HEIGHT
    goal = (height - 1) * width
    all_seen = (1 << (height * width)) - 1
    adj = []
    for i in range(height * width):
        r, c = divmod(i, width)
        adj.append([
            s * width + t
            for s, t in ((r - 1, c), (r + 1, c), (r, c - 1), (r, c + 1))
            if 0 <= s < height and 0 <= t < width
        ])

    def visit(v, seen):
        if v == goal:
            return int(seen == all_seen)
        return sum(visit(u, seen | (1 << u)) for u in adj[v] if not seen >> u & 1)

    return visit(0, 1)


def verify_values(vector, rows, finish, path):
    expected = REFERENCE
    if path is not None:
        data = []
        for line in path.read_text(encoding="utf-8").splitlines():
            line = line.split("#", 1)[0].strip()
            if not line:
                continue
            n, value = map(int, line.split())
            if n != len(data):
                raise ValueError(f"Expected index {len(data)}, got {n}")
            data.append(value)
        if tuple(data[:len(REFERENCE)]) != REFERENCE:
            raise ValueError("Saved file does not contain the expected prefix")
        expected = data
    for n, value in enumerate(expected):
        if vector[finish] != value:
            raise RuntimeError(f"Computed value disagrees at n={n}")
        vector = advance_two(vector, rows)
    return len(expected)


def main():
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("--compare", type=Path, metavar="BFILE",
                        help="compare every term in an existing b-file")
    args = parser.parse_args()
    rows, finish = reachable_states()
    vector, nonzero, initial = prove(rows, finish)
    print(f"Reachable states: {len(rows)}")
    print(f"Nonzero coordinates of the initial residual: {nonzero}")
    print(f"Recurrence verified for all n >= {len(LAG)}")
    print("Initial terms:", ", ".join(map(str, initial)))
    numerator = [a - sum(LAG[j - 1] * initial[n - j] for j in range(1, n + 1))
                 for n, a in enumerate(initial)]
    print("Numerator coefficients (ascending):", numerator)
    for width in (1, 3, 5):
        if direct_count(width) != REFERENCE[(width - 1) // 2]:
            raise RuntimeError(f"Direct walk count differs for width {width}")
    print("Direct walk counts agree for widths 1, 3 and 5")
    terms = verify_values(vector, rows, finish, args.compare)
    print(f"All {terms} reference terms agree (n=0..{terms-1})")


if __name__ == "__main__":
    main()
