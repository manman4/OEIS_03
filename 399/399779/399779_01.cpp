// OEIS A399779 / Erdos problem 793.
// Maximum size F(n) of a subset of {1,...,n} such that x does not divide
// y*z for x != y and x != z. The two factors y and z may coincide.
//
// clang++ -O3 -std=c++17 -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror 399779_01.cpp -o 399779_01
// ./399779_01 [--force | --no-bfile] [nmax]    (1 <= nmax <= 1000, default 1000)
// Print n and F(n) to stdout, with progress on stderr. Save the same rows
// to b399779.txt in the working directory unless --no-bfile is specified.
// Use --force to replace an existing file, even with a shorter table.
// Requires POSIX file operations and the GCC/Clang trailing-zero builtin.
//
// Proof of the reduction:
// For n=1 the answer is 1. For n>=2, 1 can only occur alone (1 divides
// y^2), so replace {1} by {2}. Let H be the composite part of a valid set
// and P the set of primes dividing its members. No p in P can be selected,
// since it divides the square of another member. Conversely, add all primes
// <= n outside P to any valid H. No added prime divides the product of two
// other members. If x in H divides p*z with an added prime p, coprimality
// gives x | z, impossible for prime z and implying x | z^2 otherwise.
// Thus D(n) = F(n)-pi(n) = max (|H|-|P|), allowing H empty. Enlarging n
// preserves each old score, and deleting n loses at most one member.
// Hence D(2)=0 and D increases by zero or one per step for n>=3.
//
// Choose an optimal H of MINIMUM size. Every p in P divides two or more
// different members: deleting the sole multiple would not lower the score.
// Therefore for x in H and p | x, x/p cannot divide another member y:
// taking another multiple z of p gives x | y*z, even if z=y. In particular
// x has at least three prime factors counted with multiplicity (if x=p*q,
// q divides another member), and x/gcd(x,y) is composite (1 is excluded
// by the square test, and a prime quotient contradicts the x/p property).
//
// For n <= 1000, each x in this minimum-size optimal H has at most one
// prime factor >= 23, counting multiplicity. Otherwise its third factor
// gives x >= 2*23^2 > 1000. For a prime p >= 31 dividing x, the cofactor
// x/p is composite and <= 32. Its odd part belongs to
// {1,3,5,7,9,11,13,15,21,25,27}. For distinct members, equal odd parts
// would make one cofactor divide the other, contradicting the x/p
// property. Thus at most 11 members use a prime >= 31. Each such prime
// needs two members, and there are 10 primes below 31. Consequently
// r=|P| <= 10+floor(11/2)=15.
//
// Relabel the primes in P in increasing order by the first r primes.
// Values cannot increase and divisibility of products is unchanged because
// prime exponent coordinates are simply renamed. Each prime p>=23 now
// defines its own group of entries p*a with a supported on primes <=19.
// If p<q and the largest cofactor in the p group is smaller than in the q
// group, swap the two primes: the old maximum in the q group bounds both
// new groups. Repeating removes all inversions. Maxima cannot tie by the
// x/p property. This justifies the ordering used by groups().
//
// To test D(n)>=k for k>=1, seek r+k valid composites on the first r primes,
// trying 1<=r<=15. A hit suffices even when fewer primes are used. Conversely
// from a normalized optimum of score >=k retain the largest and one other
// member of each group for p>=23, then fill to r+k arbitrarily. This fits:
// 2*max(0,r-8) <= r+k. The selected subset inherits the pair restrictions
// and group maxima. No double occurrence is required for smaller primes
// in this subset. The search below enforces the original pair and triple
// conditions, and uses coloring only as a necessary bound on completions.
//
// These arguments depend on the limit 1000. Raising it requires a new bound.
#include <algorithm>
#include <cerrno>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <numeric>
#include <string>
#include <sys/stat.h>
#include <unistd.h>
#include <vector>

namespace {
using Word = unsigned long long;
constexpr int N = 1000, R = 15, small = 8, W = 7, M = 64 * W, depth_limit = 32;

void require(bool ok) {
    if (!ok) {
        std::fputs("capacity or verification failure\n", stderr);
        std::exit(1);
    }
}
struct Set {
    Word w[W]{};
    void add(int x) { w[x / 64] |= 1ULL << (x % 64); }
    void erase(int x) { w[x / 64] &= ~(1ULL << (x % 64)); }
    void keep(const Set &b) {
        for (int k = 0; k < W; ++k)
            w[k] &= b.w[k];
    }
    void remove(const Set &b) {
        for (int k = 0; k < W; ++k)
            w[k] &= ~b.w[k];
    }
    int first() const {
        for (int k = 0; k < W; ++k)
            if (w[k])
                return 64 * k + __builtin_ctzll(w[k]);
        return -1;
    }
    int pop() {
        int i = first();
        if (i >= 0)
            erase(i);
        return i;
    }
};
int primes[N + 1], pi[N + 1], omega[N + 1], top[N + 1];
int val[M], cof[M], count, chosen[depth_limit], goal;
Set by_prime[R], adj[depth_limit][M], ban[M][M];
Word nodes;
std::vector<int> example;

void init(int limit) {
    for (int x = 2; x <= N; ++x) {
        int t = x;
        pi[x] = pi[x - 1];
        for (int q = 2; q <= x && t > 1; ++q)
            while (t % q == 0) {
                ++omega[x];
                t /= q;
                top[x] = q;
            }
        if (omega[x] == 1) {
            primes[pi[x]] = x;
            ++pi[x];
        }
    }
    require(primes[small] == 23 && primes[R - 1] == 47);
    // Larger values first for the greedy coloring and the group maxima.
    for (int x = limit; x >= 2; --x)
        if (omega[x] >= 3 && top[x] <= primes[R - 1]) {
            require(count < M);
            int i = count++;
            val[i] = x;
            cof[i] = x / top[x];
            by_prime[pi[top[x]] - 1].add(i);
            for (int j = 0; j < i; ++j) {
                int y = val[j], g = std::gcd(x, y);
                // If this pair fails, no minimum-size optimal H contains both x and y,
                // so all forbidden triples containing this pair may be skipped.
                if (y * y % x == 0 || x * x % y == 0 || omega[x / g] < 2 || omega[y / g] < 2)
                    continue;
                adj[0][i].add(j);
                adj[0][j].add(i);
                for (int k = 0; k < j; ++k) {
                    int z = val[k];
                    if (y * z % x && x * z % y && x * y % z)
                        continue;
                    ban[i][j].add(k);
                    ban[j][i].add(k);
                    ban[i][k].add(j);
                    ban[k][i].add(j);
                    ban[j][k].add(i);
                    ban[k][j].add(i);
                }
            }
        }
}

// An edge means the pair passes the pair tests and no selected element
// completes a forbidden triple with it. Future triples are checked later.
// After selecting i, remove the edge between remaining candidates j and k
// whenever {i, j, k} is a forbidden triple.
Set take(Set pool, int d, int i) {
    chosen[d] = val[i];
    pool.keep(adj[d][i]);
    Set left = pool;
    for (int j = left.pop(); j >= 0; j = left.pop()) {
        adj[d + 1][j] = adj[d][j];
        adj[d + 1][j].remove(ban[i][j]);
    }
    return pool;
}
bool clique(Set pool, int d) {
    require(nodes != ~Word(0));
    ++nodes;
    if (d == goal)
        return true;
    // A completion needs goal-d vertices. Remove goal-d-1 independent
    // color classes from 'left' only. A completion must meet the residue.
    Set left = pool;
    for (int k = 1; k < goal - d; ++k) {
        Set avail = left;
        int i = avail.pop();
        if (i < 0)
            return false;
        do {
            left.erase(i);
            avail.remove(adj[d][i]);
            i = avail.pop();
        } while (i >= 0);
    }
    for (int i = left.pop(); i >= 0; i = left.pop()) {
        pool.erase(i);
        if (clique(take(pool, d, i), d + 1))
            return true;
    }
    return false;
}

// Process the largest primes first. In each group, cofactors are picked
// in decreasing order. Group maxima increase as the primes decrease.
bool groups(Set pool, int d, int pos, int taken, int maximum, int prev) {
    if (pos < small)
        return clique(pool, d);
    require(nodes != ~Word(0));
    ++nodes;
    if (taken >= 2) {
        Set rest = pool;
        rest.remove(by_prime[pos]);
        if (groups(rest, d, pos - 1, 0, 0, maximum))
            return true;
    }
    // Reserve two slots per smaller large prime. For r<=15 and k>=1
    // the target r+k always leaves enough slots for these pairs.
    if (goal - d <= 2 * (pos - small))
        return false;
    Set choices = pool;
    choices.keep(by_prime[pos]);
    for (int i = choices.pop(); i >= 0; i = choices.pop()) {
        pool.erase(i);
        if (!taken && cof[i] <= prev)
            break;
        if (groups(take(pool, d, i), d + 1, pos, taken + 1, taken ? maximum : cof[i], prev))
            return true;
    }
    return false;
}

// Verify a lower bound directly, including products with repeated factors.
void verify(int n, int k, const std::vector<int> &core) {
    std::vector<int> s = core;
    for (int j = 0; j < pi[n]; ++j) {
        int p = primes[j];
        bool unused = true;
        for (int x : core)
            if (x % p == 0)
                unused = false;
        if (unused)
            s.push_back(p);
    }
    require(int(s.size()) >= pi[n] + k);
    std::sort(s.begin(), s.end());
    require(std::adjacent_find(s.begin(), s.end()) == s.end());
    for (int x : s) {
        require(x >= 2 && x <= n);
        for (int y : s)
            if (y != x)
                for (int z : s)
                    if (z != x && y <= z)
                        require(y * z % x != 0);
    }
}
bool possible(int n, int k) {
    for (int r = 1; r <= R && primes[r - 1] <= n; ++r) {
        goal = r + k;
        require(goal < depth_limit);
        Set pool;
        for (int i = 0; i < count; ++i)
            if (val[i] <= n && top[val[i]] <= primes[r - 1])
                pool.add(i);
        if (groups(pool, 0, r - 1, 0, 0, 0)) {
            example.assign(chosen, chosen + goal);
            verify(n, k, example);
            return true;
        }
    }
    return false;
}

constexpr char filename[] = "b399779.txt";

// A completed run can be repeated without replacing identical data.
// Never use any previous output to determine an answer.
bool identical(const std::string &rows) {
    struct stat st{};
    if (lstat(filename, &st) != 0 || !S_ISREG(st.st_mode))
        return false;
    FILE *in = std::fopen(filename, "rb");
    if (!in)
        return false;
    bool same = true;
    for (char c : rows)
        if (std::fgetc(in) != c) {
            same = false;
            break;
        }
    same = same && std::fgetc(in) == EOF && !std::ferror(in);
    return std::fclose(in) == 0 && same;
}

bool save(const std::string &rows, bool force) {
    char temp[] = "b399779.txt.tmp.XXXXXX";
    const int fd = mkstemp(temp);
    if (fd < 0) {
        std::perror("mkstemp");
        return false;
    }
    FILE *file = fdopen(fd, "wb");
    if (!file) {
        std::perror("fdopen");
        close(fd);
        unlink(temp);
        return false;
    }
    bool ok = std::fwrite(rows.data(), 1, rows.size(), file) == rows.size() && !std::ferror(file);
    if (std::fclose(file) != 0)
        ok = false;
    if (!ok) {
        std::fputs("Failed to write temporary b-file.\n", stderr);
    } else if (force) {
        if (std::rename(temp, filename) == 0)
            return true;
        std::perror(filename);
        ok = false;
    } else if (link(temp, filename) != 0) {
        if (errno == EEXIST) {
            ok = identical(rows);
            if (!ok)
                std::fputs("b399779.txt exists and could not be verified as identical. Use --force "
                           "to replace it.\n",
                           stderr);
        } else {
            std::perror(filename);
            ok = false;
        }
    }
    if (unlink(temp) != 0) {
        std::perror("unlink temporary file");
        return false;
    }
    return ok;
}

int usage() {
    std::fputs("Usage: ./399779_01 [--force | --no-bfile] [nmax: 1..1000, default 1000]\n", stderr);
    return 1;
}
} // namespace

int main(int argc, char **argv) {
    bool force = false, save_file = true;
    int limit = N;
    int arg = 1;
    if (arg < argc && std::strcmp(argv[arg], "--force") == 0) {
        force = true;
        ++arg;
    } else if (arg < argc && std::strcmp(argv[arg], "--no-bfile") == 0) {
        save_file = false;
        ++arg;
    }
    if (arg < argc) {
        if (arg != argc - 1)
            return usage();
        int n = 0;
        for (const char *p = argv[arg]; *p; ++p) {
            if (*p < '0' || *p > '9')
                return usage();
            n = 10 * n + (*p - '0'); // n was at most N before this digit.
            if (n > N)
                return usage();
        }
        if (n < 1)
            return usage();
        limit = n;
    }
    auto start = std::chrono::steady_clock::now();
    init(limit);
    int score[N + 1] = {};
    int last = 2;
    for (int k = 1; last < limit; ++k) {
        nodes = 0;
        int lo = last, hi = limit + 1;
        // Delta(last)=k-1 and the first true index, if any, lies above last.
        // Test the endpoint first to reject unattainable scores in one search.
        if (possible(limit, k))
            hi = *std::max_element(example.begin(), example.end());
        // The core remains valid down to its largest member, so its
        // maximum is a true endpoint even if it is smaller than the probe.
        while (hi <= limit && lo + 1 < hi) {
            int mid = (lo + hi) / 2;
            if (possible(mid, k))
                hi = *std::max_element(example.begin(), example.end());
            else
                lo = mid;
        }
        double sec =
            std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count();
        if (hi <= limit)
            std::fprintf(stderr, "k=%d first=%d", k, hi);
        else
            std::fprintf(stderr, "k=%d not reached through %d", k, limit);
        std::fprintf(stderr, " nodes=%llu elapsed=%.3f", nodes, sec);
        if (hi <= limit) {
            verify(hi, k, example);
            for (int x : example)
                std::fprintf(stderr, " %d", x);
        }
        std::fputc('\n', stderr);
        if (hi > limit)
            break;
        require(hi > last);
        last = hi;
        for (int n = hi; n <= limit; ++n)
            score[n] = k;
    }
    std::string rows;
    for (int n = 1; n <= limit; ++n) {
        const int answer = n == 1 ? 1 : pi[n] + score[n];
        require(answer >= 1 && answer <= n);
        rows += std::to_string(n) + " " + std::to_string(answer) + "\n";
    }
    if (save_file && !save(rows, force))
        return 1;
    if (std::fwrite(rows.data(), 1, rows.size(), stdout) != rows.size() ||
        std::fflush(stdout) != 0 || std::ferror(stdout)) {
        std::fputs("Failed to write stdout.\n", stderr);
        return 1;
    }
    return 0;
}
