#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <inttypes.h>
#include <math.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

/* Reference, timed naive method, and Strassen leaf share this i-k-j kernel.
 * Row strides let the same kernel multiply contiguous blocks or quadrant views. */
static void naive(size_t n,
                  const double *a, size_t as, const double *b, size_t bs,
                  double *restrict c, size_t cs)
{
    for (size_t i = 0; i < n; ++i) {
        const double *ar = a + i * as;
        double *cr = c + i * cs;
        for (size_t j = 0; j < n; ++j)
            cr[j] = 0.0;
        for (size_t k = 0; k < n; ++k) {
            const double aik = ar[k];
            const double *br = b + k * bs;
            for (size_t j = 0; j < n; ++j)
                cr[j] += aik * br[j];
        }
    }
}

static void combine(size_t n, double *out,
                    const double *a, size_t as, const double *b, size_t bs,
                    bool subtract)
{
    for (size_t i = 0; i < n; ++i)
        for (size_t j = 0; j < n; ++j)
            out[i * n + j] = subtract ? a[i * as + j] - b[i * bs + j]
                                      : a[i * as + j] + b[i * bs + j];
}

enum update { ASSIGN, ADD, SUBTRACT };

static void update_block(size_t n, double *dst, size_t stride,
                         const double *product, enum update op)
{
    for (size_t i = 0; i < n; ++i) {
        double *d = dst + i * stride;
        const double *p = product + i * n;
        for (size_t j = 0; j < n; ++j) {
            if (op == ASSIGN)
                d[j] = p[j];
            else if (op == ADD)
                d[j] += p[j];
            else
                d[j] -= p[j];
        }
    }
}

/* n is a power of two with n*n*sizeof(double) representable. Returns false
 * on allocation failure. External linkage keeps a named assembly entry point. */
bool strassen(size_t n, size_t cutoff,
              const double *a, size_t as, const double *b, size_t bs,
              double *c, size_t cs)
{
    if (n <= cutoff || n == 1) {
        naive(n, a, as, b, bs, c, cs);
        return true;
    }

    const size_t m = n / 2;
    const size_t area = m * m;
    /* Two contiguous operand buffers and one reusable product. The current
     * level keeps these live while the next level allocates its own scratch. */
    double *scratch = malloc(3 * area * sizeof *scratch);
    if (!scratch)
        return false;
    double *x = scratch, *y = x + area, *p = y + area;
    const double *a11 = a, *a12 = a + m, *a21 = a + m * as, *a22 = a21 + m;
    const double *b11 = b, *b12 = b + m, *b21 = b + m * bs, *b22 = b21 + m;
    double *c11 = c, *c12 = c + m, *c21 = c + m * cs, *c22 = c21 + m;

    /* M1 = (A11 + A22)(B11 + B22) */
    combine(m, x, a11, as, a22, as, false);
    combine(m, y, b11, bs, b22, bs, false);
    if (!strassen(m, cutoff, x, m, y, m, p, m))
        goto failed;
    update_block(m, c11, cs, p, ASSIGN);
    update_block(m, c22, cs, p, ASSIGN);

    /* M2 = (A21 + A22)B11 */
    combine(m, x, a21, as, a22, as, false);
    if (!strassen(m, cutoff, x, m, b11, bs, p, m))
        goto failed;
    update_block(m, c21, cs, p, ASSIGN);
    update_block(m, c22, cs, p, SUBTRACT);

    /* M3 = A11(B12 - B22) */
    combine(m, y, b12, bs, b22, bs, true);
    if (!strassen(m, cutoff, a11, as, y, m, p, m))
        goto failed;
    update_block(m, c12, cs, p, ASSIGN);
    update_block(m, c22, cs, p, ADD);

    /* M4 = A22(B21 - B11) */
    combine(m, y, b21, bs, b11, bs, true);
    if (!strassen(m, cutoff, a22, as, y, m, p, m))
        goto failed;
    update_block(m, c11, cs, p, ADD);
    update_block(m, c21, cs, p, ADD);

    /* M5 = (A11 + A12)B22 */
    combine(m, x, a11, as, a12, as, false);
    if (!strassen(m, cutoff, x, m, b22, bs, p, m))
        goto failed;
    update_block(m, c11, cs, p, SUBTRACT);
    update_block(m, c12, cs, p, ADD);

    /* M6 = (A21 - A11)(B11 + B12) */
    combine(m, x, a21, as, a11, as, true);
    combine(m, y, b11, bs, b12, bs, false);
    if (!strassen(m, cutoff, x, m, y, m, p, m))
        goto failed;
    update_block(m, c22, cs, p, ADD);

    /* M7 = (A12 - A22)(B21 + B22) */
    combine(m, x, a12, as, a22, as, true);
    combine(m, y, b21, bs, b22, bs, false);
    if (!strassen(m, cutoff, x, m, y, m, p, m))
        goto failed;
    update_block(m, c11, cs, p, ADD);

    free(scratch);
    return true;

failed:
    free(scratch);
    return false;
}

static double maxdiff(size_t n, size_t stride,
                      const double *out, const double *ref)
{
    double max = 0.0;
    for (size_t i = 0; i < n; ++i)
        for (size_t j = 0; j < n; ++j) {
            const size_t index = i * stride + j;
            const double diff = fabs(out[index] - ref[index]);
            if (!isfinite(diff))
                return INFINITY;
            if (diff > max)
                max = diff;
        }
    return max;
}

static bool bench(size_t n, size_t cutoff, size_t runs)
{
    size_t padded = 1;
    while (padded < n && padded <= SIZE_MAX / 2)
        padded *= 2;
    if (padded < n || padded > SIZE_MAX / sizeof(double) / padded) {
        fprintf(stderr, "matrix size too large: %zu\n", n);
        return false;
    }
    const size_t count = padded * padded;
    double *a = malloc(count * sizeof *a), *b = malloc(count * sizeof *b);
    double *out = malloc(count * sizeof *out), *ref = malloc(count * sizeof *ref);
    bool ok = false;
    if (!a || !b || !out || !ref) {
        fprintf(stderr, "could not allocate matrices for n=%zu\n", n);
        goto done;
    }

    srand(42);
    for (size_t i = 0; i < padded; ++i)
        for (size_t j = 0; j < padded; ++j) {
            const size_t index = i * padded + j;
            if (i < n && j < n) {
                a[index] = (double)rand() / RAND_MAX;
                b[index] = (double)rand() / RAND_MAX;
            } else {
                a[index] = 0.0;
                b[index] = 0.0;
            }
        }
    /* Reference and an untimed Strassen call also warm both methods. */
    naive(n, a, padded, b, padded, ref, padded);
    if (!strassen(padded, cutoff, a, padded, b, padded, out, padded)) {
        fprintf(stderr, "could not allocate Strassen scratch for n=%zu\n", n);
        goto done;
    }

    for (size_t run = 0; run < runs; ++run) {
        double seconds[2], errors[2];
        /* Alternate which method runs first. Keep CSV row order fixed. */
        for (size_t m = 0; m < 2; ++m) {
            const size_t method = m ^ (run & 1);
            struct timespec start, end;
            if (clock_gettime(CLOCK_MONOTONIC, &start) != 0) {
                perror("clock_gettime");
                goto done;
            }
            if (method == 0) {
                naive(n, a, padded, b, padded, out, padded);
            } else if (!strassen(padded, cutoff, a, padded, b, padded, out, padded)) {
                fprintf(stderr, "could not allocate Strassen scratch for n=%zu\n", n);
                goto done;
            }
            if (clock_gettime(CLOCK_MONOTONIC, &end) != 0) {
                perror("clock_gettime");
                goto done;
            }
            seconds[method] = (double)(end.tv_sec - start.tv_sec)
                            + (end.tv_nsec - start.tv_nsec) * 1e-9;
            errors[method] = maxdiff(n, padded, out, ref);
        }
        for (size_t method = 0; method < 2; ++method) {
            const char *name = method ? "strassen" : "naive";
            const double t = seconds[method], diff = errors[method];
            /* Effective (classical-work-equivalent) GFLOPS, not Strassen's
             * executed operation count; use the unpadded problem size. */
            const double gflops = t > 0.0 ? 2.0 * n * n * n / t / 1e9 : 0.0;
            printf("%zu,%s,%zu,%.9f,%.6f,%.9e\n", n, name, run + 1, t, gflops, diff);
            if (diff >= 1e-6) {
                fprintf(stderr, "%s failed for n=%zu, run=%zu: maxdiff=%.9e\n",
                        name, n, run + 1, diff);
                goto done;
            }
        }
    }
    ok = true;

done:
    free(ref);
    free(out);
    free(b);
    free(a);
    return ok;
}

static bool parse_positive(const char *text, size_t *out)
{
    if (*text < '0' || *text > '9')
        return false;
    char *end;
    errno = 0;
    const uintmax_t value = strtoumax(text, &end, 10);
    if (errno == ERANGE || *end || value == 0 || value > SIZE_MAX)
        return false;
    *out = (size_t)value;
    return true;
}

static void usage(FILE *stream, const char *prog)
{
    fprintf(stream, "usage: %s [--cutoff N] [--runs N] [SIZE ...]\n"
                    "defaults: --cutoff 64 --runs 5 128 256 512 1024\n", prog);
}

int main(int argc, char **argv)
{
    const size_t defaults[] = {128, 256, 512, 1024};
    size_t cutoff = 64, runs = 5;
    int i = 1;
    while (i < argc && argv[i][0] == '-') {
        const char *option = argv[i++];
        if (strcmp(option, "--help") == 0) {
            usage(stdout, argv[0]);
            return EXIT_SUCCESS;
        }
        size_t *value = NULL;
        if (strcmp(option, "--cutoff") == 0)
            value = &cutoff;
        else if (strcmp(option, "--runs") == 0)
            value = &runs;
        if (!value || i == argc || !parse_positive(argv[i++], value)) {
            fprintf(stderr, "invalid option or value: %s\n", option);
            usage(stderr, argv[0]);
            return EXIT_FAILURE;
        }
    }
    for (int j = i; j < argc; ++j) {
        size_t n;
        if (!parse_positive(argv[j], &n)) {
            fprintf(stderr, "invalid matrix size: %s\n", argv[j]);
            return EXIT_FAILURE;
        }
    }

    puts("n,method,run,seconds,gflops,maxdiff");
    if (i == argc) {
        for (size_t j = 0; j < sizeof defaults / sizeof defaults[0]; ++j)
            if (!bench(defaults[j], cutoff, runs))
                return EXIT_FAILURE;
    } else {
        for (; i < argc; ++i) {
            size_t n;
            if (!parse_positive(argv[i], &n) || !bench(n, cutoff, runs))
                return EXIT_FAILURE;
        }
    }
    return fflush(stdout) == 0 ? EXIT_SUCCESS : EXIT_FAILURE;
}
