/*
 * overlap.c - пересекающиеся буферы, функция без restrict.
 *
 * Задание 8, часть 6. Функция копирует src[i] * 2 в dst[i].
 * Вызов с dst = a + 1, src = a: области памяти перекрываются.
 *
 * Функция намеренно НЕ помечена noinline: пусть компилятор встраивает
 * вызов и пользуется тем, что видит фактические указатели.
 *
 * Без restrict компилятор обязан сохранить семантику цикла при любом
 * перекрытии, поэтому для перекрывающихся указателей он идет по
 * скалярному пути (или по versioned loop), и получается каскад:
 * a[i+1] = 2 * a[i], где a[i] уже обновлен на предыдущей итерации.
 */

#include <stddef.h>
#include <stdio.h>

#define N 16

int a[N];
int b[N];

void scale_copy(int *dst, const int *src, size_t n)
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

    /* перекрытие: dst = a + 1, src = a */
    scale_copy(a + 1, a, N - 1);
    dump("after", a, N);

    /* контроль: неперекрывающиеся буферы, тот же код */
    fill(a, N);
    scale_copy(b, a, N);
    dump("disjoint", b, N);
    return 0;
}
