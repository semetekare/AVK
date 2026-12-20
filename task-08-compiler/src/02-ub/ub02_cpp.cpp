#include <cstdio>

/* Тот же сдвиг, что в ub02.c, но собран как C++20. */
static int g(int x)
{
    return x << 8;
}

int main()
{
    int r = g(-1);
    std::printf("g(-1) = %d\n", r);
    return 0;
}
