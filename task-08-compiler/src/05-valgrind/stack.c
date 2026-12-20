/* Часть 5: выход за границу локального массива (пример ASan 2), без санитайзера.
 * local[100], чтение local[argc + 100] при argc == 1 дает local[101].
 * Возвращаем прочитанное, чтобы значение дошло до exit_group: Memcheck тогда
 * печатает Syscall param exit_group(status) contains uninitialised byte(s).
 * Сам выход за границу локального массива Memcheck не отслеживает. */
#include <stdio.h>

__attribute__((noinline)) int read_past(int idx) {
    int local[100];
    for (int i = 0; i < 100; i++) local[i] = i;
    return local[idx];
}

int main(int argc, char **argv) {
    (void)argv;
    int v = read_past(argc + 100);
    printf("v=%d\n", v);
    return v;
}
