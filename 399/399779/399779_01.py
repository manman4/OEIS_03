#!/usr/bin/env python3
"""A399779: maximum size a(n) of a set S in {1, ..., n} such that x does not
divide y*z for any x, y, z in S with x != y and x != z (y = z is allowed).

Usage:   python3 399779_01.py N [--workers W] [--search-seconds T] [--check K]
Needs:   Python 3.8+ with compatible OR-Tools and POSIX file locking.
Output:  b399779_01.txt in the working directory, with lines "n a(n)".
         Recompute from 1 to N. Compare the overlap with any existing table
         before extending it. A shorter run or a mismatch leaves it intact.
         Replace the file atomically only when a proved block extends it.
         The empty b399779_01.txt.lock file can remain between runs.

----------------------------------------------------------------------------
Mathematics of the reduction

Call a set C admissible if x does not divide y*z for x, y, z in C, x != y,
x != z.  Subsets of admissible sets are admissible.

(R) Reduction.  a(1) = 1, and for n >= 2

        a(n) = pi(n) + g(n),   g(n) = max over admissible sets C of composite
                                      numbers <= n of  |C| - |Q(C)|,

    where Q(C) is the set of primes dividing some element of C.
    Proof.  If |S| >= 2 then 1 is not in S (1 divides y*y).  Let S be
    admissible, replacing {1} by {2} if needed. Write P for its primes
    and C for its composites. A prime p in S divides no
    other y in S (else p | y*y), so P and Q(C) are disjoint and
    |S| <= pi(n) - |Q(C)| + |C|.  Conversely, for admissible C let P be the
    primes <= n outside Q(C); then P u C is admissible.  For x = p in P,
    p | y*z needs p | y or p | z, impossible for y, z != p.  For x in C, a
    factor y in P is coprime to x, so x | y*z gives x | z (then x | z*z with
    z in C - {x}, or x | 1 if z is in P too), which is impossible.

(M) Shape of a best set.  Among the sets attaining g(n) take one, C, of least
    size.  If some x in C has a prime p dividing no other element, then
    C - {x} has gain >= gain(C), against minimality.  So
    (M1) every prime of Q(C) divides at least two elements of C, and
    (M2) every element has Omega >= 3: x = p*q with p | y, q | z (y, z in
         C - {x}, possibly y = z) gives x | y*z, and x = p^2 gives x | y*y.
    For x != y in C let r = x / gcd(x, y).  Then x | y*z  <=>  r | z.
    (P) Pair rule.  x and y are not both in C if r is 1 or a prime, or if
        x | y^2 (or the same with x and y exchanged).  If r = p is prime,
        then p | x, so by (M1) some z != x in C has p | z, and x | y*z.
    (T) Triple rule.  If x, y are in C and (P) does not apply, then x is the
        only element of C divisible by r.
    Conversely (P) and (T) exclude every violation, since a forbidden
    z != x would be a second multiple of r. The model also imposes (M1),
    (M2) and the symmetry restrictions below to retain an optimum.
    (F) Filter.  A number c is removed from the candidates if for some prime
        p | c no other remaining candidate y with p | y is allowed with c by
        (P); by (M1) c cannot be in C.  This is repeated.

(S) Symmetry.  Let q be a prime outside Q(C) and q' > q a prime in Q(C).
    Exchanging the exponents of q and q' in every element maps x to
    x * (q/q')^v_q'(x) <= x; it is a bijection on exponent vectors that keeps
    divisibility, Omega and the gain.  Repeating this gives a least best set
    with
    (S1) Q(C) = {first k primes} for some k.
    For primes q > sqrt(n), the elements divisible by q are q*m with q not
    dividing m, and permuting such primes keeps everything except the bound
    <= n.  Give the set {m : q*m in C} with the largest maximum to the
    smallest such prime in Q(C), the next one to the next prime, and so on.
    Indeed, if a < b have cofactor maxima A < B, swapping the groups
    gives maxima a*B and b*A, both <= b*B <= n. Repeating gives
    (S2) for consecutive primes a < b with a > sqrt(n): if b*m is in C, then
         a*m' is in C for some m' >= m.
    The new sets are again least best sets, so (M), (P), (T), (F) still hold.

(J) Steps. Define g(1) = 0 by the empty composite set. For n >= 2,
    g(n-1) <= g(n) <= g(n-1) + 1: old composite sets remain available
    and removing n from C loses at most one unit of gain. At primes the
    composite pool is unchanged. Let J_v be the least n with g(n) >= v
    for v >= 1, or infinity if there is no such n. If a checked
    set shows g(m) >= v and the solver excludes gain >= v below
    m, then J_v = m, and a(n) = pi(n) + #{v : J_v <= n} for n >= 2.

Computation.  CP-SAT (OR-Tools) solves the model: Boolean x_c for each
candidate c, u_p for each prime, t_r for rule (T); the gain is
sum x - sum u.  Upper bounds come from the solver's optimality proofs.
Every set it returns is checked again here without the model: the whole set
S = C u {primes <= n outside Q(C)} is tested against the definition, and
|S| = pi(n) + gain is checked.
For each v the time-limited search minimizes the largest composite m
subject to gain >= v. This works even in the model built at N: for each
m <= N a least best set at m normalized by (S) survives (F) at N by
(M1) and (P), and primes > sqrt(N) are also > sqrt(m). Thus the model
keeps a witness up to m whenever g(m) >= v. Unless that search already
proves m minimal, the solver maximizes the gain at m - 1: a set of gain
>= v there has a smaller largest element and the step is repeated; otherwise
J_v = m is proved.  When no set of gain >= v is found, the gain at N itself is
maximized; if it is v - 1, the run is complete.
--check K also solves the original definition directly (all of 1..n, no
reduction) for n <= min(K, N) before saving those terms (slow beyond ~100).
----------------------------------------------------------------------------
"""
import argparse
import fcntl
import os
import re
import stat
import sys
import tempfile
import time
from math import gcd

try:
    from ortools.sat.python import cp_model
except ImportError:
    sys.exit("Error: OR-Tools is needed (pip install ortools)")

BFILE = "b399779_01.txt"
MAX_N = 100000


# ----------------------------------------------------------------------------
# Elementary number theory


class Numbers:
    def __init__(self, limit):
        self.spf = list(range(limit + 1))  # smallest prime factor
        i = 2
        while i * i <= limit:
            if self.spf[i] == i:
                for j in range(i * i, limit + 1, i):
                    if self.spf[j] == j:
                        self.spf[j] = i
            i += 1
        self.pi = [0] * (limit + 1)
        for k in range(2, limit + 1):
            self.pi[k] = self.pi[k - 1] + (self.spf[k] == k)

    def is_prime(self, m):
        return m >= 2 and self.spf[m] == m

    def factor(self, m):
        f = {}
        while m > 1:
            p = self.spf[m]
            f[p] = f.get(p, 0) + 1
            m //= p
        return f

    def big_omega(self, m):
        return sum(self.factor(m).values())


# ----------------------------------------------------------------------------
# Model for g(n)


def pair_conflict(num, x, y):
    """Rule (P): x and y are not both in a least best set."""
    d = gcd(x, y)
    r, s = x // d, y // d
    if r == 1 or s == 1 or num.is_prime(r) or num.is_prime(s):
        return True
    return (y * y) % x == 0 or (x * x) % y == 0


def candidates(num, n):
    """Numbers <= n with Omega >= 3 that survive the filter (F)."""
    pool = [c for c in range(8, n + 1) if num.big_omega(c) >= 3]
    while True:
        alive = set(pool)
        keep = [c for c in pool
                if all(any(y != c and y in alive and not pair_conflict(num, c, y)
                           for y in range(p, n + 1, p))
                       for p in num.factor(c))]
        if len(keep) == len(pool):
            return keep
        pool = keep


def build_model(num, n):
    cands = candidates(num, n)
    m = cp_model.CpModel()
    x = {c: m.NewBoolVar(f"x{c}") for c in cands}
    primes = sorted({p for c in cands for p in num.factor(c)})
    u = {p: m.NewBoolVar(f"u{p}") for p in primes}
    multiples = {p: [c for c in cands if c % p == 0] for p in primes}

    for c in cands:
        for p in num.factor(c):
            m.AddImplication(x[c], u[p])
            partners = [x[y] for y in multiples[p]
                        if y != c and not pair_conflict(num, c, y)]
            m.AddBoolOr([x[c].Not()] + partners)                    # (M1)
    for p in primes:
        m.AddBoolOr([u[p].Not()] + [x[c] for c in multiples[p]])
        m.Add(sum(x[c] for c in multiples[p]) >= 2 * u[p])          # (M1)

    t = {}

    def two_multiples(r):
        """t_r is 1 whenever at least two chosen elements are divisible by r."""
        if r not in t:
            mult_r = [c for c in cands if c % r == 0]
            t[r] = m.NewBoolVar(f"t{r}")
            m.Add(sum(x[c] for c in mult_r) <= 1 + len(mult_r) * t[r])
        return t[r]

    for a in cands:
        for b in cands:
            if a == b:
                continue
            if pair_conflict(num, a, b):                            # (P)
                if a < b:
                    m.AddBoolOr([x[a].Not(), x[b].Not()])
            else:                                                   # (T)
                r = a // gcd(a, b)
                m.AddBoolOr([x[a].Not(), x[b].Not(), two_multiples(r).Not()])

    for a, b in zip(primes, primes[1:]):                            # (S1)
        m.AddImplication(u[b], u[a])
    large = [p for p in primes if p * p > n]
    for a, b in zip(large, large[1:]):                              # (S2)
        for c in multiples[b]:
            k = c // b
            m.AddBoolOr([x[c].Not()] + [x[a * j] for j in range(k, n // a + 1)
                                        if a * j in x])
    gain = sum(x.values()) - sum(u.values())
    return m, x, gain


def solve(model, workers, seconds=None):
    solver = cp_model.CpSolver()
    solver.parameters.num_workers = workers
    if seconds is not None:
        solver.parameters.max_time_in_seconds = seconds
    status = solver.Solve(model)
    return solver, status


def check_set(num, n, chosen, value):
    """Checks a returned set against the definition, without the model."""
    if any(not 2 <= c <= n for c in chosen) or len(set(chosen)) != len(chosen):
        return False
    used = {p for c in chosen for p in num.factor(c)}
    if len(chosen) - len(used) != value:
        return False
    s = set(chosen) | {p for p in range(2, n + 1)
                       if num.is_prime(p) and p not in used}
    if len(s) != num.pi[n] + value:
        return False
    # x | y*z  <=>  x/gcd(x,y) divides z.  Since x itself is a multiple of
    # r = x/gcd(x,y), a bad z != x exists iff S has two multiples of r.
    count = {}
    for a in s:
        for b in s:
            if a == b:
                continue
            r = a // gcd(a, b)
            if r not in count:
                count[r] = sum(1 for z in range(r, n + 1, r) if z in s)
            if count[r] >= 2:
                return False
    return True


def max_gain(num, n, workers):
    """g(n) with a proof of optimality, and a checked set attaining it."""
    model, x, gain = build_model(num, n)
    if not x:
        return 0, []
    model.Maximize(gain)
    solver, status = solve(model, workers)
    if status != cp_model.OPTIMAL:
        sys.exit(f"Error: no optimality proof for g({n}) "
                 f"({solver.StatusName(status)})")
    value = round(solver.ObjectiveValue())
    if round(solver.BestObjectiveBound()) != value:
        sys.exit(f"Error: solver bound differs from its value at n = {n}")
    chosen = [c for c in x if solver.Value(x[c])]
    if not check_set(num, n, chosen, value):
        sys.exit(f"Error: the set found for n = {n} fails the direct check")
    return value, chosen


def small_example(num, n, v, workers, seconds):
    """A set of gain >= v in [2, n] with small largest element, and whether
    that largest element is proved minimal; None if nothing was found."""
    model, x, gain = build_model(num, n)
    if not x:
        return None
    model.Add(gain >= v)
    top = model.NewIntVar(0, n, "top")
    for c, var in x.items():
        model.Add(top >= c).OnlyEnforceIf(var)
    model.Minimize(top)
    solver, status = solve(model, workers, seconds)
    if status not in (cp_model.OPTIMAL, cp_model.FEASIBLE):
        return None
    chosen = [c for c in x if solver.Value(x[c])]
    value = len(chosen) - len({p for c in chosen for p in num.factor(c)})
    if value < v or not check_set(num, n, chosen, value):
        sys.exit(f"Error: a set found while searching n <= {n} fails the check")
    return chosen, status == cp_model.OPTIMAL


def direct_a(n, workers):
    """a(n) from the definition alone (all of 1..n, no derived rule)."""
    m = cp_model.CpModel()
    s = [None] + [m.NewBoolVar(f"s{i}") for i in range(1, n + 1)]
    for a in range(1, n + 1):
        for b in range(1, n + 1):
            if b == a:
                continue
            r = a // gcd(a, b)
            for z in range(r * ((b + r - 1) // r), n + 1, r):  # z >= b, a | b*z
                if z == a:
                    continue
                if z == b:
                    m.AddBoolOr([s[a].Not(), s[b].Not()])
                else:
                    m.AddBoolOr([s[a].Not(), s[b].Not(), s[z].Not()])
    m.Maximize(sum(s[1:]))
    solver, status = solve(m, workers)
    if status != cp_model.OPTIMAL:
        sys.exit(f"Error: no optimality proof in the direct check at n = {n}")
    return round(solver.ObjectiveValue())


# ----------------------------------------------------------------------------
# b-file handling


def open_lock():
    path = BFILE + ".lock"
    try:
        fd = os.open(path, os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW | os.O_CLOEXEC,
                     0o644)
    except OSError as e:
        sys.exit(f"Error: cannot open {path}: {e.strerror}")
    st = os.fstat(fd)
    if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:
        sys.exit(f"Error: {path} is not a plain file")
    try:
        fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
    except BlockingIOError:
        sys.exit("Error: another run is using this folder")
    return fd


def read_saved():
    """The complete, valid lines of the b-file: [None, a(1), a(2), ...]."""
    try:
        fd = os.open(BFILE, os.O_RDONLY | os.O_NOFOLLOW | os.O_CLOEXEC | os.O_NONBLOCK)
    except FileNotFoundError:
        return [None]
    except OSError as e:
        sys.exit(f"Error: cannot open {BFILE}: {e.strerror}")
    with os.fdopen(fd, "rb") as f:
        st = os.fstat(f.fileno())
        if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:
            sys.exit(f"Error: {BFILE} is not a plain file")
        terms = [None]
        # A final row without a newline still counts. Never discard a
        # malformed tail or replace a file we have not fully parsed.
        for i, raw in enumerate(f, 1):
            mt = re.fullmatch(rb"([1-9][0-9]{0,8}) ([0-9]{1,9})\n?", raw)
            if not mt or int(mt.group(1)) != i:
                sys.exit(f"Error: line {i} of {BFILE} is not valid; file left as it is")
            value = int(mt.group(2))
            previous = terms[-1] if i > 1 else 0
            if not 1 <= value <= i or not 0 <= value - previous <= 1:
                sys.exit(f"Error: a({i}) = {value} in {BFILE} is impossible; "
                         "file left as it is")
            terms.append(value)
    return terms


def write_terms(terms):
    """Atomically save a verified extension of the table."""
    if os.path.lexists(BFILE):
        st = os.lstat(BFILE)
        if not stat.S_ISREG(st.st_mode) or st.st_nlink != 1:
            sys.exit(f"Error: {BFILE} is not a plain file; not replacing it")
    fd, tmp = tempfile.mkstemp(prefix="." + BFILE + ".", dir=".")
    try:
        with os.fdopen(fd, "w") as f:
            for i, value in enumerate(terms[1:], 1):
                f.write(f"{i} {value}\n")
            f.flush()
            os.fsync(f.fileno())
        mask = os.umask(0)
        os.umask(mask)
        os.chmod(tmp, 0o666 & ~mask)
        os.replace(tmp, BFILE)
    except BaseException:
        if os.path.exists(tmp):
            os.unlink(tmp)
        raise


# ----------------------------------------------------------------------------


def main():
    ap = argparse.ArgumentParser(
        description="b-file for A399779 (method and proofs at the top of the file)")
    ap.add_argument("N", help=f"compute a(1..N), 1 <= N <= {MAX_N}")
    ap.add_argument("--workers", default=str(os.cpu_count() or 4),
                    help="solver threads (default: number of CPUs)")
    ap.add_argument("--search-seconds", default="30",
                    help="time for each search of a small example (default 30)")
    ap.add_argument("--check", default="0",
                    help="also solve the definition directly for n <= K (slow)")
    args = ap.parse_args()

    def integer(text, name, lo, hi):
        if not re.fullmatch(r"[0-9]{1,7}", text) or not lo <= int(text) <= hi:
            ap.error(f"{name} must be an integer from {lo} to {hi}")
        return int(text)

    N = integer(args.N, "N", 1, MAX_N)
    workers = integer(args.workers, "--workers", 1, 256)
    seconds = integer(args.search_seconds, "--search-seconds", 1, 10 ** 6)
    check = integer(args.check, "--check", 0, MAX_N)

    lock = open_lock()
    saved = read_saved()
    num = Numbers(max(N, 2))
    start = time.time()

    def term(n, steps):
        return 1 if n == 1 else num.pi[n] + sum(1 for j in steps if j <= n)

    def publish(steps, upto, done):
        terms = [None] + [term(n, steps) for n in range(1, upto + 1)]
        for n in range(done + 1, min(upto, len(saved) - 1) + 1):
            if saved[n] != terms[n]:
                sys.exit(f"Error: computed a({n}) = {terms[n]} but {BFILE} has "
                         f"{saved[n]}; file left as it is")
        for n in range(done + 1, min(check, upto) + 1):
            if direct_a(n, workers) != terms[n]:
                sys.exit(f"Error: the direct check fails at n = {n}")
        if upto >= len(saved):  # saved[0] is a placeholder
            write_terms(terms)
        return upto

    steps = []  # J_1 < J_2 < ...
    done = 0    # a(1..done) are proved and present in the table
    v = 1
    while True:
        t0 = time.time()
        found = small_example(num, N, v, workers, seconds)
        if found is None:
            value, chosen = max_gain(num, N, workers)
            if value < v:
                if value != v - 1:
                    sys.exit("Error: inconsistent values of g")
                done = publish(steps, N, done)
                print(f"g({N}) = {value} proved ({time.time() - t0:.0f} s); "
                      f"a(1..{N}) verified in {BFILE} "
                      f"(total {time.time() - start:.0f} s)", flush=True)
                break
            found = (chosen, False)
        chosen, minimal = found
        top = max(chosen)
        # Prove that gain v is impossible below top, or find a smaller example.
        while not minimal:
            value, chosen = max_gain(num, top - 1, workers)
            if value < v:
                if value != v - 1:
                    sys.exit("Error: inconsistent values of g")
                break
            top = max(chosen)
        if steps and top <= steps[-1]:
            sys.exit("Error: inconsistent values of g")
        steps.append(top)
        done = publish(steps, top - 1, done)
        print(f"a(n) - pi(n) becomes {v} at n = {top} ({time.time() - t0:.0f} s, "
              f"total {time.time() - start:.0f} s)", flush=True)
        v += 1

    if check:
        print(f"direct check of the definition passed for n <= {min(check, N)}")
    os.close(lock)


if __name__ == "__main__":
    main()
