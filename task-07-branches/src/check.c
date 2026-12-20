/* Режим check: собирает --check всех собранных частей в один поток.
 *
 * Части печатают строки `check <part> <name> <16hex>`; scripts/check.sh
 * сравнивает результат с tests/expected.txt.
 */
#include "bench.h"

static int call(int (*fn)(int, char **), const char *name)
{
    if (!fn) {
        fprintf(stderr, "check: part %s is not built\n", name);
        return 1;
    }
    char *argv[2] = {(char *)name, (char *)"--check"};
    return fn(2, argv);
}

int bench_check_run(int argc, char **argv)
{
    (void)argc;
    (void)argv;
    int rc = 0;
    rc |= call(part_a_run, "a");
    rc |= call(part_b_run, "b");
    rc |= call(part_c_run, "c");
    rc |= call(part_d_run, "d");
    rc |= call(part_e_run, "e");
    rc |= call(part_f_run, "f");
    return rc;
}
