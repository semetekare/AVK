/*
 * sums.c — S = sum_{i=1..n} 1/i четырьмя способами, отдельно float и double.
 *
 *     gcc -O2 -fno-tree-vectorize -ffp-contract=off src/sums.c -lquadmath \
 *         -o ../.cache/sums
 *     ../.cache/sums check      # значения, ошибки, инварианты
 *     ../.cache/sums bench      # 5 прогонов, CSV: build,type,method,run,...
 *
 * Векторизация выключена намеренно: она меняет порядок сложений, а здесь
 * сравниваются именно порядки. Для -ffast-math сборка идет без этого флага.
 *
 * Эталон — long double (80 бит на x86) и __float128 (libquadmath).
 */

#define _POSIX_C_SOURCE 200809L

#include <math.h>
#include <quadmath.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifndef SUMS_N
#define SUMS_N 10000000
#endif

#define LEAF 64
#define REPS 5

#if defined(__FAST_MATH__)
#define BUILD_NAME "fast"
#else
#define BUILD_NAME "ieee"
#endif

static volatile float  g_sink_f;
static volatile double g_sink_d;

static double now_sec(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}

/* ---------- float ---------- */

static float sum_fwd_f(int n) {
    float s = 0.0f;
    for (int i = 1; i <= n; i++)
        s += 1.0f / (float)i;
    return s;
}

static float sum_bwd_f(int n) {
    float s = 0.0f;
    for (int i = n; i >= 1; i--)
        s += 1.0f / (float)i;
    return s;
}

static float pair_f(int lo, int hi) {
    if (hi - lo < LEAF) {
        float s = 0.0f;
        for (int i = lo; i <= hi; i++)
            s += 1.0f / (float)i;
        return s;
    }
    int mid = lo + (hi - lo) / 2;
    return pair_f(lo, mid) + pair_f(mid + 1, hi);
}

static float sum_pair_f(int n) {
    return n < 1 ? 0.0f : pair_f(1, n);
}

static float sum_kahan_f(int n) {
    float s = 0.0f, c = 0.0f;
    for (int i = 1; i <= n; i++) {
        float x = 1.0f / (float)i;
        float y = x - c;
        float t = s + y;
        c = (t - s) - y;
        s = t;
    }
    return s;
}

/* ---------- double ---------- */

static double sum_fwd_d(int n) {
    double s = 0.0;
    for (int i = 1; i <= n; i++)
        s += 1.0 / (double)i;
    return s;
}

static double sum_bwd_d(int n) {
    double s = 0.0;
    for (int i = n; i >= 1; i--)
        s += 1.0 / (double)i;
    return s;
}

static double pair_d(int lo, int hi) {
    if (hi - lo < LEAF) {
        double s = 0.0;
        for (int i = lo; i <= hi; i++)
            s += 1.0 / (double)i;
        return s;
    }
    int mid = lo + (hi - lo) / 2;
    return pair_d(lo, mid) + pair_d(mid + 1, hi);
}

static double sum_pair_d(int n) {
    return n < 1 ? 0.0 : pair_d(1, n);
}

static double sum_kahan_d(int n) {
    double s = 0.0, c = 0.0;
    for (int i = 1; i <= n; i++) {
        double x = 1.0 / (double)i;
        double y = x - c;
        double t = s + y;
        c = (t - s) - y;
        s = t;
    }
    return s;
}

/* ---------- эталоны ---------- */

static long double sum_ref_ld(int n) {
    long double s = 0.0L;
    for (int i = 1; i <= n; i++)
        s += 1.0L / (long double)i;
    return s;
}

static __float128 sum_ref_q(int n) {
    __float128 s = 0.0Q;
    for (int i = 1; i <= n; i++)
        s += (__float128)1.0 / (__float128)i;
    return s;
}

static void fmt_q(char *buf, size_t size, __float128 x) {
    quadmath_snprintf(buf, size, "%.36Qe", x);
}

static long double rel_f(float x, __float128 ref) {
    return (long double)(((__float128)x - ref) / ref);
}

static long double rel_d(double x, __float128 ref) {
    return (long double)(((__float128)x - ref) / ref);
}

/* ---------- check ---------- */

static int check_mode(void) {
    const int n = SUMS_N;
    long double rl = sum_ref_ld(n);
    __float128 rq = sum_ref_q(n);
    char bq[128];
    fmt_q(bq, sizeof bq, rq);
    long double dref = (long double)(rq - (__float128)rl);

    printf("# sums: n=%d\n", n);
    printf("ref_ld = %.21Lg\n", rl);
    printf("ref_q  = %s\n", bq);
    printf("ref_ld - ref_q = %+.3Le (отн. %+.3Le)\n", dref, dref / rl);

    float ff = sum_fwd_f(n), bf = sum_bwd_f(n), pf = sum_pair_f(n), kf = sum_kahan_f(n);
    double fd = sum_fwd_d(n), bd = sum_bwd_d(n), pd = sum_pair_d(n), kd = sum_kahan_d(n);

    printf("float  forward  %.9g  rel %+.6Le\n", ff, rel_f(ff, rq));
    printf("float  backward %.9g  rel %+.6Le\n", bf, rel_f(bf, rq));
    printf("float  pairwise %.9g  rel %+.6Le\n", pf, rel_f(pf, rq));
    printf("float  kahan    %.9g  rel %+.6Le\n", kf, rel_f(kf, rq));
    printf("double forward  %.17g  rel %+.6Le\n", fd, rel_d(fd, rq));
    printf("double backward %.17g  rel %+.6Le\n", bd, rel_d(bd, rq));
    printf("double pairwise %.17g  rel %+.6Le\n", pd, rel_d(pd, rq));
    printf("double kahan    %.17g  rel %+.6Le\n", kd, rel_d(kd, rq));

    long double ef = rel_f(ff, rq), eb = rel_f(bf, rq), ep = rel_f(pf, rq), ek = rel_f(kf, rq);
    long double efd = rel_d(fd, rq), ebd = rel_d(bd, rq), epd = rel_d(pd, rq), ekd = rel_d(kd, rq);

    printf("ratio |forward/kahan| float  = %.3Le\n", fabsl(ef / ek));
    printf("ratio |forward/kahan| double = %.3Le\n", fabsl(efd / ekd));

    int ok = 1;
    ok &= fabsl(eb) < fabsl(ef);            /* назад точнее вперед */
    ok &= fabsl(ep) < fabsl(ef);            /* попарно точнее вперед */
    ok &= fabsl(ek) < fabsl(ef) / 100.0L;   /* Кэхэн сильно точнее */
    ok &= fabsl(ebd) < fabsl(efd);
    ok &= fabsl(epd) < fabsl(efd);
    ok &= fabsl(ekd) < fabsl(efd) / 100.0L;
    ok &= fabsl(dref / rl) < 1e-15L;        /* эталоны совпадают на этой задаче */

    printf("%s\n", ok ? "PASS" : "FAIL");
    return ok ? 0 : 1;
}

/* ---------- bench ---------- */

typedef float (*fn_f)(int);
typedef double (*fn_d)(int);

struct method {
    const char *type;
    const char *name;
    fn_f ff;
    fn_d df;
};

static const struct method methods[] = {
    {"float",  "forward",  sum_fwd_f,  0},
    {"float",  "backward", sum_bwd_f,  0},
    {"float",  "pairwise", sum_pair_f, 0},
    {"float",  "kahan",    sum_kahan_f, 0},
    {"double", "forward",  0, sum_fwd_d},
    {"double", "backward", 0, sum_bwd_d},
    {"double", "pairwise", 0, sum_pair_d},
    {"double", "kahan",    0, sum_kahan_d},
};

static void bench_mode(void) {
    const int n = SUMS_N;
    const size_t nm = sizeof methods / sizeof methods[0];
    __float128 rq = sum_ref_q(n);

    /* Прогрев: частота и кэш, иначе первый замер всегда медленнее. */
    for (size_t i = 0; i < nm; i++) {
        if (methods[i].ff)
            g_sink_f = methods[i].ff(n / 10);
        else
            g_sink_d = methods[i].df(n / 10);
    }

    for (int rep = 1; rep <= REPS; rep++) {
        for (size_t i = 0; i < nm; i++) {
            double t0 = now_sec();
            if (methods[i].ff) {
                float v = methods[i].ff(n);
                double dt = now_sec() - t0;
                g_sink_f = v;
                printf("%s,%s,%s,%d,%.6f,%.9g,%+.6Le\n",
                       BUILD_NAME, methods[i].type, methods[i].name, rep,
                       dt, v, rel_f(v, rq));
            } else {
                double v = methods[i].df(n);
                double dt = now_sec() - t0;
                g_sink_d = v;
                printf("%s,%s,%s,%d,%.6f,%.17g,%+.6Le\n",
                       BUILD_NAME, methods[i].type, methods[i].name, rep,
                       dt, v, rel_d(v, rq));
            }
        }
    }
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "check") == 0)
        return check_mode();
    if (argc > 1 && strcmp(argv[1], "bench") == 0) {
        bench_mode();
        return 0;
    }
    fprintf(stderr, "usage: %s check|bench\n", argv[0]);
    return 2;
}
