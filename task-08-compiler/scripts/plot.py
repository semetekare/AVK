#!/usr/bin/env python3
"""Графики: время от флагов и цена инструментов.

    python3 scripts/plot.py

Читает results/flags.csv, пишет
results/flags-time.png.
"""
import csv
import os
import sys

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

HERE = os.path.dirname(os.path.abspath(__file__))
TASK = os.path.dirname(HERE)
RES = os.path.join(TASK, "results")

ORDER = ["O0", "O1", "O2", "O3", "native"]
LABEL = {
    "O0": "-O0",
    "O1": "-O1",
    "O2": "-O2",
    "O3": "-O3",
    "native": "-O3\nnative",
}


def read_csv(path):
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def plot_flags():
    rows = read_csv(os.path.join(RES, "flags.csv"))
    by = {r["label"]: r for r in rows}
    labels = [k for k in ORDER if k in by]
    if not labels:
        print("plot.py: в flags.csv нет ожидаемых меток", file=sys.stderr)
        return 1

    ns = [float(by[k]["ns_per_elem"]) for k in labels]
    text = [int(by[k]["text_bytes"]) / 1024 for k in labels]
    xs = list(range(len(labels)))

    fig, (ax, ax2) = plt.subplots(
        2, 1, figsize=(7.2, 6.0), sharex=True, gridspec_kw={"height_ratios": [2, 1]}
    )

    bars = ax.bar(xs, ns, color="#3b6ea5", width=0.6)
    ax.set_ylabel("Время, нс на элемент")
    ax.set_title("Сложение двух массивов, N = 1 000 000, медиана 3 серий по 5 прогонов")
    ax.grid(axis="y", alpha=0.3)
    ax.set_ylim(0, max(ns) * 1.18)
    for b, v in zip(bars, ns):
        ax.annotate(
            f"{v:.2f}",
            (b.get_x() + b.get_width() / 2, v),
            textcoords="offset points",
            xytext=(0, 3),
            ha="center",
            fontsize=8,
        )

    ax2.bar(xs, text, color="#a5563b", width=0.6)
    ax2.set_ylabel("Размер .text, KiB")
    ax2.set_xlabel("Флаги сборки")
    ax2.grid(axis="y", alpha=0.3)
    ax2.set_ylim(0, max(text) * 1.18)
    for i, v in zip(xs, text):
        ax2.annotate(
            f"{v:.2f}",
            (i, v),
            textcoords="offset points",
            xytext=(0, 3),
            ha="center",
            fontsize=8,
        )

    ax2.set_xticks(xs)
    ax2.set_xticklabels([LABEL[k] for k in labels])

    fig.tight_layout()
    out = os.path.join(RES, "flags-time.png")
    fig.savefig(out, dpi=140)
    plt.close(fig)
    print("plot.py:", out)
    return 0


if __name__ == "__main__":
    sys.exit(plot_flags())
