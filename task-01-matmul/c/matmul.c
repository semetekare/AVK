#define _POSIX_C_SOURCE 200809L
#include <float.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define MAXN 768
#define RUNS 5

static int n;
static double a[MAXN][MAXN], b[MAXN][MAXN], c[MAXN][MAXN];

/* Build with -ffp-contract=off for bitwise comparison of loop orders. */
static void mul_ijk(void) {
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j) {
            double sum = 0.0;
            for (int k = 0; k < n; ++k)
                sum += a[i][k] * b[k][j];
            c[i][j] = sum;
        }
}

static void mul_ikj(void) {
    for (int i = 0; i < n; ++i)
        for (int k = 0; k < n; ++k) {
            const double aik = a[i][k];
            for (int j = 0; j < n; ++j)
                c[i][j] += aik * b[k][j];
        }
}

static void mul_jik(void) {
    for (int j = 0; j < n; ++j)
        for (int i = 0; i < n; ++i) {
            double sum = 0.0;
            for (int k = 0; k < n; ++k)
                sum += a[i][k] * b[k][j];
            c[i][j] = sum;
        }
}

static void mul_jki(void) {
    for (int j = 0; j < n; ++j)
        for (int k = 0; k < n; ++k) {
            const double bkj = b[k][j];
            for (int i = 0; i < n; ++i)
                c[i][j] += a[i][k] * bkj;
        }
}

static void mul_kij(void) {
    for (int k = 0; k < n; ++k)
        for (int i = 0; i < n; ++i) {
            const double aik = a[i][k];
            for (int j = 0; j < n; ++j)
                c[i][j] += aik * b[k][j];
        }
}

static void mul_kji(void) {
    for (int k = 0; k < n; ++k)
        for (int j = 0; j < n; ++j) {
            const double bkj = b[k][j];
            for (int i = 0; i < n; ++i)
                c[i][j] += a[i][k] * bkj;
        }
}

typedef struct {
    const char *name;
    void (*mul)(void);
} Method;

static const Method methods[] = {
    {"ijk", mul_ijk}, {"ikj", mul_ikj}, {"jik", mul_jik},
    {"jki", mul_jki}, {"kij", mul_kij}, {"kji", mul_kji},
};

static void init_random(unsigned seed) {
    srand(seed);
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j) {
            a[i][j] = (double)rand() / RAND_MAX;
            b[i][j] = (double)rand() / RAND_MAX;
        }
}

static void clear_c(void) {
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j)
            c[i][j] = 0.0;
}

static struct timespec now(void) {
    struct timespec ts;
    if (clock_gettime(CLOCK_MONOTONIC, &ts) != 0) {
        perror("clock_gettime");
        exit(EXIT_FAILURE);
    }
    return ts;
}

static int check(void) {
    int ok = 1;
    n = 16;
    for (int i = 0; i < n; ++i)
        for (int j = 0; j < n; ++j) {
            a[i][j] = (7 * i + 3 * j) % 10;
            b[i][j] = (5 * i + 11 * j) % 10;
        }

    for (size_t m = 0; m < sizeof methods / sizeof methods[0]; ++m) {
        clear_c();
        methods[m].mul();
        double sum = 0.0;
        for (int i = 0; i < n; ++i)
            for (int j = 0; j < n; ++j)
                sum += c[i][j];
        printf("%-4s sum=%.1f c77=%.1f\n", methods[m].name, sum, c[7][7]);
        if (sum != 79840.0 || c[7][7] != 348.0)
            ok = 0;
    }

    double ref[40][40];
    n = 40;
    init_random(7);
    mul_ijk();
    for (int i = 0; i < n; ++i)
        memcpy(ref[i], c[i], sizeof ref[i]);

    for (size_t m = 1; m < sizeof methods / sizeof methods[0]; ++m) {
        clear_c();
        methods[m].mul();
        int same = 1;
        for (int i = 0; i < n; ++i)
            if (memcmp(ref[i], c[i], sizeof ref[i]) != 0) {
                same = 0;
                break;
            }
        printf("%-4s 40x40 %s\n", methods[m].name,
               same ? "ok" : "РАСХОЖДЕНИЕ");
        if (!same)
            ok = 0;
    }
    return ok ? EXIT_SUCCESS : EXIT_FAILURE;
}

static int bench(int only_n) {
    const int sizes[] = {128, 192, 256, 512, 768};
    const size_t count = only_n ? 1 : sizeof sizes / sizeof sizes[0];

    puts("lang,method,n,run,seconds,gflops,control");
    for (size_t s = 0; s < count; ++s) {
        n = only_n ? only_n : sizes[s];
        init_random(42);
        for (size_t m = 0; m < sizeof methods / sizeof methods[0]; ++m)
            for (int run = 1; run <= RUNS; ++run) {
                clear_c();
                const struct timespec start = now();
                methods[m].mul();
                const struct timespec end = now();
                const double seconds = (double)(end.tv_sec - start.tv_sec)
                                     + (end.tv_nsec - start.tv_nsec) * 1e-9;
                if (seconds <= 0.0) {
                    fputs("clock resolution too low for measurement\n", stderr);
                    return EXIT_FAILURE;
                }
                printf("c,%s,%d,%d,%.9f,%.6f,%.*g\n", methods[m].name, n, run,
                       seconds, 2.0 * n * n * n / seconds / 1e9,
                       DBL_DECIMAL_DIG, c[7][7]);
            }
    }
    return EXIT_SUCCESS;
}

int main(int argc, char **argv) {
    if (argc == 1 || (argc == 2 && strcmp(argv[1], "bench") == 0))
        return bench(0);
    if (argc == 2 && strcmp(argv[1], "check") == 0)
        return check();
    if (argc == 3 && strcmp(argv[1], "bench") == 0) {
        char *end;
        const long size = strtol(argv[2], &end, 10);
        if (end != argv[2] && *end == '\0' && size >= 8 && size <= MAXN)
            return bench((int)size);
    }

    fprintf(stderr, "usage: %s [check | bench [N (8..%d)]]\n", argv[0], MAXN);
    return EXIT_FAILURE;
}
