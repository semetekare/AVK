/* Часть 7, контракт 2, контрольный опыт: UBSan ловит обычный невыровненный
 * доступ, когда компилятор не получил ложного обещания.
 * buf + 1 не кратен 4, чтение int по этому адресу - UB по выравниванию.
 *
 * Сборка: gcc -O2 -g -fsanitize=alignment align_classic.c -o align_classic
 * Ожидаемая строка: load of misaligned address ... which requires 4 byte alignment */
#include <stdio.h>
#include <stdlib.h>

__attribute__((noinline)) int load_int(const int *p) {
    return *p;
}

int main(void) {
    char *buf = malloc(16);
    if (!buf) return 1;
    for (int i = 0; i < 16; i++) buf[i] = (char)i;
    int v = load_int((const int *)(buf + 1));
    printf("v=%d\n", v);
    free(buf);
    return 0;
}
