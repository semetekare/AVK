#include <stdio.h>

/* Случай 5: цикл i <= 10 читает elements[10] за границей массива. */
static int elements[10] = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};

static int contains(int x)
{
    for (int i = 0; i <= 10; i++) {
        if (elements[i] == x)
            return 1;
    }
    return 0;
}

int main(void)
{
    int r = contains(42);
    printf("contains(42) = %d\n", r);
    return 0;
}
