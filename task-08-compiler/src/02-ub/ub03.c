#include <stddef.h>
#include <stdio.h>

/* Случай 3: число сдвига не меньше ширины типа. */
static size_t h(size_t x)
{
    return x << 64;
}

int main(void)
{
    size_t r = h(1);
    printf("h(1) = %zu\n", r);
    return 0;
}
