/*
 * A397205: Maximum value of |S|*|T| over subsets S, T of {1, ..., n} such that
 * the products s*t with s in S and t in T are pairwise distinct.
 *
 * A pair (S, T) is "valid" if (s, t) -> s*t is injective on S x T. For x != y,
 * r(x, y) denotes max(x, y)/min(x, y) in lowest terms (an unordered ratio > 1).
 *
 * Reductions and proofs (P3 invokes Bertrand's postulate):
 *
 * (P1) Groups. Call a prime p large if p*p > n; for 49 <= n <= 90 call 7 large too
 *      (then the large primes are 7 and the primes >= 11). A number <= n with two large
 *      prime factors, counted with multiplicity, is called exceptional: these are 49
 *      and 77 (if <= n) for 49 <= n <= 90 (7*13 = 91 and 11*11 = 121 are > n), and none
 *      otherwise (p*q > n for p, q > sqrt(n)). In the exceptional range even
 *      the smallest product of three large primes, 7^3, exceeds n.
 *      For a large p let G_p = {kp : k <= n/p, kp not exceptional}; the numbers <= n
 *      without a large prime factor form the center C. Write x = l*k with l = p for x
 *      in G_p and l = 1 for x in C; then k has no large prime factor (for 49..90:
 *      k <= 90/13 < 7 for p >= 13, k <= 8 with k != 7 for p = 11, and k <= 12 with
 *      k != 7, 11 for p = 7; otherwise k <= n/p < sqrt(n)). So if no exceptional
 *      number is in S or T, the large primes of s*t, with multiplicity, determine the
 *      multiset {l_s, l_t}. (P9) treats the exceptional numbers.
 *
 * (P2) Collisions (no exceptional number in S or T). For a group g (one G_p, or C)
 *      let SS_g (TT_g) be the set of ratios r(k, k') of the k-values of two elements
 *      of S (of T) in g, and ST_g the set of directed ratios k_s/k_t in lowest terms,
 *      s in S and t in T in g (the ratio 1 means an element of S and T). Then (S, T)
 *      is valid iff
 *        (a) SS_g and TT_h are disjoint for all groups g, h (g = h included), and
 *        (b) ST_g and ST_h are disjoint for all groups g != h.
 *      Proof. Let st = s't' with (s, t) != (s', t'); then s != s' and t != t'. By (P1)
 *      {l_s, l_t} = {l_s', l_t'}. If l_s = l_s' =: g and l_t = l_t' =: h, then
 *      swap the two pairs if necessary so k_s > k_s'. The common ratio
 *      k_s/k_s' = k_t'/k_t > 1 belongs to SS_g and TT_h. Otherwise l_s = l_t' =: g and
 *      l_t = l_s' =: h with g != h, and k_s/k_t' = k_s'/k_t is in ST_g and ST_h.
 *      Conversely, each case yields such a collision (in (b), s and s' lie in different
 *      groups, so s != s').
 *
 * (P3) The common element. At most one number lies in S and T: for two such numbers
 *      x != y, x*y = y*x is a collision. Let q be a prime with n/2 < q <= n; q is the
 *      only multiple of q that is <= n, and G_q = {q}. In a collision st = s't'
 *      involving q, both products are divisible by q. Thus q occurs on each side
 *      of the equality. Since s != s' and t != t', either s = t' = q and t = s',
 *      or t = s' = q and s = t'. Such a collision needs two common elements.
 *      Let F be the number of these primes; F >= 1 for n >= 2 (Bertrand's postulate).
 *      Fix one such q. If q is not already common, choose a set missing q and
 *      remove the old common element from that set if one exists. Now put q into
 *      both sets. Neither size has decreased and q is the only common element,
 *      so the argument above rules out new collisions. Put each unused prime
 *      in (n/2, n] on either side. Each of these primes can also be moved between
 *      sides as long as q remains the only common element. Hence the F primes can
 *      contribute j to |S| and F + 1 - j to |T| for every 1 <= j <= F.
 *
 * (P4) Groups with at least two elements. By (P3) their elements lie in at most one
 *      of S, T. A choice for such a group is a pair of disjoint sets of its k-values
 *      (in S and in T) with SS and TT disjoint ((a) with g = h). Every ratio of these
 *      groups is a ratio u/v (v < u, lowest terms) of two k-values of one group, so only
 *      these ratios (in the four roles SS, TT, ST with s > t, ST with s < t) are kept,
 *      as bit masks (a ratio of the center that is not among them cannot meet a ratio
 *      of a group). If a replacement has both sizes at least as large and each
 *      mask contained in the original one (including pc for 49, see (P9)), it
 *      cannot introduce a conflict. Keep one representative on ties. When 77
 *      is used, retain all choices of G_7 and G_11 in the exact search (P9).
 *
 * (P5) Dynamic program. These groups are taken in order of non-increasing largest
 *      k-value m_i (ties by increasing p, so G_7 and G_11 come first when 77 <= n <= 90).
 *      dp(i, mask) is the set of maximal pairs (|S|, |T|) contributed by
 *      groups i, i+1, ... when the center and groups before i have used the ratios in
 *      mask. These groups only involve ratios with numerator <= m_i, so only those bits
 *      are kept in the memo key. Choices of group i with the same bits for the groups
 *      after i form a class and share one lookup of dp(i + 1, .), except when
 *      the choice of G_7 determines extra exclusions for G_11 in (P9).
 *
 * (P6) Symmetry. Exchanging S and T preserves validity and |S|*|T|. So the first element
 *      of C (in search order) that is put into S or T is put into S. This is used only
 *      when no exceptional number is used ((P9) uses the symmetry otherwise).
 *
 * (P7) Bounds in the search over C (in increasing order). Let x, y be the numbers of
 *      center elements put into S and T so far. Adding elements only adds ratios, so the
 *      masks only grow along a branch, and a remaining center element that cannot be put
 *      into S now (by (a) within C) can never be put into S later (same for T). For the
 *      groups the search uses a relaxed dp: for 49 <= n <= 90, only ratios u/v with
 *      u <= RELAX_U (default 4) are kept and the conditions of (P9) are left out; fewer
 *      conditions allow more choices, so its pairs dominate the exact ones. (Otherwise
 *      the relaxed dp is the exact one.) For a child, the parent's front is an upper
 *      bound too; the child's own front is looked up only if that bound does not prune.
 *      Let cS, cT, cA count the remaining center elements that can still go to S,
 *      to T, or to at least one side, respectively. For 49..90 we may reduce cS
 *      and cT to the clique bounds proved in cliqueCap, and cA to min(cA,cS+cT).
 *      These are still upper bounds on the respective additions from C.
 *      For each feasible completion,
 *      there exists a pair (a, b) on the front that bounds the contributions of
 *      the groups in (P5) to |S| and |T|, respectively, from above. The pair may
 *      depend on the completion. Let e_S and e_T count the exceptional numbers
 *      in S and T, and let i and j count the additions to S and T from the remaining
 *      center elements and the F - 1 primes other than the common prime in (P3).
 *      Then |S| <= X0 + i and |T| <= Y0 + j, where X0 = x + a + 1 + e_S and
 *      Y0 = y + b + 1 + e_T. We have i <= cS + F - 1, j <= cT + F - 1 and
 *      i + j <= cA + F - 1. The program maximizes X*Y over these constraints
 *      for each pair and takes the largest bound. Since the capacities allow the full
 *      total increment and the product is nondecreasing, fix X+Y at its maximum.
 *      The feasible X form an integer interval; the product is largest at the
 *      feasible integer nearest (X+Y)/2. When all of C is decided, the exact dp
 *      gives the exact value. For 49..90, fix the center and omit the constraints
 *      from G_7 and 77 on the later groups. Their resulting front bounds the
 *      suffix for every choice of G_7. Given contributions a,b from G_7, the
 *      best product over this front and the splits in (P3) is nondecreasing
 *      in each of a,b: this holds for every fixed pair and split. Thus the least
 *      b that can beat the incumbent cannot increase with a. Skip choices below
 *      this threshold. For the rest enforce the G_7 constraints, first testing
 *      a bound without the 77 restrictions if 77 is used, then the exact dp.
 *      When the parallel tasks are made, a cheaper bound
 *      is used: groups with largest k <= 3 by the exact table of their fronts, the
 *      other remaining elements free.
 *
 * (P8) a(n) >= a(n-1), since pairs for n-1 are pairs for n. The search only looks for
 *      values > a(n-1); if none exists, a(n) = a(n-1). Only a(n-1) from this run is
 *      used; saved values are never used as bounds. Every reported value has a
 *      witness (S, T) that is checked directly (all products distinct, |S|*|T| equal).
 *
 * (P9) The exceptional numbers 49 and 77, for 49 <= n <= 90. By (P3) neither is in S
 *      and T. Each is unused (0), in S (1) or in T (2), and by the symmetry S <-> T the
 *      first used one (49 before 77) is in S: the cases (49, 77) are (0, 0), (1, 0),
 *      (1, 2), (1, 1), (0, 1) (only the first two for n < 77). (P1)-(P7) describe the
 *      collisions without exceptional numbers. Let st = s't' be a collision with an
 *      exceptional number among s, t, s', t'. The renamings (s, t) <-> (s', t') and
 *      S <-> T move any of the four places to the place of s, so we may write it as
 *      e*b = a*b' with e exceptional, e and a on one side A (e != a), b and b' on the
 *      other side B (b != b'), and B_C = the center elements in B. If 49 is among the
 *      four numbers, let e = 49; then the large primes of e*b include 7, 7.
 *      - a = 77 (77 in A): 7b = 11b', so b = 11c, b' = 7c with c != 7 (b != 77 as 77
 *        is in A); the pattern is: 49, 77 on one side, 7c and 11c on the other.
 *      - b' = 77 (77 in B): 7b = 11a, so b = 11c, a = 7c (c != 7 as a != 49); the
 *        pattern is: 49 and 7c on one side, 77 and 11c on the other.
 *      - otherwise a, b' are not exceptional and have at most one large prime each, so
 *        a = 7x, b' = 7y are in G_7, and b = xy has no large prime: 7x in A, 7y in B,
 *        xy in B_C.
 *      If 49 is not among them, e = 77, and a, b' (not exceptional) must carry 7 and 11:
 *      a = 7x, b' = 11y or a = 11x, b' = 7y, and b = xy in B_C. Conversely each of
 *      these patterns is a collision (49*11c = 77*7c, 49*11c = 7c*77, 49*xy = 7x*7y,
 *      77*xy = 7x*11y). With 49 in S (it is never in T) and X_C = the center elements on
 *      the other side than 77, the cases add exactly these conditions:
 *        49 in S:          not (7x in S, 7y in T, xy in T);
 *        77 used:          not (7x in S, 11y in T, xy in X_C), not (11x in S, 7y in T,
 *                          xy in X_C);
 *        49, 77 in S:      not (7c in T and 11c in T);
 *        49 in S, 77 in T: not (7c in S and 11c in T).
 *      Each choice of G_7 records the center elements xy of the first condition (pc).
 *      The search records the center elements in S and in T (cs, ct). For the other
 *      conditions, the dp gets from the choice of G_7 (level 0) the k-values that G_11
 *      (level 1) may not put into S or into T (fb). This needs all choices of G_7 and
 *      G_11, so dominated choices are dropped there only without 77.
 *
 * Parallelism: the choices for the first SPLIT_DEPTH center elements are enumerated,
 * and the subtrees are searched in parallel (OpenMP). Each thread has its own memo of
 * the exact dp; the memo of the relaxed dp is shared.
 *
 * Build:  gcc -O3 -std=c17 -Wall -Wextra -Wpedantic -Wshadow -Wconversion -Werror
 *             -fopenmp 397205_04.c -o 397205_04
 *         (macOS with Homebrew GCC: gcc-14 ...; without -fopenmp it runs on one thread).
 *         OMP_NUM_THREADS sets the thread count with OpenMP. On typical 64-bit
 *         systems each worker allocates two memos of 56 * 2^k bytes each (-DMEMO_BITS=k,
 *         default 20: 56 MiB each). The second is used only for relaxed fronts
 *         that do not fit in the shared memo. The shared memo takes 32 * 2^k
 *         bytes (-DSHARED_BITS=k, default 22: 128 MiB). Increasing MEMO_BITS to
 *         22 may help for 77 <= n <= 90, but each worker then allocates two
 *         224 MiB memos. A full memo may cause recomputation, not lost solutions.
 *         For n >= 91 the prime 7 stays in the center, which is much slower.
 * Usage:  ./397205_04 N        computes a(1..N), N <= MAXN (default 140)
 * Output: each result, time, node count and witness go to stderr as computed.
 *         After all N terms succeed, stdout gets one line: "1, 2, 4, ...".
 *         The b-file b397205_04.txt ("n a(n)" per line) is rewritten
 *         atomically after each new term. A node count prefixed by >= has
 *         reached the diagnostic counter limit; this does not affect the search.
 * Restart: the whole b-file is parsed, including a final row without a newline.
 *         Malformed rows stop the run before any file update. Terms 1..N are
 *         recomputed from scratch and compared with any saved values in that
 *         range. A mismatch stops the run. Rows beyond N are kept without
 *         recomputing their values.
 */
#if defined(__linux__)
#define _DEFAULT_SOURCE
#endif

#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <stdarg.h>
#include <stdatomic.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <time.h>
#include <unistd.h>

#ifdef _OPENMP
#include <omp.h>
#define OMP(x) _Pragma(#x)
#else
#define OMP(x)
#endif

#ifndef MAXN
#define MAXN 140
#endif
#ifndef MEMO_BITS
#define MEMO_BITS 20
#endif
#ifndef SHARED_BITS
#define SHARED_BITS 22
#endif
#ifndef RELAX_U
#define RELAX_U 4
#endif
#ifndef SPLIT_DEPTH
#define SPLIT_DEPTH 10
#endif

/* For n <= 140 the largest k-value is M <= 12 (n/7 <= 12 for 49 <= n <= 90, where 7 is
   large; n/11 <= 10 for 91 <= n <= 120; n/13 <= 10 for 121 <= n <= 140). Only the ratios
   of two k-values of one group get bits (at most 31, checked in setup), so a memo key
   (four masks) fits into two 64-bit words. */
_Static_assert(MAXN >= 2 && MAXN <= 140, "MAXN must be in 2..140");
_Static_assert(MEMO_BITS >= 8 && MEMO_BITS <= 28, "MEMO_BITS must be in 8..28");
_Static_assert(SHARED_BITS >= 8 && SHARED_BITS <= 28, "SHARED_BITS must be in 8..28");
/* There are at most 11 ratios u/v with v < u <= 6, so a key of the shared memo (four
   masks of the relaxed problem and the level < 256) fits into 4 * 11 + 8 + 1 bits. */
_Static_assert(RELAX_U >= 2 && RELAX_U <= 6, "RELAX_U must be in 2..6");
_Static_assert(SPLIT_DEPTH >= 0 && SPLIT_DEPTH <= 20, "SPLIT_DEPTH must be in 0..20");

#define MAXM 12 /* the largest k-value of a group (n <= 140) */
#define TABLE_SIZE ((size_t)1 << MEMO_BITS)
#define POOL_PAIRS ((size_t)1 << (MEMO_BITS + 3))
#define SHARED_SIZE ((size_t)1 << SHARED_BITS)
#define SHARED_PAIRS ((size_t)1 << (SHARED_BITS + 3))

typedef uint64_t u64;
/* Ratio masks SS, TT, ST with s > t, ST with s < t; for (P9): the center elements in S
   and in T (bit q for cen_[q]) and the k-values of G_11 excluded from S (bits 0..15)
   and from T (bits 16..31). */
typedef struct { u64 ss, tt, sp, sn, cs, ct, fb; } Mask;
typedef struct { u64 ss, tt, sp, sn, pc; int a, b; unsigned sbits, tbits; } Choice;
typedef struct { const uint8_t *p; size_t len; } Front; /* pairs (p[2t], p[2t+1]) */
typedef struct { u64 k0, k1, k2, k3; uint32_t off; uint16_t len; int16_t level; } Entry;

static const char *const bfileName = "b397205_04.txt";
static const char *const lockName = "b397205_04.txt.lock";

/* ------------------------------------------------------------------ errors */

static void fail(const char *format, ...) __attribute__((noreturn, format(printf, 1, 2)));

static void fail(const char *format, ...) {
    fprintf(stderr, "Error: ");
    va_list args;
    va_start(args, format);
    vfprintf(stderr, format, args);
    va_end(args);
    fprintf(stderr, "\n");
    exit(EXIT_FAILURE);
}

static void *xcalloc(size_t count, size_t size) {
    void *p = calloc(count == 0 ? 1 : count, size);
    if (p == NULL)
        fail("out of memory");
    return p;
}

/* ------------------------------------------------------------------ data for one n */

static int n_;                             /* current n */
static int F_, sing_[MAXN];                /* the primes in (n/2, n] */
static int G_, gm_[MAXN], gp_[MAXN];       /* groups with >= 2 elements: largest k and p,
                                              largest k non-increasing */
static int gsz_[MAXN], gk_[MAXN][MAXM];    /* number and list of the k-values of a group */
static bool special7_;                     /* 49 <= n <= 90: 7 is treated as large (P9) */
static int nEx_;                           /* 49 for 49..90, also 77 for 77..90 */
static int side_[2];                       /* case of (P9) for 49, 77: 0 unused, 1 S, 2 T */
static int extraS_, extraT_;               /* exceptional numbers in S, in T */
static int lev11_;                         /* level of G_11 (1 for 77..90), or -1 if absent */
static unsigned g11Bits_;                  /* the k-values of G_11 as bits */
static u64 cbit_[MAXN + 1];                /* (P9) the bit of a center element, else 0 */
static u64 pcRel_, rel77_;                 /* center elements a*b of (P9) for 49, for 77 */
static u64 pcCheck_, relCS_, relCT_;       /* per case: center bits used by the dp */
static int sumM_[MAXN + 1];                /* sum of the group sizes over groups i.. */
static u64 rel_[MAXN + 1];                 /* ratio bits that groups i.. can use */
static int K_, cen_[MAXN];                 /* the center, increasing */
static int pos_[MAXN + 1];                 /* index of x in cen_, or -1 */
static int M_, ridx_[MAXM + 1][MAXM + 1];  /* bit index of the ratio u/v, or -1 */
static int upTo_[MAXM + 1];                /* number of ratio bits with numerator <= u */
static int rid_[MAXN + 1][MAXN + 1];       /* index of the ratio r(x, y) */
static u64 rbit_[MAXN + 1][MAXN + 1];      /* bit for a ratio present in some G_p, else 0 */
static int R_;                             /* number of ratio bits */
/* The choices of each group i, ordered by their bits for the groups after i
   ("classes"): choice j of class k is lv[i][j] with start[i][k] <= j < start[i][k + 1]. */
typedef struct {
    Choice *lv[MAXN];
    int nLv[MAXN], *start[MAXN], nClasses[MAXN];
    int id;       /* 0, 1, 2 for exact_, full_, relaxed_ (part of the memo keys) */
    bool rules77; /* the conditions of (P9) for 77 are used */
    bool relaxed; /* (P7): only the ratio bits in relaxLow_ are kept */
} Layout;
static Layout exact_ = {.id = 0};                   /* dominated choices dropped (P4) */
static Layout full_ = {.id = 1, .rules77 = true};   /* all choices of G_7 and G_11 */
static Layout relaxed_ = {.id = 2, .relaxed = true}; /* (P7) */
static const Layout *exactL_; /* exact_ or full_, for the current case */
static u64 relaxLow_; /* the ratio bits kept by the search bounds */
static int rLow_;      /* the number of these bits */
static int Ls_, bigElems_, nsr_;           /* groups Ls_.. have m <= 3 */
static size_t *smallOff_, *smallLen_;      /* fronts of the groups with m <= 3 */
static uint8_t *smallPool_;

static int gcd(int a, int b) {
    while (b != 0) {
        const int t = a % b;
        a = b;
        b = t;
    }
    return a;
}

static bool isPrime(int p) {
    if (p < 2)
        return false;
    for (int d = 2; d * d <= p; ++d)
        if (p % d == 0)
            return false;
    return true;
}

static u64 lowBits(int count) { return count >= 64 ? ~(u64)0 : ((u64)1 << count) - 1; }

/* ------------------------------------------------------------------ per-thread state */

typedef struct {
    Entry *table;
    size_t count;
    uint8_t *pool;
    size_t poolUsed;
} Memo;

typedef struct {
    Memo exact;            /* memo of the exact dp (the relaxed one is shared) */
    Memo overflow;         /* the relaxed fronts that did not fit into the shared memo */
    bool overflowUsed;     /* overflow has been cleared and used for this term */
    uint16_t *cntS, *cntT; /* how often each ratio occurs in SS and TT of the center */
    int S[MAXN], T[MAXN], xs, ys;
    int choice[MAXN];
    long long nodes;
    /* for the node at depth j: ok[j][q] (q >= j) has bit 0 if cen_[q] can still go to S,
       bit 1 if it can still go to T; front[j] holds dp(0, mask) of that node */
    uint8_t ok[MAXN + 1][MAXN];
    uint8_t front[MAXN + 1][2 * (MAXN + 1)];
    size_t frontLen[MAXN + 1];
    bool stale[MAXN + 1]; /* front[j] is still the parent's front (a weaker bound) */
    uint8_t spill[MAXN + 1][2 * (MAXN + 1)]; /* the front just computed at each level */
} Ctx;

static void clearMemo(Memo *mm) {
    for (size_t i = 0; i < TABLE_SIZE; ++i)
        mm->table[i].level = -1;
    mm->count = 0;
    mm->poolUsed = 0;
}

/* The memo of the relaxed dp, shared by all threads (used only for 49..90).
   Entries are added during a term but never changed or removed until it ends; the
   table is emptied between terms. A writer fills an entry and the pool, then stores
   the key (release); a reader that loads that key (acquire) sees the whole entry.
   Writers are serialized by a critical section. The table is at most half full, so
   a probe always ends at an empty slot. When it or the pool is full, new fronts go to
   the thread's own overflow memo (and sharedFull_ is set). */
typedef struct {
    _Atomic(u64) key; /* 0: empty */
    uint32_t off;
    uint16_t len;
} SharedEntry;
static SharedEntry *sharedTable_;
static uint8_t *sharedPool_;
static size_t sharedCount_, sharedUsed_; /* changed inside the critical section only */
static bool sharedFull_;

static void clearShared(void) {
    for (size_t i = 0; i < SHARED_SIZE; ++i)
        atomic_store_explicit(&sharedTable_[i].key, 0, memory_order_relaxed);
    sharedCount_ = sharedUsed_ = 0;
}

/* Hash mixing intentionally keeps only the low 64 bits. The overflow
   builtins return these bits even when the mathematical result is larger. */
static u64 mul64(u64 x, u64 y) {
    u64 result;
    (void)__builtin_mul_overflow(x, y, &result);
    return result;
}

static u64 add64(u64 x, u64 y) {
    u64 result;
    (void)__builtin_add_overflow(x, y, &result);
    return result;
}

static size_t mix(u64 h) {
    h ^= h >> 31;
    h = mul64(h, 0x94D049BB133111EBu);
    h ^= h >> 29;
    h = mul64(h, 0xBF58476D1CE4E5B9u);
    h ^= h >> 32;
    return (size_t)h;
}

static bool findShared(u64 key, Front *f) {
    for (size_t i = mix(key) & (SHARED_SIZE - 1);; i = (i + 1) & (SHARED_SIZE - 1)) {
        const u64 k = atomic_load_explicit(&sharedTable_[i].key, memory_order_acquire);
        if (k == 0)
            return false;
        if (k == key) {
            f->p = sharedPool_ + 2 * (size_t)sharedTable_[i].off;
            f->len = sharedTable_[i].len;
            return true;
        }
    }
}

/* Returns false if the shared memo is full. */
static bool storeShared(u64 key, const uint8_t *pairs, size_t len) {
    bool stored = true;
    OMP(omp critical(sharedMemo))
    {
        if (2 * (sharedCount_ + 1) > SHARED_SIZE || sharedUsed_ + len > SHARED_PAIRS) {
            sharedFull_ = true;
            stored = false;
        } else {
            size_t i = mix(key) & (SHARED_SIZE - 1);
            u64 k = atomic_load_explicit(&sharedTable_[i].key, memory_order_relaxed);
            while (k != 0 && k != key) {
                i = (i + 1) & (SHARED_SIZE - 1);
                k = atomic_load_explicit(&sharedTable_[i].key, memory_order_relaxed);
            }
            if (k == 0) { /* another thread may have stored the same front meanwhile */
                SharedEntry *e = &sharedTable_[i];
                e->off = (uint32_t)sharedUsed_;
                e->len = (uint16_t)len;
                memcpy(sharedPool_ + 2 * sharedUsed_, pairs, 2 * len);
                sharedUsed_ += len;
                ++sharedCount_;
                atomic_store_explicit(&e->key, key, memory_order_release);
            }
        }
    }
    return stored;
}

static size_t hashKey(int level, const u64 *k) {
    u64 h = mul64(k[0], 0x9E3779B97F4A7C15u);
    h ^= mul64(add64(k[1], 0x632BE59BD9B4E019u), 0xC2B2AE3D27D4EB4Fu);
    h ^= mul64(add64(k[2], 0x85EBCA77C2B2AE63u), 0x165667B19E3779F9u);
    h ^= mul64(add64(k[3], 0x27D4EB2F165667C5u), 0xD6E8FEB86659FD93u);
    h ^= mul64((u64)(level + 1), 0xFF51AFD7ED558CCDu);
    h ^= h >> 31;
    h = mul64(h, 0x94D049BB133111EBu);
    h ^= h >> 29;
    return (size_t)h & (TABLE_SIZE - 1);
}

/* (P2), (P9): choice o fits the dp key m of its level. */
static bool compatible(const Choice *o, const Mask *m) {
    return ((o->ss & m->tt) | (o->tt & m->ss) | (o->sp & m->sp) | (o->sn & m->sn) |
            (o->pc & m->ct & pcCheck_) | ((u64)o->sbits & (m->fb & 0xFFFF)) |
            ((u64)o->tbits & (m->fb >> 16))) == 0;
}

/* (P9) The k-values of G_11 that the choice o of G_7 excludes (fb bits as in Mask), for
   the dp key m of level 0. */
static u64 excluded11(const Mask *m, const Choice *o) {
    const u64 other = side_[1] == 1 ? m->ct : m->cs; /* the center side opposite to 77 */
    u64 fs = 0, ft = 0;
    for (int j = 0; j < gsz_[0]; ++j) {
        const int a = gk_[0][j];
        const bool inS = (o->sbits >> a) & 1, inT = (o->tbits >> a) & 1;
        if (!inS && !inT)
            continue;
        for (int q = 0; q < gsz_[lev11_]; ++q) {
            const int b = gk_[lev11_][q];
            if (a * b > n_ || (cbit_[a * b] & other) == 0)
                continue;
            if (inS)
                ft |= (u64)1 << b; /* 7a in S, 11b in T */
            else
                fs |= (u64)1 << b; /* 11b in S, 7a in T */
        }
    }
    if (side_[0] == 1) /* 49 in S; 77 in S: 7c, 11c not both in T; 77 in T: 7c in S */
        ft |= (u64)((side_[1] == 1 ? o->tbits : o->sbits) & g11Bits_);
    return fs | ft << 16;
}

/* The dp key of `level` for the mask `used`: the bits that the groups level.. need. */
static Mask makeKey(const Layout *L, int level, const Mask *used) {
    const u64 rb = rel_[level] & (L->relaxed ? relaxLow_ : ~(u64)0);
    Mask k = {used->ss & rb, used->tt & rb, used->sp & rb, used->sn & rb, 0, 0, 0};
    if (level == 0 && !L->relaxed) { /* G_7 comes first (P9) */
        k.cs = L->rules77 ? used->cs & relCS_ : 0;
        k.ct = used->ct & (L->rules77 ? relCT_ : pcCheck_);
    } else if (level == lev11_ && L->rules77) {
        k.fb = used->fb;
    }
    return k;
}

/* The mask for the groups after `level` when choice o is taken (key: the dp key). */
static Mask advance(const Layout *L, int level, const Mask *key, const Choice *o) {
    Mask r = {key->ss | o->ss, key->tt | o->tt, key->sp | o->sp, key->sn | o->sn, 0, 0, 0};
    if (L->rules77 && level == 0)
        r.fb = excluded11(key, o);
    return r;
}

static bool findExact(const Memo *mm, int level, const u64 *k, Front *f) {
    for (size_t i = hashKey(level, k);; i = (i + 1) & (TABLE_SIZE - 1)) {
        const Entry *e = &mm->table[i];
        if (e->level < 0)
            return false;
        if (e->level == level && e->k0 == k[0] && e->k1 == k[1] && e->k2 == k[2] &&
            e->k3 == k[3]) {
            f->p = mm->pool + 2 * (size_t)e->off;
            f->len = e->len;
            return true;
        }
    }
}

static void storeExact(Memo *mm, int level, const u64 *k, const uint8_t *pairs, size_t len) {
    if (2 * (mm->count + 1) > TABLE_SIZE || mm->poolUsed + len > POOL_PAIRS)
        clearMemo(mm);
    size_t i = hashKey(level, k);
    while (mm->table[i].level >= 0)
        i = (i + 1) & (TABLE_SIZE - 1);
    Entry *e = &mm->table[i];
    e->k0 = k[0];
    e->k1 = k[1];
    e->k2 = k[2];
    e->k3 = k[3];
    e->level = (int16_t)level;
    e->off = (uint32_t)mm->poolUsed;
    e->len = (uint16_t)len;
    memcpy(mm->pool + 2 * mm->poolUsed, pairs, 2 * len);
    mm->poolUsed += len;
    ++mm->count;
}

/* (P5) dp(level, used) for the layout L (exact, or relaxed by (P7)). The pairs of the
   returned front stay valid until the next call of dp by the same thread. */
static Front dp(Ctx *c, const Layout *L, int level, Mask used) {
    static const uint8_t none[2] = {0, 0}; /* no groups left: the front {(0, 0)} */
    if (level == G_) {
        const Front f = {none, 1};
        return f;
    }
    const Mask key = makeKey(L, level, &used);
    const int mlevel = 256 * L->id + level; /* the level in the memo keys */
    u64 k[4] = {0, 0, 0, 0};
    Front f;
    if (L->relaxed) {
        k[0] = (u64)1 << 63 | key.sn << (8 + 3 * rLow_) | key.sp << (8 + 2 * rLow_) |
               key.tt << (8 + rLow_) | key.ss << 8 | (u64)level;
        if (findShared(k[0], &f) ||
            (c->overflowUsed && findExact(&c->overflow, mlevel, k, &f)))
            return f;
    } else {
        k[0] = key.ss | key.tt << R_;
        k[1] = key.sp | key.sn << R_;
        k[2] = key.ct | key.fb; /* ct is used at level 0 only, fb at level >= 1 only */
        k[3] = key.cs;
        if (findExact(&c->exact, mlevel, k, &f))
            return f;
    }
    int best[MAXN + 1];
    const int maxA = sumM_[level];
    for (int a = 0; a <= maxA; ++a)
        best[a] = -1;
    /* the choices of a class lead to the same key for the groups after this one, except
       for the excluded k-values of G_11 (P9), which depend on each choice of G_7 */
    const bool each = L->rules77 && level == 0;
    const Choice *ch = L->lv[level];
    for (int q = 0; q < L->nClasses[level]; ++q) {
        Front sub = {none, 0};
        bool have = false;
        for (int i = L->start[level][q]; i < L->start[level][q + 1]; ++i) {
            if (!compatible(&ch[i], &key))
                continue;
            if (!have || each) {
                sub = dp(c, L, level + 1, advance(L, level, &key, &ch[i]));
                have = true;
            }
            for (size_t t = 0; t < sub.len; ++t) {
                const int a = sub.p[2 * t] + ch[i].a, b = sub.p[2 * t + 1] + ch[i].b;
                if (best[a] < b)
                    best[a] = b;
            }
        }
    }
    uint8_t *pairs = c->spill[level];
    size_t len = 0;
    int run = -1;
    for (int a = maxA; a >= 0; --a)
        if (best[a] > run) { /* keep the maximal pairs only */
            pairs[2 * len] = (uint8_t)a;
            pairs[2 * len + 1] = (uint8_t)best[a];
            ++len;
            run = best[a];
        }
    if (len == 0) /* the empty choice (or one dominating it) always fits */
        fail("internal error: empty front at n=%d", n_);
    if (!L->relaxed) {
        storeExact(&c->exact, mlevel, k, pairs, len);
    } else if (!storeShared(k[0], pairs, len)) {
        if (!c->overflowUsed) {
            clearMemo(&c->overflow);
            c->overflowUsed = true;
        }
        storeExact(&c->overflow, mlevel, k, pairs, len);
    }
    f.p = pairs;
    f.len = len;
    return f;
}

/* ------------------------------------------------------------------ setup for one n */

/* (P4) All choices of group i: disjoint sets of k-values in S and in T with SS and TT
   disjoint. For G_7, pc holds the center elements a*b with a in S, b in T (P9). */
static Choice *allChoices(int i, int *count) {
    const int m = gsz_[i];
    size_t total = 1;
    for (int j = 0; j < m; ++j)
        total *= 3;
    Choice *all = xcalloc(total, sizeof *all);
    int found = 0;
    for (size_t code = 0; code < total; ++code) {
        int S[MAXM], T[MAXM], s = 0, t = 0;
        Choice o = {0, 0, 0, 0, 0, 0, 0, 0, 0};
        size_t rest = code;
        for (int j = 0; j < m; ++j, rest /= 3) {
            const int k = gk_[i][j];
            if (rest % 3 == 1) {
                S[s++] = k;
                o.sbits |= 1u << k;
            } else if (rest % 3 == 2) {
                T[t++] = k;
                o.tbits |= 1u << k;
            }
        }
        o.a = s;
        o.b = t;
        for (int x = 0; x < s; ++x)
            for (int y = 0; y < x; ++y)
                o.ss |= rbit_[S[x]][S[y]];
        for (int x = 0; x < t; ++x)
            for (int y = 0; y < x; ++y)
                o.tt |= rbit_[T[x]][T[y]];
        if ((o.ss & o.tt) != 0)
            continue;
        for (int x = 0; x < s; ++x)
            for (int y = 0; y < t; ++y) {
                if (S[x] > T[y])
                    o.sp |= rbit_[S[x]][T[y]];
                else
                    o.sn |= rbit_[S[x]][T[y]];
                if (special7_ && gp_[i] == 7 && S[x] * T[y] <= n_)
                    o.pc |= cbit_[S[x] * T[y]];
            }
        all[found++] = o;
    }
    *count = found;
    return all;
}

static int popcount(u64 x) {
    int c = 0;
    for (; x != 0; x &= x - 1)
        ++c;
    return c;
}

static int maskSize(const Choice *o) {
    return popcount(o->ss) + popcount(o->tt) + popcount(o->sp) + popcount(o->sn) +
           popcount(o->pc);
}

static int byDominance(const void *x, const void *y) { /* a, b decreasing, masks increasing */
    const Choice *p = x, *q = y;
    if (p->a != q->a)
        return p->a > q->a ? -1 : 1;
    if (p->b != q->b)
        return p->b > q->b ? -1 : 1;
    const int sp = maskSize(p), sq = maskSize(q);
    return sp < sq ? -1 : (sp > sq ? 1 : 0);
}

/* (P4) Drops every choice that another one dominates: sizes >= and each mask (with pc)
   contained in the other's. In the order of byDominance a dominator of a choice comes
   before it (if it differs), and dominance is transitive, so comparing with the kept
   choices suffices; of equal choices the first one is kept. Returns the new count. */
static int dropDominated(Choice *ch, int count) {
    qsort(ch, (size_t)count, sizeof *ch, byDominance);
    int kept = 0;
    for (int x = 0; x < count; ++x) {
        const Choice o = ch[x];
        bool dropped = false;
        for (int y = 0; y < kept && !dropped; ++y) {
            const Choice *p = &ch[y];
            dropped = p->a >= o.a && p->b >= o.b && (p->ss & ~o.ss) == 0 &&
                      (p->tt & ~o.tt) == 0 && (p->sp & ~o.sp) == 0 && (p->sn & ~o.sn) == 0 &&
                      (p->pc & ~o.pc) == 0;
        }
        if (!dropped)
            ch[kept++] = o;
    }
    return kept;
}

static u64 classRel_; /* used by compareClass */

static int compareClass(const void *x, const void *y) {
    const Choice *p = x, *q = y;
    const u64 r = classRel_;
    const u64 a[4] = {p->ss & r, p->tt & r, p->sp & r, p->sn & r};
    const u64 b[4] = {q->ss & r, q->tt & r, q->sp & r, q->sn & r};
    for (int k = 0; k < 4; ++k)
        if (a[k] != b[k])
            return a[k] < b[k] ? -1 : 1;
    return 0;
}

/* Stores the choices of group i in L, ordered by their bits for the groups after i. */
static void setChoices(Layout *L, int i, Choice *ch, int count) {
    free(L->lv[i]);
    free(L->start[i]);
    L->lv[i] = ch;
    L->nLv[i] = count;
    L->start[i] = xcalloc((size_t)count + 1, sizeof(int));
    classRel_ = rel_[i + 1] & (L->relaxed ? relaxLow_ : ~(u64)0);
    qsort(ch, (size_t)count, sizeof(Choice), compareClass);
    int k = 0;
    for (int j = 0; j < count; ++j)
        if (j == 0 || compareClass(&ch[j - 1], &ch[j]) != 0)
            L->start[i][k++] = j;
    L->start[i][k] = count;
    L->nClasses[i] = k;
}

static Choice *copyChoices(const Choice *ch, int count) {
    Choice *r = xcalloc((size_t)count, sizeof *r);
    memcpy(r, ch, (size_t)count * sizeof *r);
    return r;
}

static bool isLarge(int p) { return isPrime(p) && (p * p > n_ || (special7_ && p == 7)); }

/* (P9) the numbers <= n with two large prime factors (with multiplicity) */
static bool isExceptional(int x) { return special7_ && (x == 49 || x == 77); }

static void setup(int n, Ctx *c0) {
    n_ = n;
    F_ = G_ = K_ = 0;
    special7_ = n >= 49 && n <= 90;
    nEx_ = !special7_ ? 0 : (n >= 77 ? 2 : 1);
    lev11_ = -1;
    g11Bits_ = 0;
    for (int p = 2; p <= n; ++p)
        if (isLarge(p)) {
            if (n / p == 1) {
                sing_[F_++] = p;
                continue;
            }
            gp_[G_] = p;
            gsz_[G_] = 0;
            for (int k = 1; k <= n / p; ++k)
                if (!isExceptional(k * p)) {
                    if (gsz_[G_] == MAXM)
                        fail("internal error: group too large at n=%d", n);
                    gk_[G_][gsz_[G_]++] = k;
                }
            gm_[G_] = gk_[G_][gsz_[G_] - 1];
            if (p == 11) {
                lev11_ = G_;
                for (int j = 0; j < gsz_[G_]; ++j)
                    g11Bits_ |= 1u << gk_[G_][j];
            }
            ++G_;
        }
    M_ = G_ > 0 ? gm_[0] : 0; /* p increasing, so the largest k is non-increasing */
    for (int i = 1; i < G_; ++i)
        if (gm_[i] > gm_[i - 1])
            fail("internal error: groups out of order at n=%d", n);
    if (M_ > MAXM)
        fail("n = %d is too large for the ratio masks", n);
    if (nEx_ == 2 && (gp_[0] != 7 || lev11_ != 1))
        fail("internal error: G_7 and G_11 must come first at n=%d", n);
    /* (P4) the ratios u/v (v < u, lowest terms) of two k-values of one group get bits,
       by increasing u, so the groups i.. (largest k-value m_i) use the first
       upTo_[m_i] bits; other ratios cannot occur in two groups */
    bool used[MAXM + 1][MAXM + 1];
    memset(used, 0, sizeof used);
    for (int i = 0; i < G_; ++i)
        for (int x = 0; x < gsz_[i]; ++x)
            for (int y = 0; y < x; ++y) {
                const int u = gk_[i][x], v = gk_[i][y], g = gcd(u, v);
                used[u / g][v / g] = true;
            }
    R_ = 0;
    for (int u = 0; u <= MAXM; ++u) {
        for (int v = 0; v <= MAXM; ++v)
            ridx_[u][v] = v < u && used[u][v] ? R_++ : -1;
        upTo_[u] = R_;
    }
    if (R_ > 31)
        fail("n = %d is too large for the ratio masks", n);
    for (int x = 1; x <= n; ++x)
        for (int y = 1; y <= n; ++y) {
            if (x == y) {
                rid_[x][y] = 0;
                rbit_[x][y] = 0;
                continue;
            }
            const int g = gcd(x, y), u = (x > y ? x : y) / g, v = (x > y ? y : x) / g;
            rid_[x][y] = u * (n + 1) + v;
            rbit_[x][y] = u <= MAXM && ridx_[u][v] >= 0 ? (u64)1 << ridx_[u][v] : 0;
        }
    for (int i = 0; i <= G_; ++i)
        rel_[i] = lowBits(i < G_ ? upTo_[gm_[i]] : 0);
    sumM_[G_] = 0;
    for (int i = G_ - 1; i >= 0; --i)
        sumM_[i] = sumM_[i + 1] + gsz_[i];
    for (int x = 1; x <= n; ++x) {
        bool center = !isExceptional(x);
        for (int p = 2; p <= x; ++p)
            if (x % p == 0 && isLarge(p))
                center = false;
        pos_[x] = center ? K_ : -1;
        if (center)
            cen_[K_++] = x;
    }
    if (special7_ && K_ > 64)
        fail("internal error: center too large at n=%d", n);
    for (int x = 1; x <= n; ++x)
        cbit_[x] = special7_ && pos_[x] >= 0 ? (u64)1 << pos_[x] : 0;
    rel77_ = 0;
    if (nEx_ == 2)
        for (int j = 0; j < gsz_[0]; ++j)
            for (int q = 0; q < gsz_[1]; ++q)
                if (gk_[0][j] * gk_[1][q] <= n)
                    rel77_ |= cbit_[gk_[0][j] * gk_[1][q]];
    /* (P7) For 49..90 keep only ratios with u <= RELAX_U in the relaxation.
       At 49..55 the largest k of G_7 is 6 because 49 is exceptional. */
    if (special7_) {
        rLow_ = upTo_[RELAX_U];
        relaxLow_ = lowBits(rLow_);
    } else {
        rLow_ = R_;
        relaxLow_ = ~(u64)0;
    }
    pcRel_ = 0;
    for (int i = 0; i < G_; ++i) {
        int count = 0;
        Choice *all = allChoices(i, &count);
        for (int j = 0; j < count; ++j)
            pcRel_ |= all[j].pc;
        if (nEx_ == 2 && i <= 1)
            setChoices(&full_, i, copyChoices(all, count), count);
        count = dropDominated(all, count);
        if (nEx_ < 2 || i > 1)
            setChoices(&full_, i, copyChoices(all, count), count);
        if (special7_) {
            Choice *r = copyChoices(all, count);
            for (int j = 0; j < count; ++j) {
                r[j].ss &= relaxLow_;
                r[j].tt &= relaxLow_;
                r[j].sp &= relaxLow_;
                r[j].sn &= relaxLow_;
                r[j].pc = 0;
            }
            const int rc = dropDominated(r, count);
            setChoices(&relaxed_, i, r, rc);
        }
        setChoices(&exact_, i, all, count);
    }
    sharedFull_ = false;
    if (special7_)
        clearShared();
    /* no case of (P9) yet: the small table below does not depend on it */
    side_[0] = side_[1] = 0;
    pcCheck_ = relCS_ = relCT_ = 0;
    exactL_ = &exact_;
    /* exact fronts of the groups with m <= 3 for every mask of the ratios 2, 3, 3/2 */
    Ls_ = 0;
    while (Ls_ < G_ && gm_[Ls_] > 3)
        ++Ls_;
    bigElems_ = G_ > 0 ? sumM_[0] - sumM_[Ls_] : 0;
    nsr_ = upTo_[M_ < 3 ? M_ : 3];
    const size_t keys = (size_t)1 << (4 * nsr_);
    free(smallOff_);
    free(smallLen_);
    free(smallPool_);
    smallOff_ = xcalloc(keys, sizeof *smallOff_);
    smallLen_ = xcalloc(keys, sizeof *smallLen_);
    smallPool_ = xcalloc(keys * 2 * (size_t)(n + 1), 1);
    clearMemo(&c0->exact);
    size_t total = 0;
    const u64 low = lowBits(nsr_);
    for (size_t k = 0; k < keys; ++k) {
        const Mask m = {k & low, (k >> nsr_) & low, (k >> (2 * nsr_)) & low,
                        (k >> (3 * nsr_)) & low, 0, 0, 0};
        const Front f = dp(c0, &exact_, Ls_, m);
        smallOff_[k] = total;
        smallLen_[k] = f.len;
        memcpy(smallPool_ + 2 * total, f.p, 2 * f.len);
        total += f.len;
    }
}

/* ------------------------------------------------------------------ search over C */

static long best_;                          /* best value found so far (shared) */
static bool found_;                         /* a pair better than a(n-1) was found */
static int wS_[MAXN], wT_[MAXN], wnS_, wnT_; /* its witness */

static long readBest(void) {
    long b;
    OMP(omp atomic read)
    b = best_;
    return b;
}

static bool canS(const Ctx *c, int z) {
    for (int i = 0; i < c->xs; ++i)
        if (c->cntT[rid_[z][c->S[i]]] != 0)
            return false;
    return true;
}

static bool canT(const Ctx *c, int z) {
    for (int i = 0; i < c->ys; ++i)
        if (c->cntS[rid_[z][c->T[i]]] != 0)
            return false;
    return true;
}

/* Puts x into S; the ratios that are new in SS are stored in fresh[0 .. *nFresh-1]. */
static void addS(Ctx *c, int x, Mask *m, int *fresh, int *nFresh) {
    *nFresh = 0;
    for (int i = 0; i < c->xs; ++i) {
        const int r = rid_[x][c->S[i]];
        if (c->cntS[r]++ == 0)
            fresh[(*nFresh)++] = r;
        m->ss |= rbit_[x][c->S[i]];
    }
    for (int i = 0; i < c->ys; ++i) {
        if (x > c->T[i])
            m->sp |= rbit_[x][c->T[i]];
        else
            m->sn |= rbit_[x][c->T[i]];
    }
    m->cs |= cbit_[x];
    c->S[c->xs++] = x;
}

static void removeS(Ctx *c) {
    const int x = c->S[--c->xs];
    for (int i = 0; i < c->xs; ++i)
        --c->cntS[rid_[x][c->S[i]]];
}

/* Puts x into T; the ratios that are new in TT are stored in fresh[0 .. *nFresh-1]. */
static void addT(Ctx *c, int x, Mask *m, int *fresh, int *nFresh) {
    *nFresh = 0;
    for (int i = 0; i < c->ys; ++i) {
        const int r = rid_[x][c->T[i]];
        if (c->cntT[r]++ == 0)
            fresh[(*nFresh)++] = r;
        m->tt |= rbit_[x][c->T[i]];
    }
    for (int i = 0; i < c->xs; ++i) {
        if (c->S[i] > x)
            m->sp |= rbit_[c->S[i]][x];
        else
            m->sn |= rbit_[c->S[i]][x];
    }
    m->ct |= cbit_[x];
    c->T[c->ys++] = x;
}

static void removeT(Ctx *c) {
    const int x = c->T[--c->ys];
    for (int i = 0; i < c->ys; ++i)
        --c->cntT[rid_[x][c->T[i]]];
}

/* Clears `bit` of next[q] for every undecided center element z = cen_[q] (q > j) that
   forms one of the fresh ratios with an element of other[0 .. nOther-1]. */
static void block(uint8_t *next, int j, const int *fresh, int nFresh, const int *other,
                  int nOther, uint8_t bit) {
    for (int f = 0; f < nFresh; ++f) {
        const int u = fresh[f] / (n_ + 1), v = fresh[f] % (n_ + 1);
        for (int i = 0; i < nOther; ++i) {
            const int y = other[i];
            if (y % v == 0 && y / v * u <= n_) { /* z / y = u / v */
                const int q = pos_[y / v * u];
                if (q > j)
                    next[q] &= (uint8_t)~bit;
            }
            if (y % u == 0) { /* y / z = u / v */
                const int q = pos_[y / u * v];
                if (q > j)
                    next[q] &= (uint8_t)~bit;
            }
        }
    }
}

/* (P3) best split of the F primes in (n/2, n]: j in S, F + 1 - j in T, 1 <= j <= F */
static long bestSplit(int x, int y, int *jOut) {
    const int total = x + y + F_ + 1;
    long best = -1;
    for (int half = 0; half < 2; ++half) {
        int j = (total + half) / 2 - x;
        j = j < 1 ? 1 : (j > F_ ? F_ : j);
        const long v = (long)(x + j) * (y + F_ + 1 - j);
        if (v > best) {
            best = v;
            *jOut = j;
        }
    }
    return best;
}

/* (P7) max X*Y with X >= x0, Y >= y0, X - x0 <= capS, Y - y0 <= capT,
   (X - x0) + (Y - y0) <= capA, where capA <= capS + capT */
static long boxBound(int x0, int y0, int capS, int capT, int capA) {
    const int total = x0 + y0 + capA;
    int hi = x0 + capS, lo = total - y0 - capT;
    if (hi > total - y0)
        hi = total - y0;
    if (lo < x0)
        lo = x0;
    long best = 0;
    for (int half = 0; half < 2; ++half) {
        int x = (total + half) / 2;
        x = x > hi ? hi : (x < lo ? lo : x);
        const long v = (long)x * (total - x);
        if (v > best)
            best = v;
    }
    return best;
}

/* (P7) cheap bound: groups with m <= 3 exactly, all other remaining elements free */
static long cheapBound(const Ctx *c, int j, const Mask *m) {
    const u64 low = lowBits(nsr_);
    const size_t k = (size_t)((m->ss & low) | (m->tt & low) << nsr_ |
                              (m->sp & low) << (2 * nsr_) | (m->sn & low) << (3 * nsr_));
    const uint8_t *p = smallPool_ + 2 * smallOff_[k];
    const int rest = K_ - j + bigElems_ + F_ - 1;
    long best = 0;
    for (size_t t = 0; t < smallLen_[k]; ++t) {
        const long v = boxBound(c->xs + extraS_ + p[2 * t] + 1,
                                c->ys + extraT_ + p[2 * t + 1] + 1, rest, rest, rest);
        if (v > best)
            best = v;
    }
    return best;
}

/* (P7) Partition the eligible remaining elements into cliques. Two elements
   conflict on one side if their ratio already occurs on the opposite side.
   By (P2), at most one member of each clique can be added to this side. */
static int cliqueCap(const Ctx *c, int j, int bit, const uint16_t *opposite) {
    int label[MAXN], count = 0;
    for (int i = j; i < K_; ++i) {
        if (!(c->ok[j][i] & bit)) {
            label[i] = -1;
            continue;
        }
        int r = 0;
        for (; r < count; ++r) {
            int q = j;
            for (; q < i; ++q)
                if (label[q] == r && !opposite[rid_[cen_[q]][cen_[i]]])
                    break;
            if (q == i)
                break;
        }
        if (r == count)
            ++count;
        label[i] = r;
    }
    return count;
}

/* (P7) full bound: all groups by dp, remaining center elements by where they still fit */
static long fullBound(const Ctx *c, int j) {
    int cS = 0, cT = 0, cA = 0;
    for (int q = j; q < K_; ++q) {
        cS += c->ok[j][q] & 1;
        cT += c->ok[j][q] >> 1;
        cA += c->ok[j][q] != 0;
    }
    if (special7_) {
        if (c->xs >= 2 && cT > 1)
            cT = cliqueCap(c, j, 2, c->cntS);
        if (c->ys >= 2 && cS > 1)
            cS = cliqueCap(c, j, 1, c->cntT);
        if (cA > cS + cT)
            cA = cS + cT;
    }
    const uint8_t *p = c->front[j];
    long best = 0;
    for (size_t t = 0; t < c->frontLen[j]; ++t) {
        const long v = boxBound(c->xs + extraS_ + p[2 * t] + 1,
                                c->ys + extraT_ + p[2 * t + 1] + 1, cS + F_ - 1, cT + F_ - 1,
                                cA + F_ - 1);
        if (v > best)
            best = v;
    }
    return best;
}

static void setFront(Ctx *c, int j, const Mask *m) {
    const Front f = dp(c, special7_ ? &relaxed_ : &exact_, 0, *m);
    memcpy(c->front[j], f.p, 2 * f.len);
    c->frontLen[j] = f.len;
    c->stale[j] = false;
}

/* The front of a child starts as the parent's front. If the child added bits to the
   mask, its own front is dominated by the parent's (fewer choices fit), so the parent's
   front still gives an upper bound; it is replaced only if that bound does not prune. */
static void childFront(Ctx *c, int j, const Mask *parent, const Mask *child) {
    memcpy(c->front[j + 1], c->front[j], 2 * c->frontLen[j]);
    c->frontLen[j + 1] = c->frontLen[j];
    c->stale[j + 1] = ((parent->ss ^ child->ss) | (parent->tt ^ child->tt) |
                       (parent->sp ^ child->sp) | (parent->sn ^ child->sn)) & relaxLow_;
}

/* Rebuilds the choices of the groups from..G_-1 for a front pair (>= needA, >= needB)
   of dp(from, used). */
static void reconstruct(Ctx *c, int from, Mask used, int needA, int needB) {
    const Layout *L = exactL_;
    for (int level = from; level < G_; ++level) {
        const Mask key = makeKey(L, level, &used);
        int pick = -1;
        Mask next = key;
        for (int i = 0; i < L->nLv[level] && pick < 0; ++i) {
            const Choice *o = &L->lv[level][i];
            if (!compatible(o, &key))
                continue;
            next = advance(L, level, &key, o);
            const Front sub = dp(c, L, level + 1, next);
            for (size_t t = 0; t < sub.len && pick < 0; ++t)
                if (sub.p[2 * t] + o->a >= needA && sub.p[2 * t + 1] + o->b >= needB)
                    pick = i;
        }
        if (pick < 0)
            fail("internal error: no witness at n=%d", n_);
        const Choice *o = &L->lv[level][pick];
        used = next;
        needA = needA > o->a ? needA - o->a : 0;
        needB = needB > o->b ? needB - o->b : 0;
        c->choice[level] = pick;
    }
}

/* Does a pair (a + a', b + b') with (a', b') in f beat `value`? */
static bool beats(const Ctx *c, const Front *f, int a, int b, long value) {
    for (size_t t = 0; t < f->len; ++t) {
        int j = 1;
        if (bestSplit(c->xs + extraS_ + a + f->p[2 * t], c->ys + extraT_ + b + f->p[2 * t + 1],
                      &j) > value)
            return true;
    }
    return false;
}

/* Index the G_7 choices by their contributions a, b, leaving the DP order
   intact. Row a has a sentinel at b = m - a + 1 since a + b <= m. */
static int *order7_;
static int begin7_[MAXM + 1][MAXM + 2];

static void indexSeven(void) {
    const int m = gsz_[0], count = exactL_->nLv[0];
    const Choice *ch = exactL_->lv[0];
    int sizes[MAXM + 1][MAXM + 1] = {{0}};
    for (int i = 0; i < count; ++i)
        ++sizes[ch[i].a][ch[i].b];
    int pos = 0;
    for (int a = 0; a <= m; ++a) {
        for (int b = 0; b <= m - a; ++b) {
            begin7_[a][b] = pos;
            pos += sizes[a][b];
        }
        begin7_[a][m - a + 1] = pos;
    }
    free(order7_);
    order7_ = xcalloc((size_t)count, sizeof *order7_);
    for (int i = 0; i < count; ++i) {
        const int a = ch[i].a, b = ch[i].b;
        order7_[begin7_[a][b] + (--sizes[a][b])] = i;
    }
}

static void leaf(Ctx *c, Mask used) {
    const long current = readBest();
    long value = current;
    int needA = -1, needB = -1, split = 1;
    if (!special7_) {
        const Front f = dp(c, exactL_, 0, used); /* exact groups (P5) */
        for (size_t t = 0; t < f.len; ++t) {
            const int a = f.p[2 * t], b = f.p[2 * t + 1];
            int j = 1;
            const long v = bestSplit(c->xs + extraS_ + a, c->ys + extraT_ + b, &j);
            if (v > value) {
                value = v;
                needA = a;
                needB = b;
                split = j;
            }
        }
        if (needA < 0)
            return;
        reconstruct(c, 0, used, needA, needB);
    } else {
        const Layout *L = exactL_;
        const Mask key = makeKey(L, 0, &used);
        Mask after = key;
        /* Dropping all constraints from G_7 and 77 bounds the suffix.
           Compute every threshold before another dp call invalidates upper. */
        const Front upper = dp(c, &exact_, 1, used);
        const int m = gsz_[0];
        int threshold[MAXM + 1];
        for (int a = 0, b = m + 1; a <= m; ++a) {
            while (b > 0 && beats(c, &upper, a, b - 1, current))
                --b;
            threshold[a] = b;
        }
        for (int left = 0; left <= m; ++left) {
            if (threshold[left] > m - left)
                continue;
            const int end = begin7_[left][m - left + 1];
            for (int u = begin7_[left][threshold[left]]; u < end; ++u) {
                const int i = order7_[u];
                const Choice *o = &L->lv[0][i];
                if (!compatible(o, &key))
                    continue;
                if (L->rules77) {
                    const Front up = dp(c, &exact_, 1, advance(&exact_, 0, &key, o));
                    if (!beats(c, &up, o->a, o->b, value))
                        continue;
                }
                const Mask next = advance(L, 0, &key, o);
                const Front sub = dp(c, L, 1, next);
                for (size_t t = 0; t < sub.len; ++t) {
                    const int a = o->a + sub.p[2 * t], b = o->b + sub.p[2 * t + 1];
                    int j = 1;
                    const long v = bestSplit(c->xs + extraS_ + a, c->ys + extraT_ + b, &j);
                    if (v > value) {
                        value = v;
                        needA = a;
                        needB = b;
                        split = j;
                        c->choice[0] = i;
                        after = next;
                    }
                }
            }
        }
        if (needA < 0)
            return;
        const Choice *o = &L->lv[0][c->choice[0]];
        reconstruct(c, 1, after, needA - o->a, needB - o->b);
    }
    int S[MAXN], T[MAXN], ns = 0, nt = 0;
    for (int i = 0; i < c->xs; ++i)
        S[ns++] = c->S[i];
    for (int i = 0; i < c->ys; ++i)
        T[nt++] = c->T[i];
    for (int e = 0; e < nEx_; ++e) { /* (P9) */
        if (side_[e] == 1)
            S[ns++] = e == 0 ? 49 : 77;
        else if (side_[e] == 2)
            T[nt++] = e == 0 ? 49 : 77;
    }
    for (int level = 0; level < G_; ++level) {
        const Choice *o = &exactL_->lv[level][c->choice[level]];
        for (int k = 1; k <= gm_[level]; ++k) {
            if ((o->sbits >> k) & 1)
                S[ns++] = k * gp_[level];
            if ((o->tbits >> k) & 1)
                T[nt++] = k * gp_[level];
        }
    }
    S[ns++] = sing_[0]; /* (P3) the common element */
    T[nt++] = sing_[0];
    for (int i = 1; i < F_; ++i) {
        if (i < split)
            S[ns++] = sing_[i];
        else
            T[nt++] = sing_[i];
    }
    OMP(omp critical(record))
    {
        if (value > best_) {
            OMP(omp atomic write)
            best_ = value;
            found_ = true;
            memcpy(wS_, S, sizeof S);
            memcpy(wT_, T, sizeof T);
            wnS_ = ns;
            wnT_ = nt;
        }
    }
}

/* Counts are diagnostic only. Saturate both local and combined counts. */
static long long addNodes(long long a, long long b) {
    return b > LLONG_MAX - a ? LLONG_MAX : a + b;
}

static void search(Ctx *c, int j, Mask used, bool first) {
    c->nodes = addNodes(c->nodes, 1);
    const long best = readBest();
    if (fullBound(c, j) <= best) /* at j = K_ an upper bound; leaf() finds the value */
        return;
    if (c->stale[j]) {
        setFront(c, j, &used);
        if (fullBound(c, j) <= best)
            return;
    }
    if (j == K_) {
        leaf(c, used);
        return;
    }
    const int x = cen_[j];
    const uint8_t *ok = c->ok[j];
    uint8_t *next = c->ok[j + 1];
    if (ok[j] & 1) {
        Mask m = used;
        int fresh[MAXN], nFresh;
        addS(c, x, &m, fresh, &nFresh);
        /* (P7) z is newly blocked from S by r(z, x) in TT, from T by a new SS ratio */
        for (int q = j + 1; q < K_; ++q)
            next[q] = c->cntT[rid_[cen_[q]][x]] == 0 ? ok[q] : (uint8_t)(ok[q] & 2);
        block(next, j, fresh, nFresh, c->T, c->ys, 2);
        childFront(c, j, &used, &m);
        search(c, j + 1, m, true);
        removeS(c);
    }
    if (first && (ok[j] & 2)) { /* (P6) */
        Mask m = used;
        int fresh[MAXN], nFresh;
        addT(c, x, &m, fresh, &nFresh);
        for (int q = j + 1; q < K_; ++q)
            next[q] = c->cntS[rid_[cen_[q]][x]] == 0 ? ok[q] : (uint8_t)(ok[q] & 1);
        block(next, j, fresh, nFresh, c->S, c->xs, 1);
        childFront(c, j, &used, &m);
        search(c, j + 1, m, true);
        removeT(c);
    }
    for (int q = j + 1; q < K_; ++q)
        next[q] = ok[q];
    childFront(c, j, &used, &used);
    search(c, j + 1, used, first);
}

/* Tasks: the choices (0 none, 1 S, 2 T) for the first `depth` center elements. */
static uint8_t *tasks_;
static size_t nTasks_, capBytes_;
static int depth_;

static void collect(Ctx *c, int j, Mask used, bool first, uint8_t *code) {
    if (cheapBound(c, j, &used) <= best_)
        return;
    if (j == depth_) {
        const size_t need = (nTasks_ + 1) * (size_t)depth_;
        if (need > capBytes_) {
            capBytes_ = 2 * need + 1024;
            uint8_t *grown = realloc(tasks_, capBytes_);
            if (grown == NULL)
                fail("out of memory");
            tasks_ = grown;
        }
        if (depth_ > 0)
            memcpy(tasks_ + nTasks_ * (size_t)depth_, code, (size_t)depth_);
        ++nTasks_;
        return;
    }
    const int x = cen_[j];
    if (canS(c, x)) {
        Mask m = used;
        int fresh[MAXN], nFresh;
        addS(c, x, &m, fresh, &nFresh);
        code[j] = 1;
        collect(c, j + 1, m, true, code);
        removeS(c);
    }
    if (first && canT(c, x)) {
        Mask m = used;
        int fresh[MAXN], nFresh;
        addT(c, x, &m, fresh, &nFresh);
        code[j] = 2;
        collect(c, j + 1, m, true, code);
        removeT(c);
    }
    code[j] = 0;
    collect(c, j + 1, used, first, code);
}

static bool firstInit_; /* (P6) is used only if no exceptional number is used (P9) */

static void runTask(Ctx *c, const uint8_t *code) {
    Mask m = {0, 0, 0, 0, 0, 0, 0};
    bool first = firstInit_;
    int fresh[MAXN], nFresh;
    for (int j = 0; j < depth_; ++j) {
        if (code[j] == 1)
            addS(c, cen_[j], &m, fresh, &nFresh);
        else if (code[j] == 2)
            addT(c, cen_[j], &m, fresh, &nFresh);
        first = first || code[j] != 0;
    }
    for (int q = depth_; q < K_; ++q)
        c->ok[depth_][q] = (uint8_t)(canS(c, cen_[q]) | canT(c, cen_[q]) << 1);
    setFront(c, depth_, &m);
    search(c, depth_, m, first);
    for (int j = depth_ - 1; j >= 0; --j) {
        if (code[j] == 1)
            removeS(c);
        else if (code[j] == 2)
            removeT(c);
    }
}

static Ctx *ctx_;
static int nThreads_;

/* (P9) case k: 49 and 77 unused (0), in S (1) or in T (2); the first used one is in S.
   With 77, the cases where it can matter most come first, so that good values are
   found early. */
static void setCase(int k) {
    static const int cases[5][2] = {{0, 0}, {1, 0}, {1, 2}, {1, 1}, {0, 1}};
    side_[0] = cases[k][0];
    side_[1] = cases[k][1];
    extraS_ = (side_[0] == 1) + (side_[1] == 1);
    extraT_ = (side_[0] == 2) + (side_[1] == 2);
    pcCheck_ = side_[0] == 1 ? pcRel_ : 0;
    relCT_ = pcCheck_ | (side_[1] == 1 ? rel77_ : 0);
    relCS_ = side_[1] == 2 ? rel77_ : 0;
    exactL_ = side_[1] != 0 ? &full_ : &exact_;
    if (special7_)
        indexSeven();
    firstInit_ = side_[0] != 0 || side_[1] != 0;
}

/* Returns a(n) for n >= 2 given a(n-1); sets found_ and the witness if a(n) > a(n-1). */
static long computeTerm(int n, long previous, long long *nodes) {
    setup(n, &ctx_[0]);
    for (int t = 0; t < nThreads_; ++t)
        ctx_[t].overflowUsed = false;
    best_ = previous;
    found_ = false;
    depth_ = K_ < SPLIT_DEPTH ? K_ : SPLIT_DEPTH;
    *nodes = 0;
    const int nCases = nEx_ == 0 ? 1 : (nEx_ == 1 ? 2 : 5);
    /* Try 49 in S and 77 in T first when both exist. This only affects
       how soon a good lower bound is found. All five cases are searched. */
    static const int order[5] = {2, 0, 1, 3, 4};
    for (int step = 0; step < nCases; ++step) {
        const int k = nCases == 5 ? order[step] : step;
        setCase(k);
        for (int t = 0; t < nThreads_; ++t) /* exact fronts depend on the case */
            clearMemo(&ctx_[t].exact);
        nTasks_ = 0;
        uint8_t code[SPLIT_DEPTH + 1];
        const Mask none = {0, 0, 0, 0, 0, 0, 0};
        collect(&ctx_[0], 0, none, firstInit_, code);
        for (int t = 0; t < nThreads_; ++t)
            ctx_[t].nodes = 0;
        const long count = (long)nTasks_;
        OMP(omp parallel for schedule(dynamic, 1) num_threads(nThreads_))
        for (long i = 0; i < count; ++i) {
#ifdef _OPENMP
            Ctx *c = &ctx_[omp_get_thread_num()];
#else
            Ctx *c = &ctx_[0];
#endif
            /* At depth zero collect records one empty prefix without allocating
               tasks_. Neither pointer arithmetic nor a read is needed then. */
            runTask(c, depth_ == 0 ? NULL : tasks_ + (size_t)i * (size_t)depth_);
        }
        for (int t = 0; t < nThreads_; ++t)
            *nodes = addNodes(*nodes, ctx_[t].nodes);
    }
    side_[0] = side_[1] = 0;
    extraS_ = extraT_ = 0;
    return best_;
}

/* Direct check of a witness: subsets of {1..n}, all products distinct, value. */
static bool checkWitness(const int *S, int ns, const int *T, int nt, int n, long value) {
    static unsigned char seen[MAXN * MAXN + 1], inS[MAXN + 1], inT[MAXN + 1];
    memset(seen, 0, sizeof seen);
    memset(inS, 0, sizeof inS);
    memset(inT, 0, sizeof inT);
    for (int i = 0; i < ns; ++i) {
        if (S[i] < 1 || S[i] > n || inS[S[i]])
            return false;
        inS[S[i]] = 1;
    }
    for (int i = 0; i < nt; ++i) {
        if (T[i] < 1 || T[i] > n || inT[T[i]])
            return false;
        inT[T[i]] = 1;
    }
    for (int i = 0; i < ns; ++i)
        for (int j = 0; j < nt; ++j) {
            if (seen[S[i] * T[j]])
                return false;
            seen[S[i] * T[j]] = 1;
        }
    return (long)ns * nt == value;
}

/* ------------------------------------------------------------------ files */

static mode_t fileMode = 0644;

static void checkPlainFile(int fd, const char *name) { /* regular, exactly one link */
    struct stat st;
    if (fstat(fd, &st) != 0)
        fail("fstat %s: %s", name, strerror(errno));
    if (!S_ISREG(st.st_mode) || st.st_nlink != 1)
        fail("%s is not a plain file with one link", name);
}

static void takeLock(void) {
    const int fd = open(lockName, O_RDWR | O_CREAT | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC, 0644);
    if (fd < 0)
        fail("open %s: %s", lockName, strerror(errno));
    checkPlainFile(fd, lockName);
    if (flock(fd, LOCK_EX | LOCK_NB) != 0) {
        if (errno == EWOULDBLOCK)
            fail("another run holds %s", lockName);
        fail("flock %s: %s", lockName, strerror(errno));
    }
    /* the descriptor stays open until the program ends */
}

enum { MAX_DIGITS = 18 };

static bool parseNumber(const char *text, size_t length, long low, long high, long *value) {
    if (length == 0 || length > MAX_DIGITS)
        return false;
    char buffer[MAX_DIGITS + 1];
    for (size_t i = 0; i < length; ++i) {
        if (text[i] < '0' || text[i] > '9')
            return false;
        buffer[i] = text[i];
    }
    buffer[length] = '\0';
    errno = 0;
    char *end = NULL;
    *value = strtol(buffer, &end, 10);
    return errno == 0 && *end == '\0' && *value >= low && *value <= high;
}

/* Parse every row, with or without a final newline. O_NONBLOCK lets us
   reject a FIFO via fstat even when no writer has opened it. */
static int readSaved(long *saved) {
    const int fd = open(bfileName, O_RDONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) {
        if (errno == ENOENT)
            return 0;
        fail("open %s: %s", bfileName, strerror(errno));
    }
    checkPlainFile(fd, bfileName);
    /* Two decimal fields, a space and a newline per row, plus one byte
       to detect an oversized file without allocating unbounded memory. */
    char data[MAXN * (2 * MAX_DIGITS + 2) + 1];
    size_t size = 0;
    for (;;) {
        if (size == sizeof data)
            fail("%s: file too large", bfileName);
        const ssize_t got = read(fd, data + size, sizeof data - size);
        if (got < 0)
            fail("read %s: %s", bfileName, strerror(errno));
        if (got == 0)
            break;
        size += (size_t)got;
    }
    close(fd);
    int count = 0;
    size_t pos = 0;
    while (pos < size) {
        const char *nl = memchr(data + pos, '\n', size - pos);
        const size_t end = nl == NULL ? size : (size_t)(nl - data);
        const char *line = data + pos;
        const size_t length = end - pos;
        const char *space = memchr(line, ' ', length);
        const long n = count + 1;
        long index = 0, value = 0;
        if (n > MAXN)
            fail("%s: more than %d lines", bfileName, MAXN);
        if (space == NULL ||
            !parseNumber(line, (size_t)(space - line), n, n, &index) ||
            !parseNumber(space + 1, length - (size_t)(space - line) - 1, 1,
                         (n + 1) * (n + 1) / 4, &value)) /* |S| + |T| <= n + 1 */
            fail("%s: bad line %ld: \"%.*s\"", bfileName, n, (int)length, line);
        if (n > 1 && value < saved[n - 1]) /* (P8) */
            fail("%s: line %ld is smaller than line %ld", bfileName, n, n - 1);
        saved[n] = value;
        count = (int)n;
        pos = nl == NULL ? size : end + 1;
    }
    return count;
}

/* Replaces the b-file by a(1..count), atomically. */
static void writeAll(const long *a, int count) {
    char tempName[64];
    snprintf(tempName, sizeof tempName, "%s.XXXXXX", bfileName);
    const int fd = mkstemp(tempName);
    if (fd < 0)
        fail("mkstemp: %s", strerror(errno));
    if (fchmod(fd, fileMode) != 0) { /* mkstemp creates the file with mode 0600 */
        const int saved = errno;
        close(fd);
        unlink(tempName);
        fail("fchmod: %s", strerror(saved));
    }
    FILE *file = fdopen(fd, "w");
    if (file == NULL) {
        const int saved = errno;
        close(fd);
        unlink(tempName);
        fail("fdopen: %s", strerror(saved));
    }
    bool ok = true;
    for (int n = 1; n <= count && ok; ++n)
        ok = fprintf(file, "%d %ld\n", n, a[n]) > 0;
    ok = ok && fflush(file) == 0 && fsync(fileno(file)) == 0;
    ok = fclose(file) == 0 && ok;
    struct stat st;
    if (ok && lstat(bfileName, &st) == 0 && (!S_ISREG(st.st_mode) || st.st_nlink != 1)) {
        unlink(tempName);
        fail("%s is not a plain file with one link; not replacing it", bfileName);
    }
    if (!ok || rename(tempName, bfileName) != 0) {
        const int saved = errno;
        unlink(tempName);
        fail("writing %s: %s", bfileName, strerror(saved));
    }
}

static void usage(FILE *out) {
    fprintf(out,
            "Usage: 397205_04 N   (1 <= N <= %d)\n"
            "Computes a(1..N) of A397205 with progress and witnesses on stderr.\n"
            "Prints the complete list on stdout at the end. Updates %s after each\n"
            "new term. Saved terms in range are recomputed and compared.\n",
            MAXN, bfileName);
}

static void printSet(const char *name, int *x, int count) {
    for (int i = 1; i < count; ++i) /* sort for printing */
        for (int j = i; j > 0 && x[j - 1] > x[j]; --j) {
            const int t = x[j];
            x[j] = x[j - 1];
            x[j - 1] = t;
        }
    fprintf(stderr, "  %s = {", name);
    for (int i = 0; i < count; ++i) {
        if (i != 0)
            fputs(i % 14 == 0 ? ",\n       " : ", ", stderr);
        fprintf(stderr, "%d", x[i]);
    }
    fputs("}\n", stderr);
}

int main(int argc, char **argv) {
    if (argc == 2 && strcmp(argv[1], "--help") == 0) {
        usage(stdout);
        return EXIT_SUCCESS;
    }
    long lastN = 0;
    if (argc != 2 || !parseNumber(argv[1], strlen(argv[1]), 1, MAXN, &lastN)) {
        usage(stderr);
        return EXIT_FAILURE;
    }
    const mode_t mask = umask(0);
    umask(mask);
    fileMode = 0666 & ~mask;
    takeLock();
    static long saved[MAXN + 1], a[MAXN + 1];
    const int nSaved = readSaved(saved);

#ifdef _OPENMP
    nThreads_ = omp_get_max_threads();
#else
    nThreads_ = 1;
#endif
    ctx_ = xcalloc((size_t)nThreads_, sizeof *ctx_);
    for (int t = 0; t < nThreads_; ++t) {
        ctx_[t].exact.table = xcalloc(TABLE_SIZE, sizeof(Entry));
        ctx_[t].exact.pool = xcalloc(2 * POOL_PAIRS, 1);
        /* touched only if the shared memo gets full */
        ctx_[t].overflow.table = xcalloc(TABLE_SIZE, sizeof(Entry));
        ctx_[t].overflow.pool = xcalloc(2 * POOL_PAIRS, 1);
        ctx_[t].cntS = xcalloc((size_t)(MAXN + 1) * (MAXN + 1), sizeof(uint16_t));
        ctx_[t].cntT = xcalloc((size_t)(MAXN + 1) * (MAXN + 1), sizeof(uint16_t));
    }
    sharedTable_ = xcalloc(SHARED_SIZE, sizeof *sharedTable_);
    sharedPool_ = xcalloc(2 * SHARED_PAIRS, 1);

    static int S[MAXN], T[MAXN];
    int ns = 1, nt = 1;
    S[0] = T[0] = 1; /* a(1) = 1 */
    for (int n = 1; n <= lastN; ++n) {
        struct timespec t0, t1;
        clock_gettime(CLOCK_MONOTONIC, &t0);
        long long nodes = 0;
        long value = 1;
        if (n >= 2) {
            value = computeTerm(n, a[n - 1], &nodes);
            if (found_) {
                memcpy(S, wS_, sizeof S);
                memcpy(T, wT_, sizeof T);
                ns = wnS_;
                nt = wnT_;
            } else if (value != a[n - 1]) {
                fail("internal error at n=%d", n);
            }
        }
        if (!checkWitness(S, ns, T, nt, n, value)) /* (P8) */
            fail("internal error: invalid witness for n=%d", n);
        clock_gettime(CLOCK_MONOTONIC, &t1);
        a[n] = value;
        if (n <= nSaved) {
            if (saved[n] != value)
                fail("a(%d) = %ld differs from the saved value %ld; file not changed", n, value,
                     saved[n]);
        } else {
            writeAll(a, n);
        }
        const double seconds =
            (double)(t1.tv_sec - t0.tv_sec) + 1e-9 * (double)(t1.tv_nsec - t0.tv_nsec);
        fprintf(stderr, "a(%d) = %ld = %d * %d  (%.2f s, %s%lld nodes%s)\n",
                n, value, ns, nt, seconds,
                nodes == LLONG_MAX ? ">=" : "", nodes,
                sharedFull_ ? "; shared memo full, increasing SHARED_BITS may help" : "");
        printSet("S", S, ns);
        printSet("T", T, nt);
        fputc('\n', stderr);
    }
    for (int n = 1; n <= lastN; ++n)
        if (printf(n == 1 ? "%ld" : ", %ld", a[n]) < 0)
            fail("writing to stdout");
    if (printf("\n") < 0 || fflush(stdout) != 0)
        fail("writing to stdout");
    return EXIT_SUCCESS;
}
