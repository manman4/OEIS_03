// A397205. Maximum |S|*|T| for S,T subsets of {1,...,n} such that
// all products s*t, (s,t) in S x T, are distinct.
//
// C++17 with unsigned 128-bit integers and POSIX file operations.
//   clang++ -std=c++17 -O3 -pthread 397205_01.cpp -o 397205_01
//   ./397205_01 [--threads 1..8] [--force | --no-bfile] [nmax]
// Compute 1..nmax (default 89, maximum 97), with 4 workers by default.
// Write b397205.txt in the working directory only after all terms succeed.
// Progress goes to stderr and the final comma-separated list to stdout.
//
// Reduction. At most one element belongs to both sets: swapping two
// common elements would give equal products. For n>=2 a prime p>n/2
// exists (the primes 2,3,5,7,13,23,43,61 cover this range). Make p
// common: if needed remove the old common element from one side missing
// p, then include p on both sides. Neither size decreases. A product
// divisible by p must have p as a factor in the pair, so cancellation
// and uniqueness of the common element rule out any new collision.
// Other primes >n/2 can similarly go on either side, without overlap.
//
// For n<49 separate multiples of each prime >sqrt(n). For n>=49
// separate multiples of each prime >=11, leaving H, the numbers with
// prime factors <=7 (including 1). Each number contains at most one
// separated prime, with multiplicity, since 11^2>97. Factorization of
// a product determines the unordered pair of groups of the factors.
// For two different groups a collision therefore requires either a
// common S/S and T/T ratio, or equal directed S/T ratios when the
// groups swap roles. Cross-multiplication proves the converse.
//
// For n>=49 split H into the 5-smooth core C (including 1), the
// numbers 7i with i in C, and 49. Before assigning 49, the exponent
// of 7 separates C from the 7i group in exactly the same way.
// A new collision inside H involving 49 must be 49*x=(7i)*(7j),
// since no other number up to 97 is divisible by 49. Thus x=ij must
// be on the opposite side. For n<77 no outside coefficient reaches
// 7, so no ratio between different parts of H can occur outside H.
// Place 49 on the smaller side if both sides allow it, maximizing
// the gain. From 77 on, also pass mixed ratios to the outside groups
// and allow omission of 49 even when it is feasible inside H.
//
// For n>=49 the 7i group and the tests for 49 require the actual
// core sets. For 49<=n<=76, record which sides allow 49 and choose
// its placement after processing the ordinary groups. For n>=77,
// decide its placement or omission before processing those groups.
// At each ordinary group, the forbidden ratios determine the feasible
// continuations. Track the two sizes to evaluate the product.
// Coefficient ranges 1..floor(n/p) shrink with p, so discarded ratios
// cannot recur. For each left size keep the
// greatest right size, then drop dominated pairs. In upper bounds
// retain just ratios 2, 3, 3/2 between groups: this can only add
// feasible choices. No bound prunes a strict improvement.
#include <algorithm>
#include <atomic>
#include <cerrno>
#include <exception>
#include <memory>
#include <string>
#include <thread>
#include <sys/stat.h>
#include <unistd.h>
#include <array>
#include <charconv>
#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <numeric>
#include <vector>
#include <unordered_map>
namespace {
using W = unsigned long long;
using Mask = __uint128_t;
static_assert(sizeof(W)==8 && sizeof(Mask)==16 && sizeof(std::size_t)>=8);
// At 98 the rule for adding 49 inside the 7-smooth part first fails.
constexpr int N=97;
static Mask bit(int v) { return Mask(1)<<(v-1); }
static int count(Mask a) {
    return __builtin_popcountll(W(a))+__builtin_popcountll(W(a>>64));
}
static int pop(Mask& a) {
    int x=W(a) ? __builtin_ctzll(W(a))+1 : __builtin_ctzll(W(a>>64))+65;
    a&=a-1;
    return x;
}
struct Pair {
    Mask s=0,t=0;
    int value() const { return count(s)*count(t); }
};
static bool valid(Pair ab) {
    bool seen[N*N+1]{};
    while(ab.s) {
        int x=pop(ab.s);
        Mask b=ab.t;
        while(b) {
            int z=x*pop(b);
            if(seen[z]) return false;
            seen[z]=true;
        }
    }
    return true;
}
// Four bits per reduced ratio > 1: S/S, T/T, S/T, T/S.
// Exchange the same-side flags; preserve the two directed cross flags.
// Ratio 1 is handled separately by reserving a single common element.
constexpr Mask SS=~Mask(0)/15, TT=SS<<1;
static Mask forbid(Mask h) {
    return ((h&SS)<<1)|((h&TT)>>1)|(h&~(SS|TT));
}
struct Option {
    Mask features;
    Pair sets;
    Mask products; // In H only: ij <= n for 7i on the left, 7j on the right
    int s,t;
    Mask addLeft=0,addRight=0; // extra forbidden flags if 49 is used
};
using Frontier=std::vector<Pair>;
struct MaskHash {
    std::size_t operator()(Mask m) const {
        // Compute the low 64 bits of each product explicitly.
        W h=W(m) ^ W((m>>64)*0x9e3779b97f4a7c15ULL);
        h=W(Mask(h^(h>>30))*0xbf58476d1ce4e5b9ULL);
        return std::size_t(h^(h>>27));
    }
};
struct Level {
    Mask mask=0;
    std::vector<Option> options;
    std::unordered_map<Mask,Frontier,MaskHash> memo;
};
// Relax all interactions between groups to the ratios 2, 3, 3/2.
// Each mask has one row of maximum right sizes, indexed by the number on the left.
constexpr int states=1<<12;
using Row=std::array<int,N+1>;
struct Search {
    int n,core=0;
    Mask singles=0;
    // The core ternary tree has <= (3^34-1)/2 nodes, below 2^53.
    W nodes=0;
    Mask ratio[N+1][N+1]{};
    int order[N]{};
    // Rows are built for increasing x. Each byte indexes eight
    // earlier elements of the core in increasing order.
    struct Links { Mask feature=0; W extra=0; };
    using Block=std::array<Links,256>;
    std::vector<Block> links;
    void initLinks() {
        // For 2..97 there are at most 33 core elements and at most
        // 60 additional ratios; guard both storage capacities below.
        if(core>33) std::abort();
        links.resize(std::size_t(core)*4);
        W next=1;
        W other[N+1][N+1]{};
        for(int i=0;i<core;++i){
            int x=order[i];
            for(int j=0;j<i;++j){
                int y=order[j];
                if(y>=x) std::abort();
                Links pair{ratio[x][y],0};
                // An unrecorded ratio can still cause a collision
                // inside the core. If its reduced numerator exceeds
                // n/2 it occurs for only one pair, so the two
                // disjoint sides cannot both realize it.
                if(!pair.feature) {
                    int g=std::gcd(x,y);
                    int num=x/g,den=y/g;
                    if(num<=n/2) {
                        W& id=other[num][den];
                        if(!id) {
                            if(!next) std::abort();
                            id=next;
                            next<<=1;
                        }
                        pair.extra=id;
                    }
                }
                auto& block=links[std::size_t(4*i+j/8)];
                unsigned high=1u<<(j%8);
                for(unsigned m=0;m<high;++m) {
                    block[high+m]={block[m].feature|pair.feature,block[m].extra|pair.extra};
                }
            }
        }
    }
    static Links collect(const Block* row,W fields,int pos) {
        Links r=row[0][fields&255];
        if(pos>8) {
            const auto& b=row[1][(fields>>8)&255];
            r.feature|=b.feature;r.extra|=b.extra;
        }
        if(pos>16) {
            const auto& b=row[2][(fields>>16)&255];
            r.feature|=b.feature;r.extra|=b.extra;
        }
        if(pos>24) {
            const auto& b=row[3][(fields>>24)&255];
            r.feature|=b.feature;r.extra|=b.extra;
        }
        return r;
    }
    std::vector<Level> levels;
    std::vector<Option> seven;
    // Entry j stores the 5-smooth values ij paired with 7i on each side.
    using Bridge=std::array<Pair,9>;
    std::vector<Bridge> bridges;
    std::vector<unsigned short> bound;
    // All scores are at most n*n. Only G7 needs the three bounds
    // for placing 49 on the left, on the right or on neither side.
    struct Candidate {
        const Option* option;
        unsigned short score,left,right,omit;
        Candidate(const Option& o,int top,int l=0,int r=0,int u=0) :
            option(&o),score(static_cast<unsigned short>(top)),
            left(static_cast<unsigned short>(l)),right(static_cast<unsigned short>(r)),
            omit(static_cast<unsigned short>(u)) {}
    };
    std::vector<Row> relaxedTail;
    struct Stage {
        std::vector<Row> rest;
        std::vector<Mask> seen;
        std::unordered_map<std::size_t,std::vector<Candidate>> lists;
    };
    std::vector<Stage> early;
    std::unordered_map<std::size_t,std::vector<Candidate>> candidates;
    int best=0;
    Pair witness;
    Mask within(int x,Mask v) const {
        Mask r=0;
        while(v) r|=ratio[x][pop(v)];
        return r;
    }
    Mask cross(int x,Mask v,bool inS) const {
        Mask r=0;
        while(v) {
            int y=pop(v);
            r|=ratio[x][y]<<((inS==(x>y))?2:3);
        }
        return r;
    }
    Mask profile(Pair p) const {
        Mask h=0;
        while(p.s) {
            int x=pop(p.s);
            h|=within(x,p.s)|cross(x,p.t,true);
        }
        while(p.t) {
            int x=pop(p.t);
            h|=within(x,p.t)<<1;
        }
        return h;
    }
    explicit Search(int m):n(m) {
        Mask rest=(Mask(1)<<n)-1;
        std::vector<int> primes;
        for(int p=2;p<=n;++p) if(p*p>n || p==7) {
            bool prime=true;
            for(int j=2;j*j<=p;++j) if(p%j==0) prime=false;
            if(!prime) continue;
            for(int j=p;j<=n;j+=p) rest&=~bit(j);
            if(p>n/2) singles|=bit(p);
            else primes.push_back(p);
        }
        if(n==1) return;
        if(!singles) std::abort();
        int kmax=primes.empty()?0:n/primes[0];
        // For n>=77 the 7-group has coefficients <=13 with prime
        // factors <=5. Its reduced fractions have the same restriction.
        // Ordinary groups need every reduced ratio up to numerator 8.
        // This union uses at most 31 slots, still four bits each.
        // Only applied to positive coefficients <=13.
        auto small=[](int i){return i%7 && i%11 && i%13;};
        int idx=0;
        for(int y=2;y<=kmax;++y) for(int x=1;x<y;++x) if(std::gcd(x,y)==1) {
            if(n>=77 && y>8 && !(small(x) && small(y))) continue;
            if(idx>=32) std::abort();
            Mask mask=Mask(1)<<(4*idx++);
            for(int j=1;j*y<=n;++j) ratio[j*x][j*y]=ratio[j*y][j*x]=mask;
        }
        while(rest) order[core++]=pop(rest);
        for(int p:primes) {
            bool special=p==7 && n>=49;
            if(!special) levels.emplace_back();
            auto& options=special?seven:levels.back().options;
            Mask all=0;
            for(int i=p;i<=n;i+=p) {
                // 77 and 91 belong to the 11- and 13-groups respectively.
                if(special && !small(i/7)) continue;
                all|=bit(i);
            }
            if(!special) {
                levels.back().mask=profile({all,all});
                if(levels.back().mask>>84) std::abort();
            }
            for(Mask a=all;;a=(a-1)&all) {
                Mask other=all^a;
                for(Mask b=other;;b=(b-1)&other) {
                    if(valid({a,b})) {
                        Mask products=0;
                        if(special) for(Mask u=a;u;) {
                            int i=pop(u)/7;
                            for(Mask v=b;v;) {
                                int ij=i*(pop(v)/7);
                                if(ij<=n) products|=bit(ij);
                            }
                        }
                        options.push_back({profile({a,b}),{a,b},products,count(a),count(b)});
                        if(special && n>=77) {
                            Bridge& bridge=bridges.emplace_back();
                            for(int j=1;j<=n/11;++j) if(j!=7) {
                                auto& row=bridge[std::size_t(j)];
                                for(Mask u=a;u;) row.s|=bit((pop(u)/7)*j);
                                for(Mask u=b;u;) row.t|=bit((pop(u)/7)*j);
                            }
                            // A ratio of 49 and a 5-smooth number has a term
                            // >=49, so it cannot match an ordinary group.
                            auto& o=options.back();
                            o.addLeft=forbid(within(49,a)|cross(49,b,true));
                            o.addRight=forbid((within(49,b)<<1)|cross(49,a,false));
                        }
                    }
                    if(!b) break;
                }
                if(!a) break;
            }
        }
        levels.emplace_back();
        initLinks();
        initBounds();
    }
    // At most one shared element. For n>=2 a singleton prime > n/2
    // can take that role without decreasing either size. All other
    // elements are assigned to at most one side.
    const Frontier& tail(std::size_t j,Mask denied) {
        Level& l=levels[j];
        denied &= l.mask;
        auto it=l.memo.find(denied);
        if(it!=l.memo.end()) return it->second;
        Frontier front;
        if(j+1==levels.size()) {
            Mask b=singles,shared=bit(pop(b)),a=shared;
            front.push_back({a,b|shared});
            while(b) {a|=bit(pop(b));front.push_back({a,b|shared});}
        } else {
            std::array<Pair,N+1> bySize{};
            Row mx{};
            mx.fill(-1);
            int end=0;
            for(const auto& o:l.options) if(!(o.features&denied)) {
                for(auto u:tail(j+1,denied|forbid(o.features))) {
                    u.s|=o.sets.s; u.t|=o.sets.t;
                    int a=count(u.s),b=count(u.t);
                    auto v=static_cast<std::size_t>(a);
                    if(b>mx[v]) {mx[v]=b;bySize[v]=u;end=std::max(end,a);}
                }
            }
            int high=-1;
            for(int a=end;a>=0;--a) {
                auto v=static_cast<std::size_t>(a);
                if(mx[v]>high) {front.push_back(bySize[v]);high=mx[v];}
            }
        }
        // Only deeper levels are called while constructing a frontier.
        // A returned range is consumed before calling tail again.
        if(l.memo.size()>=131072) l.memo.clear();
        return l.memo.emplace(denied,std::move(front)).first->second;
    }
    // At most 4096*binomial(36,3) = 29245440 entries.
    // Dense index over 0 <= a+b <= k <= core, with k=core-skipped.
    // There are (k+1)(k+2)/2 pairs for each k.
    std::size_t index(int d,int a,int b,int k) const {
        int side=core+1;
        int offset=k*(k+1)*(k+2)/6+(a+b)*(a+b+1)/2+a;
        return std::size_t(d*(side*(side+1)*(side+2)/6)+offset);
    }
    void initBounds() {
        // For each incoming prohibition set retain the largest right size
        // at each left size. Only the low 12 bits are enforced here.
        std::vector<Row> prev(states),next(states);
        int end=count(singles);
        for(auto& row:prev) {
            row.fill(-1);
            for(int s=1;s<=end;++s) row[std::size_t(s)]=end+1-s;
        }
        auto add=[&](const std::vector<Option>& options) {
            std::vector<std::array<int,3>> keys;
            int len=0;
            for(auto& o:options) {
                keys.push_back({int(o.features&(states-1)),o.s,o.t});
                len=std::max(len,o.s+o.t);
            }
            // Descending (profile,left,right) keeps the greatest right
            // size for each fixed projected profile and left size.
            std::sort(keys.begin(),keys.end());
            int last=-1,left=-1;
            for(auto& row:next) row.fill(-1);
            for(auto it=keys.rbegin();it!=keys.rend();++it) {
                auto [h,a,b]=*it;
                if(h==last && a==left) continue;
                last=h;left=a;
                auto deny=std::size_t(forbid(Mask(h)));
                for(std::size_t d=0;d<states;++d) if(!(d&std::size_t(h))) {
                    auto& dst=next[d];
                    auto& src=prev[d|deny];
                    for(int i=1;i<=end;++i) if(src[std::size_t(i)]>=0) {
                        auto& x=dst[std::size_t(i+a)];
                        x=std::max(x,src[std::size_t(i)]+b);
                    }
                }
            }
            prev.swap(next);
            end+=len;
        };
        if(n>=77) {
            // Branch on the groups of size >=5, using the relaxation
            // for the unassigned groups. Smaller groups keep the exact DP.
            for(std::size_t i=0;i<levels.size() && levels[i].mask>>20;++i)
                early.emplace_back();
        }
        for(std::size_t j=levels.size()-1;j>0;--j) {
            if(j<=early.size()) early[j-1].rest=prev;
            add(levels[j-1].options);
        }
        if(!seven.empty()) {relaxedTail=prev;add(seven);}
        // Fill the k-a-b undecided slots freely, with no more skips.
        // Adding 49 freely to the smaller side gains max(x,y).
        // Even the trivial full product n*n fits in unsigned short.
        bound.resize(index(states,0,0,0));
        for(int d=0;d<states;++d) {
            for(int k=0;k<=core;++k) for(int a=k;a>=0;--a) for(int b=k-a;b>=0;--b) {
                int v=0;
                if(a+b==k) {
                    for(int i=1;i<=end;++i) {
                        int j=prev[std::size_t(d)][std::size_t(i)];
                        if(j<0) continue;
                        int x=a+i,y=b+j;
                        v=std::max(v,x*y+(n>=49?std::max(x,y):0));
                    }
                } else {
                    v=std::max(bound[index(d,a+1,b,k)],bound[index(d,a,b+1,k)]);
                }
                bound[index(d,a,b,k)]=static_cast<unsigned short>(v);
            }
        }
    }
    // Fix the final core sizes and the three small ratios. Bound each
    // G7 placement by relaxing all other inter-group ratios. For each
    // choice for 49, maximize separately over the same relaxed tail.
    // The larger of the two placement bounds also covers omission.
    const std::vector<Candidate>& shortlist(int d,int a,int b) {
        auto key=index(d,a,b,core);
        auto [it,fresh]=candidates.try_emplace(key);
        auto& list=it->second;
        if(fresh) {
            for(const auto& o:seven) if(!(o.features&Mask(d))) {
                const auto& row=relaxedTail[std::size_t(d)|(W(forbid(o.features))&(states-1))];
                int left=0,right=0,omit=0;
                for(int i=1;i<=n;++i) {
                    int j=row[std::size_t(i)];
                    if(j<0) continue;
                    int x=a+o.s+i, y=b+o.t+j;
                    left=std::max(left,(x+1)*y);
                    right=std::max(right,x*(y+1));
                    omit=std::max(omit,x*y);
                }
                int top=std::max(left,right);
                // This omission stays valid on cache hits: best never decreases.
                if(top>best) list.emplace_back(o,top,left,right,omit);
            }
            std::sort(list.begin(),list.end(),[](Candidate u,Candidate v){return u.score>v.score;});
        }
        return list;
    }
    // The low 12 bits alone suffice for an upper bound. No item pruned
    // on a cache miss can improve on a later, nondecreasing incumbent.
    void complete(std::size_t j,Pair ab,Mask denied) {
        if(j==early.size()) {
            for(auto u:tail(j,denied)) {
                Pair p{ab.s|u.s,ab.t|u.t};
                if(p.value()>best) {best=p.value();witness=p;}
            }
            return;
        }
        Stage& stage=early[j];
        auto d=std::size_t(denied&(states-1));
        auto a=count(ab.s),b=count(ab.t);
        // Future groups only see the two sizes and the remaining
        // forbidden flags. All descendants of a previous call have
        // already been considered, since recursive calls increase j.
        // At most 84 low bits hold ratios and each size fits in 7 bits.
        denied&=levels[j].mask;
        Mask state=denied|(Mask(a)<<84)|(Mask(b)<<91);
        // Direct-mapped cache. The all-ones sentinel cannot be a state.
        // Compare all bits: eviction on a hash collision only loses a hit.
        if(stage.seen.empty()) stage.seen.assign(1u<<18,~Mask(0));
        Mask& slot=stage.seen[MaskHash{}(state)&(stage.seen.size()-1)];
        if(slot==state) return;
        slot=state;
        auto key=(d*(N+1)+std::size_t(a))*(N+1)+std::size_t(b);
        auto [it,fresh]=stage.lists.try_emplace(key);
        auto& list=it->second;
        if(fresh) {
            for(const auto& o:levels[j].options) if(!(o.features&d)) {
                const auto& row=stage.rest[d|std::size_t(forbid(o.features)&(states-1))];
                int top=0;
                for(int i=1;i<=n;++i) {
                    int t=row[std::size_t(i)];
                    if(t>=0) top=std::max(top,(a+o.s+i)*(b+o.t+t));
                }
                if(top>best) list.emplace_back(o,top);
            }
            std::sort(list.begin(),list.end(),[](Candidate u,Candidate v){return u.score>v.score;});
        }
        for(auto c:list) {
            if(c.score<=best) break;
            const auto& o=*c.option;
            if(!(o.features&denied))
                complete(j+1,{ab.s|o.sets.s,ab.t|o.sets.t},denied|forbid(o.features));
        }
    }
    // The reduced fraction (7i)/x for 5-smooth x has 7 in the
    // numerator. To meet an ordinary group (coefficients <=8) it
    // must be 7/j, so x=ij. Track both orientations, including j=8.
    Mask bridgeFlags(Pair ab,const Option& o) const {
        const auto& bridge=bridges[std::size_t(&o-seven.data())];
        Mask h=0;
        for(int j=1;j<=n/11;++j) if(j!=7) {
            const auto& row=bridge[std::size_t(j)];
            Mask r=ratio[7][j];
            if(row.s&ab.s) h|=r;
            if(row.t&ab.t) h|=r<<1;
            if(row.s&ab.t) h|=r<<(7>j?2:3);
            if(row.t&ab.s) h|=r<<(7>j?3:2);
        }
        return h;
    }
    void finish(Pair ab,Mask denied) {
        if(seven.empty()) {
            for(auto u:tail(0,denied)) {
                Pair p{ab.s|u.s,ab.t|u.t};
                if(p.value()>best) {best=p.value();witness=p;}
            }
            return;
        }
        for(auto c:shortlist(int(denied&(states-1)),count(ab.s),count(ab.t))) {
            if(c.score<=best) break;
            const auto& o=*c.option;
            if(o.features&denied) continue;
            // Inside H, only 49*x = (7*i)*(7*j) is new. Its
            // feasibility depends on the actual core, not its profile.
            bool left=!(o.products&ab.t),right=!(o.products&ab.s);
            Mask base=denied|forbid(o.features);
            if(n>=77) {
                // Include mixed ratios, e.g. 63/9 = 91/13.
                base|=forbid(bridgeFlags(ab,o));
                // Inside H both tests above are exact. Outside H, 49
                // can forbid further choices, e.g. 49*11=77*7.
                auto consider=[&](Mask extra,Mask s,Mask t) {
                    complete(0,{ab.s|o.sets.s|s,ab.t|o.sets.t|t},base|extra);
                };
                if(left && c.left>best) consider(o.addLeft,bit(49),0);
                if(right && c.right>best) consider(o.addRight,0,bit(49));
                if(c.omit>best) consider(0,0,0);
                continue;
            }
            for(auto u:tail(0,base)) {
                Pair p{ab.s|o.sets.s|u.s,ab.t|o.sets.t|u.t};
                if(left && (!right || count(p.s)<=count(p.t))) p.s|=bit(49);
                else if(right) p.t|=bit(49);
                if(p.value()>best) {best=p.value();witness=p;}
            }
        }
    }
    // s,t index the core by position, while ab indexes by integer value.
    // es,et record the additional same-side ratios not stored in h.
    void visit(int pos,Pair ab,Mask h,int skipped,W s=0,W t=0,W es=0,W et=0) {
        ++nodes;
        int sum=n+1-skipped;
        if(sum*sum/4<=best) return;
        Mask denied=forbid(h);
        if(bound[index(int(denied&(states-1)),__builtin_popcountll(s),__builtin_popcountll(t),core-skipped)]<=best) return;
        if(pos==core) {finish(ab,denied);return;}
        const auto* row=links.data()+4*pos;
        Links l=collect(row,s,pos),r=collect(row,t,pos);
        W flag=W(1)<<pos;
        int x=order[pos++];
        // Equality of distinct products is equivalent to a common
        // ratio >1 between the two sides. Only new ratios need testing.
        if(!(l.extra&et) && !(l.feature&denied)) {
            Mask hs=l.feature|(r.feature<<2);
            visit(pos,{ab.s|bit(x),ab.t},h|hs,skipped,s|flag,t,es|l.extra,et);
        }
        // By S,T symmetry the first selected core element goes left.
        // For n>=49 the placement of 49 is decided later in finish().
        if(s && !(r.extra&es) && !(r.feature&h)) {
            Mask ht=(r.feature<<1)|(l.feature<<3);
            visit(pos,{ab.s,ab.t|bit(x)},h|ht,skipped,s,t|flag,es,et|r.extra);
        }
        visit(pos,ab,h,skipped+1,s,t,es,et);
    }
    void run() {
        if(n==1) {best=1;witness={1,1};nodes=1;}
        else visit(0,{0,0},0,0);
        if(!best || witness.value()!=best || ((witness.s|witness.t)>>n) || !valid(witness))
            std::abort();
    }
};
constexpr char filename[] = "b397205.txt";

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
    char temp[] = "b397205.txt.tmp.XXXXXX";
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
                std::fputs("b397205.txt exists and could not be verified as identical. Use --force "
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


int number(const char* s,int limit) {
    int value=0;
    const auto end=s+std::strlen(s);
    const auto r=std::from_chars(s,end,value);
    return r.ec==std::errc{} && r.ptr==end && value>=1 && value<=limit ? value : 0;
}

int usage() {
    std::fputs("Usage: ./397205_01 [--threads 1..8] [--force | --no-bfile] "
               "[nmax: 1..97, default 89]\n",stderr);
    return 1;
}

using Results=std::array<int,N+1>;
using Clock=std::chrono::steady_clock;

// One search per n, with no pruning information shared between workers.
// Each index is assigned once. The caller reads results only after join.
bool compute(Results& results,int limit,int workers) {
    std::atomic<int> next{limit};
    std::atomic<bool> failed{false};
    auto work=[&] {
        try {
            while(!failed.load()) {
                const int n=next.fetch_sub(1);
                if(n<1) break;
                const auto start=Clock::now();
                std::fprintf(stderr,"Starting n=%d\n",n);
                auto q=std::make_unique<Search>(n);
                q->run();
                results[std::size_t(n)]=q->best;
                const double elapsed=std::chrono::duration<double>(Clock::now()-start).count();
                std::fprintf(stderr,"n=%d a(n)=%d nodes=%llu seconds=%.3f\n",
                             n,q->best,q->nodes,elapsed);
            }
        } catch(const std::exception& e) {
            failed.store(true);
            std::fprintf(stderr,"Search failed: %s\n",e.what());
        }
    };
    std::vector<std::thread> pool;
    pool.reserve(std::size_t(workers-1));
    try {
        for(int i=1;i<workers;++i) pool.emplace_back(work);
    } catch(const std::exception& e) {
        std::fprintf(stderr,"Using fewer workers: %s\n",e.what());
    }
    work();
    for(auto& thread:pool) thread.join();
    return !failed.load();
}
} // namespace

int main(int argc,char** argv) try {
    int limit=89,workers=4;
    bool force=false,save_file=true,have_threads=false,have_limit=false;
    for(int i=1;i<argc;++i) {
        if(std::strcmp(argv[i],"--threads")==0) {
            if(have_threads || ++i==argc) return usage();
            workers=number(argv[i],8);
            if(!workers) return usage();
            have_threads=true;
        } else if(std::strcmp(argv[i],"--force")==0) {
            if(force || !save_file) return usage();
            force=true;
        } else if(std::strcmp(argv[i],"--no-bfile")==0) {
            if(force || !save_file) return usage();
            save_file=false;
        } else {
            if(have_limit) return usage();
            limit=number(argv[i],N);
            if(!limit) return usage();
            have_limit=true;
        }
    }

    const auto start=Clock::now();
    Results results{};
    if(!compute(results,limit,std::min(workers,limit))) return 1;
    std::string rows,csv;
    for(int n=1;n<=limit;++n) {
        const int value=results[std::size_t(n)];
        // Taking S={1} and T=[n] gives n. Restricting the domain
        // cannot raise the maximum. The sum of
        // the two sizes is at most n+1 by the common-element argument.
        if(value<n || value<results[std::size_t(n-1)] || value>(n+1)*(n+1)/4) {
            std::fprintf(stderr,"Inconsistent result at n=%d\n",n);
            return 1;
        }
        rows+=std::to_string(n)+" "+std::to_string(value)+"\n";
        if(n>1) csv+=", ";
        csv+=std::to_string(value);
    }
    csv+='\n';
    const bool saved=!save_file || save(rows,force);
    std::fprintf(stderr,"Elapsed %.3f seconds\n",
                 std::chrono::duration<double>(Clock::now()-start).count());
    if(std::fwrite(csv.data(),1,csv.size(),stdout)!=csv.size() ||
       std::fflush(stdout)!=0 || std::ferror(stdout)) {
        std::fputs("Failed to write standard output.\n",stderr);
        return 1;
    }
    return saved ? 0 : 1;
} catch(const std::exception& e) {
    std::fprintf(stderr,"Error: %s\n",e.what());
    return 1;
}
