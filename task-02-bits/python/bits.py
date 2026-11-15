"""Девять битовых функций без ветвлений.

Ширины в Python нет, поэтому каждая операция явно маскируется - иначе
результат разойдется с Go и Java на больших входах.
"""

M32 = 0xFFFFFFFF
M64 = 0xFFFFFFFFFFFFFFFF


def bswap32(x):
    """Развернуть порядок байтов в 32-битном слове."""
    x &= M32
    return (
        (x & 0xFF) << 24
        | (x & 0xFF00) << 8
        | (x >> 8) & 0xFF00
        | (x >> 24) & 0xFF
    ) & M32


def is_pow2(x):
    """1, если x - степень двойки (x: 64-битное беззнаковое)."""
    x &= M64
    # x & (x-1) обнуляет младшую единицу: у степени двойки остается 0.
    # Но у нуля тоже 0, поэтому нужен второй множитель «x не ноль».
    # (v | -v) >> 63 равно 1 при v != 0 и 0 при v == 0.
    d = x & (x - 1)
    nz = ((x | -x) & M64) >> 63
    dnz = ((d | -d) & M64) >> 63
    return nz & (1 - dnz)


def parity32(x):
    """1, если число единичных битов нечетно."""
    x &= M32
    # Сворачиваем 32 бита в 4, дальше 16-битная таблица четности:
    # в 0x6996 на месте бита номер n лежит четность числа n.
    x ^= x >> 16
    x ^= x >> 8
    x ^= x >> 4
    return (0x6996 >> (x & 0xF)) & 1


def popcount32(x):
    """Число единичных битов."""
    x &= M32
    # SWAR: складываем биты парами, четверками, байтами; умножение на
    # 0x01010101 собирает сумму четырех байт в старший байт.
    x = (x - ((x >> 1) & 0x55555555)) & M32
    x = ((x & 0x33333333) + ((x >> 2) & 0x33333333)) & M32
    x = ((x + (x >> 4)) & 0x0F0F0F0F) & M32
    return ((x * 0x01010101) & M32) >> 24


def ctz32(x):
    """Число хвостовых нулей, x != 0."""
    x &= M32
    # x & -x оставляет младшую единицу, минус один дает маску младших нулей.
    y = ((x & -x) - 1) & M32
    y = (y - ((y >> 1) & 0x55555555)) & M32
    y = ((y & 0x33333333) + ((y >> 2) & 0x33333333)) & M32
    y = ((y + (y >> 4)) & 0x0F0F0F0F) & M32
    return ((y * 0x01010101) & M32) >> 24


def clz32(x):
    """Число ведущих нулей, x != 0."""
    x &= M32
    # Размазываем старшую единицу вниз: все биты ниже нее станут единицами,
    # и число ведущих нулей = 32 - населенность.
    x |= x >> 1
    x |= x >> 2
    x |= x >> 4
    x |= x >> 8
    x |= x >> 16
    x = (x - ((x >> 1) & 0x55555555)) & M32
    x = ((x & 0x33333333) + ((x >> 2) & 0x33333333)) & M32
    x = ((x + (x >> 4)) & 0x0F0F0F0F) & M32
    return 32 - (((x * 0x01010101) & M32) >> 24)


def next_pow2(x):
    """Ближайшая степень двойки сверху (x <= 2^63)."""
    x &= M64
    # Для x >= 1: 2^(popcount(smear(x-1))). У нуля x-1 = 0xFFFF...F, smear
    # дает 64 единицы, и (64 & 63) = 0, то есть 1 << 0 = 1 - ответ для нуля.
    y = (x - 1) & M64
    y |= y >> 1
    y |= y >> 2
    y |= y >> 4
    y |= y >> 8
    y |= y >> 16
    y |= y >> 32
    y = (y - ((y >> 1) & 0x5555555555555555)) & M64
    y = ((y & 0x3333333333333333) + ((y >> 2) & 0x3333333333333333)) & M64
    y = ((y + (y >> 4)) & 0x0F0F0F0F0F0F0F0F) & M64
    return (1 << ((((y * 0x0101010101010101) & M64) >> 56) & 63)) & M64


def sign_extend(x, b):
    """b младших бит как знаковое (1 <= b <= 64)."""
    x &= M64
    # Знаковый бит - b-1; вычитание его же дважды и есть расширение:
    # (v ^ m) - m. Сдвиги маскируются на 63: при b = 64 без маски получился
    # бы сдвиг на 0 и маска 0 вместо всех единиц.
    m = (1 << ((b - 1) & 63)) & M64
    mask = M64 >> ((64 - b) & 63)
    v = x & mask
    r = ((v ^ m) - m) & M64
    # Обратно в знаковое без if: (r ^ 2^63) - 2^63.
    return (r ^ (1 << 63)) - (1 << 63)


def sat_add32(a, b):
    """Сложение int32 с насыщением."""
    # Складываем в 64 битах: там переполнения нет и есть где сравнить с
    # границами. (s - hi) >> 63 равно -1, пока s < hi, и 0 после.
    s = a + b
    hi = (1 << 31) - 1
    lo = -(1 << 31)
    t = s + ((hi - s) & ~((s - hi) >> 63))
    t = t + ((lo - t) & ~((lo - t) >> 63))
    return t


# --- ветвящиеся версии, только для замеров ---


def bswap32_branchy(x):
    x &= M32
    r = 0
    for _ in range(4):
        r = ((r << 8) | (x & 0xFF)) & M32
        x >>= 8
    return r


def is_pow2_branchy(x):
    x &= M64
    if x == 0:
        return 0
    if x & (x - 1) == 0:
        return 1
    return 0


def parity32_branchy(x):
    x &= M32
    p = 0
    while x:
        p ^= x & 1
        x >>= 1
    return p


def popcount32_branchy(x):
    x &= M32
    c = 0
    while x:
        c += x & 1
        x >>= 1
    return c


def ctz32_branchy(x):
    x &= M32
    n = 0
    while x & 1 == 0:
        n += 1
        x >>= 1
    return n


def clz32_branchy(x):
    x &= M32
    n = 0
    while x & 0x80000000 == 0:
        n += 1
        x = (x << 1) & M32
    return n


def next_pow2_branchy(x):
    x &= M64
    if x <= 1:
        return 1
    p = 1
    while p < x:
        p <<= 1
    return p


def sign_extend_branchy(x, b):
    x &= M64
    if b == 64:
        return (x ^ (1 << 63)) - (1 << 63)
    m = 1 << (b - 1)
    v = x & ((m << 1) - 1)
    if v & m:
        return v - (m << 1)
    return v


def sat_add32_branchy(a, b):
    s = a + b
    if s > (1 << 31) - 1:
        return (1 << 31) - 1
    if s < -(1 << 31):
        return -(1 << 31)
    return s


# --- встроенные методы: эталон для сверки и точка сравнения ---


def hw_bswap32(x):
    return int.from_bytes((x & M32).to_bytes(4, "little"), "big")


def hw_is_pow2(x):
    return 1 if (x & M64).bit_count() == 1 else 0


def hw_parity32(x):
    return (x & M32).bit_count() & 1


def hw_popcount32(x):
    return (x & M32).bit_count()


def hw_ctz32(x):
    # bit_length - тоже встроенный метод, но не битовая функция.
    return ((x & -x) & M32).bit_length() - 1


def hw_clz32(x):
    return 32 - (x & M32).bit_length()


# --- сдвиги, деление на 7, обмен: в Python только семантика ---


def f_and(x):
    return x & 0xFF


def f_or(x):
    return x | 1


def f_shl(x):
    return (x << 3) & M32


def f_sar(x):
    # Знак сохраняется: -1024 >> 3 = -128.
    return x >> 3


def f_shr(x):
    # Логический сдвиг только через маску: беззнаковых типов нет.
    return (x & M32) >> 3


def f_xor(x):
    return (x ^ (x >> 16)) & M32


def d7(x):
    # Python округляет вниз, Go и Java - к нулю. Для отрицательных это
    # разные числа, поэтому деление приходится эмулировать.
    q = abs(x) // 7
    return q if x >= 0 else -q


def m7(x):
    return x - 7 * d7(x)


def d7v(x, d):
    q = abs(x) // abs(d)
    return q if (x >= 0) == (d > 0) else -q


def m7v(x, d):
    return x - d * d7v(x, d)


def swap3_xor(a, b, c):
    a ^= b
    b ^= a
    a ^= b
    b ^= c
    c ^= b
    b ^= c
    return a, b, c


def swap3_add(a, b, c):
    a = a + b
    b = a - b
    a = a - b
    b = b + c
    c = b - c
    b = b - c
    return a, b, c


def swap3_tmp(a, b, c):
    t = a
    a = b
    b = c
    c = t
    return a, b, c
