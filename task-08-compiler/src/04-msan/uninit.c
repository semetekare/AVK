/* uninit: ветвление по неинициализированной локальной памяти (MSan).
 *
 * Локальный int a[2] не инициализирован, значение a[argc != 1] уходит
 * в условие. Наивная форма (ветвление прямо в main)
 * на -O1 сворачивается: clang видит неинициализированный alloca, считает
 * значение неопределенным и выбрасывает тело main целиком, MSan молчит
 * в этом варианте.
 *
 * Здесь загрузка и ветвление вынесены в отдельную noinline-функцию
 * branch: она компилируется без знания о том, что base указывает на
 * неинициализированный массив, поэтому загрузка и ветвление остаются
 * в коде, а MSan инструментирует условие.
 *
 * Сборка: clang -O1 -g -fsanitize=memory uninit.c -o uninit_msan
 */
#include <stdio.h>

static __attribute__((noinline)) void yes(void)
{
    printf("ненулевое значение\n");
}

static __attribute__((noinline)) void no(void)
{
    printf("ноль\n");
}

static __attribute__((noinline)) void branch(const int *base, int idx)
{
    if (base[idx]) {
        yes();
    } else {
        no();
    }
}

int main(int argc, char **argv)
{
    int a[2];

    branch(a, argc != 1);
    printf("argc = %d, %s\n", argc, argv[0]);
    return 0;
}
