#!/usr/bin/env python3
"""Графики латентности и пропускной способности.

    python3 scripts/plot.py

Читает results/latency.csv и results/bandwidth.csv,
пишет results/memory-latency.png и results/memory-bandwidth.png.
"""
import csv
import os
import statistics
from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.ticker import FuncFormatter, LogLocator

HERE = os.path.dirname(os.path.abspath(__file__))
TASK = os.path.dirname(HERE)
RES = os.path.join(TASK, "results")

plt.rcParams.update({
    "figure.facecolor": "white",
    "axes.facecolor": "white",
    "axes.grid": True,
    "grid.alpha": 0.3,
    "font.size": 9,
    "axes.titlesize": 10,
    "legend.fontsize": 8,
    "figure.dpi": 150,
})

CACHE_LINES = [
    (32 * 1024, "L1 32 КиБ"),
    (1024 * 1024, "L2 1 МиБ"),
    (16 * 1024 * 1024, "L3 16 МиБ"),
]


def read_csv(name):
    path = os.path.join(RES, name)
    if not os.path.exists(path):
        return []
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def by_bytes(rows, value_fn):
    groups = defaultdict(list)
    for r in rows:
        groups[int(r["bytes"])].append(value_fn(r))
    return {k: statistics.median(v) for k, v in groups.items()}


def fmt_size(v, _pos=None):
    if v >= 1024**3:
        return f"{v / 1024**3:g}G"
    if v >= 1024**2:
        return f"{v / 1024**2:g}M"
    if v >= 1024:
        return f"{v / 1024:g}K"
    return str(v)


def add_cache_lines(ax):
    for x, label in CACHE_LINES:
        ax.axvline(x, color="#9aa0a6", linestyle="--", linewidth=0.8, zorder=0)
        ax.annotate(label, xy=(x, 0.97), xycoords=("data", "axes fraction"),
                    xytext=(3, 0), textcoords="offset points",
                    fontsize=7, color="#555555", rotation=90, va="top")


def plot_latency():
    rows = read_csv("latency.csv")
    if not rows:
        print("plot.py: нет results/latency.csv")
        return
    ns = by_bytes(rows, lambda r: float(r["ns_min"]))
    cyc = by_bytes(rows, lambda r: float(r["cycles_at_min"]) / float(r["steps"]))
    xs = sorted(ns)
    ys = [ns[x] for x in xs]
    yc = [cyc[x] for x in xs]

    fig, ax = plt.subplots(figsize=(9.0, 4.8))
    ax.plot(xs, ys, "o-", markersize=3, linewidth=1.4, color="#1f4e79",
            label="нс на обращение")
    ax.set_xscale("log", base=2)
    ax.set_yscale("log")
    ax.set_xlabel("размер массива, байт")
    ax.set_ylabel("латентность, нс (лог. шкала)")
    ax.set_title("Pointer chasing, минимум из 5 прогонов")
    ax.xaxis.set_major_locator(LogLocator(base=2, subs=(1.0,)))
    ax.xaxis.set_minor_locator(LogLocator(base=2, subs=()))
    ax.xaxis.set_major_formatter(FuncFormatter(fmt_size))
    ax.tick_params(axis="x", labelrotation=45, labelsize=7)
    ax.set_xlim(min(xs) / 1.5, max(xs) * 1.5)
    ax.set_ylim(min(ys) / 1.5, max(ys) * 1.5)
    add_cache_lines(ax)

    ax2 = ax.twinx()
    ax2.plot(xs, yc, "s--", markersize=3, linewidth=1.1, color="#b05a2a",
             label="тактов на обращение")
    ax2.set_yscale("log")
    ax2.set_ylabel("такты на обращение (лог. шкала)")
    ax2.set_ylim(min(yc) / 1.5, max(yc) * 1.5)
    ax2.grid(False)

    lines = ax.get_lines()[:1] + ax2.get_lines()[:1]
    ax.legend(lines, [l.get_label() for l in lines], loc="upper left")
    fig.tight_layout()
    out = os.path.join(RES, "memory-latency.png")
    fig.savefig(out)
    plt.close(fig)
    print("plot.py:", out)


def plot_bandwidth():
    rows = read_csv("bandwidth.csv")
    if not rows:
        print("plot.py: нет results/bandwidth.csv")
        return
    data = {}
    for op in ("read", "write"):
        data[op] = by_bytes([r for r in rows if r["op"] == op],
                            lambda r: float(r["gbps"]))
    xs = sorted(set(data["read"]) | set(data["write"]))
    fig, ax = plt.subplots(figsize=(9.0, 4.8))
    ax.plot(xs, [data["read"].get(x) for x in xs], "o-", markersize=3,
            linewidth=1.4, color="#1f4e79", label="чтение (сумма слов)")
    ax.plot(xs, [data["write"].get(x) for x in xs], "s-", markersize=3,
            linewidth=1.4, color="#b05a2a", label="запись (заполнение слов)")
    ax.set_xscale("log", base=2)
    ax.set_xlabel("размер массива, байт")
    ax.set_ylabel("пропускная способность, ГБ/с")
    ax.set_title("Потоковое чтение и запись, один поток, -O3 -march=native")
    ax.xaxis.set_major_locator(LogLocator(base=2, subs=(1.0,)))
    ax.xaxis.set_minor_locator(LogLocator(base=2, subs=()))
    ax.xaxis.set_major_formatter(FuncFormatter(fmt_size))
    ax.tick_params(axis="x", labelrotation=45, labelsize=7)
    ax.set_xlim(min(xs) / 1.5, max(xs) * 1.5)
    ax.set_ylim(0, max(max(v.values()) for v in data.values()) * 1.15)
    add_cache_lines(ax)
    ax.legend(loc="upper right")
    fig.tight_layout()
    out = os.path.join(RES, "memory-bandwidth.png")
    fig.savefig(out)
    plt.close(fig)
    print("plot.py:", out)


if __name__ == "__main__":
    plot_latency()
    plot_bandwidth()
