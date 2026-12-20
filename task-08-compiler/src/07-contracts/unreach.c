/* Часть 7, контракт 3: __builtin_unreachable() в default.
 * Сборка:        gcc -O2 unreach.c -o unreach
 * Безопасный:    gcc -O2 -DSAFE unreach.c -o unreach_safe
 * В безопасной версии default возвращает -1, проверка диапазона остается.
 * В версии с __builtin_unreachable компилятор вправе считать, что x
 * всегда 0..2, и убрать проверки. */
#include <stdio.h>
#include <stdlib.h>

__attribute__((noinline)) int classify(int x) {
    switch (x) {
    case 0: return 10;
    case 1: return 11;
    case 2: return 12;
    default:
#ifdef SAFE
        return -1;
#else
        __builtin_unreachable();
#endif
    }
}

int main(int argc, char **argv) {
    int x = (argc > 1) ? atoi(argv[1]) : 7;
    int c = classify(x);
    printf("classify(%d) = %d\n", x, c);
    return 0;
}
