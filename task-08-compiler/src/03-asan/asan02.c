/* asan02: чтение за границей локального массива.
 *
 * local[100] на стеке, читается local[argc + 100].
 * При argc = 1 индекс 101, адрес на 4 байта за последним элементом.
 */
#include <stdio.h>

int main(int argc, char **argv)
{
    int local[100];

    local[0] = argc;
    int v = local[argc + 100];
    printf("%d %s\n", v, argv[0]);
    return 0;
}
