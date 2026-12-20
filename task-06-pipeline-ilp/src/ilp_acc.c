/* Отдельные накопители, чтобы не измерять обращение к массиву на стеке. */
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#ifndef N
#define N 8192
#endif

static float a[N];

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

#define SUM_FN(K)                                                             \
    static float sum_k##K(const float *v, size_t n) {                         \
        float s0 = 0, s1 = 0, s2 = 0, s3 = 0, s4 = 0, s5 = 0, s6 = 0, s7 = 0; \
        float s8 = 0, s9 = 0, s10 = 0, s11 = 0;                               \
        float s12 = 0, s13 = 0, s14 = 0, s15 = 0;                             \
        size_t i = 0;                                                         \
        for (; i + (K) <= n; i += (K)) {                                      \
            s0 += v[i + 0];                                                   \
            if (K > 1)  s1 += v[i + 1];                                       \
            if (K > 2)  s2 += v[i + 2];                                       \
            if (K > 3)  s3 += v[i + 3];                                       \
            if (K > 4)  s4 += v[i + 4];                                       \
            if (K > 5)  s5 += v[i + 5];                                       \
            if (K > 6)  s6 += v[i + 6];                                       \
            if (K > 7)  s7 += v[i + 7];                                       \
            if (K > 8)  s8 += v[i + 8];                                       \
            if (K > 9)  s9 += v[i + 9];                                       \
            if (K > 10) s10 += v[i + 10];                                     \
            if (K > 11) s11 += v[i + 11];                                     \
            if (K > 12) s12 += v[i + 12];                                     \
            if (K > 13) s13 += v[i + 13];                                     \
            if (K > 14) s14 += v[i + 14];                                     \
            if (K > 15) s15 += v[i + 15];                                     \
        }                                                                     \
        for (; i < n; i++) s0 += v[i];                                        \
        return ((((s0 + s1) + (s2 + s3)) + ((s4 + s5) + (s6 + s7))) +         \
                (((s8 + s9) + (s10 + s11)) + ((s12 + s13) + (s14 + s15))));   \
    }

SUM_FN(3)
SUM_FN(5)
SUM_FN(6)
SUM_FN(7)
SUM_FN(8)
SUM_FN(12)
SUM_FN(16)

typedef float (*sum_fn)(const float *, size_t);

static volatile float sink;

static double median5(double *t) {
    for (int i = 0; i < 5; i++)
        for (int j = i + 1; j < 5; j++)
            if (t[j] < t[i]) { double z = t[i]; t[i] = t[j]; t[j] = z; }
    return t[2];
}

static void bench(int k, sum_fn f) {
    double t[5];
    sink = f(a, N);
    for (int r = 0; r < 5; r++) {
        double t0 = now();
        sink = f(a, N);
        t[r] = now() - t0;
    }
    printf("acc %2d %8.3f ns/el\n", k, median5(t) * 1e9 / N);
}

int main(void) {
    for (size_t i = 0; i < N; i++) a[i] = (float)(i % 1000) / 1000.0f;
    bench(3, sum_k3);
    bench(5, sum_k5);
    bench(6, sum_k6);
    bench(7, sum_k7);
    bench(8, sum_k8);
    bench(12, sum_k12);
    bench(16, sum_k16);
    return 0;
}
