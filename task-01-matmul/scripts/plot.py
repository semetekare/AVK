"""Графики по results/summary.csv.

    python3 scripts/plot.py

Первый график - время от n для шести порядков, обе оси логарифмические:
кубическая зависимость на таком графике выглядит прямой с наклоном 3.
Второй - только лучший вариант каждого языка, чтобы видеть разрыв между языками.
"""

import csv
import statistics
from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

ORDER = ["ijk", "ikj", "jik", "jki", "kij", "kji"]
LANGS = ["python", "java", "go", "c"]
LABELS = {"python": "Python", "java": "Java", "go": "Go", "c": "C"}


def load():
    data = defaultdict(dict)  # (lang, method) -> {n: seconds}
    with open("results/summary.csv") as f:
        for r in csv.DictReader(f):
            data[(r["lang"], r["method"])][int(r["n"])] = float(r["median_seconds"])
    return data


def fig_orders(data):
    fig, axes = plt.subplots(1, len(LANGS), figsize=(16, 4.2))
    for ax, lang in zip(axes, LANGS):
        for m in ORDER:
            pts = data.get((lang, m))
            if not pts:
                continue
            xs = sorted(pts)
            ax.plot(xs, [pts[x] for x in xs], "o-", label=m, markersize=3)
        ax.set_title(LABELS[lang])
        ax.set_xlabel("n")
        ax.set_ylabel("медиана, с")
        ax.set_xscale("log")
        ax.set_yscale("log")
        ax.grid(True, which="both", alpha=0.3)
        ax.legend(fontsize=8)
    fig.suptitle("Шесть порядков циклов: время от размера матрицы")
    fig.tight_layout()
    fig.savefig("results/matmul-orders.png", dpi=150)


def fig_best(data):
    fig, ax = plt.subplots(figsize=(7, 4.5))
    for lang, style in zip(LANGS, ["o-", "s-", "^-", "D-"]):
        best = {}
        for (l, m), pts in data.items():
            if l != lang:
                continue
            for n, t in pts.items():
                best[n] = min(best.get(n, 1e9), t)
        xs = sorted(best)
        ax.plot(xs, [best[x] for x in xs], style, label=LABELS[lang])
    ax.set_xlabel("n")
    ax.set_ylabel("медиана, с")
    ax.set_xscale("log")
    ax.set_yscale("log")
    ax.grid(True, which="both", alpha=0.3)
    ax.legend()
    ax.set_title("Лучший вариант на каждом языке")
    fig.tight_layout()
    fig.savefig("results/matmul-best.png", dpi=150)


def fig_strassen():
    times = defaultdict(list)
    with open("results/strassen.csv") as f:
        for row in csv.DictReader(f):
            times[row["method"], int(row["n"])].append(float(row["seconds"]))
    fig, ax = plt.subplots(figsize=(7, 4.5))
    for method in ("naive", "strassen"):
        ns = sorted(n for m, n in times if m == method)
        ax.plot(ns, [statistics.median(times[method, n]) for n in ns], "o-", label=method)
    ax.set(xscale="log", yscale="log", xlabel="n", ylabel="медиана, с",
           title="Обычное умножение и Штрассен")
    ax.grid(True, which="both", alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig("results/strassen.png", dpi=150)


def main():
    data = load()
    fig_orders(data)
    fig_best(data)
    fig_strassen()


if __name__ == "__main__":
    main()
