/* Часть 5: вызывающая сторона для lib.c. Сама ошибки не содержит,
 * поэтому без ASan и без Valgrind дефект библиотеки не виден. */
#include <stdio.h>

int lib_fill(void);

int main(void) {
    int s = lib_fill();
    printf("lib_fill()=%d\n", s);
    return 0;
}
