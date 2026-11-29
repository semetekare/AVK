/*
 * fma.c — a*b + c: слито умножение со сложением или нет.
 *
 *     gcc -O2 src/fma.c -lm -o ../.cache/fma_ieee
 *     gcc -O2 -mfma src/fma.c -lm -o ../.cache/fma_fma
 *     gcc -O2 -mfma -ffast-math src/fma.c -lm -o ../.cache/fma_fast
 *
 * a = 1 + 2^-23, b = 1 - 2^-23, c = -1. Точный ответ -2^-46.
 * Без FMA a*b округляется до 1.0, и результат 0. С FMA — -2^-46.
 */

#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>

/* noinline: иначе gcc свернет все на месте и инструкции не будет видно. */
__attribute__((noinline)) float fma_expr_f(float a, float b, float c) {
    return a * b + c;
}

__attribute__((noinline)) double fma_expr_d(double a, double b, double c) {
    return a * b + c;
}

static uint32_t bits_f(float x) {
    uint32_t u;
    memcpy(&u, &x, sizeof u);
    return u;
}

static uint64_t bits_d(double x) {
    uint64_t u;
    memcpy(&u, &x, sizeof u);
    return u;
}

int main(void) {
    /* volatile: значения должны прийти из памяти, а не свернуться в константу. */
    volatile float af = 1.0f + 0x1p-23f;
    volatile float bf = 1.0f - 0x1p-23f;
    volatile float cf = -1.0f;

    volatile double ad = 1.0 + 0x1p-52;
    volatile double bd = 1.0 - 0x1p-52;
    volatile double cd = -1.0;

    float rf = fma_expr_f(af, bf, cf);
    double rd = fma_expr_d(ad, bd, cd);

    float exact_f = fmaf(af, bf, cf);   /* libm: точное слияние, независимо от -mfma */
    double exact_d = fma(ad, bd, cd);

    printf("float  a=%a b=%a c=%a\n", (double)af, (double)bf, (double)cf);
    printf("float  expr = %a  bits=0x%08x\n", (double)rf, bits_f(rf));
    printf("float  fmaf = %a  bits=0x%08x\n", (double)exact_f, bits_f(exact_f));
    printf("float  exact -2^-46 = %a  bits=0x%08x\n", -0x1p-46, bits_f(-0x1p-46f));

    printf("double a=%a b=%a c=%a\n", ad, bd, cd);
    printf("double expr = %a  bits=0x%016llx\n", rd,
           (unsigned long long)bits_d(rd));
    printf("double fma  = %a  bits=0x%016llx\n", exact_d,
           (unsigned long long)bits_d(exact_d));
    printf("double exact -2^-104 = %a  bits=0x%016llx\n", -0x1p-104,
           (unsigned long long)bits_d(-0x1p-104));

    /* -ffast-math разрешает считать, что NaN не бывает, и тогда x != x
     * превращается в константу 0. Обычная сборка печатает 1. */
    volatile float nan_val = __builtin_nanf("");
    volatile float inf_val = __builtin_inff();
    printf("nan != nan: %d\n", nan_val != nan_val);
    printf("inf - inf == 0: %d\n", (inf_val - inf_val) == 0.0f);
    printf("isnan(nan): %d\n", __builtin_isnan(nan_val));

#ifdef __FP_FAST_FMAF
    printf("__FP_FAST_FMAF = %d\n", __FP_FAST_FMAF);
#else
    printf("__FP_FAST_FMAF не определён\n");
#endif

    return 0;
}
