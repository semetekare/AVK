/* Диспетчер режимов: ./bench <a|b|c|d|e|f|check> [опции].
 *
 * Точки входа объявлены слабыми, поэтому бинарник собирается и тогда, когда
 * готова только часть файлов. Отсутствующий режим отвечает понятной ошибкой.
 */
#include "bench.h"

struct mode {
    const char *name;
    int (*fn)(int, char **);
};

static const struct mode modes[] = {
    {"a", part_a_run},
    {"b", part_b_run},
    {"c", part_c_run},
    {"d", part_d_run},
    {"e", part_e_run},
    {"f", part_f_run},
    {"check", bench_check_run},
};

int main(int argc, char **argv)
{
    if (argc < 2) {
        fprintf(stderr,
                "usage: %s <a|b|c|d|e|f|check> [--option value]\n",
                argv[0]);
        return 2;
    }

    for (size_t i = 0; i < sizeof modes / sizeof modes[0]; i++) {
        if (strcmp(argv[1], modes[i].name) != 0)
            continue;
        if (!modes[i].fn) {
            fprintf(stderr, "bench: mode '%s' is not built\n", argv[1]);
            return 2;
        }
        /* Часть видит свой режим как argv[0], опции начинаются с argv[1]. */
        return modes[i].fn(argc - 1, argv + 1);
    }

    fprintf(stderr, "bench: unknown mode '%s'\n", argv[1]);
    return 2;
}
