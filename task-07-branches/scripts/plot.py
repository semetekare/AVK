import csv
import os
import statistics
from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt

RESULTS = "results"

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

COLORS = {
    "mul": "#d68910", "if": "#c0392b", "tern": "#2471a3", "arith": "#1e8449", "all": "#7f8c8d",
    "mask": "#8e44ad", "goto": "#d35400", "branchless": "#16a085",
    "classic": "#c0392b", "prefetch": "#d68910", "eytzinger": "#8e44ad",
}

MARKERS = {
    "if": "o", "tern": "s", "arith": "^", "all": "D",
    "mask": "v", "goto": "P", "branchless": "X",
}
LABELS = {
    "if": "if (ветка)", "tern": "тернарный (cmov)", "arith": "маска", "mul": "умножение",
    "all": "без условия", "mask": "маска", "goto": "goto",
    "branchless": "branchless", "cmp": "сравнения", "table": "таблица",
    "classic": "обычный", "prefetch": "branchless+prefetch",
    "eytzinger": "Эйтцингер", "direct": "прямой", "switch": "switch",
}
def norm(v):
    """Часть A печатает sum_if, sum_tern: для подписей нужен суффикс."""
    return v[4:] if v.startswith("sum_") else v


def load(name):
    path = os.path.join(RESULTS, name)
    if not os.path.exists(path):
        return []
    with open(path) as f:
        return list(csv.DictReader(f))


def medians(rows, keyfn, col):
    groups = defaultdict(list)
    for r in rows:
        try:
            groups[keyfn(r)].append(float(r[col]))
        except (TypeError, ValueError):
            continue
    return {k: statistics.median(v) for k, v in groups.items()}


def fig_branch_time():
    rows = load("a-time.csv")
    if not rows:
        return
    t = medians(rows, lambda r: (r["order"], int(r["p"]), norm(r["version"])),
                "ns_per_elem")
    versions = ["if", "tern", "arith", "mul", "all"]
    fig, axes = plt.subplots(1, 2, figsize=(10, 4), sharey=True)
    for ax, order in zip(axes, ("random", "sorted")):
        ps = sorted({p for o, p, _ in t if o == order})
        for v in versions:
            ys = [t.get((order, p, v)) for p in ps]
            ax.plot(ps, ys, marker=MARKERS.get(v, "o"), markersize=3,
                    linewidth=1.4, label=LABELS.get(v, v), color=COLORS.get(v))
        ax.set_title("случайный порядок" if order == "random"
                     else "отсортированный")
        ax.set_xlabel("порог P")
        ax.set_xlim(-2, 102)
    axes[0].set_ylabel("нс на элемент")
    axes[0].legend(title="версия")
    fig.suptitle("Сумма элементов меньше P, 10^6 чисел 0..99")
    fig.tight_layout()
    fig.savefig(os.path.join(RESULTS, "branch-time.png"))
    plt.close(fig)

def fig_small_branches():
    rows = load("b-small.csv")
    if not rows:
        return
    t = medians(rows, lambda r: (r["func"], r["dataset"], r["variant"]),
                "ns_per_call")
    funcs = ["absdiff", "relu", "max"]
    datasets = ["random", "constant", "alternating"]
    variants = ["if", "tern", "mask"]
    fig, axes = plt.subplots(1, 3, figsize=(12, 3.8), sharey=True)
    width = 0.26
    for ax, func in zip(axes, funcs):
        xs = range(len(datasets))
        for k, v in enumerate(variants):
            ys = [t.get((func, ds, v), 0.0) for ds in datasets]
            ax.bar([x + (k - 1) * width for x in xs], ys, width,
                   label=LABELS.get(v, v), color=COLORS.get(v))
        ax.set_xticks(list(xs))
        ax.set_xticklabels(datasets)
        ax.set_title(func)
    axes[0].set_ylabel("нс на вызов")
    axes[0].legend(title="реализация")
    fig.suptitle("Маленькие функции на трех наборах данных")
    fig.tight_layout()
    fig.savefig(os.path.join(RESULTS, "small-branches.png"))
    plt.close(fig)


def fig_binary_search():
    rows = load("d-search.csv")
    if not rows:
        return
    t = medians(rows, lambda r: (int(r["size"]), r["version"]), "ns_per_query")
    versions = ["classic", "branchless", "prefetch", "eytzinger"]
    fig, ax = plt.subplots(figsize=(7.5, 4.6))
    for v in versions:
        sizes = sorted(s for s, ver in t if ver == v)
        if not sizes:
            continue
        ax.plot(sizes, [t[(s, v)] for s in sizes],
                marker=MARKERS.get(v, "o"), markersize=4, linewidth=1.4,
                label=LABELS.get(v, v), color=COLORS.get(v))
    ax.set_xscale("log", base=2)
    ax.set_xlabel("размер массива, элементов")
    ax.set_ylabel("нс на запрос")
    ax.set_title("lower_bound: 10^6 запросов")
    ax.legend()
    fig.tight_layout()
    fig.savefig(os.path.join(RESULTS, "binary-search.png"))
    plt.close(fig)


fig_branch_time()
fig_small_branches()
fig_binary_search()
