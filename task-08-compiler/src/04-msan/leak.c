/* leak: утечка памяти (LSan в составе ASan).
 *
 * malloc(10) без free. На -O0 LSan печатает Direct leak of 10 byte(s).
 * На -O1 GCC может убрать ненаблюдаемое выделение целиком, тогда LSan
 * молчит.
 */
#include <stdlib.h>

int main(void)
{
    char *p = malloc(10);

    p[0] = 'x';
    return 0;
}
