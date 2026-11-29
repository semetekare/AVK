"""Графики по results/summary.csv.

    python3 scripts/plot.py

Три графика:

1. суммы: относительная ошибка четырех способов в float и double, обе оси
   логарифмические — разница между forward и kahan в float шесть порядков;
2. субнормальные: время на 10^8 умножений по конфигурациям FTZ/DAZ;
3. цена операций: наносекунды на операцию для сложения, умножения, деления,
   корня и Кэхэна.
"""

import csv
import statistics
from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

METHODS = ["forward", "backward", "pairwise", "kahan"]
CONFIGS = ["base", "ftz", "daz", "ftz+daz", "default"]


def load():
    sums = defaultdict(dict)
    sub = defaultdict(dict)
    ops = defaultdict(dict)
    with open("results/summary.csv") as f:
        for r in csv.DictReader(f):
            if r["table"] == "sums":
                sums[(r["type"], r["method"])][r["config"]] = float(r["rel_error_or_ns"])
            elif r["table"] == "subnormal":
                sub[(r["config"], r["method"])][r["start"]] = float(r["median_seconds"])
            elif r["table"] == "ops":
                ops[r["type"]][r["method"]] = float(r["rel_error_or_ns"])
    return sums, sub, ops


def fig_sums(sums):
    fig, ax = plt.subplots(figsize=(7.5, 4.5))
    width = 0.35
    for i, typ in enumerate(("float", "double")):
        xs = [j + (i - 0.5) * width for j in range(len(METHODS))]
        ys = [abs(sums[(typ, m)]["ieee"]) for m in METHODS]
        bars = ax.bar(xs, ys, width, label=typ)
        for b, y in zip(bars, ys):
            ax.text(b.get_x() + b.get_width() / 2, y * 1.4, f"{y:.0e}",
                    ha="center", fontsize=7, rotation=90)
    ax.set_xticks(range(len(METHODS)))
    ax.set_xticklabels(METHODS)
    ax.set_yscale("log")
    ax.set_ylabel("|относительная ошибка|")
    ax.set_title("Сумма 1/i, n = 10^7: ошибка четырех способов")
    ax.grid(True, axis="y", which="both", alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig("results/sums-error.png", dpi=150)
    plt.close(fig)


def fig_subnormal(sub):
    fig, ax = plt.subplots(figsize=(8, 4.5))
    width = 0.35
    xs = range(len(CONFIGS))
    for i, profile in enumerate(("keep", "decay")):
        norm = [sub[(c, profile)].get("normal", 0) for c in CONFIGS]
        subn = [sub[(c, profile)].get("subnormal", 0) for c in CONFIGS]
        ax.bar([x + (i - 0.5) * width for x in xs], norm, width,
               label=f"{profile}: старт 1.0")
        ax.bar([x + (i - 0.5) * width for x in xs], subn, width,
               label=f"{profile}: старт 1e-38", alpha=0.55, hatch="//")
    ax.set_xticks(list(xs))
    ax.set_xticklabels(CONFIGS)
    ax.set_ylabel("медиана, с (10^8 умножений)")
    ax.set_title("Субнормальные числа: FTZ/DAZ и -ffast-math")
    ax.grid(True, axis="y", alpha=0.3)
    ax.legend(fontsize=8)
    fig.tight_layout()
    fig.savefig("results/subnormal.png", dpi=150)
    plt.close(fig)


def fig_sweep():
    import csv as _csv
    rows = []
    with open("results/sweep.csv") as f:
        for r in _csv.DictReader(f):
            rows.append(r)
    blocks = sorted({int(r["block"]) for r in rows})
    fig, ax = plt.subplots(figsize=(7, 4.5))
    for cfg, style in (("base", "o-"), ("ftz", "s--")):
        ratio = []
        for b in blocks:
            sub = [float(r["seconds"]) for r in rows
                   if r["config"] == cfg and int(r["block"]) == b and r["start"] == "subnormal"]
            nor = [float(r["seconds"]) for r in rows
                   if r["config"] == cfg and int(r["block"]) == b and r["start"] == "normal"]
            ratio.append(statistics.median(sub) / statistics.median(nor))
        ax.plot(blocks, ratio, style, label=cfg)
    ax.axhline(1.0, color="grey", linewidth=0.8)
    ax.set_xscale("log")
    ax.set_xlabel("блок между сбросами, итераций")
    ax.set_ylabel("время(1e-38) / время(1.0)")
    ax.set_title("Остаток штрафа за субнормальные при FTZ")
    ax.grid(True, which="both", alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig("results/subnormal-sweep.png", dpi=150)
    plt.close(fig)


def fig_ops(ops):
    fig, ax = plt.subplots(figsize=(7.5, 4.5))
    names = ["add", "mul", "div", "sqrt", "kahan"]
    width = 0.35
    for i, typ in enumerate(("float", "double")):
        xs = [j + (i - 0.5) * width for j in range(len(names))]
        ys = [ops[typ][n] for n in names]
        bars = ax.bar(xs, ys, width, label=typ)
        for b, y in zip(bars, ys):
            ax.text(b.get_x() + b.get_width() / 2, y + 0.05, f"{y:.2f}",
                    ha="center", fontsize=7)
    ax.set_xticks(range(len(names)))
    ax.set_xticklabels(names)
    ax.set_ylabel("нс на операцию (задержка цепочки)")
    ax.set_title("Цена операций: сложение, умножение, деление, корень, Кэхэн")
    ax.grid(True, axis="y", alpha=0.3)
    ax.legend()
    fig.tight_layout()
    fig.savefig("results/ops.png", dpi=150)
    plt.close(fig)


def main():
    sums, sub, ops = load()
    fig_sums(sums)
    fig_subnormal(sub)
    fig_ops(ops)
    fig_sweep()


if __name__ == "__main__":
    main()
