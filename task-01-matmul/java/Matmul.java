// Умножение матриц: шесть порядков циклов плюс попытки ускорения.
//
// Запуск:
//   javac Matmul.java && java Matmul check   - проверка на целочисленных данных
//   java Matmul bench                        - замеры, CSV в stdout
//
// Матрицы квадратные, n x n. Порядок в имени метода - порядок циклов:
// ijk значит for i: for j: for k.

public class Matmul {

    static double[][] zeros(int n) {
        double[][] m = new double[n][n];
        return m; // new double[n][n] уже заполнен нулями
    }

    static void mulIjk(double[][] a, double[][] b, double[][] c, int n) {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++) {
                double s = 0.0;
                for (int k = 0; k < n; k++)
                    s += a[i][k] * b[k][j];
                c[i][j] = s;
            }
    }

    static void mulIkj(double[][] a, double[][] b, double[][] c, int n) {
        // k внутри i, j снаружи: строка b[k] идет по памяти подряд.
        for (int i = 0; i < n; i++)
            for (int k = 0; k < n; k++) {
                double z = a[i][k];
                double[] bk = b[k];
                double[] ci = c[i];
                for (int j = 0; j < n; j++)
                    ci[j] += z * bk[j];
            }
    }

    static void mulJik(double[][] a, double[][] b, double[][] c, int n) {
        for (int j = 0; j < n; j++)
            for (int i = 0; i < n; i++) {
                double s = 0.0;
                for (int k = 0; k < n; k++)
                    s += a[i][k] * b[k][j];
                c[i][j] = s;
            }
    }

    static void mulJki(double[][] a, double[][] b, double[][] c, int n) {
        // j снаружи: по b и по c идем столбцами, то есть с шагом в строку.
        for (int j = 0; j < n; j++)
            for (int k = 0; k < n; k++) {
                double z = b[k][j];
                for (int i = 0; i < n; i++)
                    c[i][j] += a[i][k] * z;
            }
    }

    static void mulKij(double[][] a, double[][] b, double[][] c, int n) {
        for (int k = 0; k < n; k++) {
            double[] bk = b[k];
            for (int i = 0; i < n; i++) {
                double z = a[i][k];
                double[] ci = c[i];
                for (int j = 0; j < n; j++)
                    ci[j] += z * bk[j];
            }
        }
    }

    static void mulKji(double[][] a, double[][] b, double[][] c, int n) {
        for (int k = 0; k < n; k++) {
            double[] bk = b[k];
            for (int j = 0; j < n; j++) {
                double z = bk[j];
                for (int i = 0; i < n; i++)
                    c[i][j] += a[i][k] * z;
            }
        }
    }

    // --- ускорение: плоский массив и транспонированная B ---

    static double[] flatten(double[][] m, int n) {
        double[] f = new double[n * n];
        for (int i = 0; i < n; i++)
            System.arraycopy(m[i], 0, f, i * n, n);
        return f;
    }

    static double[] mulFlatIkj(double[] a, double[] b, int n) {
        // Тот же ikj, но в плоском массиве: индексы считаются руками,
        // зато нет двойной разыменовки double[][], как в двумерном варианте.
        double[] c = new double[n * n];
        for (int i = 0; i < n; i++) {
            int row = i * n;
            for (int k = 0; k < n; k++) {
                double z = a[row + k];
                int brow = k * n;
                for (int j = 0; j < n; j++)
                    c[row + j] += z * b[brow + j];
            }
        }
        return c;
    }

    // bt[j*n+i] = b[i][j]: столбцы B становятся строками.
    static double[] transpose(double[] b, int n) {
        double[] bt = new double[n * n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                bt[j * n + i] = b[i * n + j];
        return bt;
    }

    // c[i][j] = скалярное произведение строки a[i] и строки bt[j].
    // Оба слагаемых читаются подряд, сумма накапливается в одной переменной.
    static double[] mulFlatDot(double[] a, double[] bt, int n) {
        double[] c = new double[n * n];
        for (int i = 0; i < n; i++) {
            int arow = i * n;
            int crow = i * n;
            for (int j = 0; j < n; j++) {
                int brow = j * n;
                double s = 0.0;
                for (int k = 0; k < n; k++)
                    s += a[arow + k] * bt[brow + k];
                c[crow + j] = s;
            }
        }
        return c;
    }

    // Блочный вариант: пока блок bt[k][j] (block x block) в L1, гоним по нему все i.
    static double[] mulFlatTiled(double[] a, double[] b, int n, int block) {
        double[] c = new double[n * n];
        for (int k0 = 0; k0 < n; k0 += block) {
            int k1 = Math.min(k0 + block, n);
            for (int i0 = 0; i0 < n; i0 += block) {
                int i1 = Math.min(i0 + block, n);
                for (int i = i0; i < i1; i++) {
                    int row = i * n;
                    for (int k = k0; k < k1; k++) {
                        double z = a[row + k];
                        int brow = k * n;
                        for (int j = 0; j < n; j++)
                            c[row + j] += z * b[brow + j];
                    }
                }
            }
        }
        return c;
    }

    // Блочный ikj в двумерном виде. Отдельно от плоского варианта:
    // плоский массив отключает SuperWord (см. отчет), и сравнивать
    // блочность на нем было бы нечестно.
    static void mulTiled2d(double[][] a, double[][] b, double[][] c, int n, int block) {
        for (int i0 = 0; i0 < n; i0 += block) {
            int i1 = Math.min(i0 + block, n);
            for (int k0 = 0; k0 < n; k0 += block) {
                int k1 = Math.min(k0 + block, n);
                for (int i = i0; i < i1; i++) {
                    double[] ci = c[i];
                    double[] ai = a[i];
                    for (int k = k0; k < k1; k++) {
                        double z = ai[k];
                        double[] bk = b[k];
                        for (int j = 0; j < n; j++)
                            ci[j] += z * bk[j];
                    }
                }
            }
        }
    }

    // --- параллельный вариант: строки C делятся между потоками ---

    static void mulParallel(double[][] a, double[][] b, double[][] c, int n,
                            java.util.concurrent.ExecutorService pool, int threads) {
        java.util.concurrent.CountDownLatch done = new java.util.concurrent.CountDownLatch(threads);
        int chunk = (n + threads - 1) / threads;
        for (int t = 0; t < threads; t++) {
            final int i0 = t * chunk;
            final int i1 = Math.min(i0 + chunk, n);
            if (i0 >= i1) { done.countDown(); continue; }
            pool.submit(() -> {
                try {
                    for (int i = i0; i < i1; i++) {
                        double[] ci = c[i];
                        double[] ai = a[i];
                        for (int k = 0; k < n; k++) {
                            double z = ai[k];
                            double[] bk = b[k];
                            for (int j = 0; j < n; j++)
                                ci[j] += z * bk[j];
                        }
                    }
                } finally {
                    done.countDown();
                }
            });
        }
        try {
            done.await();
        } catch (InterruptedException e) {
            throw new RuntimeException(e);
        }
    }

    // --- проверка и замеры ---

    static double[][] testA(int n) {
        double[][] m = new double[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                m[i][j] = (i * 7 + j * 3) % 10; // целые, чтобы результат был точным
        return m;
    }

    static double[][] testB(int n) {
        double[][] m = new double[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                m[i][j] = (i * 5 + j * 11) % 10;
        return m;
    }

    static double checksum(double[][] m, int n) {
        double s = 0.0;
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                s += m[i][j];
        return s;
    }

    static double[][] randomMatrix(int n, java.util.Random rnd) {
        double[][] m = new double[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                m[i][j] = rnd.nextDouble();
        return m;
    }

    public static void main(String[] args) {
        // Без этого printf в русской локали пишет 0,123456 и ломает CSV.
        java.util.Locale.setDefault(java.util.Locale.ROOT);

        String mode = args.length > 0 ? args[0] : "bench";

        if (mode.equals("sweep")) {
            sweep();
            return;
        }

        if (mode.equals("check")) {
            int n = 16;
            double[][] a = testA(n), b = testB(n);
            double[][] c = zeros(n);
            mulIjk(a, b, c, n);
            System.out.printf("ijk  sum=%.1f c77=%.1f%n", checksum(c, n), c[7][7]);
            mulIkj(a, b, c = zeros(n), n);
            System.out.printf("ikj  sum=%.1f c77=%.1f%n", checksum(c, n), c[7][7]);
            mulJik(a, b, c = zeros(n), n);
            System.out.printf("jik  sum=%.1f c77=%.1f%n", checksum(c, n), c[7][7]);
            mulJki(a, b, c = zeros(n), n);
            System.out.printf("jki  sum=%.1f c77=%.1f%n", checksum(c, n), c[7][7]);
            mulKij(a, b, c = zeros(n), n);
            System.out.printf("kij  sum=%.1f c77=%.1f%n", checksum(c, n), c[7][7]);
            mulKji(a, b, c = zeros(n), n);
            System.out.printf("kji  sum=%.1f c77=%.1f%n", checksum(c, n), c[7][7]);

            double[] af = flatten(a, n), bf = flatten(b, n);
            double[] cf = mulFlatIkj(af, bf, n);
            System.out.printf("flat sum=%.1f c77=%.1f%n", sum(cf), cf[7 * n + 7]);
            cf = mulFlatTiled(af, bf, n, 8);
            System.out.printf("tile sum=%.1f c77=%.1f%n", sum(cf), cf[7 * n + 7]);
            cf = mulFlatDot(af, transpose(bf, n), n);
            System.out.printf("dot  sum=%.1f c77=%.1f%n", sum(cf), cf[7 * n + 7]);

            // Сверка матриц целиком на 40x40 с блоком 8: на 16x16 блок
            // больше матрицы и ошибка в разбиении не проявляется.
            int m = 40;
            double[][] ra = randomMatrix(m, new java.util.Random(7));
            double[][] rb = randomMatrix(m, new java.util.Random(8));
            double[][] ref = zeros(m);
            mulIjk(ra, rb, ref, m);
            double[][] other = zeros(m);
            mulIkj(ra, rb, other, m);
            System.out.println("ikj  40x40 " + (same(ref, other, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            mulJik(ra, rb, other = zeros(m), m);
            System.out.println("jik  40x40 " + (same(ref, other, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            mulJki(ra, rb, other = zeros(m), m);
            System.out.println("jki  40x40 " + (same(ref, other, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            mulKij(ra, rb, other = zeros(m), m);
            System.out.println("kij  40x40 " + (same(ref, other, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            mulKji(ra, rb, other = zeros(m), m);
            System.out.println("kji  40x40 " + (same(ref, other, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            double[] raf = flatten(ra, m), rbf = flatten(rb, m);
            System.out.println("flat 40x40 " + (sameFlat(mulFlatIkj(raf, rbf, m), ref, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            System.out.println("tile 40x40 " + (sameFlat(mulFlatTiled(raf, rbf, m, 8), ref, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            System.out.println("dot  40x40 " + (sameFlat(mulFlatDot(raf, transpose(rbf, m), m), ref, m) ? "ok" : "РАСХОЖДЕНИЕ"));

            double[][] tc = zeros(m);
            mulTiled2d(ra, rb, tc, m, 8);
            System.out.println("tile2d 40x40 " + (same(ref, tc, m) ? "ok" : "РАСХОЖДЕНИЕ"));

            java.util.concurrent.ExecutorService p2 =
                    java.util.concurrent.Executors.newFixedThreadPool(4);
            double[][] pc = zeros(m);
            mulParallel(ra, rb, pc, m, p2, 4);
            p2.shutdown();
            System.out.println("par  40x40 " + (same(ref, pc, m) ? "ok" : "РАСХОЖДЕНИЕ"));
            return;
        }

        int runs = 7;
        // parallel - отдельный режим: его нельзя гонять на одном ядре,
        // а последовательные варианты нельзя мешать с восемью потоками.
        boolean parallelOnly = mode.equals("parallel");
        int[] sizes = {128, 192, 256, 512, 768};
        String[] names = {"ijk", "ikj", "jik", "jki", "kij", "kji"};

        // Прогрев: без него первый замер ловит интерпретацию байт-кода и загрузку классов,
        // а JIT успевает скомпилировать метод только к третьему-четвертому запуску.
        int wn = 96;
        double[][] wa = randomMatrix(wn, new java.util.Random(1));
        double[][] wb = randomMatrix(wn, new java.util.Random(2));
        double[][] wc = zeros(wn);
        for (int r = 0; r < 3; r++) {
            mulIjk(wa, wb, wc, wn);
            mulIkj(wa, wb, wc, wn);
            mulJik(wa, wb, wc, wn);
            mulJki(wa, wb, wc, wn);
            mulKij(wa, wb, wc, wn);
            mulKji(wa, wb, wc, wn);
        }

        System.out.println("lang,method,n,run,seconds,gflops,control");
        for (int n : sizes) {
            double[][] a = randomMatrix(n, new java.util.Random(42));
            double[][] b = randomMatrix(n, new java.util.Random(43));
            double[][] c = zeros(n);

            if (!parallelOnly)
            for (int m = 0; m < 6; m++) {
                // один прогрев на каждом размере: на n=128 время около 0.2 мс,
                // и без прогрева в замер попадает компиляция метода
                for (int i = 0; i < n; i++)
                    java.util.Arrays.fill(c[i], 0.0);
                switch (m) {
                    case 0: mulIjk(a, b, c, n); break;
                    case 1: mulIkj(a, b, c, n); break;
                    case 2: mulJik(a, b, c, n); break;
                    case 3: mulJki(a, b, c, n); break;
                    case 4: mulKij(a, b, c, n); break;
                    default: mulKji(a, b, c, n); break;
                }
                for (int r = 1; r <= runs; r++) {
                    for (int i = 0; i < n; i++)
                        java.util.Arrays.fill(c[i], 0.0);
                    long t0 = System.nanoTime();
                    switch (m) {
                        case 0: mulIjk(a, b, c, n); break;
                        case 1: mulIkj(a, b, c, n); break;
                        case 2: mulJik(a, b, c, n); break;
                        case 3: mulJki(a, b, c, n); break;
                        case 4: mulKij(a, b, c, n); break;
                        default: mulKji(a, b, c, n); break;
                    }
                    double t = (System.nanoTime() - t0) / 1e9;
                    System.out.printf("java,%s,%d,%d,%.6f,%.3f,%.9f%n",
                            names[m], n, r, t, 2.0 * n * n * n / t / 1e9, c[7][7]);
                }
            }

            // оптимизированные варианты, отдельные имена в CSV
            if (!parallelOnly) {
                double[] af = flatten(a, n);
                double[] bf = flatten(b, n);
                double[] btf = transpose(bf, n);

                mulFlatIkj(af, bf, n); // прогрев
                for (int r = 1; r <= runs; r++) {
                    long t0 = System.nanoTime();
                    double[] cf = mulFlatIkj(af, bf, n);
                    double t = (System.nanoTime() - t0) / 1e9;
                    System.out.printf("java,opt_flat_ikj,%d,%d,%.6f,%.3f,%.9f%n",
                            n, r, t, 2.0 * n * n * n / t / 1e9, cf[7 * n + 7]);
                }

                mulFlatTiled(af, bf, n, 64); // прогрев
                for (int r = 1; r <= runs; r++) {
                    long t0 = System.nanoTime();
                    double[] cf = mulFlatTiled(af, bf, n, 64);
                    double t = (System.nanoTime() - t0) / 1e9;
                    System.out.printf("java,opt_flat_tiled,%d,%d,%.6f,%.3f,%.9f%n",
                            n, r, t, 2.0 * n * n * n / t / 1e9, cf[7 * n + 7]);
                }

                mulTiled2d(a, b, c = zeros(n), n, 64); // прогрев
                for (int r = 1; r <= runs; r++) {
                    for (int i = 0; i < n; i++)
                        java.util.Arrays.fill(c[i], 0.0);
                    long t0 = System.nanoTime();
                    mulTiled2d(a, b, c, n, 64);
                    double t = (System.nanoTime() - t0) / 1e9;
                    System.out.printf("java,opt_2d_tiled,%d,%d,%.6f,%.3f,%.9f%n",
                            n, r, t, 2.0 * n * n * n / t / 1e9, c[7][7]);
                }

                mulFlatDot(af, btf, n); // прогрев
                for (int r = 1; r <= runs; r++) {
                    long t0 = System.nanoTime();
                    double[] cf = mulFlatDot(af, btf, n);
                    double t = (System.nanoTime() - t0) / 1e9;
                    System.out.printf("java,opt_flat_dot,%d,%d,%.6f,%.3f,%.9f%n",
                            n, r, t, 2.0 * n * n * n / t / 1e9, cf[7 * n + 7]);
                }
            }

            // Параллельный вариант. Пул создается заранее и не входит в замер,
            // иначе время уйдет на запуск потоков, а не на умножение.
            // Гоняем его только в режиме parallel: на одном ядре восемь
            // потоков делят одно ядро и результат ничего не значит.
            if (parallelOnly) {
            int threads = 8;
            java.util.concurrent.ExecutorService pool =
                    java.util.concurrent.Executors.newFixedThreadPool(threads);
            mulParallel(a, b, c = zeros(n), n, pool, threads); // прогрев
            for (int r = 1; r <= runs; r++) {
                for (int i = 0; i < n; i++)
                    java.util.Arrays.fill(c[i], 0.0);
                long t0 = System.nanoTime();
                mulParallel(a, b, c, n, pool, threads);
                double t = (System.nanoTime() - t0) / 1e9;
                System.out.printf("java,opt_parallel_8,%d,%d,%.6f,%.3f,%.9f%n",
                        n, r, t, 2.0 * n * n * n / t / 1e9, c[7][7]);
            }
            pool.shutdown();
            }
        }
    }

    // Прогон по размерам: как меняется скорость ijk и ikj, когда матрица B
    // перестает влезать в L2. Внутренний цикл ikj читает одну строку B
    // (n*8 байт), внутренний цикл ijk обходит всю B (n^2*8 байт) — отсюда
    // разные рабочие наборы при одном и том же n.
    static void sweep() {
        int[] sizes = {192, 256, 320, 384, 448, 512, 640, 768};
        System.out.println("n,b_kib,ijk_gflops,ikj_gflops");
        for (int n : sizes) {
            double[][] a = randomMatrix(n, new java.util.Random(1));
            double[][] b = randomMatrix(n, new java.util.Random(2));
            double[][] c = zeros(n);
            double tIjk = best(mulIjkRef, a, b, c, n);
            double tIkj = best(mulIkjRef, a, b, c, n);
            System.out.printf("%d,%.0f,%.2f,%.2f%n", n, n * n * 8.0 / 1024,
                    2.0 * n * n * n / tIjk / 1e9, 2.0 * n * n * n / tIkj / 1e9);
        }
    }

    interface Mul { void run(double[][] a, double[][] b, double[][] c, int n); }

    static final Mul mulIjkRef = Matmul::mulIjk;
    static final Mul mulIkjRef = Matmul::mulIkj;

    // Лучшее из пяти запусков после трех прогревов: на этих размерах
    // разброс между запусками заметный, медиана по пяти шумит сильнее.
    static double best(Mul fn, double[][] a, double[][] b, double[][] c, int n) {
        for (int w = 0; w < 3; w++) fn.run(a, b, c, n);
        double out = 1e9;
        for (int t = 0; t < 5; t++) {
            long t0 = System.nanoTime();
            fn.run(a, b, c, n);
            out = Math.min(out, (System.nanoTime() - t0) / 1e9);
        }
        return out;
    }

    static boolean same(double[][] x, double[][] y, int n) {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                if (x[i][j] != y[i][j]) return false;
        return true;
    }

    static boolean sameFlat(double[] x, double[][] y, int n) {
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++)
                if (x[i * n + j] != y[i][j]) return false;
        return true;
    }

    static double sum(double[] v) {
        double s = 0.0;
        for (double x : v) s += x;
        return s;
    }
}
