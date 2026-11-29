/*
 * ops.c — цена отдельных операций: сложение, умножение, деление, корень,
 * Кэхэн. Нужен для ответа на четвертый вопрос задания.
 *
 *     gcc -O2 -fno-tree-vectorize -ffp-contract=off src/ops.c -lm -o ../.cache/ops
 *     ../.cache/ops check
 *     ../.cache/ops bench     # 5 прогонов, CSV: type,op,run,ns_per_op,checksum
 *
 * Векторизация выключена: иначе восемь независимых сложений сворачиваются
 * в addps, и меряется пропускная способность вектора, а не задержка одной
 * инструкции. Здесь меряется задержка: каждая операция зависит от предыдущей,
 * поэтому число наносекунд на операцию — это задержка инструкции, а не
 * пропускная способность конвейера. Пропускная способность была бы в 2-4
 * раза выше; в отчете это оговорено.
 */

#define _POSIX_C_SOURCE 200809L

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#ifndef OPS_N
#define OPS_N 20000000L
#endif

#define REPS 5
#define LANES 8

static volatile float g_f;
static volatile double g_d;

static double now_sec(void) {
    struct timespec t;
    clock_gettime(CLOCK_MONOTONIC, &t);
    return (double)t.tv_sec + (double)t.tv_nsec * 1e-9;
}

/* ---- зависимая цепочка: меряется задержка инструкции ---- */

static float chain_add_f(long n) {
    float x = 0.0f;
    for (long i = 0; i < n; i++)
        x += 1e-7f;
    g_f = x;
    return x;
}

static double chain_add_d(long n) {
    double x = 0.0;
    for (long i = 0; i < n; i++)
        x += 1e-16;
    g_d = x;
    return x;
}

static float chain_mul_f(long n) {
    float x = 1.0f;
    for (long i = 0; i < n; i++)
        x *= 1.0000001f;
    g_f = x;
    return x;
}

static double chain_mul_d(long n) {
    double x = 1.0;
    for (long i = 0; i < n; i++)
        x *= 1.0000000000000002;
    g_d = x;
    return x;
}

static float chain_div_f(long n) {
    float x = 1.0f;
    for (long i = 0; i < n; i++)
        x /= 1.0000001f;
    g_f = x;
    return x;
}

static double chain_div_d(long n) {
    double x = 1.0;
    for (long i = 0; i < n; i++)
        x /= 1.0000000000000002;
    g_d = x;
    return x;
}

/* Чистый корень: x = sqrt(x) сходится к 1, но корень выполняется каждую
 * итерацию, и в цепочке нет ни одного сложения. */
static float chain_sqrt_f(long n) {
    float x = 4.0f;
    for (long i = 0; i < n; i++)
        x = sqrtf(x);
    g_f = x;
    return x;
}

static double chain_sqrt_d(long n) {
    double x = 4.0;
    for (long i = 0; i < n; i++)
        x = sqrt(x);
    g_d = x;
    return x;
}

/* Кэхэн на тех же данных, что обычное сложение: цена компенсации. */
static float chain_kahan_f(long n) {
    float s = 0.0f, c = 0.0f;
    for (long i = 0; i < n; i++) {
        float x = 1e-7f;
        float y = x - c;
        float t = s + y;
        c = (t - s) - y;
        s = t;
    }
    g_f = s;
    return s;
}

static double chain_kahan_d(long n) {
    double s = 0.0, c = 0.0;
    for (long i = 0; i < n; i++) {
        double x = 1e-16;
        double y = x - c;
        double t = s + y;
        c = (t - s) - y;
        s = t;
    }
    g_d = s;
    return s;
}

/* ---- таблица ---- */

typedef float (*fn_f)(long);
typedef double (*fn_d)(long);

struct op {
    const char *type;
    const char *name;
    fn_f ff;
    fn_d df;
};

static const struct op ops[] = {
    {"float",  "add",   chain_add_f,   0},
    {"double", "add",   0,             chain_add_d},
    {"float",  "mul",   chain_mul_f,   0},
    {"double", "mul",   0,             chain_mul_d},
    {"float",  "div",   chain_div_f,   0},
    {"double", "div",   0,             chain_div_d},
    {"float",  "sqrt",  chain_sqrt_f,  0},
    {"double", "sqrt",  0,             chain_sqrt_d},
    {"float",  "kahan", chain_kahan_f, 0},
    {"double", "kahan", 0,             chain_kahan_d},
};

#define NOPS (sizeof ops / sizeof ops[0])

/* Сколько операций в одном вызове: sqrt-цепочка делает еще два сложения,
 * но в пересчете на итерацию считается одна "дорогая" операция. */
static void bench_mode(void) {
    /* Прогрев. */
    for (size_t i = 0; i < NOPS; i++) {
        if (ops[i].ff)
            ops[i].ff(OPS_N / 10);
        else
            ops[i].df(OPS_N / 10);
    }

    for (int rep = 1; rep <= REPS; rep++) {
        for (size_t i = 0; i < NOPS; i++) {
            double t0 = now_sec();
            double checksum;
            if (ops[i].ff)
                checksum = (double)ops[i].ff(OPS_N);
            else
                checksum = ops[i].df(OPS_N);
            double dt = now_sec() - t0;
            printf("%s,%s,%d,%.6f,%.9g\n",
                   ops[i].type, ops[i].name, rep,
                   dt / (double)OPS_N * 1e9, checksum);
        }
    }
}

static int check_mode(void) {
    /* Значения не важны, важен порядок величин и что цикл не выброшен. */
    float a = chain_add_f(OPS_N / 100);
    float m = chain_mul_f(OPS_N / 100);
    float d = chain_div_f(OPS_N / 100);
    float s = chain_sqrt_f(OPS_N / 100);

    int ok = 1;
    ok &= a > 0.0f;      /* сложения реально прошли */
    ok &= m > 1.0f;
    ok &= d > 0.0f && d < 1.0f;
    ok &= s >= 0.0f;
    ok &= g_f == s || g_f == a || g_f == m || g_f == d;

    printf("chain add  %g\n", (double)a);
    printf("chain mul  %g\n", (double)m);
    printf("chain div  %g\n", (double)d);
    printf("chain sqrt %g\n", (double)s);
    printf("%s\n", ok ? "PASS" : "FAIL");
    return ok ? 0 : 1;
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
