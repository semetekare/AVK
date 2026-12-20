/* Часть 5: выход за границу глобального массива (пример ASan 3), без санитайзера.
 * elements[10], цикл i <= 10 читает elements[10].
 * Memcheck границы глобальных объектов не проверяет и обычно молчит. */
#include <stdio.h>

int elements[10] = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9};

__attribute__((noinline)) int contains(int x) {
    int found = 0;
    for (int i = 0; i <= 10; i++)
        if (elements[i] == x) found = 1;
    return found;
}

int main(void) {
    int x = 42;
    printf("contains(%d)=%d\n", x, contains(x));
    return 0;
}
