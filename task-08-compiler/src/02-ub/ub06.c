#include <stdio.h>

/* Случай 6: запись через int * и short * в один объект, нарушение
   правил алиасинга (strict aliasing). */
static int foo(int *x, short *y)
{
    *x = 5;
    *y = 10;
    return *x;
}

int main(void)
{
    int i = 0;
    int r = foo(&i, (short *)&i);
    printf("foo(&i, (short *)&i) = %d, i = %d\n", r, i);
    return 0;
}
