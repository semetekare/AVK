"""C = A * B для квадратных матриц n x n.

Шесть функций - это один и тот же алгоритм, в котором по-разному
вложены циклы i, j, k. Порядок в имени = порядок циклов:
ijk значит

    for i: for j: for k: ...

i и j - строка и столбец результата, k - индекс суммирования.
Число умножений и сложений у всех шести одинаковое, 2*n^3.
"""

from operator import mul

# Многопроцессность: потоки в CPython не помогут, GIL не отдаст
# байт-код двум ядрам одновременно, поэтому работаем процессами.
from multiprocessing import get_context


def zeros(n):
    # Отдельные строки, а не [row] * n: иначе все строки - один и тот же список.
    return [[0.0] * n for _ in range(n)]


def matmul_ijk(a, b, n):
    c = zeros(n)
    for i in range(n):
        for j in range(n):
            s = 0.0
            for k in range(n):
                s += a[i][k] * b[k][j]
            c[i][j] = s
    return c


def matmul_ikj(a, b, n):
    # Считаем не по одному элементу, а сразу всю строку c[i].
    # a[i][k] берется один раз и размножается по строке b[k].
    c = zeros(n)
    for i in range(n):
        for k in range(n):
            z = a[i][k]
            for j in range(n):
                c[i][j] += z * b[k][j]
    return c


def matmul_jik(a, b, n):
    c = zeros(n)
    for j in range(n):
        for i in range(n):
            s = 0.0
            for k in range(n):
                s += a[i][k] * b[k][j]
            c[i][j] = s
    return c


def matmul_jki(a, b, n):
    # j снаружи: по b идем по столбцу, по c тоже по столбцу.
    c = zeros(n)
    for j in range(n):
        for k in range(n):
            z = b[k][j]
            for i in range(n):
                c[i][j] += a[i][k] * z
    return c


def matmul_kij(a, b, n):
    # k снаружи - это ikj, у которого наружу вынесли сумму.
    # Внутри бежим по j, то есть по подряд идущим элементам строк.
    c = zeros(n)
    for k in range(n):
        bk = b[k]
        for i in range(n):
            z = a[i][k]
            ci = c[i]
            for j in range(n):
                ci[j] += z * bk[j]
    return c


def matmul_kji(a, b, n):
    c = zeros(n)
    for k in range(n):
        bk = b[k]
        for j in range(n):
            z = bk[j]
            for i in range(n):
                c[i][j] += a[i][k] * z
    return c


# --- дальше не шесть порядков, а попытки ускорить лучший из них ---


def matmul_ikj_local(a, b, n):
    # Тот же ikj, но строка c[i] и строка a[i] вынесены в локальные имена.
    # В CPython c[i][j] += ... - это три словарных поиска на каждую операцию.
    c = zeros(n)
    for i in range(n):
        ci = c[i]
        ai = a[i]
        for k in range(n):
            z = ai[k]
            bk = b[k]
            for j in range(n):
                ci[j] += z * bk[j]
    return c


def matmul_ikj_tiled(a, b, n, block=32):
    # Блочный ikj: i и k идут блоками, j по всей строке.
    # Так блок строк B (block x n) дольше живет в кэше.
    # Внутри блока порядок операций тот же, поэтому сумма копится в том же
    # порядке k и результат совпадает с ikj бит в бит.
    c = zeros(n)
    for i0 in range(0, n, block):
        i1 = min(i0 + block, n)
        for k0 in range(0, n, block):
            k1 = min(k0 + block, n)
            for i in range(i0, i1):
                ci = c[i]
                ai = a[i]
                for k in range(k0, k1):
                    z = ai[k]
                    bk = b[k]
                    for j in range(n):
                        ci[j] += z * bk[j]
    return c


def transpose(b, n):
    # bt[j][i] = b[i][j]. Нужна для варианта с суммой через map.
    bt = [[0.0] * n for _ in range(n)]
    for i in range(n):
        bi = b[i]
        for j in range(n):
            bt[j][i] = bi[j]
    return bt


def matmul_dot(a, bt, n):
    # Скалярное произведение двух списков силами C: sum(map(mul, ...)).
    # Цикл по k все равно есть, но он внутри sum, а не в байт-коде Python.
    return [[sum(map(mul, row, col)) for col in bt] for row in a]


# Процессам нужны сами матрицы. Через аргументы Pool.map они копируются
# каждому воркеру (pickle), и на n=192 это дороже самого счета.
# Поэтому кладем матрицы в глобальные имена ДО создания пула: при fork
# потомки наследуют память и не копируют ничего, пока только читают.
_SHARED = {}


def _rows_worker(bounds):
    i0, i1 = bounds
    a, b, n = _SHARED["a"], _SHARED["b"], _SHARED["n"]
    c = zeros(n)
    for i in range(i0, i1):
        ci = c[i]
        ai = a[i]
        for k in range(n):
            z = ai[k]
            bk = b[k]
            for j in range(n):
                ci[j] += z * bk[j]
    return i0, c


def prepare_shared(a, b, n):
    """Запомнить матрицы до создания пула.

    Порядок важен: при fork потомок получает копию памяти родителя
    в момент fork. Если положить матрицы в _SHARED после, воркеры
    увидят пустой словарь.
    """
    _SHARED["a"], _SHARED["b"], _SHARED["n"] = a, b, n


def _row_bounds(n, workers):
    step = (n + workers - 1) // workers
    out = []
    for t in range(workers):
        i0 = t * step
        i1 = min(i0 + step, n)
        if i0 < i1:
            out.append((i0, i1))
    return out


def matmul_parallel(a, b, n, workers=8):
    """Считает строки C в нескольких процессах.

    Потоки здесь не годятся: GIL не пускает два потока в байт-код
    одновременно, и выигрыша не будет. Процессы память не делят,
    поэтому матрицы передаются через fork.
    """
    prepare_shared(a, b, n)
    bounds = _row_bounds(n, workers)
    with get_context("fork").Pool(len(bounds)) as pool:
        parts = pool.map(_rows_worker, bounds)
    c = zeros(n)
    for i0, part in parts:
        # part - целая матрица n x n, заполнены только строки воркера
        c[i0:i0 + len(part)] = part[i0:i0 + len(part)]
    return c


def matmul_parallel_pool(a, b, n, pool, workers=8):
    """То же, но пул создан снаружи: его запуск не попадает в замер."""
    _SHARED["a"], _SHARED["b"], _SHARED["n"] = a, b, n
    parts = pool.map(_rows_worker, _row_bounds(n, workers))
    c = zeros(n)
    for i0, part in parts:
        c[i0:i0 + len(part)] = part[i0:i0 + len(part)]
    return c
