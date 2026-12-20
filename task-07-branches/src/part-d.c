#include "bench.h"

#include <limits.h>

#define D_QN 1000000u                    /* 1e6 запросов */
#define D_ARRAY_SEED 0x9E3779B9ULL
#define D_QUERY_SEED 0xD1CE5EEDULL
#define D_DEFAULT_N (1u << 16)

typedef int32_t (*d_search)(const int32_t *a, int n, int32_t x, int *iters);

static const char *const d_names[4] = {
    "classic", "branchless", "prefetch", "eytzinger"
};

/* ------------------------------------------------------------------ */
/* Четыре поиска. a - либо отсортированный массив, либо укладка дерева. */

__attribute__((noinline, optimize("no-if-conversion", "no-if-conversion2")))
static int32_t lb_classic(const int32_t *a, int n, int32_t x, int *iters)
{
    int lo = 0, hi = n, it = 0;

    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (a[mid] < x)
            lo = mid + 1;
        else
            hi = mid;
        it++;
    }

    *iters = it;
    if (lo >= n)
        return INT32_MAX;
    return a[lo];
}

__attribute__((noinline))
static int32_t lb_branchless(const int32_t *a, int n, int32_t x, int *iters)
{
    int base = 0, len = n, it = 0;

    if (n <= 0) {
        *iters = 0;
        return INT32_MAX;
    }

    while (len > 1) {
        int half = len / 2;
        base += (a[base + half - 1] < x) * half;
        len -= half;
        it++;
    }

    /* len == 1: ответ либо base, либо base+1 (последний элемент < x). */
    {
        int idx = base + (a[base] < x);
        int safe = idx < n ? idx : n - 1;   /* без чтения за границей */
        int32_t v = a[safe];

        *iters = it;
        return idx < n ? v : INT32_MAX;
    }
}

__attribute__((noinline))
static int32_t lb_prefetch(const int32_t *a, int n, int32_t x, int *iters)
{
    int base = 0, len = n, it = 0;

    if (n <= 0) {
        *iters = 0;
        return INT32_MAX;
    }

    while (len > 1) {
        int half = len / 2;
        /* Позиции, которые будут опрошены на следующей итерации, если
         * пойти влево / вправо. half/2 и (len-half)/2 - это половины
         * новых длин (half и len-half). */
        int pl = base + half / 2 - 1;
        int pr = base + half + (len - half) / 2 - 1;

        /* Беззнаковое сравнение отсекает и pl < 0, и выход за n. */
        if ((unsigned)pl < (unsigned)n)
            __builtin_prefetch(a + pl);
        if ((unsigned)pr < (unsigned)n)
            __builtin_prefetch(a + pr);

        base += (a[base + half - 1] < x) * half;
        len -= half;
        it++;
    }

    {
        int idx = base + (a[base] < x);
        int safe = idx < n ? idx : n - 1;
        int32_t v = a[safe];

        *iters = it;
        return idx < n ? v : INT32_MAX;
    }
}

/* Inorder-обход: узел i получает следующий элемент отсортированного массива. */
static void eyt_build(int32_t *t, const int32_t *a, int n, int i, int *k)
{
    if (i > n)
        return;
    eyt_build(t, a, n, 2 * i, k);
    t[i - 1] = a[(*k)++];
    eyt_build(t, a, n, 2 * i + 1, k);
}

__attribute__((noinline))
static int32_t lb_eytzinger(const int32_t *t, int n, int32_t x, int *iters)
{
    int k = 1, it = 0;
    int32_t ans = INT32_MAX;

    if (n <= 0) {
        *iters = 0;
        return INT32_MAX;
    }

    while (k <= n) {
        /* Предвыборка обоих детей; индексы 0-based, поэтому 2k-1 и 2k. */
        int l = 2 * k - 1;
        int r = 2 * k;

        if ((unsigned)l < (unsigned)n)
            __builtin_prefetch(t + l);
        if ((unsigned)r < (unsigned)n)
            __builtin_prefetch(t + r);

        {
            int32_t v = t[k - 1];
            int go = v < x;      /* setcc, не переход */

            ans = go ? ans : v;  /* cmov: кандидат остаётся или обновляется */
            k = 2 * k + go;
        }
        it++;
    }

    *iters = it;
    return ans;
}

struct ddata {
    int32_t *a;      /* отсортированный массив */
    int32_t *t;      /* та же последовательность в укладке Eytzinger */
    int32_t *q;      /* запросы, общие для всех версий */
    size_t n;
    size_t nq;
};

static void d_free(struct ddata *d)
{
    free(d->a);
    free(d->t);
    free(d->q);
    d->a = d->t = d->q = NULL;
}

static int d_setup(struct ddata *d, size_t n)
{
    size_t cap = n ? n : 1;

    memset(d, 0, sizeof *d);
    d->n = n;
    d->nq = D_QN;
    d->a = malloc(cap * sizeof *d->a);
    d->t = malloc(cap * sizeof *d->t);
    d->q = malloc(d->nq * sizeof *d->q);
    if (!d->a || !d->t || !d->q) {
        d_free(d);
        return -1;
    }
    if (n == 0) {
        d->a[0] = d->t[0] = 0;
        memset(d->q, 0, d->nq * sizeof *d->q);
        return 0;
    }
    /* Значения 0..n-1: массив плотный, доля точных попаданий ~1-1/e. */
    bench_fill_sorted(d->a, n, 0, (int)(n - 1), D_ARRAY_SEED);
    bench_fill_random(d->q, d->nq, 0, (int)(n - 1), D_QUERY_SEED);
    {
        int k = 0;
        eyt_build(d->t, d->a, (int)n, 1, &k);
    }
    return 0;
}
struct dctx {
    d_search fn;
    const int32_t *a;
    int n;
    const int32_t *q;
    size_t nq;
    uint64_t sum;
    uint64_t iters;
};

static void d_kernel(void *p)
{
    struct dctx *c = p;
    uint64_t sum = 0, it = 0;

    for (size_t i = 0; i < c->nq; i++) {
        int k = 0;
        int32_t v = c->fn(c->a, c->n, c->q[i], &k);

        sum += (uint64_t)(int64_t)v;
        it += (uint64_t)k;
    }
    c->sum = sum;
    c->iters = it;
    bench_sink = (int64_t)(sum ^ it);
}

static uint64_t d_hash(uint64_t sum, size_t n, size_t nq)
{
    uint64_t h = bench_mix(0x243F6A8885A308D3ULL, sum);

    h = bench_mix(h, (uint64_t)n);
    h = bench_mix(h, (uint64_t)nq);
    return h;
}

static const d_search fn[] = {lb_classic, lb_branchless, lb_prefetch, lb_eytzinger};

/* Эталон для самопроверки: линейный поиск. */

static int32_t ref_lb(const int32_t *a, int n, int32_t x)
{
    for (int i = 0; i < n; i++)
        if (a[i] >= x)
            return a[i];
    return INT32_MAX;
}

/* Малые массивы: n = 0..8, дубликаты, n = 1, запросы за обоими концами. */
static int d_selftest(void)
{
    static const int32_t cases[][8] = {
        {0, 0, 0, 0, 0, 0, 0, 0},           /* n = 0 */
        {7, 0, 0, 0, 0, 0, 0, 0},           /* n = 1 */
        {7, 7, 0, 0, 0, 0, 0, 0},           /* n = 2, дубликат */
        {7, 7, 7, 0, 0, 0, 0, 0},           /* n = 3, все равны */
        {1, 2, 2, 3, 5, 0, 0, 0},           /* n = 5, дубликат в середине */
        {0, 10, 20, 30, 40, 50, 60, 70}     /* n = 8 */
    };
    static const int cn[6] = {0, 1, 2, 3, 5, 8};

    for (int c = 0; c < 6; c++) {
        int n = cn[c];
        int32_t t[16];
        const int32_t *arr[4];
        int k = 0;

        eyt_build(t, cases[c], n, 1, &k);
        arr[0] = arr[1] = arr[2] = cases[c];
        arr[3] = t;

        for (int32_t x = -1; x <= 72; x++) {
            int32_t want = ref_lb(cases[c], n, x);

            for (int v = 0; v < 4; v++) {
                int it = -1;
                int32_t got = fn[v](arr[v], n, x, &it);

                if (got != want) {
                    fprintf(stderr,
                            "d: selftest failed: %s n=%d x=%d got=%d want=%d\n",
                            d_names[v], n, (int)x, (int)got, (int)want);
                    return 1;
                }
                if (it < 0) {
                    fprintf(stderr, "d: selftest failed: %s no iters\n",
                            d_names[v]);
                    return 1;
                }
            }
        }
    }
    return 0;
}

static int d_find_version(const char *name)
{
    if (!name)
        return -1;
    for (int i = 0; i < 4; i++)
        if (strcmp(name, d_names[i]) == 0)
            return i;
    return -2;
}

/* ------------------------------------------------------------------ */
/* Режим --size: 4 строки CSV (или одна, если задан --version). */

static int d_run_size(size_t n, int only)
{
    struct ddata d;
    const int32_t *arr[4];

    if (d_setup(&d, n) != 0) {
        fprintf(stderr, "d: out of memory for n=%zu\n", n);
        return 1;
    }
    arr[0] = arr[1] = arr[2] = d.a;
    arr[3] = d.t;

    for (int v = 0; v < 4; v++) {
        struct dctx c;
        double med, nspq, ipq;
        uint64_t h;

        if (only >= 0 && v != only)
            continue;

        c.fn = fn[v];
        c.a = arr[v];
        c.n = (int)n;
        c.q = d.q;
        c.nq = d.nq;
        c.sum = 0;
        c.iters = 0;

        med = bench_median_ns(d_kernel, &c, BENCH_REPS);
        nspq = med / (double)d.nq;
        ipq = (double)c.iters / (double)d.nq;
        h = d_hash(c.sum, n, d.nq);
        bench_csv("%zu,%s,%.6f,%.6f,%016llx", n, d_names[v], nspq, ipq,
                  (unsigned long long)h);
    }

    d_free(&d);
    return 0;
}

static int d_run_stat(size_t n, int only, long passes)
{
    struct ddata d;
    const int32_t *arr[4];
    struct dctx c;
    uint64_t total = 0, iters = 0;
    if (only < 0) {
        fprintf(stderr, "d: --stat needs --version <%s|%s|%s|%s>\n",
                d_names[0], d_names[1], d_names[2], d_names[3]);
        return 2;
    }
    if (d_setup(&d, n) != 0) {
        fprintf(stderr, "d: out of memory for n=%zu\n", n);
        return 1;
    }
    arr[0] = arr[1] = arr[2] = d.a;
    arr[3] = d.t;

    c.fn = fn[only];
    c.a = arr[only];
    c.n = (int)n;
    c.q = d.q;
    c.nq = d.nq;
    c.sum = 0;
    c.iters = 0;

    double t0 = bench_now_ns();
    for (long i = 0; i < passes; i++) {
        d_kernel(&c);
        total += c.sum;      /* переполнение не страшно: нужно только
                              * не дать компилятору выбросить прогоны */
        iters += c.iters;
    }
    double t1 = bench_now_ns();
    double secs = (t1 - t0) / 1e9;

    bench_sink = (int64_t)(total ^ (uint64_t)passes);
    bench_csv("%ld,%.6f,%016llx,%.6f", passes, secs,
              (unsigned long long)d_hash(c.sum, n, d.nq),
              (double)iters / ((double)passes * (double)d.nq));

    d_free(&d);
    return 0;
}

/* ------------------------------------------------------------------ */
/* Режим --check: поэлементное совпадение всех версий. */

static int d_check_size(size_t n)
{
    struct ddata d;
    const int32_t *arr[4];
    uint64_t sum[4] = {0, 0, 0, 0};
    int bad = 0;

    if (d_setup(&d, n) != 0) {
        fprintf(stderr, "d: out of memory for n=%zu\n", n);
        return 1;
    }
    arr[0] = arr[1] = arr[2] = d.a;
    arr[3] = d.t;

    for (size_t i = 0; i < d.nq && !bad; i++) {
        int32_t v[4];

        for (int j = 0; j < 4; j++) {
            int it = 0;

            v[j] = fn[j](arr[j], (int)n, d.q[i], &it);
            sum[j] += (uint64_t)(int64_t)v[j];
        }
        for (int j = 1; j < 4; j++) {
            if (v[j] != v[0]) {
                fprintf(stderr,
                        "d: mismatch n=%zu q=%zu x=%d: %s=%d vs %s=%d\n",
                        n, i, (int)d.q[i], d_names[0], (int)v[0],
                        d_names[j], (int)v[j]);
                bad = 1;
                break;
            }
        }
    }

    for (int j = 0; j < 4; j++)
        bench_csv("check d %s_n%zu %016llx", d_names[j], n,
                  (unsigned long long)d_hash(sum[j], n, d.nq));

    d_free(&d);
    return bad;
}

static int d_check(void)
{
    static const size_t sizes[3] = {1024u, 65536u, (size_t)1 << 20};
    int rc = d_selftest();

    if (rc != 0)
        return rc;
    for (int i = 0; i < 3; i++) {
        if (d_check_size(sizes[i]) != 0)
            rc = 1;
    }
    return rc;
}

/* ------------------------------------------------------------------ */

int part_d_run(int argc, char **argv)
{
    const char *vs;
    long n;
    int only;

    if (bench_has_flag(argc, argv, "--check"))
        return d_check();

    vs = bench_opt_str(argc, argv, "--version", NULL);
    only = d_find_version(vs);
    if (only == -2) {
        fprintf(stderr, "d: unknown --version '%s'\n", vs);
        return 2;
    }

    n = (long)bench_opt_int(argc, argv, "--size", (int)D_DEFAULT_N);
    if (n < 0 || n > ((long)1 << 26)) {
        fprintf(stderr, "d: --size must be in [0, %ld]\n", (long)1 << 26);
        return 2;
    }

    if (bench_has_flag(argc, argv, "--stat")) {
        long passes = bench_opt_int(argc, argv, "--passes", 1);
        if (passes < 1) return 2;

        return d_run_stat((size_t)n, only, passes);
    }
    return d_run_size((size_t)n, only);
}
