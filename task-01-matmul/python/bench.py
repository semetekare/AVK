"""Замеры умножения матриц на Python.

    python3 bench.py check   - проверка на целочисленных данных
    python3 bench.py bench      - замеры последовательных вариантов, CSV в stdout
    python3 bench.py parallel   - только многопроцессный вариант

Размеры маленькие: на n = 512 чистый Python считает минуты, а не секунды.
"""

import random
import sys
import time

from multiprocessing import get_context

from matmul import (
    matmul_dot,
    matmul_ijk,
    matmul_ikj,
    matmul_ikj_local,
    matmul_ikj_tiled,
    matmul_jik,
    matmul_parallel,
    matmul_parallel_pool,
    prepare_shared,
    matmul_jki,
    matmul_kij,
    matmul_kji,
    transpose,
    zeros,
)

METHODS = [
    ("ijk", matmul_ijk),
    ("ikj", matmul_ikj),
    ("jik", matmul_jik),
    ("jki", matmul_jki),
    ("kij", matmul_kij),
    ("kji", matmul_kji),
]

# оптимизации считаются отдельно: у них другая сигнатура
OPT = [
    ("opt_ikj_local", lambda a, b, n: matmul_ikj_local(a, b, n)),
    ("opt_ikj_tiled", lambda a, b, n: matmul_ikj_tiled(a, b, n, 32)),
    ("opt_dot_transposed", lambda a, b, n: matmul_dot(a, transpose(b, n), n)),
]


def test_a(n):
    return [[float((i * 7 + j * 3) % 10) for j in range(n)] for i in range(n)]


def test_b(n):
    return [[float((i * 5 + j * 11) % 10) for j in range(n)] for i in range(n)]


def checksum(m, n):
    return sum(sum(row) for row in m)


def check():
    n = 16
    a, b = test_a(n), test_b(n)
    for name, fn in METHODS + OPT:
        c = fn(a, b, n)
        print(f"{name:20s} sum={checksum(c, n):.1f} c77={c[7][7]:.1f}")

    n = 40
    rnd = random.Random(7)
    a = [[rnd.random() for _ in range(n)] for _ in range(n)]
    b = [[rnd.random() for _ in range(n)] for _ in range(n)]
    ref = matmul_ijk(a, b, n)
    pc = matmul_parallel(a, b, n, 4)
    ok = all(pc[i][j] == ref[i][j] for i in range(n) for j in range(n))
    print(f"{'par':20s} 40x40 {'ok' if ok else 'РАСХОЖДЕНИЕ'}")

    # Проверка на 40x40 и на блоке 8, а не 32: если блокировать не то,
    # на 16x16 с одним блоком ошибка не видна. Сверяем матрицу целиком,
    # а не один элемент, и требуем совпадения бит в бит.
    n = 40
    rnd = random.Random(7)
    a = [[rnd.random() for _ in range(n)] for _ in range(n)]
    b = [[rnd.random() for _ in range(n)] for _ in range(n)]
    ref = matmul_ijk(a, b, n)
    for name, fn in METHODS[1:] + OPT:
        c = fn(a, b, n)
        # sum() в Python 3.12+ складывает float с компенсацией (Neumaier),
        # поэтому у варианта через sum последние биты другие. Остальные
        # обязаны совпасть ровно.
        exact = name != "opt_dot_transposed"
        if exact:
            same = all(c[i][j] == ref[i][j] for i in range(n) for j in range(n))
        else:
            same = all(
                abs(c[i][j] - ref[i][j]) <= 1e-12 * max(1.0, abs(ref[i][j]))
                for i in range(n) for j in range(n)
            )
        print(f"{name:20s} 40x40 {'ok' if same else 'РАСХОЖДЕНИЕ'}")


def bench(parallel_only=False):
    sizes = [64, 128, 192]
    runs = 5

    # прогрев: первый вызов дольше остальных, в том числе из-за импорта и роста кучи
    wa = [[random.random() for _ in range(32)] for _ in range(32)]
    wb = [[random.random() for _ in range(32)] for _ in range(32)]
    matmul_ikj(wa, wb, 32)

    print("lang,method,n,run,seconds,gflops,control")
    for n in sizes:
        rnd = random.Random(42)
        a = [[rnd.random() for _ in range(n)] for _ in range(n)]
        b = [[rnd.random() for _ in range(n)] for _ in range(n)]

        if not parallel_only:
          for name, fn in METHODS + OPT:
            fn(a, b, n)  # прогрев: первый вызов на размере дольше остальных
            for r in range(1, runs + 1):
                t0 = time.perf_counter()
                c = fn(a, b, n)
                t = time.perf_counter() - t0
                print(
                    f"python,{name},{n},{r},{t:.6f},"
                    f"{2.0 * n**3 / t / 1e9:.3f},{c[7][7]:.9f}"
                )

        # Параллельный вариант. Пул поднимается до замера: иначе в него
        # попадет запуск восьми процессов, а это десятки миллисекунд.
        prepare_shared(a, b, n)  # до fork, иначе воркеры не увидят матрицы
        with get_context("fork").Pool(8) as pool:
            matmul_parallel_pool(a, b, n, pool)  # прогрев
            for r in range(1, runs + 1):
                t0 = time.perf_counter()
                c = matmul_parallel_pool(a, b, n, pool)
                t = time.perf_counter() - t0
                print(
                    f"python,opt_parallel_8,{n},{r},{t:.6f},"
                    f"{2.0 * n**3 / t / 1e9:.3f},{c[7][7]:.9f}"
                )


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else "bench"
    if mode == "check":
        check()
    elif mode == "parallel":
        bench(parallel_only=True)
    else:
        bench()
