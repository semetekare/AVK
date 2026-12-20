/* Часть 5: ошибка внутри библиотеки.
 * malloc(8 * sizeof(int)), запись buf[8] (9-й элемент) за границей блока,
 * затем чтение buf[8]. Обычный запуск молчит, ASan ловит heap-buffer-overflow,
 * Memcheck видит Invalid write/read. */
#include <stdio.h>
#include <stdlib.h>

int lib_fill(void) {
    int *buf = malloc(8 * sizeof(int));
    if (!buf) return -1;
    for (int i = 0; i <= 8; i++)
        buf[i] = i; /* i == 8: 4 байта за границей блока из 32 байт */
    int s = buf[0] + buf[8];
    free(buf);
    return s;
}
