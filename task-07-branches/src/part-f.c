#include "bench.h"

#define F_N (1u << 20)    /* элементов в массивах A/B/E */
#define F_KEYS (1u << 18) /* запросов к массиву D */
#define F_TREE (1u << 16) /* размер массива D */
#define F_P 50            /* порог P для A */

typedef struct {
    int32_t *a;     /* случайные 0..99 */
    int32_t *asort; /* они же отсортированные */
    int32_t *b;     /* случайные для absdiff */
    int32_t *keys;  /* случайные запросы */
    int32_t *ksort; /* те же запросы, отсортированные */
    int32_t *ops;   /* случайные op 0..7 */
} f_data;

static f_data f_d;
static int f_data_ready;

static int f_cmp_i32(const void *pa, const void *pb)
{
    int32_t a = *(const int32_t *)pa;
    int32_t b = *(const int32_t *)pb;
    return (a > b) - (a < b);
}

static void f_data_init(void)
{
    if (f_data_ready)
        return;

    f_d.a = malloc(F_N * sizeof *f_d.a);
    f_d.asort = malloc(F_N * sizeof *f_d.asort);
    f_d.b = malloc(F_N * sizeof *f_d.b);
    f_d.keys = malloc(F_KEYS * sizeof *f_d.keys);
    f_d.ksort = malloc(F_KEYS * sizeof *f_d.ksort);
    f_d.ops = malloc(F_N * sizeof *f_d.ops);

    if (!f_d.a || !f_d.asort || !f_d.b || !f_d.keys || !f_d.ksort ||
        !f_d.ops) {
        fprintf(stderr, "f: out of memory\n");
        exit(1);
    }

    /* A: те же данные в двух порядках - ровно то, на чем ломается профиль. */
    bench_fill_random(f_d.a, F_N, 0, 99, 0xF00DULL);
    memcpy(f_d.asort, f_d.a, F_N * sizeof *f_d.a);
    qsort(f_d.asort, F_N, sizeof *f_d.asort, f_cmp_i32);

    bench_fill_random(f_d.b, F_N, 0, 99, 0xBEEFULL);

    /* D: запросы по маленькому массиву 0..99 - lower_bound в 2^16. */
    bench_fill_random(f_d.keys, F_KEYS, 0, 99, 0x4B45ULL);
    memcpy(f_d.ksort, f_d.keys, F_KEYS * sizeof *f_d.keys);
    qsort(f_d.ksort, F_KEYS, sizeof *f_d.ksort, f_cmp_i32);

    /* E: случайные op 0..7. */
    bench_fill_random(f_d.ops, F_N, 0, 7, 0x0F5EULL);

    f_data_ready = 1;
}
/* Контекст прогона: какие данные брать и с каким порогом. */
typedef struct {
    const f_data *d;
    int sorted; /* 1 - отсортированные данные (непредставительный режим) */
    int p;      /* порог для A */
    int64_t sum;
} f_ctx;

/* A: сумма с настоящей веткой. Атрибут нужен, чтобы GCC не сделал
 * if-conversion и ветка осталась видимой для профиля. */
__attribute__((noinline, optimize("no-if-conversion", "no-if-conversion2")))
static int64_t f_sum_if(const int32_t *a, size_t n, int p)
{
    int64_t acc = 0;

    for (size_t i = 0; i < n; i++)
        if (a[i] < p)
            acc += a[i];
    return acc;
}

static void f_k_sum(void *vp)
{
    f_ctx *c = (f_ctx *)vp;
    const int32_t *a = c->sorted ? c->d->asort : c->d->a;

    c->sum = f_sum_if(a, F_N, c->p);
    bench_sink += c->sum;
}

/* B: |a-b| без ветки - фиксированная стоимость, профилю тут нечего менять. */
__attribute__((noinline)) static int64_t f_absdiff(const int32_t *a,
                                                   const int32_t *b, size_t n)
{
    int64_t acc = 0;

    for (size_t i = 0; i < n; i++) {
        int32_t d = a[i] - b[i];
        int32_t m = d >> 31;
        acc += (int64_t)((d ^ m) - m);
    }
    return acc;
}

static void f_k_absdiff(void *vp)
{
    f_ctx *c = (f_ctx *)vp;

    c->sum = f_absdiff(c->d->a, c->d->b, F_N);
    bench_sink += c->sum;
}

/* D: branchless lower_bound: кандидат выбирается cmov, перехода по данным
 * нет; разница между режимами только в прогреве кэша. */
__attribute__((noinline)) static int32_t f_lower_bound(const int32_t *a,
                                                       size_t n, int32_t key)
{
    size_t base = 0;
    size_t len = n;

    while (len > 1) {
        size_t half = len / 2;
        base = (a[base + half - 1] < key) ? base + half : base;
        len -= half;
    }
    return a[base];
}

/* Массив для D: сортированные значения 0..99, растянутые на 2^16. */
static int32_t f_tree[F_TREE];

static void f_tree_init(void)
{
    for (size_t i = 0; i < F_TREE; i++)
        f_tree[i] = (int32_t)(i * 100u / F_TREE);
}

static void f_k_search(void *vp)
{
    f_ctx *c = (f_ctx *)vp;
    const int32_t *k = c->sorted ? c->d->ksort : c->d->keys;
    int64_t acc = 0;

    for (size_t i = 0; i < F_KEYS; i++)
        acc += f_lower_bound(f_tree, F_TREE, k[i]);

    c->sum = acc;
    bench_sink += acc;
}

/* E: восемь обработчиков и switch по op. */
#define F_EBODY(K)                                                         \
    int64_t y = x + (int64_t)(K)*0x9e3779b9LL;                             \
    y = (y ^ (y >> 13)) * 0x100000001b3LL;                                 \
    y ^= (y >> 7) + (int64_t)(K);                                          \
    return y;

__attribute__((noinline)) static int64_t ff0(int64_t x) { F_EBODY(0) }
__attribute__((noinline)) static int64_t ff1(int64_t x) { F_EBODY(1) }
__attribute__((noinline)) static int64_t ff2(int64_t x) { F_EBODY(2) }
__attribute__((noinline)) static int64_t ff3(int64_t x) { F_EBODY(3) }
__attribute__((noinline)) static int64_t ff4(int64_t x) { F_EBODY(4) }
__attribute__((noinline)) static int64_t ff5(int64_t x) { F_EBODY(5) }
__attribute__((noinline)) static int64_t ff6(int64_t x) { F_EBODY(6) }
__attribute__((noinline)) static int64_t ff7(int64_t x) { F_EBODY(7) }

__attribute__((cold, noinline)) static int64_t f_rare(int op, int64_t x)
{
    return x ^ (int64_t)op;
}

/* Барьер: не даем GCC превратить вызов в хвостовой переход. */
#define F_KEEP_CALL(r) __asm__ volatile("" : "+r"(r))

__attribute__((noinline)) static int64_t f_dispatch(int op, int64_t x)
{
    int64_t r;

    switch (op) {
    case 0: r = ff0(x); break;
    case 1: r = ff1(x); break;
    case 2: r = ff2(x); break;
    case 3: r = ff3(x); break;
    case 4: r = ff4(x); break;
    case 5: r = ff5(x); break;
    case 6: r = ff6(x); break;
    case 7: r = ff7(x); break;
    default: return f_rare(op, x);
    }
    F_KEEP_CALL(r);
    return r;
}

__attribute__((noinline)) static int64_t f_switch_sum(const int32_t *ops,
                                                      size_t n, int sorted)
{
    int64_t acc = 0;
    int64_t x = 1;

    for (size_t i = 0; i < n; i++) {
        /* В непредставительном режиме op всегда 0: переход предсказуем. */
        int op = sorted ? 0 : (int)ops[i];
        acc += f_dispatch(op, x);
        x += (int64_t)(i & 7u);
    }
    return acc;
}

static void f_k_switch(void *vp)
{
    f_ctx *c = (f_ctx *)vp;

    c->sum = f_switch_sum(c->d->ops, F_N, c->sorted);
    bench_sink += c->sum;
}

typedef struct {
    const char *name;
    void (*kernel)(void *);
    size_t ops; /* сколько операций в одном прогоне ядра */
} f_config;

static const f_config f_configs[] = {
    {"a-random-p50", f_k_sum, F_N},
    {"a-sorted-p50", f_k_sum, F_N},
    {"b-absdiff-random", f_k_absdiff, F_N},
    {"d-branchless-65536", f_k_search, F_KEYS},
    {"e-switch-random", f_k_switch, F_N},
};

#define F_NCONFIG (sizeof f_configs / sizeof f_configs[0])

static void f_setup(const char *name, f_ctx *c)
{
    *c = (f_ctx){&f_d, !strcmp(name, "a-sorted-p50"), F_P, 0};
}

static const f_config *f_find(const char *name)
{
    for (size_t i = 0; i < F_NCONFIG; i++)
        if (strcmp(f_configs[i].name, name) == 0)
            return &f_configs[i];
    return NULL;
}

/* Смесь: все ядра по кругу. Представительная - случайные данные и P=50,
 * непредставительная - sorted и P=0, чтобы профиль увидел "ветка никогда
 * не срабатывает" и "переход всегда один и тот же". */
static void f_workload(int sorted, double seconds)
{
    static const char *const mix[] = {
        "a-random-p50", "b-absdiff-random",
        "d-branchless-65536", "e-switch-random",
    };
    f_ctx c;
    uint64_t h = 0;
    long iters = 0;
    double t0 = bench_now_ns();
    double deadline = t0 + seconds * 1e9;

    do {
        for (size_t i = 0; i < sizeof mix / sizeof mix[0]; i++) {
            const f_config *cfg = f_find(mix[i]);

            f_setup(cfg->name, &c);
            if (sorted) {
                c.sorted = 1;
                c.p = 0;
            }
            cfg->kernel(&c);
            h = bench_mix(h, (uint64_t)c.sum);
        }
        iters++;
    } while (bench_now_ns() < deadline);

    bench_sink += (int64_t)h;
    fprintf(stderr,
            "f: workload %s: %ld iters, %.3f s, checksum %016llx\n",
            sorted ? "sorted" : "representative", iters,
            (bench_now_ns() - t0) / 1e9, (unsigned long long)h);
}

typedef struct {
    const f_config *cfg;
    f_ctx *ctx;
    int passes;
} f_rep;

static void f_rep_kernel(void *vp)
{
    f_rep *r = (f_rep *)vp;

    for (int i = 0; i < r->passes; i++)
        r->cfg->kernel(r->ctx);
}

static int f_mode_config(int argc, char **argv)
{
    const char *name = bench_opt_str(argc, argv, "--config", "a-random-p50");
    const char *build = bench_opt_str(argc, argv, "--build", "normal");
    int passes = bench_opt_int(argc, argv, "--passes", 1);
    const f_config *cfg = f_find(name);
    f_ctx c;

    if (!cfg) {
        fprintf(stderr, "f: unknown config '%s'\n", name);
        return 2;
    }
    if (passes < 1)
        passes = 1;

    f_setup(name, &c);
    f_rep r = {cfg, &c, passes};

    /* Медиана BENCH_REPS прогонов, а не один замер. */
    double ns = bench_median_ns(f_rep_kernel, &r, BENCH_REPS);
    double ops = (double)cfg->ops * (double)passes;

    bench_csv("%s,%s,%.6f,%016llx", build, name, ns / ops,
              (unsigned long long)bench_mix(0, (uint64_t)c.sum));
    return 0;
}

static int f_mode_check(void)
{
    f_ctx c;

    /* Каждое ядро в обоих порядках данных: суммы не обязаны совпадать между
     * порядками, но обязаны быть воспроизводимыми. */
    static const struct {
        const char *name;
        const char *cfg;
        int sorted;
        int p;
    } cases[] = {
        {"sum_random_p50", "a-random-p50", 0, F_P},
        {"sum_sorted_p50", "a-sorted-p50", 1, F_P},
        {"absdiff_random", "b-absdiff-random", 0, F_P},
        {"search_65536", "d-branchless-65536", 0, F_P},
        {"switch_random", "e-switch-random", 0, F_P},
        {"switch_const", "e-switch-random", 1, F_P},
    };

    for (size_t i = 0; i < sizeof cases / sizeof cases[0]; i++) {
        f_setup(cases[i].cfg, &c);
        c.sorted = cases[i].sorted;
        c.p = cases[i].p;
        f_find(cases[i].cfg)->kernel(&c);
        printf("check f %s %016llx\n", cases[i].name,
               (unsigned long long)bench_mix(0, (uint64_t)c.sum));
    }

    /* Смесь целиком: устойчивый хеш по всем ядрам. */
    uint64_t h = 0;
    for (size_t i = 0; i < F_NCONFIG; i++) {
        f_setup(f_configs[i].name, &c);
        f_configs[i].kernel(&c);
        h = bench_mix(h, (uint64_t)c.sum);
    }
    printf("check f mix %016llx\n", (unsigned long long)h);
    return 0;
}

int part_f_run(int argc, char **argv)
{
    f_data_init();
    f_tree_init();

    if (bench_has_flag(argc, argv, "--check"))
        return f_mode_check();

    if (bench_has_flag(argc, argv, "--workload")) {
        int sorted = strcmp(bench_opt_str(argc, argv, "--mode", "representative"),
                            "sorted") == 0;
        int secs = bench_opt_int(argc, argv, "--seconds", 3);

        if (secs < 1)
            secs = 1;
        f_workload(sorted, (double)secs);
        return 0;
    }

    return f_mode_config(argc, argv);
}
