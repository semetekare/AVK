#include <stdio.h>

/* Случай 7: чтение локальной переменной без инициализации. */
static int uninitialized(void)
{
    int x;
    return x;
}

int main(void)
{
    printf("uninitialized() = %d\n", uninitialized());
    return 0;
}
