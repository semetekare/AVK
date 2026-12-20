#include "bench.h"

/* Размер рабочего набора: 1e6 вызовов на прогон, как в частях A/B. */
#define E_N (1u << 20)

#define E_BODY(K)                                                          \
    int64_t y = x + (int64_t)(K)*0x9e3779b9LL;                             \
    y = (y ^ (y >> 13)) * 0x100000001b3LL;                                 \
    y ^= (y >> 7) + (int64_t)(K);                                          \
    return y;

__attribute__((noinline)) int64_t f0(int64_t x) { E_BODY(0) }
__attribute__((noinline)) int64_t f1(int64_t x) { E_BODY(1) }
__attribute__((noinline)) int64_t f2(int64_t x) { E_BODY(2) }
__attribute__((noinline)) int64_t f3(int64_t x) { E_BODY(3) }
__attribute__((noinline)) int64_t f4(int64_t x) { E_BODY(4) }
__attribute__((noinline)) int64_t f5(int64_t x) { E_BODY(5) }
__attribute__((noinline)) int64_t f6(int64_t x) { E_BODY(6) }
__attribute__((noinline)) int64_t f7(int64_t x) { E_BODY(7) }

__attribute__((cold, noinline)) int64_t e_rare_handler(int op, int64_t x)
{
    return x ^ (int64_t)op;
}

/* Барьер после вызова: без него GCC делает хвостовой переход (jmp f0),
 * и тогда сравнивались бы не вызовы, а разные вещи. Барьер бесплатный. */
#define E_KEEP_CALL(r) __asm__ volatile("" : "+r"(r))

__attribute__((noinline)) int64_t dispatch_switch(int op, int64_t x)
{
    int64_t r;

    switch (op) {
    case 0: r = f0(x); break;
    case 1: r = f1(x); break;
    case 2: r = f2(x); break;
    case 3: r = f3(x); break;
    case 4: r = f4(x); break;
    case 5: r = f5(x); break;
    case 6: r = f6(x); break;
    case 7: r = f7(x); break;
    default: return e_rare_handler(op, x);
    }
    E_KEEP_CALL(r);
    return r;
}

typedef int64_t (*e_fn)(int64_t);

static const e_fn e_table[8] = {f0, f1, f2, f3, f4, f5, f6, f7};

/* Косвенный вызов через таблицу указателей: call *%rax. */
__attribute__((noinline)) int64_t dispatch_table(int op, int64_t x)
{
    int64_t r;

    if (op < 0 || op > 7)
        return e_rare_handler(op, x);
    /* Указатель грузим в регистр отдельно: тогда в ассемблере видно
     * `call *%rax`, а не вызов с памятью как операндом. */
    e_fn fn = e_table[op];
    E_KEEP_CALL(fn);
    r = fn(x);
    E_KEEP_CALL(r);
    return r;
}

/* Прямой вызов: базовый уровень для сравнения с косвенными. */
__attribute__((noinline)) int64_t dispatch_direct(int op, int64_t x)
{
    (void)op;
    return f3(x);
}

enum { SEQ_CONST = 0, SEQ_CYCLE = 1, SEQ_RANDOM = 2 };

/* const - всегда 3 (совпадает с direct), cycle - 0..7 по кругу,
 * random - равномерно 0..7 с фиксированным seed. */
static void e_fill_ops(int32_t *ops, size_t n, int seq, uint64_t seed)
{
    bench_rng r;
    bench_rng_seed(&r, seed);
    switch (seq) {
    case SEQ_CYCLE:
        for (size_t i = 0; i < n; i++)
            ops[i] = (int32_t)(i & 7u);
        break;
    case SEQ_RANDOM:
        for (size_t i = 0; i < n; i++)
            ops[i] = (int32_t)bench_rng_range(&r, 0, 7);
        break;
    case SEQ_CONST:
    default:
        for (size_t i = 0; i < n; i++)
            ops[i] = 3;
        break;
    }
}

enum { DISP_SWITCH = 0, DISP_TABLE = 1, DISP_DIRECT = 2 };

typedef struct {
    const int32_t *ops;
    size_t n;
    int disp;
    int64_t sum;
} e_ctx;

static int64_t e_call(int disp, int op, int64_t x)
{
    switch (disp) {
    case DISP_TABLE: return dispatch_table(op, x);
    case DISP_DIRECT: return dispatch_direct(op, x);
    case DISP_SWITCH:
    default: return dispatch_switch(op, x);
    }
}

/* Аргумент тоже зависит от индекса: иначе все вызовы одинаковы и меряется
 * не диспетчеризация, а один и тот же поток зависимостей. */
static void e_kernel(void *p)
{
    e_ctx *c = (e_ctx *)p;
    int64_t acc = 0;
    int64_t x = 1;

    for (size_t i = 0; i < c->n; i++) {
        acc += e_call(c->disp, c->ops[i], x);
        x += (int64_t)(i & 7u);
    }
    c->sum = acc;
    bench_sink += acc;
}

__attribute__((noinline)) int64_t e_hot_plain(int64_t x)
{
    int64_t y = x + 0x1234567;

    y = (y ^ (y >> 13)) * 0x100000001b3LL;
    y ^= (y >> 7);
    return y;
}

#define E_ALIGN_N (1u << 22)

typedef struct {
    int64_t x;
    int64_t sum;
} e_align_ctx;

/* Цикл вызовов: накладные расходы на вызов одинаковы в обеих сборках,
 * поэтому разница в ns_per_call - это разница в размещении тела. */
static void e_align_kernel(void *p)
{
    e_align_ctx *c = (e_align_ctx *)p;
    int64_t acc = 0;

    for (size_t i = 0; i < E_ALIGN_N; i++)
        acc += e_hot_plain(c->x + (int64_t)i);

    c->sum = acc;
    bench_sink += acc;
}

static int e_parse_disp(const char *s)
{
    if (strcmp(s, "table") == 0)
        return DISP_TABLE;
    if (strcmp(s, "direct") == 0)
        return DISP_DIRECT;
    return DISP_SWITCH;
}

static int e_parse_seq(const char *s)
{
    if (strcmp(s, "cycle") == 0)
        return SEQ_CYCLE;
    if (strcmp(s, "random") == 0)
        return SEQ_RANDOM;
    return SEQ_CONST;
}

static const char *e_disp_name(int d)
{
    switch (d) {
    case DISP_TABLE: return "table";
    case DISP_DIRECT: return "direct";
    default: return "switch";
    }
}

static const char *e_seq_name(int s)
{
    switch (s) {
    case SEQ_CYCLE: return "cycle";
    case SEQ_RANDOM: return "random";
    default: return "const";
    }
}

static int e_mode_dispatch(int argc, char **argv)
{
    int disp = e_parse_disp(bench_opt_str(argc, argv, "--dispatch", "switch"));
    int seq = e_parse_seq(bench_opt_str(argc, argv, "--sequence", "random"));

    int32_t *ops = malloc(E_N * sizeof *ops);
    if (!ops) {
        fprintf(stderr, "e: out of memory\n");
        return 1;
    }
    e_fill_ops(ops, E_N, seq, 0xE0E0ULL);

    e_ctx c = {ops, E_N, disp, 0};
    if (bench_has_flag(argc, argv, "--stat")) {
        int passes = bench_opt_int(argc, argv, "--passes", 200);
        if (passes < 1) { free(ops); return 2; }
        double start = bench_now_ns();
        for (int i = 0; i < passes; i++) e_kernel(&c);
        bench_csv("%d,%.6f,%016llx", passes, (bench_now_ns() - start) / 1e9,
                  (unsigned long long)bench_mix(0, c.sum));
    } else {
        double ns = bench_median_ns(e_kernel, &c, BENCH_REPS);
        bench_csv("%s,%s,%.6f,%016llx", e_disp_name(disp), e_seq_name(seq),
                  ns / (double)E_N, (unsigned long long)bench_mix(0, (uint64_t)c.sum));
    }
    free(ops);
    return 0;
}

static int e_mode_align(int argc, char **argv)
{
    const char *build = bench_opt_str(argc, argv, "--build", "align1");

    e_align_ctx c;
    c.x = 0x12345678;
    c.sum = 0;

    double ns = bench_median_ns(e_align_kernel, &c, BENCH_REPS);

    /* Контрольная сумма обязана совпасть у align1 и align64: измеряется
     * та же функция на тех же данных, меняется только адрес. */
    bench_csv("%s,%.6f,%016llx", build, ns / (double)E_ALIGN_N,
              (unsigned long long)bench_mix(0, (uint64_t)c.sum));
    return 0;
}

static int e_mode_check(void)
{
    int32_t x = 0x5bd1e995;
    int fail = 0;

    /* switch и table обязаны совпасть на всех op 0..7. */
    for (int op = 0; op < 8; op++) {
        int64_t xs = dispatch_switch(op, x);
        int64_t xt = dispatch_table(op, x);
        int64_t xd = dispatch_direct(op, x);
        int64_t xf = (int64_t[]){f0(x), f1(x), f2(x), f3(x),
                                 f4(x), f5(x), f6(x), f7(x)}[op];

        if (xs != xt) {
            fprintf(stderr, "e: switch/table mismatch at op=%d\n", op);
            fail = 1;
        }
        if (xf != xs) {
            fprintf(stderr, "e: f%d/switch mismatch\n", op);
            fail = 1;
        }
        if (xd != f3(x)) {
            fprintf(stderr, "e: direct != f3\n");
            fail = 1;
        }
        printf("check e f%d %016llx\n", op,
               (unsigned long long)bench_mix(0, (uint64_t)xs));
    }

    printf("check e switch %016llx\n",
           (unsigned long long)bench_mix(0, (uint64_t)dispatch_switch(3, x)));
    printf("check e table %016llx\n",
           (unsigned long long)bench_mix(0, (uint64_t)dispatch_table(3, x)));
    printf("check e direct %016llx\n",
           (unsigned long long)bench_mix(0, (uint64_t)dispatch_direct(3, x)));
    printf("check e rare %016llx\n",
           (unsigned long long)bench_mix(0, (uint64_t)e_rare_handler(9, x)));

    /* Каждая последовательность при direct и switch(const) дает f3. */
    for (int seq = 0; seq < 3; seq++) {
        int32_t *ops = malloc(1024 * sizeof *ops);
        if (!ops) {
            fprintf(stderr, "e: out of memory\n");
            return 1;
        }
        e_fill_ops(ops, 1024, seq, 0xE0E0ULL);
        uint64_t hs = 0, ht = 0, hd = 0;
        for (size_t i = 0; i < 1024; i++) {
            hs = bench_mix(hs, (uint64_t)dispatch_switch(ops[i], x));
            ht = bench_mix(ht, (uint64_t)dispatch_table(ops[i], x));
            hd = bench_mix(hd, (uint64_t)dispatch_direct(ops[i], x));
        }
        if (hs != ht) {
            fprintf(stderr, "e: sequence %s switch/table mismatch\n",
                    e_seq_name(seq));
            fail = 1;
        }
        if (seq == SEQ_CONST && hs != hd) {
            fprintf(stderr, "e: const sequence switch/direct mismatch\n");
            fail = 1;
        }
        printf("check e seq_%s %016llx\n", e_seq_name(seq),
               (unsigned long long)hs);
        free(ops);
    }

    return fail;
}

int part_e_run(int argc, char **argv)
{
    if (bench_has_flag(argc, argv, "--check"))
        return e_mode_check();
    if (bench_has_flag(argc, argv, "--align"))
        return e_mode_align(argc, argv);
    return e_mode_dispatch(argc, argv);
}
