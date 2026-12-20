#include <stdio.h>
#include <stdint.h>
#include <inttypes.h>

/* add на x86 двухоперандная: один вход должен лежать в регистре результата.
 * Ограничение "0" связывает %0 и %1, поэтому addq читает уже загруженное a. */
__attribute__((noinline))
long add_asm(long a, long b)
{
    long r;
    __asm__("addq %2, %0" : "=r"(r) : "0"(a), "r"(b));
    return r;
}

__attribute__((noinline))
long add_plain(long a, long b)
{
    return a + b;
}

/* Встроенная функция: компилятор сам выбирает add и выставляет флаг переполнения. */
__attribute__((noinline))
long add_builtin(long a, long b)
{
    long r;
    if (__builtin_add_overflow(a, b, &r))
        return 0;
    return r;
}

struct pair {
    long a;
    long b;
    const char *name;
};

int main(void)
{
    static const struct pair pairs[] = {
        { 2, 3, "2 + 3" },
        { -5, 3, "-5 + 3" },
        { 0, 0, "0 + 0" },
        { INT64_MIN, 1, "INT64_MIN + 1" },
        { INT64_MAX, -1, "INT64_MAX + (-1)" },
        { 1000000000000000000L, 1000000000000000000L, "1e18 + 1e18" },
        { -1, -1, "-1 + (-1)" },
        { INT64_MIN, INT64_MAX, "INT64_MIN + INT64_MAX" },
    };
    size_t n = sizeof(pairs) / sizeof(pairs[0]);
    int bad = 0;

    printf("%-24s %20s %20s %20s %20s %s\n",
           "пара", "a", "asm", "a + b", "builtin", "совпало");
    for (size_t i = 0; i < n; i++) {
        long a = pairs[i].a;
        long b = pairs[i].b;
        long x = add_asm(a, b);
        long y = add_plain(a, b);
        long z = add_builtin(a, b);
        int ok = (x == y) && (y == z);
        if (!ok)
            bad = 1;
        printf("%-24s %20" PRId64 " %20" PRId64 " %20" PRId64 " %20" PRId64 " %s\n",
               pairs[i].name, (int64_t)a, (int64_t)x, (int64_t)y, (int64_t)z,
               ok ? "да" : "НЕТ");
    }
    printf("итог: %s\n", bad ? "есть расхождения" : "все пары совпали");
    return bad;
}
