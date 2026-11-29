/*
 * subnormal.c — цена субнормальных чисел и FTZ/DAZ.
 *
 *     gcc -O2 src/subnormal.c -o ../.cache/subnormal
 *     ../.cache/subnormal check
 *     ../.cache/subnormal bench base
 *     ../.cache/subnormal bench ftz+daz
 *     ../.cache/subnormal bench ftz
 *     ../.cache/subnormal bench daz
 *     ../.cache/subnormal bench default   # не трогать MXCSR
 *
 * Отдельно собирается с -ffast-math: ../.cache/subnormal_fast bench default.
 * -ffast-math сам выставляет FTZ, поэтому режим default показывает именно его.
 *
 * Значение удерживается в субнормальном диапазоне сбросом каждые BLOCK
 * итераций. Если этого не делать, множитель 0.5 уводит его в ноль за
 * ~25 итераций, и весь цикл работает с нулем — тогда разницы нет.
 */

#define _POSIX_C_SOURCE 200809L

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <xmmintrin.h>

#ifndef SUBNORMAL_N
#define SUBNORMAL_N 100000000L
#endif

#define BLOCK 1024
#define REPS 5

/* volatile: результат обязан попасть в память, иначе цикл могут выбросить. */
static volatile float g_sink;

static double now_sec(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}

/* Сброс каждые BLOCK итераций: значение все время остается в диапазоне start. */
static float chain_keep(float start, float mul, long n) {
    float x = start;
    for (long b = 0; b < n; b += BLOCK) {
        x = start;
        for (int i = 0; i < BLOCK; i++)
            x *= mul;
        g_sink = x;
    }
    return x;
}

/* Одна цепочка без сброса: значение само уходит туда, куда велит множитель. */
static float chain_decay(float start, float mul, long n) {
    float x = start;
    for (long i = 0; i < n; i++)
        x *= mul;
    g_sink = x;
    return x;
}

/*
 * Демонстрация для отчета: dead_loop при -O2 превращается в ret, потому что
 * результат никуда не идет. live_loop пишет в volatile, и тело цикла остается.
 * Обе функции не static, поэтому попадают в листинг, даже если не вызываются.
 */
__attribute__((noinline)) void dead_loop(int n) {
    float x = 1.0f;
    for (int i = 0; i < n; i++)
        x *= 0.999999f;
    (void)x;
}

__attribute__((noinline)) void live_loop(int n) {
    float x = 1.0f;
    for (int i = 0; i < n; i++)
        x *= 0.999999f;
    g_sink = x;
}

static unsigned config_csr(const char *name, unsigned old) {
    unsigned base = old & ~0x8040u;   /* снять FTZ (15) и DAZ (6) */

    /* default: не трогать MXCSR — так видно, что выставил сам -ffast-math. */
    if (strcmp(name, "default") == 0)
        return old;
    if (strcmp(name, "base") == 0)
        return base;
    if (strcmp(name, "ftz+daz") == 0)
        return base | 0x8040u;
    if (strcmp(name, "ftz") == 0)
        return base | 0x8000u;
    if (strcmp(name, "daz") == 0)
        return base | 0x0040u;

    fprintf(stderr, "unknown config: %s\n", name);
    exit(2);
}

/*
 * keep  — множитель 0.999999 и сброс каждые BLOCK итераций: значение все время
 *         остается в диапазоне start (субнормальное или нормальное);
 * decay — множитель 0.5 без сброса: от 1e-38 значение уходит в ноль за ~130
 *         итераций, и остаток цикла умножает ноль. Так выглядит наивный замер,
 *         который «не видит» субнормальных чисел.
 */
enum { P_KEEP, P_DECAY, NPROFILES };
static const char *profile_name[NPROFILES] = {"keep", "decay"};
static const float profile_mul[NPROFILES] = {0.999999f, 0.5f};

static void bench_mode(const char *config) {
    unsigned old = _mm_getcsr();
    unsigned csr = config_csr(config, old);
    _mm_setcsr(csr);
    fprintf(stderr, "# config=%s mxcsr=0x%08x\n", config, _mm_getcsr());

    /* volatile: компилятор не должен знать, что старт всегда 1e-38 или 1.0. */
    volatile float starts[2] = {1e-38f, 1.0f};
    const char *start_name[2] = {"subnormal", "normal"};

    /* Прогрев: частота, кэш, предсказатель. */
    for (int p = 0; p < NPROFILES; p++) {
        for (int k = 0; k < 2; k++) {
            if (p == P_KEEP)
                chain_keep(starts[k], profile_mul[p], SUBNORMAL_N / 20);
            else
                chain_decay(starts[k], profile_mul[p], SUBNORMAL_N / 20);
        }
    }

    for (int rep = 1; rep <= REPS; rep++) {
        for (int p = 0; p < NPROFILES; p++) {
            for (int kk = 0; kk < 2; kk++) {
                /* четные прогоны начинаются с субнормального, нечетные — с 1.0 */
                int k = (rep & 1) ? 1 - kk : kk;
                double t0 = now_sec();
                float x = (p == P_KEEP)
                              ? chain_keep(starts[k], profile_mul[p], SUBNORMAL_N)
                              : chain_decay(starts[k], profile_mul[p], SUBNORMAL_N);
                double dt = now_sec() - t0;
                printf("%s,%s,%s,%d,%.6f,%.9g,%.9g\n",
                       config, profile_name[p], start_name[k], rep,
                       dt, (double)x, (double)g_sink);
            }
        }
    }

    _mm_setcsr(old);
}

/*
 * sweep: как остаток от FTZ зависит от размера блока между сбросами.
 * Чем больше блок, тем реже встречается субнормальный вход, и тем меньше
 * остается от штрафа. Это проверка гипотезы «платим за вход в состояние».
 *
 * Блок читается из volatile: иначе gcc при маленьком блоке сворачивает
 * внутренний цикл в константу и мерит пустоту.
 */
static void sweep_mode(void) {
    volatile int blocks[] = {256, 1024, 4096, 65536};
    const int nb = (int)(sizeof blocks / sizeof blocks[0]);
    unsigned old = _mm_getcsr();

    printf("config,block,start,seconds\n");
    for (int c = 0; c < 2; c++) {
        const char *name = c ? "ftz" : "base";
        _mm_setcsr(c ? ((old & ~0x8040u) | 0x8000u) : (old & ~0x8040u));

        for (int b = 0; b < nb; b++) {
            for (int rep = 0; rep < 3; rep++) {
                for (int k = 0; k < 2; k++) {
                    volatile float starts[2] = {1e-38f, 1.0f};
                    float x = starts[k];
                    int block = blocks[b];
                    double t0 = now_sec();
                    for (long pos = 0; pos < SUBNORMAL_N; pos += block) {
                        x = starts[k];
                        for (int i = 0; i < block; i++)
                            x *= 0.999999f;
                        g_sink = x;
                    }
                    double dt = now_sec() - t0;
                    printf("%s,%d,%s,%.6f\n", name, block,
                           k ? "normal" : "subnormal", dt);
                }
            }
        }
    }
    _mm_setcsr(old);
}

/* Почему третий замер может показать 0 секунд: dead_loop при -O2 — это ret. */
static void dead_mode(void) {
    const int n = 1000000000;
    double t0 = now_sec();
    dead_loop(n);
    double td = now_sec() - t0;

    t0 = now_sec();
    live_loop(n);
    double tl = now_sec() - t0;

    printf("dead_loop(%d) = %.6f s (тело выброшено)\n", n, td);
    printf("live_loop(%d) = %.6f s (запись в volatile)\n", n, tl);
    printf("g_sink = %.9g\n", (double)g_sink);
}

static int check_mode(void) {
    unsigned old = _mm_getcsr();
    float sub = chain_keep(1e-38f, 0.999999f, SUBNORMAL_N);
    float nor = chain_keep(1.0f, 0.999999f, SUBNORMAL_N);
    float zero = chain_decay(1e-38f, 0.5f, SUBNORMAL_N);

    _mm_setcsr((old & ~0x8040u) | 0x8040u);
    float flushed = chain_keep(1e-38f, 0.999999f, SUBNORMAL_N);
    _mm_setcsr(old);

    int ok = 1;
    ok &= fpclassify(sub) == FP_SUBNORMAL;
    ok &= fpclassify(nor) == FP_NORMAL;
    ok &= zero == 0.0f;
    ok &= flushed == 0.0f;
    ok &= g_sink != 12345.0f;   /* g_sink реально пишется */

    printf("base  keep 1e-38 -> %.9g (%s)\n", sub,
           fpclassify(sub) == FP_SUBNORMAL ? "субнормальное" : "не субнормальное");
    printf("base  keep 1.0   -> %.9g (%s)\n", nor,
           fpclassify(nor) == FP_NORMAL ? "нормальное" : "не нормальное");
    printf("base  decay 0.5  -> %.9g\n", zero);
    printf("ftz+daz keep     -> %.9g\n", flushed);
    printf("%s\n", ok ? "PASS" : "FAIL");
    return ok ? 0 : 1;
}

int main(int argc, char **argv) {
    if (argc > 1 && strcmp(argv[1], "check") == 0)
        return check_mode();
    if (argc > 1 && strcmp(argv[1], "sweep") == 0) {
        sweep_mode();
        return 0;
    }
    if (argc > 1 && strcmp(argv[1], "dead") == 0) {
        dead_mode();
        return 0;
    }
    if (argc > 1 && strcmp(argv[1], "bench") == 0) {
        bench_mode(argc > 2 ? argv[2] : "base");
        return 0;
    }
    fprintf(stderr, "usage: %s check|dead|sweep|bench <base|default|ftz+daz|ftz|daz>\n", argv[0]);
    return 2;
}
