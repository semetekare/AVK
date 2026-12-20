/* Часть 5: CPU-bound цикл для замера цены инструментов.
 * Сумма массива int, размер и число проходов из argv.
 *   ./toolcost [N] [REPS]      по умолчанию N=100000000, REPS=1
 * Печать: n=<N> reps=<R> sum=<S> time=<секунды с 6 знаками>
 * time - суммарное время REPS проходов, clock_gettime(CLOCK_MONOTONIC).
 * Сумма кладется в volatile int64_t, чтобы компилятор не выбросил цикл. */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

int main(int argc, char **argv) {
    long n = (argc > 1) ? strtol(argv[1], NULL, 10) : 100000000L;
    long reps = (argc > 2) ? strtol(argv[2], NULL, 10) : 1L;
    if (n <= 0 || reps <= 0) {
        fprintf(stderr, "usage: %s [N] [REPS]\n", argv[0]);
        return 2;
    }

    int *a = malloc((size_t)n * sizeof *a);
    if (!a) {
        fprintf(stderr, "malloc failed\n");
        return 1;
    }
    for (long i = 0; i < n; i++) a[i] = (int)(i % 1000);

    volatile int64_t sink = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (long r = 0; r < reps; r++) {
        int64_t s = 0;
        for (long i = 0; i < n; i++) s += a[i];
        sink = s;
    }
    clock_gettime(CLOCK_MONOTONIC, &t1);

    double dt = (double)(t1.tv_sec - t0.tv_sec) +
                (double)(t1.tv_nsec - t0.tv_nsec) / 1e9;
    printf("n=%ld reps=%ld sum=%lld time=%.6f\n", n, reps,
           (long long)sink, dt);
    free(a);
    return 0;
}
