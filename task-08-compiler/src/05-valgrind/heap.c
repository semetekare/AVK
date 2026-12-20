/* Часть 5: та же ошибка, что в ASan-примере 1, но без санитайзера.
 * malloc(16) байт (4 int), запись в p[24], затем free.
 * Memcheck видит выход за границу блока, ASan - тоже, обычный запуск молчит. */
#include <stdio.h>
#include <stdlib.h>

int main(void) {
    int *p = malloc(16);
    if (!p) return 1;
    p[0] = 1;
    p[24] = 7; /* 96 байт от начала блока размера 16 */
    printf("p[0]=%d p[24]=%d\n", p[0], p[24]);
    free(p);
    return 0;
}
