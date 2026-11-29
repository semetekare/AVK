"""Сводка по замерам results/matmul.csv и results/c-matmul.csv.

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
    for filename in ("results/matmul.csv", "results/c-matmul.csv"):
        with open(filename) as f:
            for r in csv.DictReader(f):
                rows[(r["lang"], r["method"], int(r["n"]))].append(
                    (float(r["seconds"]), float(r["control"]))
                )

    for n in sorted({n for lang, _, n in rows if lang == "c"}):
        controls = {ctrl.hex() for method in ORDER for _, ctrl in rows["c", method, n]}
        if len(controls) != 1 or any(len(rows["c", method, n]) != 5 for method in ORDER):
            raise SystemExit(f"C n={n}: неверное число замеров или не совпал control")

    out = []
    out.append("| язык | метод | n | медиана, с | разброс | GFLOPS |")
    out.append("|---|---|---|---|---|---|")

    keys = sorted(rows, key=lambda k: (k[0], k[2], rank(k[1])))
    with open("results/summary.csv", "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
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
