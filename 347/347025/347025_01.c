/*
 * A347025. Maximum size of a family of nonempty subsets of [n] such
 * that no member is the union of other members.
 *
 * cc -O2 -std=c11 -Wall -Wextra -Wpedantic -Wconversion -Wshadow -Werror \
 *    347025_01.c -o 347025_01
 * ./347025_01 [nmax]       prints a(0), ..., a(nmax), with 0 <= nmax <= 8
 * ./347025_01 --cases      lists the upper-bound SAT instances
 * ./347025_01 --cnf NAME   writes one such instance in DIMACS format
 *
 * For n <= 4 the program enumerates every family. For n = 5, ..., 8
 * it builds and checks explicit families, then applies the known upper
 * bounds from the computation for Erdős Problem 1023. The upper bounds
 * for n = 5, 6, 7 exclude sizes 14, 25, 45, respectively. For n = 8
 * the 35-lemma upper-bound proof uses relabeling, private elements,
 * and splitting the family by membership of element 1. Its SAT
 * instances (L1 through V4) were checked with LRAT proofs. In the
 * proof, P1a--P4 handle families with singletons. Without singletons,
 * both parts of a split are union-free families on seven points, so
 * each has size at most 44 by L1. A selected full set forces one part
 * to have size one, by splitting at its private element. M7 excludes
 * a seven-element set, and S6a--S6c exclude a six-element set. L7a/b
 * then cover families with only sizes 2 through 4. With a five-set
 * present, Q1a/Q2a cover families without pairs. With pairs, the R5
 * cases cover a five-set omitting some pair endpoint, and V2--V4
 * cover five-sets containing every pair endpoint.
 * The 8-point construction is the K_2 case
 * of its extremal-family classification. See also:
 * https://www.erdosproblems.com/1023
 *
 * CNF replay, for example:
 *   ./347025_01 --cnf L1 > L1.cnf
 *   cadical -q --lrat --binary=false L1.cnf L1.lrat
 *   cake_lpr L1.cnf L1.lrat
 * CaDiCaL exits with status 20 for UNSAT. An independent proof checker
 * must verify the resulting LRAT file. Run every listed case to replay
 * all bounds. The ordinary sequence mode uses the previously checked
 * bounds and needs no solver.
 */
#include <stdbool.h>
#include <limits.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

enum { MAX_N = 8, MASKS = 1 << MAX_N };
/* At most 255 selection variables, 1024 private-element variables,
   and 255^2 counter variables. The encoding uses fewer than 200000
   clauses: <= 8*3^7 + 255 union clauses, <= 255 + 3 fixed literals
   and <= 2*255^2 + 2*255 counter clauses. */
_Static_assert(INT_MAX >= 200000, "DIMACS counters require a sufficiently wide int");

enum { E1 = 1, E2 = 2, E3 = 4, E4 = 8, E5 = 16, E6 = 32, E7 = 64, E8 = 128 };
enum { PAIR12 = E1 | E2, FIRST5 = 31, FIRST6 = 63,
       FROM2_TO6 = FIRST6 ^ E1, FROM2_TO7 = 127 ^ E1,
       FROM3_TO7 = 127 ^ PAIR12 };

static int bit_count(unsigned mask)
{
    int count = 0;
    while (mask != 0u) {
        mask &= mask - 1u;
        ++count;
    }
    return count;
}

static bool in_list(unsigned value, const unsigned *items, size_t count)
{
    for (size_t i = 0; i < count; ++i)
        if (items[i] == value)
            return true;
    return false;
}

/* C is a union of other members iff the union of all its proper
   member subsets equals C. Equivalently C needs a private element. */
static bool union_free(const bool *family, unsigned limit)
{
    for (unsigned c = 1; c < limit; ++c) {
        if (!family[c])
            continue;
        unsigned covered = 0;
        for (unsigned b = (c - 1u) & c; b != 0u; b = (b - 1u) & c)
            if (family[b])
                covered |= b;
        if (covered == c)
            return false;
    }
    return true;
}

static int enumerate_small(int n)
{
    const unsigned limit = 1u << n; /* n <= 4 */
    const uint32_t end = UINT32_C(1) << (limit - 1u);
    bool family[MASKS] = { false };
    int best = 0;
    for (uint32_t code = 0; code < end; ++code) {
        const int size = bit_count((unsigned)code);
        if (size <= best)
            continue;
        for (unsigned s = 1; s < limit; ++s)
            family[s] = ((code >> (s - 1u)) & 1u) != 0u;
        if (union_free(family, limit))
            best = size;
    }
    return best;
}

static int construct(int n)
{
    static const unsigned triples8[] = {
        E1|E2|E3, E1|E4|E5, E2|E4|E5, E1|E2|E6,
        E1|E3|E6, E2|E3|E6, E3|E5|E7, E4|E6|E7,
        E3|E4|E8, E5|E6|E8, E1|E7|E8, E2|E7|E8
    };
    static const unsigned omitted8[] = {
        E1|E2|E4|E5, E1|E2|E3|E6, E1|E2|E7|E8
    };
    const unsigned limit = 1u << n;
    bool family[MASKS] = { false };
    int size = 0;
    for (unsigned s = 1; s < limit; ++s) {
        const int rank = bit_count(s);
        const unsigned triangle1 = E1 | E2 | E3;
        const unsigned triangle2 = E4 | E5 | E6;
        bool chosen = false;
        if (n == 5) {
            chosen = (rank == 2 && ((s & triangle1) == s || s == (E4 | E5)))
                  || (rank == 3 && s != triangle1);
        } else if (n <= 7) {
            if ((s & E7) != 0u)
                chosen = rank == 4;
            else
                chosen = (rank == 2 && ((s & triangle1) == s || (s & triangle2) == s))
                      || (rank == 3 && s != triangle1 && s != triangle2);
        } else {
            chosen = s == PAIR12
                  || (rank == 3 && in_list(s, triples8, sizeof triples8 / sizeof *triples8))
                  || (rank == 4 && !in_list(s, omitted8, sizeof omitted8 / sizeof *omitted8));
        }
        family[s] = chosen;
        size += chosen;
    }
    return union_free(family, limit) ? size : -1;
}

struct proof_case {
    const char *name;
    int n, total, without1, with1;
    unsigned required[3];
    int min_rank, max_rank;
    unsigned allowed_singletons;
    bool forbid_pairs_at1, allow_pair12;
    unsigned protected_set, private_element, edge_support;
};

#define R5(NAME, K, A, P) \
    {NAME, 8, .without1=K, .with1=81-(K), .required={PAIR12,A}, \
     .min_rank=2, .max_rank=5, .protected_set=A, .private_element=P}
#define S6(NAME, K) \
    {NAME, 8, .without1=K, .with1=81-(K), .required={FROM2_TO7}, \
     .min_rank=2, .max_rank=6, .protected_set=FROM2_TO7, .private_element=E2}
#define Q5(NAME, K) \
    {NAME, 8, .without1=K, .with1=81-(K), .required={FROM2_TO6}, \
     .min_rank=3, .max_rank=5, .protected_set=FROM2_TO6, .private_element=E2}

static const struct proof_case cases[] = {
    {"U5", 5, .total=14}, {"U6", 6, .total=25},
    {"L1", 7, .total=45}, {"L2", 7, 44, .required={E1}},
    {"M7", 7, 30, .required={FIRST6}, .protected_set=FIRST6},
    {"N2a", 7, 39, .required={FIRST5}, .min_rank=3},
    {"N3", 7, 40, .required={FIRST6}, .min_rank=2},
    {"N4", 7, 42, .required={FIRST5}, .min_rank=2},
    {"P1a", 8, 81, .required={E1,E2,E3}},
    {"P1b", 8, 81, .required={E1,E2,E1|E3}, .allowed_singletons=PAIR12},
    {"P1c", 8, 81, .required={E1,E2}, .allowed_singletons=PAIR12,
     .forbid_pairs_at1=true, .allow_pair12=true},
    {"P2a", 8, 81, .required={E1}, .allowed_singletons=E1, .min_rank=3},
    {"P2b", 8, 81, .required={E1,E2|E3}, .allowed_singletons=E1,
     .forbid_pairs_at1=true},
    {"P3", 8, 81, .required={E1,PAIR12}, .allowed_singletons=E1,
     .forbid_pairs_at1=true, .allow_pair12=true},
    {"P4", 8, 81, .required={E1,PAIR12,E1|E3}, .allowed_singletons=E1},
    S6("S6a", 37), S6("S6b", 38), S6("S6c", 39),
    {"L7a", 8, 81, .min_rank=3, .max_rank=4},
    {"L7b", 8, 81, .required={PAIR12}, .min_rank=2, .max_rank=4},
    Q5("Q1a", 37), Q5("Q2a", 38),
    R5("R5ov2_38_43",38,FROM2_TO6,E2), R5("R5ov3_38_43",38,FROM2_TO6,E3),
    R5("R5dj3_38_43",38,FROM3_TO7,E3),
    R5("R5ov2_39_42",39,FROM2_TO6,E2), R5("R5ov3_39_42",39,FROM2_TO6,E3),
    R5("R5dj3_39_42",39,FROM3_TO7,E3),
    R5("R5ov2_40_41",40,FROM2_TO6,E2), R5("R5ov3_40_41",40,FROM2_TO6,E3),
    R5("R5dj3_40_41",40,FROM3_TO7,E3),
    R5("R5ov2_41_40",41,FROM2_TO6,E2), R5("R5ov3_41_40",41,FROM2_TO6,E3),
    R5("R5dj3_41_40",41,FROM3_TO7,E3),
    {"V2", 8, 81, .required={PAIR12}, .min_rank=2, .max_rank=5, .edge_support=PAIR12},
    {"V3", 8, 81, .min_rank=2, .max_rank=5, .edge_support=7},
    {"V4", 8, 81, .min_rank=2, .max_rank=5, .edge_support=15}
};

static bool forbidden(const struct proof_case *p, unsigned s)
{
    const int rank = bit_count(s);
    if (rank == 1 && p->allowed_singletons != 0u)
        return (s & p->allowed_singletons) == 0u;
    if (rank < p->min_rank || (p->max_rank != 0 && rank > p->max_rank))
        return true;
    if (rank == 2 && p->forbid_pairs_at1 && (s & E1) != 0u)
        return !(p->allow_pair12 && s == PAIR12);
    if (s != p->protected_set && (s & p->protected_set) == s
        && (p->private_element == 0u || (s & p->private_element) != 0u))
        return true;
    return p->edge_support != 0u
        && ((rank == 2 && (s & p->edge_support) != s)
         || (rank == 5 && (s & p->edge_support) != p->edge_support));
}

struct cnf {
    int variables, clauses;
    bool write, io_error;
};

static void clause(struct cnf *c, int count, const int *literals)
{
    ++c->clauses;
    if (!c->write || c->io_error)
        return;
    for (int i = 0; i < count; ++i) {
        if (printf("%d ", literals[i]) < 0) {
            c->io_error = true;
            return;
        }
    }
    if (puts("0") == EOF)
        c->io_error = true;
}

static void unit(struct cnf *c, int a)
{
    clause(c, 1, &a);
}

static void binary(struct cnf *c, int a, int b)
{
    const int literals[] = {a,b};
    clause(c, 2, literals);
}

/* Requiring k selections is equivalent to allowing at most len-k
   omissions. Sinz's sequential counter tracks lower thresholds for
   the number of omissions in each prefix. */
static void at_least(struct cnf *c, const int *sets, int len, int k)
{
    if (k <= 0)
        return;
    if (k > len) {
        clause(c, 0, NULL);
        return;
    }
    const int cap = len - k;
    if (cap == 0) {
        for (int i = 0; i < len; ++i)
            unit(c, sets[i]);
        return;
    }
    const int first = c->variables + 1;
    c->variables += (len - 1) * cap;
    binary(c, sets[0], first);
    for (int j = 1; j < cap; ++j)
        unit(c, -first - j);
    for (int i = 1; i < len - 1; ++i) {
        const int now = first + i * cap;
        const int prev = now - cap;
        binary(c, sets[i], now);
        binary(c, -prev, now);
        for (int j = 1; j < cap; ++j) {
            const int literals[] = {sets[i], -prev - j + 1, now + j};
            clause(c, 3, literals);
            binary(c, -prev - j, now + j);
        }
        binary(c, sets[i], -prev - cap + 1);
    }
    binary(c, sets[len - 1], -c->variables);
}

static struct cnf encode(const struct proof_case *p, bool write)
{
    const int limit = 1 << p->n;
    struct cnf c = {.variables=limit-1, .write=write};
    for (int s = 1; s < limit; ++s) {
        const int rank = bit_count((unsigned)s);
        if (rank == 1)
            continue;
        int choice[MAX_N + 1] = {-s};
        int element[MAX_N], count = 0;
        for (int i = 0; i < p->n; ++i) {
            if ((s & (1 << i)) == 0)
                continue;
            element[count++] = 1 << i;
            choice[count] = ++c.variables;
        }
        clause(&c, count + 1, choice);
        for (int b = (s - 1) & s; b != 0; b = (b - 1) & s)
            for (int i = 0; i < count; ++i)
                if ((b & element[i]) != 0)
                    binary(&c, -choice[i+1], -b);
    }
    for (size_t i = 0; i < sizeof p->required / sizeof *p->required; ++i)
        if (p->required[i] != 0u)
            unit(&c, (int)p->required[i]);
    for (int s = 1; s < limit; ++s)
        if (forbidden(p, (unsigned)s))
            unit(&c, -s);

    int sets[MASKS - 1] = {0};
    if (p->total != 0) {
        for (int s = 1; s < limit; ++s)
            sets[s-1] = s;
        at_least(&c, sets, limit - 1, p->total);
    } else {
        int len = 0;
        for (int s = 2; s < limit; s += 2)
            sets[len++] = s;
        at_least(&c, sets, len, p->without1);
        len = 0;
        for (int s = 1; s < limit; s += 2)
            sets[len++] = s;
        at_least(&c, sets, len, p->with1);
    }
    return c;
}

int main(int argc, char **argv)
{
    const size_t num_cases = sizeof cases / sizeof *cases;
    int nmax = MAX_N;
    if (argc == 2 && strcmp(argv[1], "--cases") == 0) {
        for (size_t i = 0; i < num_cases; ++i)
            if (puts(cases[i].name) == EOF)
                return 2;
        return fflush(stdout) == 0 ? 0 : 2;
    }
    if (argc == 3 && strcmp(argv[1], "--cnf") == 0) {
        for (size_t i = 0; i < num_cases; ++i) {
            if (strcmp(argv[2], cases[i].name) != 0)
                continue;
            const struct cnf count = encode(&cases[i], false);
            if (printf("p cnf %d %d\n", count.variables, count.clauses) < 0)
                return 2;
            const struct cnf written = encode(&cases[i], true);
            return !written.io_error && fflush(stdout) == 0 ? 0 : 2;
        }
    } else if (argc == 1 || (argc == 2 && argv[1][0] >= '0'
                            && argv[1][0] <= '8' && argv[1][1] == '\0')) {
        if (argc == 2)
            nmax = argv[1][0] - '0';
        static const int audited_upper[] = {13, 24, 44, 80};
        int values[MAX_N + 1];
        for (int n = 0; n <= nmax; ++n) {
            const int value = n <= 4 ? enumerate_small(n) : construct(n);
            if (n > 4 && value != audited_upper[n-5]) {
                fprintf(stderr, "Could not verify the lower-bound construction for n=%d.\n", n);
                return 2;
            }
            values[n] = value;
        }
        for (int n = 0; n <= nmax; ++n)
            if (printf("%s%d", n == 0 ? "" : ", ", values[n]) < 0)
                return 2;
        return puts("") != EOF && fflush(stdout) == 0 ? 0 : 2;
    }
    fprintf(stderr, "Usage: %s [0..8 | --cases | --cnf NAME]\n", argv[0]);
    return 1;
}
