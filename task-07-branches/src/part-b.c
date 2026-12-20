#include "bench.h"

/* ---------- атрибуты ---------- */

#define NOINLINE __attribute__((noinline))

/* Ветка остаётся веткой: без if-conversion GCC не заменит её на cmov. */
#define BRANCHY                                                              \
    NOINLINE __attribute__((optimize("no-if-conversion", "no-if-conversion2")))

/* ---------- ядра: absdiff(x, y) = |x - y| ---------- */

BRANCHY static int32_t absdiff_if(int32_t x, int32_t y)
{
    uint32_t d = (uint32_t)x - (uint32_t)y;
    if (x < y)
        d = 0u - d;
    return (int32_t)d;
}

NOINLINE static int32_t absdiff_tern(int32_t x, int32_t y)
{
    int32_t d = x - y;
    return d < 0 ? -d : d;
}

NOINLINE static int32_t absdiff_mask(int32_t x, int32_t y)
{
    int32_t d = x - y;
    int32_t m = d >> 31; /* арифметический сдвиг: 0 или -1 */
    return (d ^ m) - m;
}

/* ---------- ядра: relu(x) = max(x, 0) ---------- */

BRANCHY static int32_t relu_if(int32_t x)
{
    if (x < 0)
        return 0;
    return x;
}

NOINLINE static int32_t relu_tern(int32_t x)
{
    return x < 0 ? 0 : x;
}

NOINLINE static int32_t relu_mask(int32_t x)
{
    int32_t m = x >> 31;
    return x & ~m;
}

/* ---------- ядра: max(x, y) ---------- */

/* Как и у absdiff: `if (x > y) return x; return y;` на GIMPLE становится
 * MAX_EXPR и раскрывается в cmov. Условие по разности x - y шаблон MAX_EXPR не
 * ловится, и остаётся jg. Данные маленькие, переполнения разности нет. */
BRANCHY static int32_t max_if(int32_t x, int32_t y)
{
    int32_t d = x - y;
    if (d > 0)
        return x;
    return y;
}

NOINLINE static int32_t max_tern(int32_t x, int32_t y)
{
    return x > y ? x : y;
}

NOINLINE static int32_t max_mask(int32_t x, int32_t y)
{
    int32_t d = x - y;
    int32_t m = d >> 31;
    return x - (d & m);
}

/* ---------- ядра: короткое замыкание ---------- */

BRANCHY static void add_if(int32_t *p, int32_t a)
{
    if (p && a > 0)
        *p += a;
}

/* Та же семантика, но два отдельных выхода: видно, какая проверка сработала. */
BRANCHY static void add_goto(int32_t *p, int32_t a)
{
    if (!p) goto done;
    if (a <= 0) goto done;
    *p += a;
done:
    return;
}

/* Проверка указателя остаётся веткой, условие a > 0 - маской. */
NOINLINE static void add_branchless(int32_t *p, int32_t a)
{
    if (!p)
        return;
    int32_t m = -(int32_t)(a > 0);
    *p += a & m;
}

/* ---------- контексты прогонов ---------- */

typedef struct {
    const int32_t *x;
    const int32_t *y; /* не используется relu */
    size_t n;
    int64_t sum;
} pair_ctx;

typedef struct {
    int32_t *const *p;
    const int32_t *a;
    size_t n;
} add_ctx;

typedef void (*run_fn)(void *);

/* ---------- обёртки: один прогон ядра по массиву ---------- */

#define PAIR_RUN(NAME, FN)                                                   \
    static void run_##NAME(void *v)                                          \
    {                                                                        \
        pair_ctx *c = v;                                                     \
        int64_t s = 0;                                                       \
        for (size_t i = 0; i < c->n; i++)                                    \
            s += FN(c->x[i], c->y[i]);                                       \
        c->sum = s;                                                          \
        bench_sink += s;                                                     \
    }

#define RELU_RUN(NAME, FN)                                                   \
    static void run_##NAME(void *v)                                          \
    {                                                                        \
        pair_ctx *c = v;                                                     \
        int64_t s = 0;                                                       \
        for (size_t i = 0; i < c->n; i++)                                    \
            s += FN(c->x[i]);                                                \
        c->sum = s;                                                          \
        bench_sink += s;                                                     \
    }

PAIR_RUN(absdiff_if, absdiff_if)
PAIR_RUN(absdiff_tern, absdiff_tern)
PAIR_RUN(absdiff_mask, absdiff_mask)
RELU_RUN(relu_if, relu_if)
RELU_RUN(relu_tern, relu_tern)
RELU_RUN(relu_mask, relu_mask)
PAIR_RUN(max_if, max_if)
PAIR_RUN(max_tern, max_tern)
PAIR_RUN(max_mask, max_mask)

#define ADD_RUN(NAME, FN)                                                    \
    static void run_##NAME(void *v)                                          \
    {                                                                        \
        add_ctx *c = v;                                                      \
        for (size_t i = 0; i < c->n; i++)                                    \
            FN(c->p[i], c->a[i]);                                            \
    }

ADD_RUN(add_if, add_if)
ADD_RUN(add_goto, add_goto)
ADD_RUN(add_branchless, add_branchless)

/* ---------- таблицы вариантов ---------- */

typedef struct {
    const char *name;
    run_fn run;
} variant_desc;

typedef struct {
    const char *name;
    variant_desc var[3];
} func_desc;

static const func_desc funcs[3] = {
    {"absdiff",
     {{"if", run_absdiff_if}, {"tern", run_absdiff_tern}, {"mask", run_absdiff_mask}}},
    {"relu",
     {{"if", run_relu_if}, {"tern", run_relu_tern}, {"mask", run_relu_mask}}},
    {"max",
     {{"if", run_max_if}, {"tern", run_max_tern}, {"mask", run_max_mask}}},
};

static const variant_desc add_vars[3] = {
    {"if", run_add_if},
    {"goto", run_add_goto},
    {"branchless", run_add_branchless},
};

static const char *const pair_dataset_names[3] = {"random", "constant", "alternating"};
static const char *const short_dataset_names[4] = {"pos", "nonpos", "null", "mixed"};

enum { F_ABSDIFF, F_RELU, F_MAX };
enum { DS_RANDOM, DS_CONSTANT, DS_ALTERNATING };
enum { S_POS, S_NONPOS, S_NULL, S_MIXED };

#define PART_N (1u << 20)
#define PART_SEED 12345u
#define VALUE_MAX 900
#define STAT_PASSES_DEFAULT 200

/* ---------- генерация данных ---------- */

/* random     - независимые x и y, отношение случайное;
 * constant   - отношение всегда одно и то же (absdiff x<y, relu x>=0, max x>y);
 * alternating- чётный элемент даёт одно отношение, нечётный - обратное. */
static void fill_pairs(int fi, int di, int32_t *x, int32_t *y, size_t n)
{
    bench_rng r;
    bench_rng_seed(&r, PART_SEED);


    for (size_t i = 0; i < n; i++) {
        if (di == DS_RANDOM) {
            x[i] = bench_rng_range(&r, -1000, 1000);
            y[i] = bench_rng_range(&r, -1000, 1000);
        } else {
            int v = i % VALUE_MAX + 1;
            if (di == DS_ALTERNATING && (i & 1)) v = -v;
            x[i] = fi == F_ABSDIFF ? -v : v;
            y[i] = fi == F_RELU ? 0 : -x[i];
        }
    }
}

/* pos     - указатель всегда валиден, a > 0;
 * nonpos  - указатель валиден, a <= 0;
 * null    - все указатели NULL, буфер трогать нельзя;
 * mixed   - примерно каждый пятый указатель NULL, знак a случайный. */
static void fill_short(int di, int32_t **p, int32_t *a, int32_t *buf, size_t n)
{
    bench_rng r;
    bench_rng_seed(&r, PART_SEED + 7);

    for (size_t i = 0; i < n; i++) {
        switch (di) {
        case S_POS:
            p[i] = &buf[i];
            a[i] = bench_rng_range(&r, 1, VALUE_MAX);
            break;
        case S_NONPOS:
            p[i] = &buf[i];
            a[i] = bench_rng_range(&r, -VALUE_MAX, 0);
            break;
        case S_NULL:
            p[i] = NULL;
            a[i] = bench_rng_range(&r, -VALUE_MAX, VALUE_MAX);
            break;
        case S_MIXED:
        default:
            p[i] = (bench_rng_u32(&r) % 5u) == 0 ? NULL : &buf[i];
            a[i] = bench_rng_range(&r, -VALUE_MAX, VALUE_MAX);
            break;
        }
    }
}

static void fill_pristine(int32_t *b, size_t n)
{
    bench_rng r;
    bench_rng_seed(&r, PART_SEED + 99);
    for (size_t i = 0; i < n; i++)
        b[i] = bench_rng_range(&r, -100, 100);
}

static int64_t buffer_sum(const int32_t *b, size_t n)
{
    int64_t s = 0;
    for (size_t i = 0; i < n; i++)
        s += b[i];
    return s;
}

static uint64_t buffer_hash(const int32_t *b, size_t n)
{
    uint64_t h = 0;
    for (size_t i = 0; i < n; i++)
        h = bench_mix(h, (uint64_t)(uint32_t)b[i]);
    return h;
}

/* ---------- разбор имён ---------- */

static int lookup(const char *const *names, int count, const char *s)
{
    if (!s)
        return -1;
    for (int i = 0; i < count; i++)
        if (strcmp(names[i], s) == 0)
            return i;
    return -1;
}

static void bad_value(const char *opt, const char *const *names, int count)
{
    fprintf(stderr, "b: bad %s, expected:", opt);
    for (int i = 0; i < count; i++)
        fprintf(stderr, " %s", names[i]);
    fputc('\n', stderr);
}

static void *xmalloc(size_t bytes)
{
    void *p = malloc(bytes);
    if (!p) {
        fprintf(stderr, "b: out of memory (%zu bytes)\n", bytes);
        exit(1);
    }
    return p;
}

/* ---------- режим --func (обычные функции) ---------- */

static int time_funcs(int argc, char **argv)
{
    const char *fname = bench_opt_str(argc, argv, "--func", "absdiff");
    const char *dname = bench_opt_str(argc, argv, "--dataset", "random");
    const char *vname = bench_opt_str(argc, argv, "--variant", NULL);

    int fi = -1;
    for (int i = 0; i < 3; i++)
        if (strcmp(funcs[i].name, fname) == 0)
            fi = i;
    if (fi < 0) {
        const char *names[3] = {funcs[0].name, funcs[1].name, funcs[2].name};
        bad_value("--func", names, 3);
        return 2;
    }

    int di = lookup(pair_dataset_names, 3, dname);
    if (di < 0) {
        bad_value("--dataset", pair_dataset_names, 3);
        return 2;
    }

    int vi = -1;
    if (vname) {
        for (int i = 0; i < 3; i++)
            if (strcmp(funcs[fi].var[i].name, vname) == 0)
                vi = i;
        if (vi < 0) {
            const char *names[3] = {funcs[fi].var[0].name, funcs[fi].var[1].name,
                                    funcs[fi].var[2].name};
            bad_value("--variant", names, 3);
            return 2;
        }
    }

    size_t n = PART_N;
    int32_t *x = xmalloc(n * sizeof *x);
    int32_t *y = xmalloc(n * sizeof *y);
    fill_pairs(fi, di, x, y, n);

    pair_ctx c = {.x = x, .y = y, .n = n, .sum = 0};
    if (bench_has_flag(argc, argv, "--stat")) {
        int passes = bench_opt_int(argc, argv, "--passes", STAT_PASSES_DEFAULT);
        if (passes < 1 || vi < 0) {
            free(x);
            free(y);
            return 2;
        }
        double start = bench_now_ns();
        for (int i = 0; i < passes; i++) funcs[fi].var[vi].run(&c);
        bench_csv("%d,%.6f,%016llx", passes, (bench_now_ns() - start) / 1e9,
                  (unsigned long long)bench_mix(0, c.sum));
    } else
    for (int v = 0; v < 3; v++) {
        if (vi >= 0 && v != vi)
            continue;
        c.sum = 0;
        double ns = bench_median_ns(funcs[fi].var[v].run, &c, BENCH_REPS);
        uint64_t h = bench_mix(0, (uint64_t)c.sum);
        bench_csv("%s,%s,%s,%.6f,%016llx", funcs[fi].name, funcs[fi].var[v].name,
                  pair_dataset_names[di], ns / (double)n, (unsigned long long)h);
    }

    free(x);
    free(y);
    return 0;
}

/* ---------- режим --short (короткое замыкание) ---------- */

typedef struct {
    int32_t **p;
    int32_t *a;
    int32_t *buf;
    int32_t *pristine;
    size_t n;
} short_state;

/* Один прогон на чистом буфере: нужен для контрольной суммы, чтобы она не
 * зависела от числа прогонов и не попадала во время. */
static int64_t short_checksum(run_fn run, short_state *st)
{
    add_ctx c = {.p = (int32_t *const *)st->p, .a = st->a, .n = st->n};
    memcpy(st->buf, st->pristine, st->n * sizeof *st->buf);
    run(&c);
    return buffer_sum(st->buf, st->n);
}

static int time_short(int argc, char **argv)
{
    const char *dname = bench_opt_str(argc, argv, "--dataset", "mixed");
    const char *vname = bench_opt_str(argc, argv, "--variant", NULL);

    int di = lookup(short_dataset_names, 4, dname);
    if (di < 0) {
        bad_value("--dataset", short_dataset_names, 4);
        return 2;
    }

    int vi = -1;
    if (vname) {
        for (int i = 0; i < 3; i++)
            if (strcmp(add_vars[i].name, vname) == 0)
                vi = i;
        if (vi < 0) {
            const char *names[3] = {add_vars[0].name, add_vars[1].name, add_vars[2].name};
            bad_value("--variant", names, 3);
            return 2;
        }
    }

    size_t n = PART_N;
    short_state st;
    st.n = n;
    st.p = xmalloc(n * sizeof *st.p);
    st.a = xmalloc(n * sizeof *st.a);
    st.buf = xmalloc(n * sizeof *st.buf);
    st.pristine = xmalloc(n * sizeof *st.pristine);

    fill_pristine(st.pristine, n);
    fill_short(di, st.p, st.a, st.buf, n);

    add_ctx c = {.p = (int32_t *const *)st.p, .a = st.a, .n = n};

    for (int v = 0; v < 3; v++) {
        if (vi >= 0 && v != vi)
            continue;
        int64_t sum = short_checksum(add_vars[v].run, &st);
        memcpy(st.buf, st.pristine, n * sizeof *st.buf);
        double ns = bench_median_ns(add_vars[v].run, &c, BENCH_REPS);
        uint64_t h = bench_mix(0, (uint64_t)sum);
        bench_csv("%s,%s,%.6f,%016llx", add_vars[v].name, short_dataset_names[di],
                  ns / (double)n, (unsigned long long)h);
    }

    free(st.p);
    free(st.a);
    free(st.buf);
    free(st.pristine);
    return 0;
}

/* ---------- режим --check ---------- */

static int check_funcs(void)
{
    size_t n = PART_N;
    int32_t *x = xmalloc(n * sizeof *x);
    int32_t *y = xmalloc(n * sizeof *y);
    int rc = 0;

    for (int fi = 0; fi < 3; fi++) {
        for (int di = 0; di < 3; di++) {
            fill_pairs(fi, di, x, y, n);
            int64_t ref = 0;

            for (int v = 0; v < 3; v++) {
                pair_ctx c = {.x = x, .y = y, .n = n, .sum = 0};
                char name[64];
                snprintf(name, sizeof name, "%s_%s_%s", funcs[fi].name,
                         funcs[fi].var[v].name, pair_dataset_names[di]);
                funcs[fi].var[v].run(&c);
                bench_csv("check b %s %016llx", name,
                          (unsigned long long)bench_mix(0, (uint64_t)c.sum));
                if (v == 0) {
                    ref = c.sum;
                } else if (c.sum != ref) {
                    fprintf(stderr,
                            "b: %s: %s gives %lld, %s gives %lld\n", name,
                            funcs[fi].var[0].name, (long long)ref,
                            funcs[fi].var[v].name, (long long)c.sum);
                    rc = 1;
                }
            }
        }
    }

    free(x);
    free(y);
    return rc;
}

static int check_short(void)
{
    size_t n = PART_N;
    short_state st;
    st.n = n;
    st.p = xmalloc(n * sizeof *st.p);
    st.a = xmalloc(n * sizeof *st.a);
    st.buf = xmalloc(n * sizeof *st.buf);
    st.pristine = xmalloc(n * sizeof *st.pristine);
    int rc = 0;

    fill_pristine(st.pristine, n);

    uint64_t pristine_hash = buffer_hash(st.pristine, n);
    uint64_t null_hash = 0;

    bench_csv("check b null_pristine %016llx", (unsigned long long)pristine_hash);

    for (int di = 0; di < 4; di++) {
        fill_short(di, st.p, st.a, st.buf, n);
        int64_t ref = 0;

        for (int v = 0; v < 3; v++) {
            add_ctx c = {.p = (int32_t *const *)st.p, .a = st.a, .n = n};
            char name[64];

            memcpy(st.buf, st.pristine, n * sizeof *st.buf);
            add_vars[v].run(&c);

            snprintf(name, sizeof name, "add_%s_%s", add_vars[v].name,
                     short_dataset_names[di]);
            bench_csv("check b %s %016llx", name,
                      (unsigned long long)bench_mix(0, (uint64_t)buffer_sum(st.buf, n)));

            if (v == 0) {
                ref = buffer_sum(st.buf, n);
            } else if (buffer_sum(st.buf, n) != ref) {
                fprintf(stderr, "b: %s: buffer differs from %s\n", name,
                        add_vars[0].name);
                rc = 1;
            }

            if (di == S_NULL && memcmp(st.buf, st.pristine, n * sizeof *st.buf) != 0) {
                fprintf(stderr, "b: %s: NULL pointer wrote into the buffer\n", name);
                rc = 1;
            }
        }

        /* Здесь буфер ещё держит результат последнего прогона по этому набору. */
        if (di == S_NULL)
            null_hash = buffer_hash(st.buf, n);
    }

    /* После прогонов null буфер обязан совпасть с исходным. */
    bench_csv("check b null_after %016llx", (unsigned long long)null_hash);
    if (null_hash != pristine_hash) {
        fprintf(stderr, "b: null dataset changed the buffer\n");
        rc = 1;
    }

    free(st.p);
    free(st.a);
    free(st.buf);
    free(st.pristine);
    return rc;
}

static int check_all(void)
{
    int rc = check_funcs();
    if (check_short() != 0)
        rc = 1;
    return rc;
}

/* ---------- точка входа ---------- */

int part_b_run(int argc, char **argv)
{
    int is_short = bench_has_flag(argc, argv, "--short");
    if (bench_has_flag(argc, argv, "--check"))
        return check_all();
    if (is_short)
        return time_short(argc, argv);
    return time_funcs(argc, argv);
}
