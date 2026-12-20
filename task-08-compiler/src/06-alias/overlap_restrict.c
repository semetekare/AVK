/*
 * overlap_restrict.c - то же перекрытие, но с restrict у обоих указателей.
 *
 * Задание 8, часть 6. Вызов тот же: dst = a + 1, src = a.
 * restrict обещает компилятору, что объекты не пересекаются, а они
 * пересекаются: это нарушение контракта, то есть UB.
 *
 * Поэтому результат здесь не "правильный ответ", а следствие UB:
 * компилятор вправе читать исходные a[i] векторно и записывать в a[i+1],
 * каскада a[i+1] = 2 * a[i] не будет.
 */

#include <stddef.h>
#include <stdio.h>

#define N 16

int a[N];
int b[N];

void scale_copy(int *restrict dst, const int *restrict src, size_t n)
{
    for (size_t i = 0; i < n; i++)
        dst[i] = src[i] * 2;
}

static void fill(int *v, size_t n)
{
    for (size_t i = 0; i < n; i++)
        v[i] = (int)(i + 1);
}

static void dump(const char *tag, const int *v, size_t n)
{
    printf("%s:", tag);
    for (size_t i = 0; i < n; i++)
        printf(" %d", v[i]);
    printf("\n");
}

int main(void)
{
    fill(a, N);
    dump("before", a, N);

    /* перекрытие: dst = a + 1, src = a, хотя restrict обещал обратное */
    scale_copy(a + 1, a, N - 1);
    dump("after", a, N);

    /* контроль: неперекрывающиеся буферы, тот же код */
    fill(a, N);
    scale_copy(b, a, N);
    dump("disjoint", b, N);
    return 0;
}
