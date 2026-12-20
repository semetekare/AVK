/*
 * alias.c - сложение двух массивов int без restrict.
 *
 * Задание 8, часть 6. Цикл c[i] = a[i] + b[i], int, без restrict.
 * Сборки: -O2, -O2 -fno-strict-aliasing, -O2 -fopt-info-vec-all.
 *
 * Компилятор не знает, могут ли x, y, z пересекаться по памяти,
 * поэтому перед векторизацией вставляет проверку указателей
 * (versioned loop): один путь векторный, второй скалярный.
 */

#include <stddef.h>
#include <stdint.h>
#include <stdio.h>

#define N 1000000

int a[N];
int b[N];
int c[N];

void add_arrays(int *x, const int *y, const int *z, size_t n)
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
