/*
 * alias_restrict.c - то же сложение, но restrict у всех трех указателей.
 *
 * Задание 8, часть 6. Отличие от alias.c только в квалификаторе restrict:
 * компилятор получает право считать, что x, y, z не пересекаются,
 * и может убрать проверку указателей и векторизовать цикл безусловно.
 */

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#define N 1000000

int a[N];
int b[N];
int c[N];

void add_arrays(int *restrict x, const int *restrict y,
                const int *restrict z, size_t n)
{
    for (size_t i = 0; i < n; i++)
        x[i] = y[i] + z[i];
}

int main(void)
{
    for (size_t i = 0; i < N; i++) {
        b[i] = (int)(i % 1000);
        c[i] = (int)((i * 3) % 1000);
    }

    add_arrays(a, b, c, N);

    volatile int sink = a[N - 1];
    printf("check=%d\n", sink);
    return 0;
}
