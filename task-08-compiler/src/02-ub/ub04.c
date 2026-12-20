#include <stdio.h>

/* Случай 4: разыменование p, затем проверка p == NULL. */
static int deref_then_check(int *p)
{
    int v = *p;
    if (p == NULL)
        return -1;
    return v;
}

int main(void)
{
    int r = deref_then_check(NULL);
    printf("deref_then_check(NULL) = %d\n", r);
    return 0;
}
