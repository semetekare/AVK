#include <stdio.h>

/* Случай 2: сдвиг влево отрицательного значения. */
static int g(int x)
{
    return x << 8;
}

int main(void)
{
    int r = g(-1);
    printf("g(-1) = %d\n", r);
    return 0;
}
