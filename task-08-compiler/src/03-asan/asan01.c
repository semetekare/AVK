/* asan01: запись за границей heap-блока.
 *
 * malloc(16), запись p[24] (смещение 24 при регионе 16 байт), затем free.
 * На -O0 запись остается в коде, ASan видит heap-buffer-overflow.
 * На -O1 GCC удаляет ненаблюдаемую запись до инструментирования,
 * поэтому ASan молчит.
 */
#include <stdlib.h>

int main(void)
{
    char *p = malloc(16);

    p[24] = 'x';
    free(p);
    return 0;
}
