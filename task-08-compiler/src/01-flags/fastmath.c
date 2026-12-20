/* Почему -ffast-math ломает программы, которые считают деньги или физику.
 *
 * Четыре проверки, каждая печатает то, что видит программа:
 *   1. x != x для NaN: способ поймать «не число» без isnan;
 *   2. (0.1 + 0.2) == 0.3: сравнение, на котором держатся денежные расчеты;
 *   3. (a + b) + c против a + (b + c): перестановка слагаемых;
 *   4. сумма Кэхэна против обычной на длинном ряду.
 *
 * Сборка: gcc -O2 fastmath.c -o fm_ieee
 *         gcc -O2 -ffast-math fastmath.c -o fm_fast
 */
#include <stdio.h>
#include <math.h>

static double sum_plain(const double *v, int n)
{
    double s = 0.0;
    for (int i = 0; i < n; i++) s += v[i];
    return s;
}

static double sum_kahan(const double *v, int n)
{
    double s = 0.0, c = 0.0;
    for (int i = 0; i < n; i++) {
        double y = v[i] - c;
        double t = s + y;
        c = (t - s) - y;
        s = t;
    }
    return s;
}

int main(void)
{
    double nan = NAN;
    printf("1. x != x при NaN: %d\n", nan != nan);

    double a = 0.1, b = 0.2, c = 0.3;
    printf("2. (0.1 + 0.2) == 0.3: %d, разность %.17g\n", (a + b) == c,
           (a + b) - c);

    /* volatile, чтобы компилятор не свернул порядок сложений на этапе
       компиляции: иначе обе записи дают одно и то же по построению. */
    volatile double pa = 1e16, pb = -1e16, pc = 1.0;
    double left = (pa + pb) + pc;    /* 0 + 1 = 1 */
    double right = pa + (pb + pc);   /* 1e16 + (-1e16) = 0 */
    printf("3. (a + b) + c = %.1f, a + (b + c) = %.1f\n", left, right);

    double v[1000];
    for (int i = 0; i < 1000; i++) v[i] = 1.0 / (double)(i + 1);
    printf("4. обычная сумма %.17g, Кэхэн %.17g\n",
           sum_plain(v, 1000), sum_kahan(v, 1000));
    return 0;
}
