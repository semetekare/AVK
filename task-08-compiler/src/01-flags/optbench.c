#define _POSIX_C_SOURCE 199309L

#include <stdint.h>
#include <stdio.h>
#include <time.h>

#define N 1000000

int32_t a[N];
int32_t b[N];
int32_t c[N];

__attribute__((noinline))
void add_arrays(int32_t *x, const int32_t *y, const int32_t *z, size_t n)
{
    for (size_t i = 0; i < n; i++)
        x[i] = y[i] + z[i];
}

static double now_ns(void)
{
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (double)ts.tv_sec * 1e9 + (double)ts.tv_nsec;
}

static void sort5(double *v)
{
    for (int i = 1; i < 5; i++) {
        double key = v[i];
        int j = i - 1;
        while (j >= 0 && v[j] > key) {
            v[j + 1] = v[j];
            j--;
        }
        v[j + 1] = key;
    }
}

int main(void)
{
    for (size_t i = 0; i < N; i++) {
        b[i] = (int32_t)(i % 1000);
        c[i] = (int32_t)((i * 3) % 1000);
    }

    double t_ms[5];
    volatile int32_t sink = 0;

    /* Прогрев: страницы bss отображены, но при первом проходе еще идут
       page fault на каждую страницу, плюс кэш холодный. Без прогрева
       первый прогон выбивается из остальных, и медиана пяти едет. */
    add_arrays(a, b, c, N);
    sink = a[N - 1];

    for (int run = 0; run < 5; run++) {
        double t0 = now_ns();
        add_arrays(a, b, c, N);
        double t1 = now_ns();
        sink = a[N - 1];
        t_ms[run] = (t1 - t0) / 1e6;
        fprintf(stderr, "run %d: %.6f ms (%.6f ns/elem)\n",
                run + 1, t_ms[run], t_ms[run] * 1e6 / (double)N);
    }

    double sorted[5];
    for (int i = 0; i < 5; i++)
        sorted[i] = t_ms[i];
    sort5(sorted);

    double median_ms = sorted[2];
    double min_ms = sorted[0];
    double max_ms = sorted[4];
    double ns_per_elem = median_ms * 1e6 / (double)N;

    printf("ns_per_elem=%.4f\n", ns_per_elem);
    printf("n=%d runs=5 median_ms=%.6f min_ms=%.6f max_ms=%.6f check=%d\n",
           N, median_ms, min_ms, max_ms, (int)sink);
    return 0;
}
