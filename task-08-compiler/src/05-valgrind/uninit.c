/* Часть 5: чтение неинициализированной локальной памяти (пример MSan),
 * без санитайзера. Ветвление по a[argc != 1], значение не задано.
 * -O0: компилятор не вправе выбросить ветку, Memcheck видит условный переход
 * по неинициализированному значению. */
#include <stdio.h>

int main(int argc, char **argv) {
    (void)argv;
    int a[2];
    if (a[argc != 1])
        printf("nonzero\n");
    else
        printf("zero\n");
    return 0;
}
