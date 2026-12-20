/* asan03: чтение за границей глобального массива.
 *
 * Глобальный int a[100], читается a[argc + 100].
 */
#include <stdio.h>

int a[100];

int main(int argc, char **argv)
{
    a[0] = argc;
    int v = a[argc + 100];
    printf("%d %s\n", v, argv[0]);
    return 0;
}
