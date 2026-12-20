/* Общий стенд задания 7: таймер, xorshift/splitmix, сортировка, CSV. */
#include "bench.h"

#include <stdarg.h>

volatile int64_t bench_sink;

double bench_now_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

void bench_rng_seed(bench_rng *r, uint64_t seed)
{
    /* splitmix64: ноль не вырождается, в отличие от чистого xorshift. */
    r->s = seed + 0x9e3779b97f4a7c15ULL;
}

uint64_t bench_rng_u64(bench_rng *r)
{
    uint64_t z = (r->s += 0x9e3779b97f4a7c15ULL);
    z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ULL;
    z = (z ^ (z >> 27)) * 0x94d049bb133111ebULL;
    return z ^ (z >> 31);
}

uint32_t bench_rng_u32(bench_rng *r)
{
    return (uint32_t)(bench_rng_u64(r) >> 32);
}

int bench_rng_range(bench_rng *r, int lo, int hi)
{
    uint32_t span = (uint32_t)(hi - lo + 1);
    return lo + (int)(bench_rng_u32(r) % span);
}

static int cmp_i32(const void *pa, const void *pb)
{
    int32_t a = *(const int32_t *)pa;
    int32_t b = *(const int32_t *)pb;
    return (a > b) - (a < b);
}

void bench_fill_random(int32_t *a, size_t n, int lo, int hi, uint64_t seed)
{
    bench_rng r;
    bench_rng_seed(&r, seed);
    for (size_t i = 0; i < n; i++)
        a[i] = (int32_t)bench_rng_range(&r, lo, hi);
}

void bench_fill_sorted(int32_t *a, size_t n, int lo, int hi, uint64_t seed)
{
    bench_fill_random(a, n, lo, hi, seed);
    qsort(a, n, sizeof *a, cmp_i32);
}

static int cmp_double(const void *pa, const void *pb)
{
    double a = *(const double *)pa;
    double b = *(const double *)pb;
    return (a > b) - (a < b);
}

double bench_median_ns(bench_kernel fn, void *ctx, int reps)
{
    double t[64];
    if (reps < 1)
        reps = 1;
    if (reps > (int)(sizeof t / sizeof t[0]))
        reps = (int)(sizeof t / sizeof t[0]);

    for (int i = 0; i < BENCH_WARMUP; i++)
        fn(ctx);

    for (int i = 0; i < reps; i++) {
        double t0 = bench_now_ns();
        fn(ctx);
        t[i] = bench_now_ns() - t0;
    }
    qsort(t, (size_t)reps, sizeof t[0], cmp_double);
    return t[reps / 2];
}

void bench_csv(const char *fmt, ...)
{
    va_list ap;
    va_start(ap, fmt);
    vprintf(fmt, ap);
    va_end(ap);
    putchar('\n');
}

static const char *opt_value(int argc, char **argv, const char *name)
{
    size_t len = strlen(name);
    for (int i = 1; i < argc; i++) {
        if (strncmp(argv[i], name, len) == 0) {
            if (argv[i][len] == '=')
                return argv[i] + len + 1;
            if (argv[i][len] == '\0' && i + 1 < argc)
                return argv[i + 1];
        }
    }
    return NULL;
}

int bench_opt_int(int argc, char **argv, const char *name, int def)
{
    const char *v = opt_value(argc, argv, name);
    return v ? atoi(v) : def;
}

const char *bench_opt_str(int argc, char **argv, const char *name, const char *def)
{
    const char *v = opt_value(argc, argv, name);
    return v ? v : def;
}

int bench_has_flag(int argc, char **argv, const char *name)
{
    for (int i = 1; i < argc; i++)
        if (strcmp(argv[i], name) == 0)
            return 1;
    return 0;
}

uint64_t bench_mix(uint64_t h, uint64_t v)
{
    h ^= v + 0x9e3779b97f4a7c15ULL + (h << 6) + (h >> 2);
    return h;
}
