#include "bench.h"

#define TABLE_N ((size_t)1 << 24)
#define CHECK_TABLE_N ((size_t)1 << 20)

/* Таблица 256 байт, инициализируется один раз при первом обращении. */
static unsigned char lower_tab[256];
static int lower_tab_ready;

static void lower_tab_init(void)
{
    if (lower_tab_ready)
        return;
    for (int c = 0; c < 256; c++)
        lower_tab[c] = (unsigned char)(c >= 'a' && c <= 'z');
    lower_tab_ready = 1;
}

/* used: тело обязано остаться в объектном файле отдельным символом, иначе
 * -O2 встроит его в цикл и в .s нечего будет смотреть. */
__attribute__((used)) static int is_lower_cmp(unsigned char c)
{
    return c >= (unsigned char)'a' && c <= (unsigned char)'z';
}

__attribute__((used)) static int is_lower_table(unsigned char c)
{
    return lower_tab[c];
}

enum { DS_ASCII, DS_LETTERS, DS_MIXED };
static const char *ds_name(int ds)
{
    switch (ds) {
    case DS_ASCII:   return "ascii";
    case DS_LETTERS: return "letters";
    default:         return "mixed";
    }
}

/* Наборы детерминированные: один и тот же seed даёт одни и те же байты. */
static void fill_bytes(unsigned char *b, size_t n, int ds, uint64_t seed)
{
    static const char letters[] = "abcdefghijklmnopqrstuvwxyz"
                                  "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    bench_rng r;

    bench_rng_seed(&r, seed);
    switch (ds) {
    case DS_ASCII:
        /* Весь 7-битный ASCII: строчных букв 26 из 128. */
        for (size_t i = 0; i < n; i++)
            b[i] = (unsigned char)bench_rng_range(&r, 0, 127);
        break;
    case DS_LETTERS:
        /* Только буквы: нижний регистр ровно в половине случаев. */
        for (size_t i = 0; i < n; i++)
            b[i] = (unsigned char)letters[bench_rng_range(&r, 0, 51)];
        break;
    default:
        /* 3/4 - текст в нижнем регистре, 1/4 - произвольные байты 0..255. */
        for (size_t i = 0; i < n; i++) {
            uint32_t v = bench_rng_u32(&r);
            if (v % 4u != 0u)
                b[i] = (unsigned char)('a' + (v >> 8) % 26u);
            else
                b[i] = (unsigned char)((v >> 16) & 0xffu);
        }
        break;
    }
}

typedef struct {
    const unsigned char *data;
    size_t n;
    int64_t hits;
} table_ctx;

static void kernel_table_cmp(void *p)
{
    table_ctx *t = (table_ctx *)p;
    const unsigned char *d = t->data;
    size_t n = t->n;
    int64_t h = 0;

    for (size_t i = 0; i < n; i++)
        h += is_lower_cmp(d[i]);

    t->hits = h;
    bench_sink += h;
}

static void kernel_table_lut(void *p)
{
    table_ctx *t = (table_ctx *)p;
    const unsigned char *d = t->data;
    size_t n = t->n;
    int64_t h = 0;

    for (size_t i = 0; i < n; i++)
        h += is_lower_table(d[i]);

    t->hits = h;
    bench_sink += h;
}

#define SPLIT_N ((size_t)1 << 20)
#define CHECK_SPLIT_N ((size_t)1 << 16)

typedef struct {
    int32_t side;    /* 0 - buy, 1 - sell */
    int32_t amount;
} order_t;

static inline uint64_t buy_cost(int32_t amount, int work)
{
    uint64_t v = (uint64_t)(int64_t)amount;

    for (int k = 0; k < work; k++)
        v = v * 3u + (v >> 2) - (v & 7u) + 17u;
    return v;
}

static inline uint64_t sell_cost(int32_t amount, int work)
{
    uint64_t v = (uint64_t)(int64_t)amount;

    for (int k = 0; k < work; k++)
        v = v * 5u + (v >> 3) + (v & 15u) - 23u;
    return v;
}

typedef struct {
    const order_t *ord;
    size_t n;
    order_t *buy;     /* рабочие буферы для варианта partition */
    order_t *sell;
    int work;         /* --work K: во сколько раз длиннее обработка */
    uint64_t acc_buy;
    uint64_t acc_sell;
} split_ctx;

static void fill_orders(order_t *o, size_t n, uint64_t seed)
{
    bench_rng r;

    bench_rng_seed(&r, seed);
    for (size_t i = 0; i < n; i++) {
        o[i].side = (int32_t)(bench_rng_u32(&r) & 1u);
        o[i].amount = (int32_t)bench_rng_range(&r, 1, 10000);
    }
}

/* Один проход, ветвление на каждом заказе. */
static void kernel_split_branchy(void *p)
{
    split_ctx *c = (split_ctx *)p;
    const order_t *o = c->ord;
    size_t n = c->n;
    int work = c->work;
    uint64_t ab = 0, as = 0;

    for (size_t i = 0; i < n; i++) {
        int32_t side = o[i].side;
        int32_t amount = o[i].amount;

        if (side == 0)
            ab += buy_cost(amount, work);
        else
            as += sell_cost(amount, work);
    }

    c->acc_buy = ab;
    c->acc_sell = as;
    bench_sink += (int64_t)(ab + as);
}
/* Проход 1 разбивает заказы на два однородных массива (это входит в
 * замер), проход 2 обрабатывает каждый массив без ветвлений по side.
 * Разбиение устойчивое, поэтому порядок заказов внутри стороны сохранён
 * и суммы совпадают с branchy. */
static void kernel_split_partition(void *p)
{
    split_ctx *c = (split_ctx *)p;
    const order_t *o = c->ord;
    order_t *buy = c->buy;
    order_t *sell = c->sell;
    size_t n = c->n;
    int work = c->work;
    size_t nb = 0, ns = 0;
    uint64_t ab = 0, as = 0;

    for (size_t i = 0; i < n; i++) {
        order_t cur = o[i];

        if (cur.side == 0)
            buy[nb++] = cur;
        else
            sell[ns++] = cur;
    }

    for (size_t i = 0; i < nb; i++)
        ab += buy_cost(buy[i].amount, work);

    for (size_t i = 0; i < ns; i++)
        as += sell_cost(sell[i].amount, work);

    c->acc_buy = ab;
    c->acc_sell = as;
    bench_sink += (int64_t)(ab + as);
}

static uint64_t split_sum(const split_ctx *c)
{
    return bench_mix(bench_mix(0, (uint64_t)c->acc_buy), (uint64_t)c->acc_sell);
}

#define FLAGS_N ((size_t)1 << 24)
#define CHECK_FLAGS_N ((size_t)1 << 16)

typedef struct {
    const unsigned char *flags;
    size_t n;
    int64_t x;
    int64_t acc;
} flags_ctx;

static void fill_flags(unsigned char *f, size_t n, uint64_t seed)
{
    bench_rng r;

    bench_rng_seed(&r, seed);
    for (size_t i = 0; i < n; i++)
        f[i] = (unsigned char)(bench_rng_u32(&r) & 1u);
}

/* Инкремент: ветка против сложения флага. Без атрибута -O2 сам делает
 * `cmpb $1,(%rax); sbbq $-1,%rdx` и ветки не остаётся - тогда сравнивать
 * нечего, поэтому, как в частях A и B, запрещаем if-conversion. */
__attribute__((optimize("no-if-conversion", "no-if-conversion2")))
static void kernel_inc_if(void *p)
{
    flags_ctx *c = (flags_ctx *)p;
    const unsigned char *f = c->flags;
    size_t n = c->n;
    int64_t x = 0;

    for (size_t i = 0; i < n; i++)
        if (f[i])
            x++;

    c->x = x;
    c->acc = 0;
    bench_sink += x;
}

static void kernel_inc_add(void *p)
{
    flags_ctx *c = (flags_ctx *)p;
    const unsigned char *f = c->flags;
    size_t n = c->n;
    int64_t x = 0;

    for (size_t i = 0; i < n; i++)
        x += f[i];

    c->x = x;
    c->acc = 0;
    bench_sink += x;
}

/* Обнуление: счётчик серии, который по флагу сбрасывается, а затем снова
 * растёт на 1. Добавка +1 одинакова во всех вариантах, зато сумма зависит
 * от флагов. Ветку в варианте `if` держим тем же атрибутом: иначе GCC
 * выдаёт cmovne, и все три варианта становятся одинаково branchless. */
__attribute__((optimize("no-if-conversion", "no-if-conversion2")))
static void kernel_clear_if(void *p)
{
    flags_ctx *c = (flags_ctx *)p;
    const unsigned char *f = c->flags;
    size_t n = c->n;
    int64_t x = 1, acc = 0;

    for (size_t i = 0; i < n; i++) {
        if (f[i])
            x = 0;
        x += 1;
        acc += x;
    }

    c->x = x;
    c->acc = acc;
    bench_sink += acc;
}

static void kernel_clear_mul(void *p)
{
    flags_ctx *c = (flags_ctx *)p;
    const unsigned char *f = c->flags;
    size_t n = c->n;
    int64_t x = 1, acc = 0;

    for (size_t i = 0; i < n; i++) {
        x *= !f[i];
        x += 1;
        acc += x;
    }

    c->x = x;
    c->acc = acc;
    bench_sink += acc;
}

static void kernel_clear_tern(void *p)
{
    flags_ctx *c = (flags_ctx *)p;
    const unsigned char *f = c->flags;
    size_t n = c->n;
    int64_t x = 1, acc = 0;

    for (size_t i = 0; i < n; i++) {
        x = f[i] ? 0 : x;
        x += 1;
        acc += x;
    }

    c->x = x;
    c->acc = acc;
    bench_sink += acc;
}

struct flag_case {
    const char *op;
    const char *variant;
    bench_kernel fn;
    int hash_acc;      /* 0 - x, 1 - acc */
};

static const struct flag_case flag_cases[] = {
    {"inc",   "if",   kernel_inc_if,   0},
    {"inc",   "add",  kernel_inc_add,  0},
    {"clear", "if",   kernel_clear_if, 1},
    {"clear", "mul",  kernel_clear_mul, 1},
    {"clear", "tern", kernel_clear_tern, 1},
};

#define FLAG_CASES ((int)(sizeof flag_cases / sizeof flag_cases[0]))

static uint64_t flag_hash(const flags_ctx *c, int hash_acc)
{
    return bench_mix(0, (uint64_t)(hash_acc ? c->acc : c->x));
}

static void *allocate(size_t bytes)
{
    void *p = malloc(bytes);
    if (!p) exit(1);
    return p;
}

static int run_table(const char *name)
{
    int ds = 0;
    while (ds < 3 && strcmp(name, ds_name(ds))) ds++;
    if (ds == 3) return 2;
    unsigned char *buf = allocate(TABLE_N);
    lower_tab_init();
    fill_bytes(buf, TABLE_N, ds, 0x7A11C0DEULL);
    table_ctx ctx = {buf, TABLE_N, 0};
    for (int v = 0; v < 2; v++) {
        double ns = bench_median_ns(v ? kernel_table_lut : kernel_table_cmp, &ctx, BENCH_REPS);
        bench_csv("%s,%s,%.6f,%016llx", v ? "table" : "cmp", name, ns / TABLE_N,
                  (unsigned long long)bench_mix(0, ctx.hits));
    }
    free(buf);
    return 0;
}

static int run_split(void)
{
    size_t bytes = SPLIT_N * sizeof(order_t);
    order_t *ord = allocate(bytes);
    split_ctx ctx = {ord, SPLIT_N, allocate(bytes), allocate(bytes), 1, 0, 0};
    fill_orders(ord, SPLIT_N, 0x5EED5EEDULL);
    for (int v = 0; v < 2; v++) {
        bench_kernel fn = v ? kernel_split_partition : kernel_split_branchy;
        double ns = bench_median_ns(fn, &ctx, BENCH_REPS);
        bench_csv("%s,%.6f,%016llx", v ? "partition" : "branchy", ns / SPLIT_N,
                  (unsigned long long)split_sum(&ctx));
    }
    free(ord);
    free(ctx.buy);
    free(ctx.sell);
    return 0;
}

static int run_flags(void)
{
    unsigned char *flags = allocate(FLAGS_N);
    flags_ctx ctx = {flags, FLAGS_N, 0, 0};
    fill_flags(flags, FLAGS_N, 0xF1A65EEDULL);
    for (int i = 0; i < FLAG_CASES; i++) {
        const struct flag_case *fc = &flag_cases[i];
        double ns = bench_median_ns(fc->fn, &ctx, BENCH_REPS);
        bench_csv("%s,%s,%.6f,%016llx", fc->op, fc->variant, ns / FLAGS_N,
                  (unsigned long long)flag_hash(&ctx, fc->hash_acc));
    }
    free(flags);
    return 0;
}

static int run_check(void)
{
    unsigned char *buf;
    table_ctx tc;
    split_ctx sc;
    flags_ctx fc;
    order_t *ord = NULL, *buy = NULL, *sell = NULL;
    unsigned char *flags = NULL;
    uint64_t h;
    int bad = 0;

    lower_tab_init();

    /* 1a. Таблица против сравнений на всех 256 значениях. */
    h = 0;
    for (int c = 0; c < 256; c++) {
        int a = is_lower_cmp((unsigned char)c);
        int b = is_lower_table((unsigned char)c);

        if (a != b) {
            fprintf(stderr, "part-c: table mismatch at %d\n", c);
            bad = 1;
        }
        h = bench_mix(h, (uint64_t)(unsigned)c * 2u + (uint64_t)(a & 1));
    }
    printf("check c table %016llx\n", (unsigned long long)h);

    /* 1b. Те же два варианта на всех трёх наборах: суммы обязаны совпасть. */
    buf = (unsigned char *)malloc(CHECK_TABLE_N);
    if (!buf) {
        fprintf(stderr, "part-c: out of memory\n");
        return 1;
    }
    tc.n = CHECK_TABLE_N;
    for (int ds = DS_ASCII; ds <= DS_MIXED; ds++) {
        uint64_t hc, hl;

        fill_bytes(buf, CHECK_TABLE_N, ds, 0x7A11C0DEULL);
        tc.data = buf;
        tc.hits = 0;
        kernel_table_cmp(&tc);
        hc = bench_mix(0, (uint64_t)tc.hits);
        tc.hits = 0;
        kernel_table_lut(&tc);
        hl = bench_mix(0, (uint64_t)tc.hits);

        if (hc != hl) {
            fprintf(stderr, "part-c: table dataset %s mismatch\n", ds_name(ds));
            bad = 1;
        }
        printf("check c table_%s %016llx\n", ds_name(ds),
               (unsigned long long)hc);
    }
    free(buf);

    /* 2. Разбиение против одного прохода. */
    ord = (order_t *)malloc(CHECK_SPLIT_N * sizeof *ord);
    buy = (order_t *)malloc(CHECK_SPLIT_N * sizeof *buy);
    sell = (order_t *)malloc(CHECK_SPLIT_N * sizeof *sell);
    flags = (unsigned char *)malloc(CHECK_FLAGS_N);
    if (!ord || !buy || !sell || !flags) {
        fprintf(stderr, "part-c: out of memory\n");
        bad = 1;
        goto out;
    }

    fill_orders(ord, CHECK_SPLIT_N, 0x5EED5EEDULL);
    sc.ord = ord;
    sc.n = CHECK_SPLIT_N;
    sc.buy = buy;
    sc.sell = sell;
    sc.work = 1;              /* та же сумма, что и у режима --split */
    sc.acc_buy = 0;
    sc.acc_sell = 0;

    kernel_split_branchy(&sc);
    h = split_sum(&sc);
    sc.acc_buy = 0;
    sc.acc_sell = 0;
    kernel_split_partition(&sc);
    if (h != split_sum(&sc)) {
        fprintf(stderr, "part-c: split variants mismatch\n");
        bad = 1;
    }
    printf("check c split %016llx\n", (unsigned long long)h);

    /* 3. Флаги: inc и clear, все варианты одной операции. */
    fill_flags(flags, CHECK_FLAGS_N, 0xF1A65EEDULL);
    fc.flags = flags;
    fc.n = CHECK_FLAGS_N;
    fc.x = 0;
    fc.acc = 0;

    kernel_inc_if(&fc);
    h = bench_mix(0, (uint64_t)fc.x);
    kernel_inc_add(&fc);
    if (h != bench_mix(0, (uint64_t)fc.x)) {
        fprintf(stderr, "part-c: inc variants mismatch\n");
        bad = 1;
    }

    kernel_clear_if(&fc);
    {
        uint64_t hc = bench_mix(0, (uint64_t)fc.acc);

        kernel_clear_mul(&fc);
        if (hc != bench_mix(0, (uint64_t)fc.acc)) {
            fprintf(stderr, "part-c: clear mul mismatch\n");
            bad = 1;
        }
        kernel_clear_tern(&fc);
        if (hc != bench_mix(0, (uint64_t)fc.acc)) {
            fprintf(stderr, "part-c: clear tern mismatch\n");
            bad = 1;
        }
        h = hc;
    }
    printf("check c flags %016llx\n", (unsigned long long)h);

out:
    free(ord);
    free(buy);
    free(sell);
    free(flags);
    return bad;
}
int part_c_run(int argc, char **argv)
{
    if (bench_has_flag(argc, argv, "--check"))
        return run_check();

    if (bench_has_flag(argc, argv, "--table"))
        return run_table(bench_opt_str(argc, argv, "--dataset", "ascii"));
    if (bench_has_flag(argc, argv, "--split")) return run_split();
    if (bench_has_flag(argc, argv, "--flags")) return run_flags();
    return 2;
}
