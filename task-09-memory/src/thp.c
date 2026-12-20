// Сколько памяти массива легло в прозрачные огромные страницы.
// Сборка: gcc -O2 -std=c17 src/thp.c -o thp
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static long smaps_value(const char *key) {
    FILE *f = fopen("/proc/self/smaps_rollup", "r");
    if (!f) return -1;
    char line[256];
    long v = -1;
    while (fgets(line, sizeof line, f)) {
        if (strncmp(line, key, strlen(key)) == 0) {
            sscanf(line + strlen(key), "%ld", &v);
            break;
        }
    }
    fclose(f);
    return v;
}

int main(int argc, char **argv) {
    if (argc < 2) {
        fprintf(stderr, "usage: %s bytes\n", argv[0]);
        return 2;
    }
    size_t bytes = strtoull(argv[1], NULL, 0);
    char *p = malloc(bytes);
    if (!p) {
        fprintf(stderr, "malloc failed\n");
        return 1;
    }
    // По одной записи на страницу: массив размечен, страницы реально выделены.
    for (size_t i = 0; i < bytes; i += 4096) p[i] = 1;
    long rss = smaps_value("Rss:");
    long huge = smaps_value("AnonHugePages:");
    printf("%zu,%ld,%ld,%.1f\n", bytes, huge, rss,
           bytes ? 100.0 * (double)huge * 1024.0 / (double)bytes : 0.0);
    free(p);
    return 0;
}
