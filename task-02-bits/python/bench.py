"""Проверка и замеры девяти битовых функций.

    python3 bench.py check   - сверка с эталоном
    python3 bench.py bench   - замеры, CSV в stdout

Формат строки check одинаковый во всех трех языках, поэтому scripts/check.sh
сравнивает их вывод построчно.
"""

import random
import sys
import time

import bits

M32 = 0xFFFFFFFF
M64 = 0xFFFFFFFFFFFFFFFF


def to_i32(u):
    """Младшие 32 бита как знаковое: без if, чтобы совпадало с (int) в Java."""
    u &= M32
    return (u ^ 0x80000000) - 0x80000000


class LCG:
    """Тот же генератор, что в Java и Go: одни и те же входы в check."""

    def __init__(self, seed):
        self.s = seed & M64

    def next(self):
        self.s = (self.s * 6364136223846793005 + 1442695040888963407) & M64
        return self.s


# --- эталон: встроенные методы и наивные реализации ---


def ref_bswap32(x):
    return int.from_bytes((x & M32).to_bytes(4, "little"), "big")


def ref_is_pow2(x):
    return 1 if (x & M64).bit_count() == 1 else 0


def ref_parity32(x):
    return (x & M32).bit_count() & 1


def ref_popcount32(x):
    return (x & M32).bit_count()


def ref_ctz32(x):
    return ((x & -x) & M32).bit_length() - 1


def ref_clz32(x):
    return 32 - (x & M32).bit_length()


def ref_next_pow2(x):
    if x <= 1:
        return 1
    return 1 << (x - 1).bit_length()


def ref_sign_extend(x, b):
    v = x & ((1 << b) - 1)
    return v - (1 << b) if v >> (b - 1) else v


def ref_sat_add32(a, b):
    return max(-(1 << 31), min((1 << 31) - 1, a + b))


checks = 0
failures = 0
quiet = False


def cmp(fn, args, got, want):
    global checks, failures
    verdict = "ok" if got == want else "FAIL"
    if got != want:
        failures += 1
    checks += 1
    if not quiet or got != want:
        print(f"{fn} {args} {got & M64:016x} {want & M64:016x} {verdict}")


def check(rounds=64, silent=False):
    """Сверка с эталоном. rounds - сколько случайных входов на функцию,
    silent - печатать только расхождения (стресс-прогон)."""
    global quiet
    quiet = silent
    if not quiet:
        print("# формат: функция аргументы got want вердикт; got/want - 64 бита в hex")

    for x in (0x11223344, 0, 0xFFFFFFFF, 0xFF, 0x12345678, 1, 0x80000000, 0x00FF00FF):
        cmp("bswap32", f"{x:x}", bits.bswap32(x), ref_bswap32(x))
    for x in (0, 1, 2, 3, 6, 1 << 31, 1 << 31 | 1, 1 << 62, 1 << 63, M64):
        cmp("is_pow2", f"{x:x}", bits.is_pow2(x), ref_is_pow2(x))
    for x in (0, 1, 3, 7, 0xFFFFFFFF, 0x80000000, 0x0F, 0x55555555):
        cmp("parity32", f"{x:x}", bits.parity32(x), ref_parity32(x))
    for x in (0, 1, 0xFFFFFFFF, 0x80000000, 0x55555555, 0xF0F0F0F0, 0x7FFFFFFF):
        cmp("popcount32", f"{x:x}", bits.popcount32(x), ref_popcount32(x))
    for x in (1, 2, 8, 0x80000000, 0xFFFFFFFF, 0xFFFFFFF0, 6):
        cmp("ctz32", f"{x:x}", bits.ctz32(x), ref_ctz32(x))
    for x in (1, 2, 0x80000000, 0xFFFFFFFF, 0x0000FFFF, 0x00FFFFFF, 0x7FFFFFFF):
        cmp("clz32", f"{x:x}", bits.clz32(x), ref_clz32(x))
    for x in (0, 1, 2, 3, 8, 9, 1 << 31, 1 << 62, 1 << 63, (1 << 62) + 1,
              0x7FFFFFFF, 0xFFFFFFFF):
        cmp("next_pow2", f"{x:x}", bits.next_pow2(x), ref_next_pow2(x))
    for x, b in (
        (0xF, 4), (0x7, 4), (0x80, 8), (0xFF, 8), (0x7F, 8), (0, 1), (1, 1),
        (M64, 64), (0x7FFFFFFFFFFFFFFF, 64), (0x8000000000000000, 64),
        (1, 64), (0x3, 2), (0x2, 2), (0xFFFFFFFF, 32), (0x80000000, 32),
    ):
        cmp("sign_extend", f"{x:x} {b}", bits.sign_extend(x, b), ref_sign_extend(x, b))
    for a, b in (
        ((1 << 31) - 1, 1), (-(1 << 31), -1), (0, 0), (1, 2),
        ((1 << 31) - 1, (1 << 31) - 1), (-(1 << 31), -(1 << 31)),
        ((1 << 31) - 1, -1), (-(1 << 31), 1), (-100, 50), (1 << 30, 1 << 30),
        (-1, 1), (0x7FFFFFFF, 0x7FFFFFFF),
    ):
        cmp("sat_add32", f"{a & M32:x} {b & M32:x}",
            bits.sat_add32(a, b), ref_sat_add32(a, b))

    # Случайные входы: тот же генератор и то же число шагов во всех языках,
    # поэтому строки вывода трех программ обязаны совпасть.
    rnd = LCG(12345)
    for _ in range(rounds):
        v = rnd.next()
        x32 = (v >> 32) & M32
        x32nz = x32 | 1
        b = 1 + ((v >> 58) % 64)
        a, bb = to_i32(v), to_i32(v >> 32)

        cmp("bswap32", f"{x32:x}", bits.bswap32(x32), ref_bswap32(x32))
        cmp("is_pow2", f"{v:x}", bits.is_pow2(v), ref_is_pow2(v))
        cmp("parity32", f"{x32:x}", bits.parity32(x32), ref_parity32(x32))
        cmp("popcount32", f"{x32:x}", bits.popcount32(x32), ref_popcount32(x32))
        cmp("ctz32", f"{x32nz:x}", bits.ctz32(x32nz), ref_ctz32(x32nz))
        cmp("clz32", f"{x32nz:x}", bits.clz32(x32nz), ref_clz32(x32nz))
        cmp("next_pow2", f"{v >> 1:x}", bits.next_pow2(v >> 1), ref_next_pow2(v >> 1))
        cmp("sign_extend", f"{v:x} {b}", bits.sign_extend(v, b), ref_sign_extend(v, b))
        cmp("sat_add32", f"{a & M32:x} {bb & M32:x}",
            bits.sat_add32(a, bb), ref_sat_add32(a, bb))

    if not quiet:
        print()
        print("== граничные случаи из задания")
        for name, value in spec_rows():
            print(f"{name:<26} {value}")
        print()
    print(f"# проверок {checks}, расхождений {failures}")
    return failures


def spec_rows():
    """Та же таблица, что в задании, но числами: удобно сверять глазами."""
    return [
        ("is_pow2(0)", bits.is_pow2(0)),
        ("is_pow2(1)", bits.is_pow2(1)),
        ("is_pow2(1<<63)", bits.is_pow2(1 << 63)),
        ("next_pow2(0)", bits.next_pow2(0)),
        ("next_pow2(8)", bits.next_pow2(8)),
        ("next_pow2(9)", bits.next_pow2(9)),
        ("sign_extend(0xF,4)", bits.sign_extend(0xF, 4)),
        ("sign_extend(0x7,4)", bits.sign_extend(0x7, 4)),
        ("sign_extend(0x80,8)", bits.sign_extend(0x80, 8)),
        ("sat_add32(MAX,1)", bits.sat_add32((1 << 31) - 1, 1)),
        ("sat_add32(MIN,-1)", bits.sat_add32(-(1 << 31), -1)),
        ("bswap32(0x11223344)", f"0x{bits.bswap32(0x11223344):08x}"),
        ("popcount32(0xFFFFFFFF)", bits.popcount32(0xFFFFFFFF)),
        ("parity32(0)", bits.parity32(0)),
        ("clz32(1)", bits.clz32(1)),
        ("ctz32(1)", bits.ctz32(1)),
    ]


# --- замеры ---
#
# Два набора: l1 - 1024 элемента, 128 проходов (все в L1); l3 - 65536
# элементов, один проход. Размеры меньше, чем в Java и Go: интерпретатор
# медленнее, и миллион вызовов на клетку - это минуты.

def _identity(x):
    return x


def _identity2(a, b):
    return a


CASES = [
    # Пустой проход: та же выборка из памяти и то же накопление, но без
    # вызова функции. Разница с ним и есть цена самой функции.
    ("loop", "baseline", _identity, "u32"),
    # И вызов пустой функции: в CPython вызов - это отдельный байткод
    # CALL с созданием кадра, он дороже самой битовой операции, поэтому
    # его надо вычитать, а не приписывать телу функции.
    ("nop32", "call", _identity, "u32"),
    ("nop64to32", "call", _identity, "u64"),
    ("nop64to64", "call", _identity, "p64"),
    ("nopSE", "call", _identity2, "se"),
    ("nopSA", "call", _identity2, "sa"),

    ("bswap32", "bf", bits.bswap32, "u32"),
    ("bswap32", "branchy", bits.bswap32_branchy, "u32"),
    ("bswap32", "builtin", bits.hw_bswap32, "u32"),

    ("is_pow2", "bf", bits.is_pow2, "u64"),
    ("is_pow2", "branchy", bits.is_pow2_branchy, "u64"),
    ("is_pow2", "builtin", bits.hw_is_pow2, "u64"),

    ("parity32", "bf", bits.parity32, "u32"),
    ("parity32", "branchy", bits.parity32_branchy, "u32"),
    ("parity32", "builtin", bits.hw_parity32, "u32"),

    ("popcount32", "bf", bits.popcount32, "u32"),
    ("popcount32", "branchy", bits.popcount32_branchy, "u32"),
    ("popcount32", "builtin", bits.hw_popcount32, "u32"),

    ("ctz32", "bf", bits.ctz32, "nz32"),
    ("ctz32", "branchy", bits.ctz32_branchy, "nz32"),
    ("ctz32", "builtin", bits.hw_ctz32, "nz32"),

    ("clz32", "bf", bits.clz32, "nz32"),
    ("clz32", "branchy", bits.clz32_branchy, "nz32"),
    ("clz32", "builtin", bits.hw_clz32, "nz32"),

    ("next_pow2", "bf", bits.next_pow2, "p64"),
    ("next_pow2", "branchy", bits.next_pow2_branchy, "p64"),

    ("sign_extend", "bf", bits.sign_extend, "se"),
    ("sign_extend", "branchy", bits.sign_extend_branchy, "se"),

    ("sat_add32", "bf", bits.sat_add32, "sa"),
    ("sat_add32", "branchy", bits.sat_add32_branchy, "sa"),
]


def load(n):
    """Те же входы, что в Java и Go: генератор и порядок те же."""
    rnd = LCG(2024)
    d = {"u32": [], "nz32": [], "u64": [], "p64": [], "se": [], "sa": []}
    for _ in range(n):
        v = rnd.next()
        d["u32"].append((v >> 32) & M32)
        d["nz32"].append(((v >> 32) & M32) | 1)
        d["u64"].append(v)
        d["p64"].append(v >> 1)  # область next_pow2: x <= 2^63
        d["se"].append((v, 1 + ((v >> 58) % 64)))
        d["sa"].append((to_i32(v), to_i32(v >> 32)))
    return d


def bench():
    """Замеры. Вызов функции входит в измерение у всех вариантов одинаково,
    его цена - строка nop в сводке. В CPython вызов стоит дороже любой из
    девяти операций, поэтому тело получается только вычитанием.
    """
    print("lang,func,family,dataset,run,measure,ns_per_op,checksum")
    for ds, (n, reps) in (("l1", (1024, 128)), ("l3", (65536, 1))):
        data = load(n)
        ops = n * reps

        for name, family, fn, kind in CASES:
            arg = data[kind]
            two = isinstance(arg[0], tuple)

            def one_pass(fn=fn, arg=arg, two=two, reps=reps):
                acc = 0
                if two:
                    for _ in range(reps):
                        for x, y in arg:
                            acc += fn(x, y) & M64
                else:
                    for _ in range(reps):
                        for x in arg:
                            acc += fn(x) & M64
                return acc & M64

            one_pass()
            one_pass()  # прогрев
            for run in range(1, 4):
                for m in range(1, 8):
                    t0 = time.perf_counter_ns()
                    acc = one_pass()
                    dt = time.perf_counter_ns() - t0
                    print(f"python,{name},{family},{ds},{run},{m},{dt / ops:.6f},{acc}")


# --- деление на 7 и обмен ---
#
# // и % - вызовы C-функции, которая всегда делит. Замены на умножение
# здесь быть не может, компилятора нет. D - переменная, а не литерал:
# так у обоих вариантов одинаковый байткод.

D = 7


def bench6():
    n = 20000
    rnd = LCG(777)
    xs = [to_i32(rnd.next() >> 32) for _ in range(n)]

    print("lang,func,run,measure,ns_per_op,checksum")

    def run(name, fn):
        def one_pass():
            acc = 0
            for v in xs:
                acc += fn(v) & M64
            return acc & M64

        one_pass()
        one_pass()
        for run_ in range(1, 4):
            for m in range(1, 8):
                t0 = time.perf_counter_ns()
                acc = one_pass()
                dt = time.perf_counter_ns() - t0
                print(f"python,{name},{run_},{m},{dt / n:.6f},{acc}")

    run("d7", lambda x: x // 7)
    run("d7v", lambda x: x // D)
    run("m7", lambda x: x % 7)
    run("m7v", lambda x: x % D)

    # Варианты обмена здесь разные по числу байткодов. Накопитель
    # несимметричный: XOR всех трех переменных не зависит от перестановки.

    def swap_xor_pass():
        a, b, c = 1, 2, 3
        acc = 0
        for v in xs:
            a += v
            a ^= b
            b ^= a
            a ^= b
            b ^= c
            c ^= b
            b ^= c
            acc += a + (b << 1) + (c << 2)
        return acc & M64

    def swap_add_pass():
        a, b, c = 1, 2, 3
        acc = 0
        for v in xs:
            a += v
            a = a + b
            b = a - b
            a = a - b
            b = b + c
            c = b - c
            b = b - c
            acc += a + (b << 1) + (c << 2)
        return acc & M64

    def swap_tmp_pass():
        a, b, c = 1, 2, 3
        acc = 0
        for v in xs:
            a += v
            t = a
            a = b
            b = c
            c = t
            acc += a + (b << 1) + (c << 2)
        return acc & M64

    for name, fn in (("swap3_xor", swap_xor_pass),
                     ("swap3_add", swap_add_pass),
                     ("swap3_tmp", swap_tmp_pass)):
        fn()
        fn()
        for run_ in range(1, 4):
            for m in range(1, 8):
                t0 = time.perf_counter_ns()
                acc = fn()
                dt = time.perf_counter_ns() - t0
                print(f"python,{name},{run_},{m},{dt / n:.6f},{acc}")


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "bench"
    if mode == "check":
        rounds = int(sys.argv[2]) if len(sys.argv) > 2 else 64
        silent = len(sys.argv) > 3 and sys.argv[3] == "quiet"
        sys.exit(1 if check(rounds, silent) else 0)
    elif mode == "bench6":
        bench6()
    else:
        bench()
