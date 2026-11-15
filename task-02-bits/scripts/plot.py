"""Графики по results/summary.csv.

    python3 scripts/plot.py

Три графика:

  bits-branchy.png  во сколько раз ветвящаяся версия дороже безветвящейся,
                    по функциям и языкам. Единица - «разницы нет».
  bits-builtin.png  во сколько раз ручная реализация дороже встроенной.
  bits-abs.png      абсолютное время набора в L1, наносекунды на операцию,
                    обе ветки рядом: видно, где разница есть, а где нет.

Все три - по медианам из summary.csv, поэтому график и таблица не расходятся.
"""

import csv
from collections import defaultdict

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt  # noqa: E402

FUNCS = [
    "bswap32", "is_pow2", "parity32", "popcount32", "ctz32", "clz32",
    "next_pow2", "sign_extend", "sat_add32",
]
LANGS = ["python", "java", "go"]
COLOR = {"python": "#3b6ea5", "java": "#b5562a", "go": "#2f7d4f"}


def load():
    """(lang, dataset) -> {(func, family): body_ns}.

    Берем именно body_ns - время тела без вызова функции: иначе у Go и
    Python вызов перевешивает саму операцию и все столбики одинаковые.
    """
    d = defaultdict(dict)
    with open("results/summary.csv") as f:
        for r in csv.DictReader(f):
            v = r.get("body_ns") or r["median_ns"]
            d[(r["lang"], r["dataset"])][(r["func"], r["family"])] = float(v)
    return d


def fig_ratio(data, dataset, out, title, num, den):
    """Столбики: отношение медиан num/den по функциям, три языка рядом."""
    fig, ax = plt.subplots(figsize=(10, 4.6))
    width = 0.26
    for i, lang in enumerate(LANGS):
        rows = data.get((lang, dataset), {})
        xs, ys = [], []
        for k, fn in enumerate(FUNCS):
            a = rows.get((fn, num))
            b = rows.get((fn, den))
            # Меньше 0.05 нс - шум: тело такой функции короче, чем разброс
            # между измерениями, и отношение по нему ничего не значит.
            if a is None or b is None or b < 0.15:
                continue
            xs.append(k + (i - 1) * width)
            ys.append(a / b)
        ax.bar(xs, ys, width, label=lang, color=COLOR[lang])
    ax.axhline(1.0, color="black", linewidth=0.8, linestyle="--")
    ax.set_xticks(range(len(FUNCS)))
    ax.set_xticklabels(FUNCS, rotation=20, ha="right")
    ax.set_ylabel(f"время тела {num} / {den}")
    ax.set_yscale("log")
    ax.grid(True, axis="y", which="both", alpha=0.3)
    ax.legend()
    ax.set_title(title)
    fig.tight_layout()
    fig.savefig(out, dpi=150)
    plt.close(fig)


def fig_abs(data, dataset, out):
    """Абсолютное время: bf против branchy, по функциям, для каждого языка."""
    fig, axes = plt.subplots(1, 3, figsize=(13, 4.4), sharey=True)
    for ax, lang in zip(axes, LANGS):
        rows = data.get((lang, dataset), {})
        xs = range(len(FUNCS))
        bf = [rows.get((fn, "bf")) for fn in FUNCS]
        br = [rows.get((fn, "branchy")) for fn in FUNCS]
        hw = [rows.get((fn, "builtin")) for fn in FUNCS]
        ax.plot(list(xs), bf, "o-", label="без ветвлений", color=COLOR[lang])
        ax.plot(list(xs), br, "s--", label="с ветвлением", color="#999999")
        ax.plot(list(xs), hw, "^:", label="встроенная", color="#c9a227")
        ax.set_ylim(bottom=0.1)
        ax.set_xticks(list(xs))
        ax.set_xticklabels(FUNCS, rotation=45, ha="right", fontsize=7)
        ax.set_yscale("log")
        ax.set_title(lang)
        ax.grid(True, which="both", alpha=0.3)
    axes[0].set_ylabel("нс на операцию")
    axes[0].legend(fontsize=8)
    fig.suptitle("Набор в L1: без ветвлений, с ветвлением, встроенная")
    fig.tight_layout()
    fig.savefig(out, dpi=150)
    plt.close(fig)


def main():
    data = load()
    fig_ratio(data, "l1", "results/bits-branchy.png",
              "Во сколько раз ветвящаяся версия дороже безветвящейся (L1)",
              "branchy", "bf")
    fig_ratio(data, "l1", "results/bits-builtin.png",
              "Во сколько раз ручная реализация дороже встроенной (L1)",
              "bf", "builtin")
    fig_abs(data, "l1", "results/bits-abs.png")


if __name__ == "__main__":
    main()
