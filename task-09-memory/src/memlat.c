// Латентность памяти: случайный pointer chasing по одному циклу.
// Сборка: gcc -O2 -std=c17 src/memlat.c -o memlat
#define _GNU_SOURCE
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <time.h>

#ifdef __linux__
#include <linux/perf_event.h>
#include <sys/ioctl.h>
#include <sys/syscall.h>
#include <unistd.h>
#endif

static uint64_t rng_state = 88172645463325252ull;

static uint64_t rng(void) {
    rng_state ^= rng_state << 13;
    rng_state ^= rng_state >> 7;
    rng_state ^= rng_state << 17;
    return rng_state;
}

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

// Счетчик тактов ядра через perf_event_open. При недоступности вернет -1,
// и тогда cycles в выводе будут нулями.
static int cycles_open(void) {
#ifdef __linux__
    struct perf_event_attr pe;
    memset(&pe, 0, sizeof pe);
    pe.size = sizeof pe;
    pe.type = PERF_TYPE_HARDWARE;
    pe.config = PERF_COUNT_HW_CPU_CYCLES;
    pe.disabled = 1;
    pe.exclude_kernel = 1;
    pe.exclude_hv = 1;
    return (int)syscall(SYS_perf_event_open, &pe, 0, -1, -1, 0);
#else
    return -1;
#endif
}

// Один проход по цепочке p. Возвращает время в нс на шаг и число тактов.
__attribute__((noinline))
static double chase(const size_t *p, size_t start, long steps, int fd,
                    uint64_t *cycles_out) {
    size_t i = start;
    uint64_t cycles = 0;
#ifdef __linux__
    if (fd >= 0) {
        ioctl(fd, PERF_EVENT_IOC_RESET, 0);
        ioctl(fd, PERF_EVENT_IOC_ENABLE, 0);
    }
#endif
    double t0 = now();
    for (long k = 0; k < steps; k++) i = p[i];
    double t = now() - t0;
#ifdef __linux__
    if (fd >= 0) {
        ioctl(fd, PERF_EVENT_IOC_DISABLE, 0);
        uint64_t c = 0;
        if (read(fd, &c, sizeof c) == (ssize_t)sizeof c) cycles = c;
    }
#endif
    // Не дать компилятору выкинуть цепочку: результат нужен снаружи.
    __asm__ volatile("" : "+r"(i));
    *cycles_out = cycles;
    (void)i;
    return t * 1e9 / (double)steps;
}

// Случайная циклическая перестановка индексов (алгоритм Саттоло) и прогрев.
__attribute__((noinline))
static size_t *build_cycle(size_t bytes) {
    size_t n = bytes / sizeof(size_t);
    size_t *p = malloc(n * sizeof *p);
    if (!p) return NULL;
    for (size_t i = 0; i < n; i++) p[i] = i;
    for (size_t i = n - 1; i > 0; i--) {
        size_t j = (size_t)(rng() % i);
        size_t t = p[i];
        p[i] = p[j];
        p[j] = t;
    }
    // Один раз пройти всю цепочку: страницы уже размечены записью,
    // а здесь прогреваются кэши и TLB.
    volatile size_t sink = 0;
    size_t i = 0;
    for (size_t k = 0; k < n; k++) i = p[i];
    sink ^= i;
    (void)sink;
    return p;
}

static int cmp_double(const void *a, const void *b) {
    double x = *(const double *)a, y = *(const double *)b;
    return (x > y) - (x < y);
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "usage: %s bytes [reps] [seed]\n", argv[0]);
        return 2;
    }
    size_t bytes = strtoull(argv[1], NULL, 0);
    int reps = argc > 2 ? atoi(argv[2]) : 5;
    uint64_t seed = argc > 3 ? strtoull(argv[3], NULL, 0)
                             : 88172645463325252ull;
    if (bytes < sizeof(size_t) || bytes % sizeof(size_t) != 0 || reps < 1) {
        fprintf(stderr, "bad arguments\n");
        return 2;
    }
    rng_state = seed ? seed : 88172645463325252ull;

    size_t *p = build_cycle(bytes);
    if (!p) {
        fprintf(stderr, "malloc failed\n");
        return 1;
    }

    int fd = cycles_open();

    // Калибровка: шагов хватает примерно на 0,25 с, но не меньше миллиона.
    uint64_t c_cal = 0;
    double cal = chase(p, 0, 1000000, fd, &c_cal);
    long steps = (long)(2.5e8 / cal);
    if (steps < 1000000) steps = 1000000;
    if (steps > 2000000000L) steps = 2000000000L;

    double *times = malloc((size_t)reps * sizeof *times);
    uint64_t *cyc = malloc((size_t)reps * sizeof *cyc);
    if (!times || !cyc) {
        fprintf(stderr, "malloc failed\n");
        return 1;
    }
    double best = 1e30;
    uint64_t best_cyc = 0;
    size_t start = 0;
    for (int r = 0; r < reps; r++) {
        uint64_t c = 0;
        double ns = chase(p, start, steps, fd, &c);
        times[r] = ns;
        cyc[r] = c;
        if (ns < best) {
            best = ns;
            best_cyc = c;
        }
        // Следующий прогон начинается с другого места цикла.
        start = (size_t)((start + (size_t)steps % (bytes / sizeof(size_t))) %
                         (bytes / sizeof(size_t)));
    }
    double sum = 0;
    for (int r = 0; r < reps; r++) sum += times[r];
    double mean = sum / reps;
    double var = 0;
    for (int r = 0; r < reps; r++) {
        double d = times[r] - mean;
        var += d * d;
    }
    double cv = mean > 0 ? 100.0 * sqrt(var / reps) / mean : 0;
    qsort(times, (size_t)reps, sizeof *times, cmp_double);
    double med = times[reps / 2];

    printf("%zu,%ld,%.4f,%.4f,%llu,%.1f\n", bytes, steps, best, med,
           (unsigned long long)best_cyc, cv);

    if (fd >= 0) close(fd);
    free(times);
    free(cyc);
    free(p);
    return 0;
}
