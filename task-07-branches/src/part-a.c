#include "bench.h"

#define A_SEED 12345
#define A_LO 0
#define A_HI 99
#define A_N 1000000u
#define A_SMALL_N 1000u
#define A_CHECK_N 100000u
#define A_STAT_PASSES 200

/* Порог ограничен диапазоном данных: так `p - x` в sum_arith не переполняется
 * и все версии считают ровно одно и то же. */
#define A_P_MIN 0
#define A_P_MAX 100

typedef struct {
    const int32_t *a;
    size_t n;
    int32_t p;
    int64_t sum;
} a_ctx;

/* Ветка. Атрибут обязателен: без него -O2 включит if-conversion и сделает
 * cmov, а нам нужен именно условный переход. */
__attribute__((noinline, optimize("no-if-conversion", "no-if-conversion2")))
static void a_sum_if(void *vp)
{
    a_ctx *c = (a_ctx *)vp;
    const int32_t *a = c->a;
    size_t n = c->n;
    int32_t p = c->p;
    int64_t s = 0;

    for (size_t i = 0; i < n; i++) {
        int32_t x = a[i];
        if (x < p)
            s += x;
    }

    c->sum = s;
    bench_sink += s;
}

/* Тернарник: тот же смысл, но записан выражением. */
__attribute__((noinline))
static void a_sum_tern(void *vp)
{
    a_ctx *c = (a_ctx *)vp;
    const int32_t *a = c->a;
    size_t n = c->n;
    int32_t p = c->p;
    int64_t s = 0;

    for (size_t i = 0; i < n; i++) {
        int32_t x = a[i];
        s += (x < p) ? x : 0;
    }

    c->sum = s;
    bench_sink += s;
}

/* Арифметика без сравнения: d = p - x, маска = ~((d - 1) >> 31) - все
 * единицы при d > 0 и ноль при d <= 0. Переполнения нет: 0 <= x <= 99,
 * 0 <= p <= 100, поэтому d - 1 укладывается в int32. */
__attribute__((noinline))
static void a_sum_arith(void *vp)
{
    a_ctx *c = (a_ctx *)vp;
    const int32_t *a = c->a;
    size_t n = c->n;
    int32_t p = c->p;
    int64_t s = 0;

    for (size_t i = 0; i < n; i++) {
        int32_t x = a[i];
        int32_t d = p - x;
        int32_t m = ~((d - 1) >> 31);
        s += (int64_t)(x & m);
    }

    c->sum = s;
    bench_sink += s;
}

/* Умножение по условию задания; исходная серия arith использовала маску. */
__attribute__((noinline))
static void a_sum_mul(void *vp)
{
    a_ctx *c = vp;
    int64_t s = 0;
    for (size_t i = 0; i < c->n; i++) {
        int32_t x = c->a[i];
        s += x * (x < c->p);
    }
    c->sum = s;
    bench_sink += s;
}

/* Без условия: суммирует все элементы, независимо от p. */
__attribute__((noinline))
static void a_sum_all(void *vp)
{
    a_ctx *c = (a_ctx *)vp;
    const int32_t *a = c->a;
    size_t n = c->n;
    int64_t s = 0;

    for (size_t i = 0; i < n; i++)
        s += a[i];

    c->sum = s;
    bench_sink += s;
}

static const struct {
    const char *name;   /* имя версии в CSV */
    const char *suffix; /* то, что принимает --version */
    bench_kernel fn;
    int conditional;    /* учитывает ли порог p */
} a_kernels[] = {
    {"sum_if", "if", a_sum_if, 1},
    {"sum_tern", "tern", a_sum_tern, 1},
    {"sum_arith", "arith", a_sum_arith, 1},
    {"sum_mul", "mul", a_sum_mul, 1},
    {"sum_all", "all", a_sum_all, 0},
};

#define A_NKERNELS (sizeof a_kernels / sizeof a_kernels[0])

static int32_t *a_fill(size_t n, const char *order)
{
    int32_t *a = (int32_t *)malloc(n * sizeof *a);
    if (!a) {
        fprintf(stderr, "part-a: не удалось выделить %zu элементов\n", n);
        return NULL;
    }
    if (strcmp(order, "sorted") == 0)
        bench_fill_sorted(a, n, A_LO, A_HI, A_SEED);
    else
        bench_fill_random(a, n, A_LO, A_HI, A_SEED);
    return a;
}

static int a_valid_order(const char *order)
{
    return strcmp(order, "random") == 0 || strcmp(order, "sorted") == 0;
}

/* Индекс ядра по суффиксу --version (if|tern|arith|mul|all), -1 если нет. */
static int a_find_kernel(const char *suffix)
{
    if (!suffix)
        return -1;
    for (size_t k = 0; k < A_NKERNELS; k++)
        if (strcmp(suffix, a_kernels[k].suffix) == 0)
            return (int)k;
    return -1;
}

/* Обычный замер: медиана полного прогона ядра / n. */
static int a_run_timing(size_t n, int p, const char *order, int small,
                        int only)
{
    int32_t *a = a_fill(n, order);
    if (!a)
        return 1;

    for (size_t k = 0; k < A_NKERNELS; k++) {
        if (only >= 0 && (size_t)only != k)
            continue;

        a_ctx c;
        c.a = a;
        c.n = n;
        c.p = (int32_t)p;
        c.sum = 0;

        double med = bench_median_ns(a_kernels[k].fn, &c, BENCH_REPS);
        double per = med / (double)n;
        unsigned long long cs =
            (unsigned long long)bench_mix(0, (uint64_t)c.sum);

        if (small)
            bench_csv("%zu,%s,%d,%s,%.6f,%016llx", n, order, p,
                      a_kernels[k].name, per, cs);
        else
            bench_csv("%s,%d,%s,%.6f,%016llx", order, p,
                      a_kernels[k].name, per, cs);
    }

    free(a);
    return 0;
}
static int a_run_stat(int argc, char **argv, int p, const char *order,
                      int only)
{
    int passes = bench_opt_int(argc, argv, "--passes", A_STAT_PASSES);
    if (passes < 1) {
        fprintf(stderr, "part-a: --passes должен быть >= 1\n");
        return 2;
    }
    if (only < 0) {
        fprintf(stderr, "part-a: --stat требует --version if|tern|arith|mul|all\n");
        return 2;
    }

    int32_t *a = a_fill(A_N, order);
    if (!a)
        return 1;

    a_ctx c;
    c.a = a;
    c.n = A_N;
    c.p = (int32_t)p;
    c.sum = 0;

    double t0 = bench_now_ns();
    for (int i = 0; i < passes; i++)
        a_kernels[only].fn(&c);
    double total = (bench_now_ns() - t0) / 1e9;

    unsigned long long cs =
        (unsigned long long)bench_mix(0, (uint64_t)c.sum);
    bench_csv("%d,%.6f,%016llx", passes, total, cs);

    free(a);
    return 0;
}

static int a_run_check(void)
{
    static const char *const orders[] = {"random", "sorted"};
    static const int ps[] = {0, 50, 100};
    int bad = 0;

    for (size_t o = 0; o < sizeof orders / sizeof orders[0]; o++) {
        int32_t *a = a_fill(A_CHECK_N, orders[o]);
        if (!a)
            return 1;

        for (size_t pi = 0; pi < sizeof ps / sizeof ps[0]; pi++) {
            int64_t sums[A_NKERNELS];

            for (size_t k = 0; k < A_NKERNELS; k++) {
                a_ctx c;
                c.a = a;
                c.n = A_CHECK_N;
                c.p = (int32_t)ps[pi];
                c.sum = 0;
                a_kernels[k].fn(&c);
                sums[k] = c.sum;
            }

            for (size_t k = 1; k < A_NKERNELS; k++) {
                /* sum_all участвует в сверке только при p=100. */
                if (!a_kernels[k].conditional && ps[pi] != 100)
                    continue;
                if (sums[k] != sums[0]) {
                    fprintf(stderr,
                            "part-a: %s p=%d: %s дал %lld, %s дал %lld\n",
                            orders[o], ps[pi], a_kernels[k].name,
                            (long long)sums[k], a_kernels[0].name,
                            (long long)sums[0]);
                    bad = 1;
                }
            }

            bench_csv("check a %s_p%d %016llx", orders[o], ps[pi],
                      (unsigned long long)bench_mix(0, (uint64_t)sums[0]));
        }

        free(a);
    }

    return bad ? 1 : 0;
}

int part_a_run(int argc, char **argv)
{
    if (bench_has_flag(argc, argv, "--check"))
        return a_run_check();

    int p = bench_opt_int(argc, argv, "--p", 50);
    if (p < A_P_MIN)
        p = A_P_MIN;
    if (p > A_P_MAX)
        p = A_P_MAX;

    const char *order = bench_opt_str(argc, argv, "--order", "random");
    if (!a_valid_order(order)) {
        fprintf(stderr, "part-a: --order должен быть random или sorted\n");
        return 2;
    }

    const char *ver = bench_opt_str(argc, argv, "--version", NULL);
    int only = a_find_kernel(ver);
    if (ver && only < 0) {
        fprintf(stderr,
                "part-a: --version должен быть if|tern|arith|mul|all\n");
        return 2;
    }

    if (bench_has_flag(argc, argv, "--stat"))
        return a_run_stat(argc, argv, p, order, only);

    int small = bench_has_flag(argc, argv, "--small");
    return a_run_timing(small ? A_SMALL_N : A_N, p, order, small, only);
}
