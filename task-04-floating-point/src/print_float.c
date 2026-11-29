/*
 * print_float.c — разбор float по битам.
 *
 *     gcc -O2 src/print_float.c -o ../.cache/print_float && ../.cache/print_float
 *     ../.cache/print_float check     # канонические строки для tests/expected.txt
 *
 * Вариант с нарушением strict aliasing собирается отдельно:
 *
 *     gcc -O2 -Wstrict-aliasing=2 -DUSE_ALIAS src/print_float.c -o ../.cache/print_float_alias
 *
 * По стандарту это неопределенное поведение; что именно делает gcc 16.2.1,
 * записано в REPORT.md.
 */

#include <stdint.h>
#include <stdio.h>
#include <string.h>

static uint32_t float_bits(float f) {
#ifdef USE_ALIAS
    /* Так делать нельзя: нарушение strict aliasing, UB. Оставлено для опыта. */
    return *(uint32_t *)&f;
#else
    /* Законный способ: memcpy копирует байты, компилятор его сворачивает. */
    uint32_t u;
    memcpy(&u, &f, sizeof u);
    return u;
#endif
}

void print_float(float f) {
    uint32_t u = float_bits(f);
    uint32_t s = u >> 31;
    uint32_t e = (u >> 23) & 0xFFu;
    uint32_t m = u & 0x7FFFFFu;

    printf("%-14g s=%u e=%3u (2^%4d) m=0x%06x\n",
           f, s, e, (int)e - 127, m);
}

static void print_double(double d) {
    uint64_t u;
    memcpy(&u, &d, sizeof u);
    unsigned s = (unsigned)(u >> 63);
    unsigned e = (unsigned)((u >> 52) & 0x7FFu);
    unsigned long long m = u & 0xFFFFFFFFFFFFFULL;

    printf("%-24.17g s=%u e=%4u (2^%5d) m=0x%013llx\n",
           d, s, e, (int)e - 1023, m);
}

int main(int argc, char **argv) {
    volatile float zero = 0.0f, one = 1.0f;

    const char *names[] = {"1.0", "-6.25", "0.1", "1e-40", "inf", "nan"};
    float vals[6];

    vals[0] = 1.0f;
    vals[1] = -6.25f;
    vals[2] = 0.1f;
    vals[3] = 1e-40f;
    vals[4] = one / zero;   /* +inf, деление на ноль с плавающей точкой */
    vals[5] = zero / zero;  /* NaN, молча */

    if (argc > 1 && strcmp(argv[1], "check") == 0) {
        for (int i = 0; i < 6; i++) {
            uint32_t u = float_bits(vals[i]);
            printf("%s|%u|%u|%d|0x%06x\n",
                   names[i], u >> 31, (u >> 23) & 0xFFu,
                   (int)((u >> 23) & 0xFFu) - 127, u & 0x7FFFFFu);
        }
        return 0;
    }

    for (int i = 0; i < 6; i++)
        print_float(vals[i]);

    /* Почему 0.1 + 0.2 != 0.3 — в float и в double это разные истории. */
    float fa = 0.1f, fb = 0.2f, fs = fa + fb, fc = 0.3f;
    printf("\n0.1f + 0.2f (float):\n");
    print_float(fa);
    print_float(fb);
    print_float(fs);
    print_float(fc);
    printf("0.1f + 0.2f == 0.3f: %s\n", fs == fc ? "да" : "нет");

    double da = 0.1, db = 0.2, ds = da + db, dc = 0.3;
    printf("\n0.1 + 0.2 (double):\n");
    print_double(da);
    print_double(db);
    print_double(ds);
    print_double(dc);
    printf("0.1 + 0.2 == 0.3: %s\n", ds == dc ? "да" : "нет");

    printf("\n%%a: 0.1=%a 0.2=%a sum=%a 0.3=%a\n", da, db, ds, dc);
    printf("%%a: 0.1f=%a 0.2f=%a sum=%a 0.3f=%a\n", fa, fb, fs, fc);

    return 0;
}
