/* Общий стенд задания 7: таймер, генерация данных, вывод CSV.
 *
 * Один бинарник, режимы через argv[1]: a, b, c, d, e, f, check.
 * Каждая часть получает argc/argv, где argv[0] - имя режима, опции идут
 * начиная с argv[1]: --p 50 --order sorted. Разбор опций общий.
 */
#ifndef BENCH_H
#define BENCH_H

#ifndef _POSIX_C_SOURCE
#define _POSIX_C_SOURCE 200809L
#endif

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define BENCH_REPS 7
#define BENCH_WARMUP 2

/* Куда части складывают результат, чтобы компилятор не выбросил цикл. */
extern volatile int64_t bench_sink;

double bench_now_ns(void);

typedef struct {
    uint64_t s;
} bench_rng;

void bench_rng_seed(bench_rng *r, uint64_t seed);
uint64_t bench_rng_u64(bench_rng *r);
uint32_t bench_rng_u32(bench_rng *r);
/* Целое из [lo, hi], включительно. */
int bench_rng_range(bench_rng *r, int lo, int hi);

/* Заполняют n элементов значениями из [lo, hi]. */
void bench_fill_random(int32_t *a, size_t n, int lo, int hi, uint64_t seed);
void bench_fill_sorted(int32_t *a, size_t n, int lo, int hi, uint64_t seed);

typedef void (*bench_kernel)(void *ctx);

/* Медиана reps прогонов ядра после BENCH_WARMUP прогревочных, наносекунды.
 * Ядро само обходит свои данные; делить на число операций - забота части. */
double bench_median_ns(bench_kernel fn, void *ctx, int reps);

/* Строка CSV в stdout. Заголовки пишет scripts/run.sh, не бинарник. */
void bench_csv(const char *fmt, ...);

/* Разбор опций: --name value и --name=value. */
int bench_opt_int(int argc, char **argv, const char *name, int def);
const char *bench_opt_str(int argc, char **argv, const char *name, const char *def);
int bench_has_flag(int argc, char **argv, const char *name);

/* Устойчивый хеш для контрольных сумм: одинаков на всех машинах. */
uint64_t bench_mix(uint64_t h, uint64_t v);

/* Точки входа частей. Слабые: несобранная часть не мешает линковке. */
int part_a_run(int argc, char **argv) __attribute__((weak));
int part_b_run(int argc, char **argv) __attribute__((weak));
int part_c_run(int argc, char **argv) __attribute__((weak));
int part_d_run(int argc, char **argv) __attribute__((weak));
int part_e_run(int argc, char **argv) __attribute__((weak));
int part_f_run(int argc, char **argv) __attribute__((weak));
int bench_check_run(int argc, char **argv) __attribute__((weak));

#endif
