#include <limits.h>
#include <stdio.h>

/* Случай 1: знаковое переполнение при x + 1. */
static int f(int x)
{
    return x + 1 > x;
}

int main(void)
{
    int r = f(INT_MAX);
    printf("f(INT_MAX) = %d\n", r);
    return 0;
}
