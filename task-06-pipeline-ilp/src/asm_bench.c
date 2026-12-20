#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#define REP16(s) s; s; s; s; s; s; s; s; s; s; s; s; s; s; s; s

static uint64_t lat_imul(uint64_t x, long n) {
    for (long i = 0; i < n; i++) {
        REP16(__asm__ volatile("imul %0, %0" : "+r"(x)));
    }
    return x;
}

static uint64_t tp_imul(long n) {
    uint64_t x0 = 1, x1 = 2, x2 = 3, x3 = 4;
    uint64_t x4 = 5, x5 = 6, x6 = 7, x7 = 8;
    for (long i = 0; i < n; i++) {
        __asm__ volatile("imul %0, %0" : "+r"(x0));
        __asm__ volatile("imul %0, %0" : "+r"(x1));
        __asm__ volatile("imul %0, %0" : "+r"(x2));
        __asm__ volatile("imul %0, %0" : "+r"(x3));
        __asm__ volatile("imul %0, %0" : "+r"(x4));
        __asm__ volatile("imul %0, %0" : "+r"(x5));
        __asm__ volatile("imul %0, %0" : "+r"(x6));
        __asm__ volatile("imul %0, %0" : "+r"(x7));
        __asm__ volatile("imul %0, %0" : "+r"(x0));
        __asm__ volatile("imul %0, %0" : "+r"(x1));
        __asm__ volatile("imul %0, %0" : "+r"(x2));
        __asm__ volatile("imul %0, %0" : "+r"(x3));
        __asm__ volatile("imul %0, %0" : "+r"(x4));
        __asm__ volatile("imul %0, %0" : "+r"(x5));
        __asm__ volatile("imul %0, %0" : "+r"(x6));
        __asm__ volatile("imul %0, %0" : "+r"(x7));
    }
    return x0 ^ x1 ^ x2 ^ x3 ^ x4 ^ x5 ^ x6 ^ x7;
}

int main(int argc, char **argv) {
    long n = argc > 1 ? atol(argv[1]) : 1000000;
    int mode = argc > 2 ? atoi(argv[2]) : 0;   /* 1 - lat, 2 - tp */
    uint64_t r = 0;
    if (mode != 2) r ^= lat_imul(3, n);
    if (mode != 1) r ^= tp_imul(n);
    printf("%llu\n", (unsigned long long)r);
    return 0;
}
