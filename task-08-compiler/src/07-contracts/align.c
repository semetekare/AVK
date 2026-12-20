/* Часть 7, контракт 2: __builtin_assume_aligned(p, 32).
 * Доступ к float идет в отдельных noinline-функциях: иначе компилятор
 * свернул бы его в main и санитайзер мог промолчать.
 *
 * Сборка (нужен -O3, на -O2 цикл не векторизуется):
 *   gcc -O3 align.c -o align
 *   gcc -O3 -g -fsanitize=alignment align.c -o align_ubsan_align
 *   gcc -O3 -g -fsanitize=undefined align.c -o align_ubsan
 *
 * copy8     - цикл по float с обещанием выравнивания 32, в ассемблере movaps;
 * copy8_plain - тот же цикл без обещания, в ассемблере movups;
 * copy32    - копия 32 байт вектором, обещание выравнивания 32, movaps.
 *
 * Смещение адреса задается argv в байтах, по умолчанию 4 (buf + 1 для float):
 *   ./align      адрес кратен 4, но не 32, movaps падает по SIGSEGV;
 *   ./align 1    адрес не кратен 4, UBSan ловит обращение к float.
 */
#include <stdio.h>
#include <stdlib.h>

typedef float v8f __attribute__((vector_size(32)));

__attribute__((noinline)) void copy8(float *dst, const float *src) {
    dst = __builtin_assume_aligned(dst, 32);
    src = __builtin_assume_aligned(src, 32);
    for (int i = 0; i < 8; i++) dst[i] = src[i];
}

__attribute__((noinline)) void copy8_plain(float *dst, const float *src) {
    for (int i = 0; i < 8; i++) dst[i] = src[i];
}

__attribute__((noinline)) void copy32(float *dst, const float *src) {
    v8f *d = __builtin_assume_aligned(dst, 32);
    const v8f *s = __builtin_assume_aligned(src, 32);
    *d = *s;
}

static void mark(const char *what) {
    printf("call %s\n", what);
    fflush(stdout);
}

int main(int argc, char **argv) {
    size_t off = (argc > 1) ? (size_t)strtoul(argv[1], NULL, 10) : 4;
    float *a = malloc(64);
    float *b = malloc(64);
    if (!a || !b) return 1;
    for (int i = 0; i < 16; i++) {
        a[i] = (float)i;
        b[i] = 0.0f;
    }
    float *mis = (float *)((char *)b + off);
    printf("off=%zu b=%p mis=%p (mis %% 32 = %zu)\n", off, (void *)b,
           (void *)mis, (size_t)((unsigned long)mis % 32));

    mark("copy8_plain");
    copy8_plain(mis, a);
    printf("copy8_plain: mis[0]=%f mis[7]=%f\n", mis[0], mis[7]);
    fflush(stdout);

    mark("copy8");
    copy8(mis, a);
    printf("copy8: mis[0]=%f mis[7]=%f\n", mis[0], mis[7]);
    fflush(stdout);

    mark("copy32");
    copy32(mis, a);
    printf("copy32: mis[0]=%f mis[7]=%f\n", mis[0], mis[7]);
    fflush(stdout);

    free(a);
    free(b);
    return 0;
}
