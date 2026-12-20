/* asan04: обращение к освобожденной памяти.
 *
 * free(p), затем чтение p[0]. Чтение выводится, чтобы компилятор
 * не мог его выбросить.
 */
#include <stdio.h>
#include <stdlib.h>

int main(void)
{
    int *p = malloc(16);

    p[0] = 7;
    free(p);
    printf("%d\n", p[0]);
    return 0;
}
