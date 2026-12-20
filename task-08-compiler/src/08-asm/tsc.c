#define _GNU_SOURCE
#include <stdio.h>
#include <stdint.h>
#include <inttypes.h>
#include <time.h>
#include <x86intrin.h>

#define N_EMPTY 100000000L   /* итераций пустого цикла */
#define N_DEP    20000000L   /* итераций цикла с зависимостью по памяти */
#define REPS 5

/* --- чтение счетчика --------------------------------------------------- */

static inline uint64_t tsc_asm(void)
{
    unsigned lo, hi;
    __asm__ volatile("rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}

/* lfence не дает процессору выполнить rdtsc раньше предыдущих обращений
 * к памяти; сам rdtsc сериализующим не является. */
static inline uint64_t tsc_lfence(void)
{
    unsigned lo, hi;
    __asm__ volatile("lfence\n\trdtsc" : "=a"(lo), "=d"(hi) : : "memory");
    return ((uint64_t)hi << 32) | lo;
}

/* rdtscp сериализует чтение и отдает в ecx номер логического процессора:
 * видно, не переехал ли поток на другое ядро между двумя чтениями. */
static inline uint64_t tsc_rdtscp(unsigned *cpu)
{
    unsigned lo, hi, aux;
    __asm__ volatile("rdtscp" : "=a"(lo), "=d"(hi), "=c"(aux));
    if (cpu)
        *cpu = aux;
    return ((uint64_t)hi << 32) | lo;
}

static inline uint64_t tsc_intrin(void)
{
    return __rdtsc();
}

static double now_s(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec + (double)ts.tv_nsec * 1e-9;
}

__attribute__((noinline))
static void empty_loop(long n)
{
    for (long i = 0; i < n; i++)
        __asm__ volatile("" : : "r"(i));
}

/* Цепочка p[i] = p[i-1] + 1 через volatile: каждая итерация ждет результат
 * предыдущей через память (store-to-load forwarding), компилятор не может
 * подставить сохраненное значение. */
__attribute__((noinline))
static void dep_loop(long n, volatile long *p, size_t m)
{
    long reps = n / (long)m;
    for (long r = 0; r < reps; r++)
        for (size_t i = 1; i < m; i++)
            p[i] = p[i - 1] + 1;
}

int main(void)
{
    /* 1. Частота TSC: дельта TSC делится на дельту CLOCK_MONOTONIC.
     * Окно около 100 мс на пробу, всего 5 проб. */
    printf("== частота TSC по отношению к CLOCK_MONOTONIC ==\n");
    printf("%-5s %16s %16s %12s %10s\n",
           "проба", "dTSC", "dCLOCK, нс", "TSC, МГц", "нс/тик");
    double hz_sum = 0.0;
    for (int k = 0; k < REPS; k++) {
        double c0 = now_s();
        uint64_t a0 = tsc_asm();
        double c1;
        do {
            c1 = now_s();
        } while (c1 - c0 < 0.100);
        uint64_t a1 = tsc_lfence();
        uint64_t dt = a1 - a0;
        double hz = (double)dt / (c1 - c0);
        hz_sum += hz;
        printf("%-5d %16" PRIu64 " %16.0f %12.1f %10.4f\n",
               k + 1, dt, (c1 - c0) * 1e9, hz / 1e6,
               (c1 - c0) * 1e9 / (double)dt);
    }
    double hz = hz_sum / REPS;
    printf("оценка частоты TSC: %.3f ГГц, %.4f нс на тик\n", hz / 1e9, 1e9 / hz);

    /* 2. Три способа в одной точке: сырые показания и дельты между ними. */
    printf("\n== три способа чтения в одной точке ==\n");
    printf("%-5s %20s %20s %18s %11s %11s %11s %4s\n",
           "проба", "TSC (asm rdtsc)", "__rdtsc()", "CLOCK, нс",
           "intr-asm", "lfence-asm", "rdtscp-asm", "cpu");
    for (int k = 0; k < REPS; k++) {
        unsigned ca;
        uint64_t x0 = tsc_asm();
        uint64_t x1 = tsc_intrin();
        uint64_t x2 = tsc_lfence();
        uint64_t x3 = tsc_rdtscp(&ca);
        double c = now_s();
        printf("%-5d %20" PRIu64 " %20" PRIu64 " %18.0f %11" PRIu64
               " %11" PRIu64 " %11" PRIu64 " %4u\n",
               k + 1, x0, x1, c * 1e9, x1 - x0, x2 - x1, x3 - x2, ca);
    }

    /* 4. Пустой цикл. */
    printf("\n== пустой цикл, %ld итераций, %d прогонов ==\n", N_EMPTY, REPS);
    printf("%-5s %16s %16s %12s %12s\n", "прогон", "dTSC", "dCLOCK, нс",
           "тик/итер", "нс/итер");
    uint64_t empty_min = UINT64_MAX;
    for (int k = 0; k < REPS; k++) {
        double c0 = now_s();
        uint64_t a0 = tsc_lfence();
        empty_loop(N_EMPTY);
        uint64_t a1 = tsc_lfence();
        double c1 = now_s();
        if (a1 - a0 < empty_min)
            empty_min = a1 - a0;
        printf("%-5d %16" PRIu64 " %16.0f %12.4f %12.4f\n",
               k + 1, a1 - a0, (c1 - c0) * 1e9,
               (double)(a1 - a0) / (double)N_EMPTY,
               (c1 - c0) * 1e9 / (double)N_EMPTY);
    }

    /* 5. Цикл с зависимостью по памяти, цепочка сохранена через volatile. */
    static volatile long p[4096];
    p[0] = 0;
    printf("\n== цикл p[i] = p[i-1] + 1 (volatile), %ld итераций, %d прогонов ==\n",
           N_DEP, REPS);
    printf("%-5s %16s %16s %12s %12s\n", "прогон", "dTSC", "dCLOCK, нс",
           "тик/итер", "нс/итер");
    for (int k = 0; k < REPS; k++) {
        double c0 = now_s();
        uint64_t a0 = tsc_lfence();
        dep_loop(N_DEP, p, 4096);
        uint64_t a1 = tsc_lfence();
        double c1 = now_s();
        printf("%-5d %16" PRIu64 " %16.0f %12.4f %12.4f\n",
               k + 1, a1 - a0, (c1 - c0) * 1e9,
               (double)(a1 - a0) / (double)N_DEP,
               (c1 - c0) * 1e9 / (double)N_DEP);
    }

    printf("\nперевод: 1 тик TSC = %.4f нс при %.3f ГГц\n", 1e9 / hz, hz / 1e9);
    printf("пустой цикл: минимум %" PRIu64 " тик, %.4f тик/итер, %.4f нс/итер по TSC\n",
           empty_min, (double)empty_min / (double)N_EMPTY,
           (double)empty_min / hz * 1e9 / (double)N_EMPTY);
    return 0;
}
