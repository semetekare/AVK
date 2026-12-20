#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#ifndef N
#define N 1000000
#endif

static float a[N], x[N], y[N], y2[N], c[17];

static double now(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return ts.tv_sec + ts.tv_nsec * 1e-9;
}

static float sum_k1(const float *v, size_t n) {
    float s = 0;
    for (size_t i = 0; i < n; i++) s += v[i];
    return s;
}

static float sum_k2(const float *v, size_t n) {
    float s0 = 0, s1 = 0;
    size_t i = 0;
    for (; i + 1 < n; i += 2) { s0 += v[i]; s1 += v[i + 1]; }
    for (; i < n; i++) s0 += v[i];
    return s0 + s1;
}

static float sum_k4(const float *v, size_t n) {
    float s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    size_t i = 0;
    for (; i + 3 < n; i += 4) {
        s0 += v[i]; s1 += v[i + 1]; s2 += v[i + 2]; s3 += v[i + 3];
    }
    for (; i < n; i++) s0 += v[i];
    return (s0 + s1) + (s2 + s3);
}

static float sum_k8(const float *v, size_t n) {
    float s0 = 0, s1 = 0, s2 = 0, s3 = 0;
    float s4 = 0, s5 = 0, s6 = 0, s7 = 0;
    size_t i = 0;
    for (; i + 7 < n; i += 8) {
        s0 += v[i];     s1 += v[i + 1]; s2 += v[i + 2]; s3 += v[i + 3];
        s4 += v[i + 4]; s5 += v[i + 5]; s6 += v[i + 6]; s7 += v[i + 7];
    }
    for (; i < n; i++) s0 += v[i];
    return ((s0 + s1) + (s2 + s3)) + ((s4 + s5) + (s6 + s7));
}

static float maxdiff(const float *u, const float *v, size_t n) {
    float d = 0.0f;
    for (size_t i = 0; i < n; i++) {
        float e = fabsf(u[i] - v[i]);
        if (!isfinite(e)) return INFINITY;
        if (e > d) d = e;
    }
    return d;
}

static void poly_horner(const float *xx, float *yy, size_t n, const float *cc) {
    for (size_t i = 0; i < n; i++) {
        float p = cc[16];
        for (int k = 15; k >= 0; k--) p = p * xx[i] + cc[k];
        yy[i] = p;
    }
}

static void poly_estrin(const float *xx, float *yy, size_t n, const float *cc) {
    for (size_t i = 0; i < n; i++) {
        float t = xx[i], t2 = t * t, t4 = t2 * t2, t8 = t4 * t4, t16 = t8 * t8;
        float p0 = cc[0] + cc[1] * t;
        float p1 = cc[2] + cc[3] * t;
        float p2 = cc[4] + cc[5] * t;
        float p3 = cc[6] + cc[7] * t;
        float p4 = cc[8] + cc[9] * t;
        float p5 = cc[10] + cc[11] * t;
        float p6 = cc[12] + cc[13] * t;
        float p7 = cc[14] + cc[15] * t;
        float p8 = cc[16];
        float q0 = p0 + p1 * t2, q1 = p2 + p3 * t2, q2 = p4 + p5 * t2;
        float q3 = p6 + p7 * t2, q4 = p8;
        float r0 = q0 + q1 * t4, r1 = q2 + q3 * t4, r2 = q4;
        float s0 = r0 + r1 * t8;
        yy[i] = s0 + r2 * t16;
    }
}

static void poly_horner4(const float *xx, float *yy, size_t n, const float *cc) {
    size_t i = 0;
    for (; i + 3 < n; i += 4) {
        float p0 = cc[16], p1 = cc[16], p2 = cc[16], p3 = cc[16];
        for (int k = 15; k >= 0; k--) {
            p0 = p0 * xx[i] + cc[k];
            p1 = p1 * xx[i + 1] + cc[k];
            p2 = p2 * xx[i + 2] + cc[k];
            p3 = p3 * xx[i + 3] + cc[k];
        }
        yy[i] = p0; yy[i + 1] = p1; yy[i + 2] = p2; yy[i + 3] = p3;
    }
    for (; i < n; i++) {
        float p = cc[16];
        for (int k = 15; k >= 0; k--) p = p * xx[i] + cc[k];
        yy[i] = p;
    }
}

typedef float (*sum_fn)(const float *, size_t);
typedef void (*poly_fn)(const float *, float *, size_t, const float *);

static volatile float sink;

static double median5(double *t) {
    for (int i = 0; i < 5; i++)
        for (int j = i + 1; j < 5; j++)
            if (t[j] < t[i]) { double z = t[i]; t[i] = t[j]; t[j] = z; }
    return t[2];
}

static void bench_sum(const char *name, sum_fn f) {
    double t[5];
    sink = f(a, N);                 /* прогрев, не учитывается */
    for (int r = 0; r < 5; r++) {
        double t0 = now();
        sink = f(a, N);
        t[r] = now() - t0;
    }
    printf("sum  %-4s %8.3f ns/el\n", name, median5(t) * 1e9 / N);
}

static void bench_poly(const char *name, poly_fn f) {
    double t[5];
    float result = 0.0f;

    f(x, y, N, c);                 /* прогрев */
    result = sum_k1(y, N);         /* проверка результата */

    for (int r = 0; r < 5; r++) {
        double t0 = now();
        f(x, y, N, c);
        t[r] = now() - t0;
        result = sum_k1(y, N);     /* контрольная сумма вне замера */
    }
    sink = result;
    printf("poly %-7s %8.3f ns/el, checksum=%g\n",
           name, median5(t) * 1e9 / N, (double)result);
}

int main(void) {
    for (size_t i = 0; i < N; i++) {
        a[i] = (float)(i % 1000) / 1000.0f;
        x[i] = 2.0f * (float)i / (float)N - 1.0f;
    }
    for (int k = 0; k <= 16; k++) c[k] = 1.0f / (float)(k + 1);

    bench_sum("k1", sum_k1);
    bench_sum("k2", sum_k2);
    bench_sum("k4", sum_k4);
    bench_sum("k8", sum_k8);

    bench_poly("horner", poly_horner);
    bench_poly("estrin", poly_estrin);
    bench_poly("horner4", poly_horner4);

    double ref = 0;
    for (size_t i = 0; i < N; i++) ref += a[i];
    sum_fn sums[] = {sum_k1, sum_k2, sum_k4, sum_k8};
    int failed = 0;
    for (int i = 0; i < 4; i++) {
        double err = fabs(sums[i](a, N) - ref);
        printf("k%d: abs error %g\n", 1 << i, err);
        if (!(err <= 1e-6 * ref)) failed = 1;
    }

    poly_horner(x, y, N, c);
    poly_estrin(x, y2, N, c);
    float estrin = maxdiff(y, y2, N);
    poly_horner4(x, y2, N, c);
    float horner4 = maxdiff(y, y2, N);
    printf("maxdiff: estrin %g, horner4 %g\n", estrin, horner4);
    return failed || estrin > 1e-5f || horner4 > 1e-5f;
}
