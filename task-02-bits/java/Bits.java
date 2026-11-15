// Биты без ветвлений: девять функций, в теле которых нет ни одного перехода.
//
// Запуск:
//   javac Bits.java -d ../.cache/java
//   java -cp ../.cache/java Bits check   - сверка с эталоном
//   java -cp ../.cache/java Bits bench   - замеры, CSV в stdout
//
// Байткод: javap -c -p Bits, его разбирает scripts/check_branchfree.sh.
// Машинного кода без hsdis не видно, поэтому «одна инструкция» проверяется
// косвенно: ручная реализация против встроенной.

import java.util.Locale;

public class Bits {

    // --- девять функций без ветвлений ---
    //
    // Беззнаковых типов нет, но битовые операции от знаковости не зависят.
    // Сдвиг маскируется по модулю разрядности (x >>> 32 - это x >>> 0),
    // поэтому сдвиги на переменную величину идут через & 63.

    static int bswap32(int x) {
        return ((x & 0xff) << 24) | ((x & 0xff00) << 8)
                | ((x >>> 8) & 0xff00) | ((x >>> 24) & 0xff);
    }

    static int is_pow2(long x) {
        // x & (x-1) обнуляет младшую единицу: у степени двойки остается 0.
        // Но у нуля тоже 0, поэтому нужен второй множитель «x не ноль».
        // (v | -v) >>> 63 равно 1 при v != 0 и 0 при v == 0.
        long d = x & (x - 1);
        long nz = (x | -x) >>> 63;
        long dnz = (d | -d) >>> 63;
        return (int) (nz & (1 - dnz));
    }

    static int parity32(int x) {
        // Сворачиваем 32 бита в 4, дальше 16-битная таблица четности:
        // в 0x6996 на месте бита номер n лежит четность числа n.
        x ^= x >>> 16;
        x ^= x >>> 8;
        x ^= x >>> 4;
        return (0x6996 >>> (x & 0xf)) & 1;
    }

    static int popcount32(int x) {
        // SWAR: складываем биты парами, четверками, байтами; умножение
        // на 0x01010101 собирает сумму четырех байт в старший байт.
        x = x - ((x >>> 1) & 0x55555555);
        x = (x & 0x33333333) + ((x >>> 2) & 0x33333333);
        x = (x + (x >>> 4)) & 0x0f0f0f0f;
        return (x * 0x01010101) >>> 24;
    }

    static int ctz32(int x) {
        // x & -x оставляет младшую единицу, минус один превращает ее в маску
        // младших нулей; число единиц в маске и есть число хвостовых нулей.
        int y = (x & -x) - 1;
        y = y - ((y >>> 1) & 0x55555555);
        y = (y & 0x33333333) + ((y >>> 2) & 0x33333333);
        y = (y + (y >>> 4)) & 0x0f0f0f0f;
        return (y * 0x01010101) >>> 24;
    }

    static int clz32(int x) {
        // Размазываем старшую единицу вниз (пять сдвигов), тогда все биты
        // ниже нее единицы, и число ведущих нулей = 32 - населенность.
        x |= x >>> 1;
        x |= x >>> 2;
        x |= x >>> 4;
        x |= x >>> 8;
        x |= x >>> 16;
        x = x - ((x >>> 1) & 0x55555555);
        x = (x & 0x33333333) + ((x >>> 2) & 0x33333333);
        x = (x + (x >>> 4)) & 0x0f0f0f0f;
        return 32 - ((x * 0x01010101) >>> 24);
    }

    static long next_pow2(long x) {
        // Для x >= 1: 2^(popcount(smear(x-1))). Для x = 0: x-1 = 0xFFFF...F,
        // smear дает 64 единицы, а (64 & 63) = 0, то есть 1 << 0 = 1 - как раз
        // ответ для нуля. Маска 63 заодно спасает от сдвига на 64.
        long y = x - 1;
        y |= y >>> 1;
        y |= y >>> 2;
        y |= y >>> 4;
        y |= y >>> 8;
        y |= y >>> 16;
        y |= y >>> 32;
        y = y - ((y >>> 1) & 0x5555555555555555L);
        y = (y & 0x3333333333333333L) + ((y >>> 2) & 0x3333333333333333L);
        y = (y + (y >>> 4)) & 0x0f0f0f0f0f0f0f0fL;
        return 1L << (((y * 0x0101010101010101L) >>> 56) & 63);
    }

    static long sign_extend(long x, int b) {
        // Знаковый бит - b-1; вычитание его же дважды (в виде m) и есть
        // расширение: (v ^ m) - m. Сдвиги маскируются на 63: при b = 64
        // (64-b) & 63 = 0, то есть маска остается всеми единицами, а не нулем.
        long m = 1L << ((b - 1) & 63);
        long mask = -1L >>> ((64 - b) & 63);
        long v = x & mask;
        return (v ^ m) - m;
    }

    static int sat_add32(int a, int b) {
        // Складываем в 64 битах: там переполнения int32 не случается, и есть
        // место, где сравнить сумму с границами. Дальше два «зажима» маской:
        // (s - hi) >> 63 равно -1, пока s < hi, и 0 после; ~ от него - маска
        // «пора прижать к границе».
        long s = (long) a + (long) b;
        long hi = (1L << 31) - 1;
        long lo = -(1L << 31);
        long t = s + ((hi - s) & ~((s - hi) >> 63));
        t = t + ((lo - t) & ~((lo - t) >> 63));
        return (int) t;
    }

    // --- ветвящиеся версии, только для замеров ---

    static int bswap32_branchy(int x) {
        int r = 0;
        for (int i = 0; i < 4; i++) {
            r = (r << 8) | (x & 0xff);
            x >>>= 8;
        }
        return r;
    }

    static int is_pow2_branchy(long x) {
        if (x == 0) {
            return 0;
        }
        if ((x & (x - 1)) == 0) {
            return 1;
        }
        return 0;
    }

    static int parity32_branchy(int x) {
        int p = 0;
        while (x != 0) {
            p ^= x & 1;
            x >>>= 1;
        }
        return p;
    }

    static int popcount32_branchy(int x) {
        int c = 0;
        while (x != 0) {
            c += x & 1;
            x >>>= 1;
        }
        return c;
    }

    static int ctz32_branchy(int x) {
        int n = 0;
        while ((x & 1) == 0) {
            n++;
            x >>>= 1;
        }
        return n;
    }

    static int clz32_branchy(int x) {
        int n = 0;
        while ((x & 0x80000000) == 0) {
            n++;
            x <<= 1;
        }
        return n;
    }

    static long next_pow2_branchy(long x) {
        // Сравнение беззнаковое: на x > 2^62 цикл доходит до p = 2^63, то
        // есть до Long.MIN_VALUE, и обычное p < x останется истинным навсегда.
        if (Long.compareUnsigned(x, 1) <= 0) {
            return 1;
        }
        long p = 1;
        while (Long.compareUnsigned(p, x) < 0) {
            p <<= 1;
        }
        return p;
    }

    static long sign_extend_branchy(long x, int b) {
        if (b == 64) {
            return x;
        }
        long m = 1L << (b - 1);
        long v = x & ((m << 1) - 1);
        if ((v & m) != 0) {
            return v - (m << 1);
        }
        return v;
    }

    static int sat_add32_branchy(int a, int b) {
        long s = (long) a + (long) b;
        if (s > (1L << 31) - 1) {
            return Integer.MAX_VALUE;
        }
        if (s < -(1L << 31)) {
            return Integer.MIN_VALUE;
        }
        return (int) s;
    }

    // --- встроенные методы: эталон для сверки и точка сравнения ---

    static int hw_bswap32(int x) {
        return Integer.reverseBytes(x);
    }

    static int hw_is_pow2(long x) {
        return Integer.bitCount((int) x) + Long.bitCount(x >>> 32) == 1 ? 1 : 0;
    }

    static int hw_parity32(int x) {
        return Integer.bitCount(x) & 1;
    }

    static int hw_popcount32(int x) {
        return Integer.bitCount(x);
    }

    static int hw_ctz32(int x) {
        return Integer.numberOfTrailingZeros(x);
    }

    static int hw_clz32(int x) {
        return Integer.numberOfLeadingZeros(x);
    }

    // --- сдвиги, деление на 7, обмен: нужны ради байткода ---

    static int f_and(int x) {
        return x & 0xff;
    }

    static int f_or(int x) {
        return x | 1;
    }

    static int f_shl(int x) {
        return x << 3;
    }

    static int f_sar(int x) {
        return x >> 3;
    }

    static int f_shr(int x) {
        return x >>> 3;
    }

    static int f_xor(int x) {
        return x ^ (x >>> 16);
    }

    static int d7(int x) {
        return x / 7;
    }

    static int m7(int x) {
        return x % 7;
    }

    static int d7v(int x, int d) {
        return x / d;
    }

    static int m7v(int x, int d) {
        return x % d;
    }

    static int[] swap3_xor(int a, int b, int c) {
        a ^= b;
        b ^= a;
        a ^= b;
        b ^= c;
        c ^= b;
        b ^= c;
        return new int[]{a, b, c};
    }

    static int[] swap3_add(int a, int b, int c) {
        a = a + b;
        b = a - b;
        a = a - b;
        b = b + c;
        c = b - c;
        b = b - c;
        return new int[]{a, b, c};
    }

    static int[] swap3_tmp(int a, int b, int c) {
        int t = a;
        a = b;
        b = c;
        c = t;
        return new int[]{a, b, c};
    }

    // --- эталон для сверки ---

    static int ref_bswap32(int x) {
        return Integer.reverseBytes(x);
    }

    static int ref_is_pow2(long x) {
        return Integer.bitCount((int) x) + Long.bitCount(x >>> 32) == 1 ? 1 : 0;
    }

    static int ref_parity32(int x) {
        return Integer.bitCount(x) & 1;
    }

    static int ref_popcount32(int x) {
        return Integer.bitCount(x);
    }

    static int ref_ctz32(int x) {
        return Integer.numberOfTrailingZeros(x);
    }

    static int ref_clz32(int x) {
        return Integer.numberOfLeadingZeros(x);
    }

    static long ref_next_pow2(long x) {
        // Сравнение беззнаковое: 1L << 63 - это Long.MIN_VALUE, то есть
        // отрицательное число, и обычное x <= 1 на нем соврало бы.
        if (Long.compareUnsigned(x, 1) <= 0) {
            return 1;
        }
        return 1L << (64 - Long.numberOfLeadingZeros(x - 1));
    }

    static long ref_sign_extend(long x, int b) {
        if (b == 64) {
            return x;
        }
        long m = 1L << (b - 1);
        long v = x & ((m << 1) - 1);
        if ((v & m) != 0) {
            return v - (m << 1);
        }
        return v;
    }

    static int ref_sat_add32(int a, int b) {
        long s = (long) a + (long) b;
        if (s > (1L << 31) - 1) {
            return Integer.MAX_VALUE;
        }
        if (s < -(1L << 31)) {
            return Integer.MIN_VALUE;
        }
        return (int) s;
    }

    // --- проверка ---

    static int checks;
    static int failures;
    static boolean quiet;

    static void cmp(String fn, String args, long got, long want) {
        String verdict = got == want ? "ok" : "FAIL";
        if (got != want) {
            failures++;
        }
        checks++;
        if (!quiet || got != want) {
            System.out.printf(Locale.ROOT, "%s %s %016x %016x %s%n",
                    fn, args, got, want, verdict);
        }
    }

    // Беззнаковое 32-битное значение в 64-битной сетке.
    static long u32(int v) {
        return v & 0xFFFFFFFFL;
    }

    static final class LCG {
        long s;

        LCG(long seed) {
            s = seed;
        }

        long next() {
            s = s * 6364136223846793005L + 1442695040888963407L;
            return s;
        }
    }

    // check сверяет девять функций с эталоном. rounds - сколько случайных
    // входов на функцию, silent - печатать только расхождения.
    static void check(int rounds, boolean silent) {
        quiet = silent;
        if (!quiet) {
            System.out.println("# формат: функция аргументы got want вердикт; got/want - 64 бита в hex");
        }

        int[] bswapIn = {0x11223344, 0, 0xFFFFFFFF, 0xFF, 0x12345678, 1, 0x80000000, 0x00FF00FF};
        for (int x : bswapIn) {
            cmp("bswap32", Integer.toHexString(x), u32(bswap32(x)), u32(ref_bswap32(x)));
        }

        long[] powIn = {0, 1, 2, 3, 6, 1L << 31, (1L << 31) | 1, 1L << 62, 1L << 63, -1L};
        for (long x : powIn) {
            cmp("is_pow2", Long.toHexString(x), is_pow2(x), ref_is_pow2(x));
        }

        int[] parityIn = {0, 1, 3, 7, 0xFFFFFFFF, 0x80000000, 0x0F, 0x55555555};
        for (int x : parityIn) {
            cmp("parity32", Integer.toHexString(x), u32(parity32(x)), u32(ref_parity32(x)));
        }

        int[] popIn = {0, 1, 0xFFFFFFFF, 0x80000000, 0x55555555, 0xF0F0F0F0, 0x7FFFFFFF};
        for (int x : popIn) {
            cmp("popcount32", Integer.toHexString(x), u32(popcount32(x)), u32(ref_popcount32(x)));
        }

        int[] ctzIn = {1, 2, 8, 0x80000000, 0xFFFFFFFF, 0xFFFFFFF0, 6};
        for (int x : ctzIn) {
            cmp("ctz32", Integer.toHexString(x), u32(ctz32(x)), u32(ref_ctz32(x)));
        }

        int[] clzIn = {1, 2, 0x80000000, 0xFFFFFFFF, 0x0000FFFF, 0x00FFFFFF, 0x7FFFFFFF};
        for (int x : clzIn) {
            cmp("clz32", Integer.toHexString(x), u32(clz32(x)), u32(ref_clz32(x)));
        }

        long[] nextIn = {0, 1, 2, 3, 8, 9, 1L << 31, 1L << 62, 1L << 63, (1L << 62) + 1,
                0x7FFFFFFFL, 0xFFFFFFFFL};
        for (long x : nextIn) {
            cmp("next_pow2", Long.toHexString(x), next_pow2(x), ref_next_pow2(x));
        }

        long[] seX = {0xF, 0x7, 0x80, 0xFF, 0x7F, 0, 1, -1L, 0x7FFFFFFFFFFFFFFFL,
                Long.MIN_VALUE, 1, 0x3, 0x2, 0xFFFFFFFFL, 0x80000000L};
        int[] seB = {4, 4, 8, 8, 8, 1, 1, 64, 64, 64, 64, 2, 2, 32, 32};
        for (int i = 0; i < seX.length; i++) {
            cmp("sign_extend", Long.toHexString(seX[i]) + " " + seB[i],
                    sign_extend(seX[i], seB[i]), ref_sign_extend(seX[i], seB[i]));
        }

        int[] saA = {Integer.MAX_VALUE, Integer.MIN_VALUE, 0, 1, Integer.MAX_VALUE,
                Integer.MIN_VALUE, Integer.MAX_VALUE, Integer.MIN_VALUE, -100, 1 << 30,
                -1, 0x7FFFFFFF};
        int[] saB = {1, -1, 0, 2, Integer.MAX_VALUE, Integer.MIN_VALUE, -1, 1, 50,
                1 << 30, 1, 0x7FFFFFFF};
        for (int i = 0; i < saA.length; i++) {
            cmp("sat_add32", Integer.toHexString(saA[i]) + " " + Integer.toHexString(saB[i]),
                    sat_add32(saA[i], saB[i]), ref_sat_add32(saA[i], saB[i]));
        }

        // Случайные входы: тот же генератор и то же число шагов во всех языках,
        // поэтому строки вывода трех программ обязаны совпасть.
        LCG rnd = new LCG(12345);
        for (int i = 0; i < rounds; i++) {
            long v = rnd.next();
            int x32 = (int) (v >>> 32);
            int x32nz = x32 | 1;
            int b = (int) (1 + ((v >>> 58) % 64));
            int a = (int) v;
            int bb = (int) (v >>> 32);

            cmp("bswap32", Integer.toHexString(x32), u32(bswap32(x32)), u32(ref_bswap32(x32)));
            cmp("is_pow2", Long.toHexString(v), is_pow2(v), ref_is_pow2(v));
            cmp("parity32", Integer.toHexString(x32), u32(parity32(x32)), u32(ref_parity32(x32)));
            cmp("popcount32", Integer.toHexString(x32), u32(popcount32(x32)), u32(ref_popcount32(x32)));
            cmp("ctz32", Integer.toHexString(x32nz), u32(ctz32(x32nz)), u32(ref_ctz32(x32nz)));
            cmp("clz32", Integer.toHexString(x32nz), u32(clz32(x32nz)), u32(ref_clz32(x32nz)));
            cmp("next_pow2", Long.toHexString(v >>> 1), next_pow2(v >>> 1), ref_next_pow2(v >>> 1));
            cmp("sign_extend", Long.toHexString(v) + " " + b,
                    sign_extend(v, b), ref_sign_extend(v, b));
            cmp("sat_add32", Integer.toHexString(a) + " " + Integer.toHexString(bb),
                    sat_add32(a, bb), ref_sat_add32(a, bb));
        }

        String[][] spec = {
                {"is_pow2(0)", Long.toString(is_pow2(0))},
                {"is_pow2(1)", Long.toString(is_pow2(1))},
                {"is_pow2(1<<63)", Long.toString(is_pow2(1L << 63))},
                {"next_pow2(0)", Long.toString(next_pow2(0))},
                {"next_pow2(8)", Long.toString(next_pow2(8))},
                {"next_pow2(9)", Long.toString(next_pow2(9))},
                {"sign_extend(0xF,4)", Long.toString(sign_extend(0xF, 4))},
                {"sign_extend(0x7,4)", Long.toString(sign_extend(0x7, 4))},
                {"sign_extend(0x80,8)", Long.toString(sign_extend(0x80, 8))},
                {"sat_add32(MAX,1)", Integer.toString(sat_add32(Integer.MAX_VALUE, 1))},
                {"sat_add32(MIN,-1)", Integer.toString(sat_add32(Integer.MIN_VALUE, -1))},
                {"bswap32(0x11223344)", String.format(Locale.ROOT, "0x%08x", bswap32(0x11223344))},
                {"popcount32(0xFFFFFFFF)", Integer.toString(popcount32(0xFFFFFFFF))},
                {"parity32(0)", Integer.toString(parity32(0))},
                {"clz32(1)", Integer.toString(clz32(1))},
                {"ctz32(1)", Integer.toString(ctz32(1))},
        };
        if (!quiet) {
            System.out.println();
            System.out.println("== граничные случаи из задания");
            for (String[] row : spec) {
                System.out.printf(Locale.ROOT, "%-26s %s%n", row[0], row[1]);
            }
            System.out.println();
        }
        System.out.printf(Locale.ROOT, "# проверок %d, расхождений %d%n", checks, failures);
        if (failures != 0) {
            System.exit(1);
        }
    }

    // --- замеры ---

    // --- замеры ---
    //
    // l1 - 4096 элементов, 256 проходов (все в L1, ветки успевают
    // предсказаться); l3 - 1 МиБ, один проход (в L2 не влезает, в L3
    // влезает, обход последовательный).
    //
    // В обоих случаях на одно измерение приходится 1 << 20 операций.

    static int N;
    static int REPS;

    static long[] xs64;
    static int[] xs32;
    static int[] xs32nz;
    static long[] xs64p;
    static int[] bs;
    static int[] i32a;
    static int[] i32b;

    static void fillInputs(int n, int reps) {
        N = n;
        REPS = reps;
        xs64 = new long[N];
        xs32 = new int[N];
        xs32nz = new int[N];
        xs64p = new long[N];
        bs = new int[N];
        i32a = new int[N];
        i32b = new int[N];
        LCG rnd = new LCG(2024);
        for (int i = 0; i < N; i++) {
            long v = rnd.next();
            xs32[i] = (int) (v >>> 32);
            xs32nz[i] = xs32[i] | 1;
            xs64[i] = v;
            xs64p[i] = v >>> 1; // область next_pow2: x <= 2^63
            bs[i] = (int) (1 + ((v >>> 58) % 64));
            i32a[i] = (int) v;
            i32b[i] = (int) (v >>> 32);
        }
    }

    interface Pass {
        long run();
    }

    // Пустые функции той же сигнатуры: их время - цена цикла и накладных
    // расходов, в сводке оно вычитается.
    static int nop32(int x) {
        return x;
    }

    static int nop64to32(long x) {
        return (int) x;
    }

    static long nop64to64(long x) {
        return x;
    }

    static long nopSE(long x, int b) {
        return x;
    }

    static int nopSA(int a, int b) {
        return a;
    }

    // Каждый случай - свой цикл с ПРЯМЫМ вызовом метода. Через интерфейс
    // вызов идет косвенно, и в замере сидит переход по указателю, а не тело.

    static Object[][] cases() {
        return new Object[][]{
                {"loop", "baseline", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += xs32[i];
                        }
                    }
                    return acc;
                }},
                // Пустые функции той же сигнатуры: их время - цена цикла и
                // накладных расходов. JIT встраивает их в ничто, поэтому все
                // пять стоят одинаково, но сигнатуры разные - чтобы вычитание
                // в сводке было честным для каждой функции.
                {"nop32", "call", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += nop32(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"nop64to32", "call", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += nop64to32(xs64[i]);
                        }
                    }
                    return acc;
                }},
                {"nop64to64", "call", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += nop64to64(xs64p[i]);
                        }
                    }
                    return acc;
                }},
                {"nopSE", "call", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += nopSE(xs64[i], bs[i]);
                        }
                    }
                    return acc;
                }},
                {"nopSA", "call", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += nopSA(i32a[i], i32b[i]);
                        }
                    }
                    return acc;
                }},

                {"bswap32", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += bswap32(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"bswap32", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += bswap32_branchy(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"bswap32", "builtin", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += hw_bswap32(xs32[i]);
                        }
                    }
                    return acc;
                }},

                {"is_pow2", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += is_pow2(xs64[i]);
                        }
                    }
                    return acc;
                }},
                {"is_pow2", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += is_pow2_branchy(xs64[i]);
                        }
                    }
                    return acc;
                }},
                {"is_pow2", "builtin", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += hw_is_pow2(xs64[i]);
                        }
                    }
                    return acc;
                }},

                {"parity32", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += parity32(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"parity32", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += parity32_branchy(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"parity32", "builtin", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += hw_parity32(xs32[i]);
                        }
                    }
                    return acc;
                }},

                {"popcount32", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += popcount32(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"popcount32", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += popcount32_branchy(xs32[i]);
                        }
                    }
                    return acc;
                }},
                {"popcount32", "builtin", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += hw_popcount32(xs32[i]);
                        }
                    }
                    return acc;
                }},

                {"ctz32", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += ctz32(xs32nz[i]);
                        }
                    }
                    return acc;
                }},
                {"ctz32", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += ctz32_branchy(xs32nz[i]);
                        }
                    }
                    return acc;
                }},
                {"ctz32", "builtin", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += hw_ctz32(xs32nz[i]);
                        }
                    }
                    return acc;
                }},

                {"clz32", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += clz32(xs32nz[i]);
                        }
                    }
                    return acc;
                }},
                {"clz32", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += clz32_branchy(xs32nz[i]);
                        }
                    }
                    return acc;
                }},
                {"clz32", "builtin", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += hw_clz32(xs32nz[i]);
                        }
                    }
                    return acc;
                }},

                {"next_pow2", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += next_pow2(xs64p[i]);
                        }
                    }
                    return acc;
                }},
                {"next_pow2", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += next_pow2_branchy(xs64p[i]);
                        }
                    }
                    return acc;
                }},

                {"sign_extend", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += sign_extend(xs64[i], bs[i]);
                        }
                    }
                    return acc;
                }},
                {"sign_extend", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += sign_extend_branchy(xs64[i], bs[i]);
                        }
                    }
                    return acc;
                }},

                {"sat_add32", "bf", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += sat_add32(i32a[i], i32b[i]);
                        }
                    }
                    return acc;
                }},
                {"sat_add32", "branchy", (Pass) () -> {
                    long acc = 0;
                    for (int r = 0; r < REPS; r++) {
                        for (int i = 0; i < N; i++) {
                            acc += sat_add32_branchy(i32a[i], i32b[i]);
                        }
                    }
                    return acc;
                }},
        };
    }

    static void bench() {
        String[] sets = {"l1", "l3"};
        System.out.println("lang,func,family,dataset,run,measure,ns_per_op,checksum");
        for (String ds : sets) {
            if (ds.equals("l1")) {
                fillInputs(4096, 256);
            } else {
                fillInputs(1 << 20, 1);
            }
            for (Object[] c : cases()) {
                String fn = (String) c[0];
                String family = (String) c[1];
                Pass pass = (Pass) c[2];

                // Прогрев по времени, а не по числу проходов: JIT компилирует
                // цикл после нескольких тысяч итераций, и без прогрева первый
                // замер ловит интерпретацию байткода.
                long until = System.nanoTime() + 200_000_000L;
                long acc = 0;
                while (System.nanoTime() < until) {
                    acc += pass.run();
                }
                for (int run = 1; run <= 3; run++) {
                    for (int m = 1; m <= 7; m++) {
                        long t0 = System.nanoTime();
                        acc += pass.run();
                        long dt = System.nanoTime() - t0;
                        double ops = (double) N * REPS;
                        System.out.printf(Locale.ROOT, "java,%s,%s,%s,%d,%d,%.6f,%d%n",
                                fn, family, ds, run, m, dt / ops, acc);
                    }
                }
            }
        }
    }


    // --- деление на 7 и обмен ---
    //
    // В байткоде у d7 стоит idiv, и это все, что видно без hsdis. Заменил ли
    // JIT деление умножением, проверяется временем: d7 делит на литерал,
    // d7v - на то же 7 из нефинального поля. Поле не final специально:
    // финальное JIT свернул бы в константу.

    static int SEVEN = 7;

    static void bench6() {
        int n = 1 << 20;
        int[] xs = new int[n];
        LCG r = new LCG(777);
        for (int i = 0; i < n; i++) {
            xs[i] = (int) (r.next() >>> 32);
        }

        System.out.println("lang,func,run,measure,ns_per_op,checksum");

        String[] divNames = {"d7", "d7v", "m7", "m7v"};
        java.util.function.IntUnaryOperator[] divFns = new java.util.function.IntUnaryOperator[]{
                Bits::d7,
                x -> d7v(x, SEVEN),
                Bits::m7,
                x -> m7v(x, SEVEN),
        };
        for (int k = 0; k < divNames.length; k++) {
            java.util.function.IntUnaryOperator f = divFns[k];
            Pass pass = () -> {
                long acc = 0;
                for (int i = 0; i < n; i++) {
                    acc += f.applyAsInt(xs[i]);
                }
                return acc;
            };
            runCase("java", divNames[k], n, pass);
        }

        runCase("java", "swap3_xor", n, () -> swapXorPass(xs));
        runCase("java", "swap3_add", n, () -> swapAddPass(xs));
        runCase("java", "swap3_tmp", n, () -> swapTmpPass(xs));
    }

    // Три отдельных цикла с прямым вызовом. Накопитель несимметричный:
    // XOR всех трех переменных не зависит от перестановки.

    static long swapXorPass(int[] xs) {
        int a = 1;
        int b = 2;
        int c = 3;
        long acc = 0;
        for (int i = 0; i < xs.length; i++) {
            a += xs[i];
            a ^= b;
            b ^= a;
            a ^= b;
            b ^= c;
            c ^= b;
            b ^= c;
            acc += a + (b << 1) + (c << 2);
        }
        return acc;
    }

    static long swapAddPass(int[] xs) {
        int a = 1;
        int b = 2;
        int c = 3;
        long acc = 0;
        for (int i = 0; i < xs.length; i++) {
            a += xs[i];
            a = a + b;
            b = a - b;
            a = a - b;
            b = b + c;
            c = b - c;
            b = b - c;
            acc += a + (b << 1) + (c << 2);
        }
        return acc;
    }

    static long swapTmpPass(int[] xs) {
        int a = 1;
        int b = 2;
        int c = 3;
        long acc = 0;
        for (int i = 0; i < xs.length; i++) {
            a += xs[i];
            int t = a;
            a = b;
            b = c;
            c = t;
            acc += a + (b << 1) + (c << 2);
        }
        return acc;
    }

    static void runCase(String lang, String name, int n, Pass pass) {
        long until = System.nanoTime() + 200_000_000L;
        long acc = 0;
        while (System.nanoTime() < until) {
            acc += pass.run();
        }
        for (int run = 1; run <= 3; run++) {
            for (int m = 1; m <= 7; m++) {
                long t0 = System.nanoTime();
                acc += pass.run();
                long dt = System.nanoTime() - t0;
                System.out.printf(Locale.ROOT, "%s,%s,%d,%d,%.6f,%d%n",
                        lang, name, run, m, (double) dt / n, acc);
            }
        }
    }

    public static void main(String[] args) {
        Locale.setDefault(Locale.ROOT);
        String mode = args.length > 0 ? args[0] : "bench";
        if (mode.equals("bench6")) {
            bench6();
        } else if (mode.equals("check")) {
            int rounds = args.length > 1 ? Integer.parseInt(args[1]) : 64;
            boolean silent = args.length > 2 && args[2].equals("quiet");
            check(rounds, silent);
        } else {
            bench();
        }
    }
}
