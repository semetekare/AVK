// Пропускная способность памяти: потоковое чтение и запись.
// Сборка: gcc -O3 -march=native -std=c17 src/bw.c -o bw
// Основные режимы читают и пишут 64-битные слова. Режимы *-byte
// повторяют байтовые циклы из условия и служат контролем.
#define _POSIX_C_SOURCE 199309L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

// Сумма слов с четырьмя независимыми накопителями.
__attribute__((noinline))
static uint64_t sum_words(const uint64_t *a, size_t n) {
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    size_t i = 0;
    for (; i + 3 < n; i += 4) {
        s0 += a[i];
        s1 += a[i + 1];
        s2 += a[i + 2];
        s3 += a[i + 3];
    }
    for (; i < n; i++) s0 += a[i];
    uint64_t s = s0 + s1 + s2 + s3;
    __asm__ volatile("" : "+r"(s));
    return s;
}

// Байтовая сумма из условия: тот же контекст, но без ручной упаковки в слова.
__attribute__((noinline))
static uint64_t sum_bytes(const uint8_t *a, size_t n) {
    uint64_t s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    size_t i = 0;
    for (; i + 3 < n; i += 4) {
        s0 += a[i];
        s1 += a[i + 1];
        s2 += a[i + 2];
        s3 += a[i + 3];
    }
    for (; i < n; i++) s0 += a[i];
    uint64_t s = s0 + s1 + s2 + s3;
    __asm__ volatile("" : "+r"(s));
    return s;
}

// Запись слов. Значение зависит от pass, чтобы проходы нельзя было
// выбросить как повторную запись одного и того же.
__attribute__((noinline))
static void fill_words(uint64_t *a, size_t n, uint64_t pass) {
    uint64_t v = pass * 0x9e3779b97f4a7c15ull;
    for (size_t i = 0; i < n; i++) a[i] = v + i;
}

// Байтовая запись из условия. pass меняет начальное значение.
__attribute__((noinline))
static void fill_bytes(uint8_t *a, size_t n, size_t pass) {
    uint8_t v = (uint8_t)(pass * 131 + 17);
    for (size_t i = 0; i < n; i++) a[i] = (uint8_t)(v + i);
}

int main(int argc, char **argv) {
    if (argc < 3) {
        fprintf(stderr,
                "usage: %s bytes read|write|read-byte|write-byte [reps] [passes]\n",
                argv[0]);
        return 2;
    }
    size_t bytes = strtoull(argv[1], NULL, 0);
    const char *op = argv[2];
    int write = op[0] == 'w';
    int bybyte = strstr(op, "-byte") != NULL;
    int reps = argc > 3 ? atoi(argv[3]) : 5;
    long forced = argc > 4 ? atol(argv[4]) : 0;
    if (bytes == 0 || reps < 1 || (bytes % sizeof(uint64_t) && !bybyte)) {
        fprintf(stderr, "bad arguments\n");
        return 2;
    }

    uint8_t *a = malloc(bytes);
    if (!a) {
        fprintf(stderr, "malloc failed\n");
        return 1;
    }
    // Первичное заполнение: страницы размечены, данные готовы.
    for (size_t i = 0; i < bytes; i++) a[i] = (uint8_t)(i * 37 + 11);

    volatile uint64_t sink = 0;

    // Калибровка одного прохода и выбор числа проходов на замер.
    double t0 = now();
    if (write && bybyte) fill_bytes(a, bytes, 1);
    else if (write) fill_words((uint64_t *)a, bytes / 8, 1);
    else if (bybyte) sink ^= sum_bytes(a, bytes);
    else sink ^= sum_words((const uint64_t *)a, bytes / 8);
    double one_pass = now() - t0;
    long passes = forced > 0 ? forced
                             : (long)(0.1 / (one_pass > 1e-9 ? one_pass : 1e-9));
    if (passes < 1) passes = 1;
    if (passes > 4000000L) passes = 4000000L;

    double best = 1e30;
    for (int r = 0; r < reps; r++) {
        t0 = now();
        if (write && bybyte) {
            for (long k = 0; k < passes; k++)
                fill_bytes(a, bytes, (size_t)(k + r));
        } else if (write) {
            for (long k = 0; k < passes; k++)
                fill_words((uint64_t *)a, bytes / 8, (uint64_t)(k + r));
        } else if (bybyte) {
            for (long k = 0; k < passes; k++)
                sink ^= sum_bytes(a, bytes);
        } else {
            for (long k = 0; k < passes; k++)
                sink ^= sum_words((const uint64_t *)a, bytes / 8);
        }
        double t = now() - t0;
        if (t < best) best = t;
    }
    // Контрольная сумма после замера: для чтения это сумма исходных
    // байтов, для записи — сумма байтов, которые в итоге лежат в массиве.
    uint64_t check = sum_bytes(a, bytes);
    double gbps = (double)bytes * (double)passes / best / 1e9;
    printf("%zu,%s,%ld,%d,%.2f,%llu,%llu\n", bytes, op, passes, reps, gbps,
           (unsigned long long)check, (unsigned long long)sink);

    free(a);
    return 0;
}
