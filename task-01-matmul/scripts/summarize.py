"""Сводка по сырым замерам results/matmul.csv.

    python3 scripts/summarize.py

Пишет results/summary.md (таблица для отчета) и results/summary.csv
(медиана, разброс, GFLOPS на клетку; по нему строятся графики).
"""

import csv
import statistics
from collections import defaultdict

ORDER = ["ijk", "ikj", "jik", "jki", "kij", "kji"]


def rank(method):
    # Фиксированный порядок: сначала шесть перестановок, потом оптимизации.
    # Иначе алфавит ставит kij раньше ijk и таблица читается хуже.
    return ORDER.index(method) if method in ORDER else 10 + len(method)


def main():
    rows = defaultdict(list)
    with open("results/matmul.csv") as f:
        for r in csv.DictReader(f):
            rows[(r["lang"], r["method"], int(r["n"]))].append(
                (float(r["seconds"]), float(r["control"]))
            )

    out = []
    out.append("| язык | метод | n | медиана, с | разброс | GFLOPS |")
    out.append("|---|---|---|---|---|---|")

    keys = sorted(rows, key=lambda k: (k[0], k[2], rank(k[1])))
    with open("results/summary.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["lang", "method", "n", "median_seconds", "spread", "gflops", "control"])
        for lang, method, n in keys:
            times = [t for t, _ in rows[(lang, method, n)]]
            ctrl = rows[(lang, method, n)][0][1]
            med = statistics.median(times)
            # разброс = (max-min)/медиана: видно, где числу нельзя верить
            spread = (max(times) - min(times)) / med
            gflops = 2.0 * n**3 / med / 1e9
            out.append(
                f"| {lang} | {method} | {n} | {med:.4f} | {spread:.0%} | {gflops:.2f} |"
            )
            w.writerow([lang, method, n, f"{med:.6f}", f"{spread:.4f}",
                        f"{gflops:.3f}", f"{ctrl:.9f}"])

    with open("results/summary.md", "w") as f:
        f.write("\n".join(out) + "\n")
    print("\n".join(out))


if __name__ == "__main__":
    main()
