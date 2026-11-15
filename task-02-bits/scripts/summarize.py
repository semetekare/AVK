"""Сводка по сырым замерам results/bits.csv.

    python3 scripts/summarize.py

Пишет results/summary.csv (медиана, разброс, время тела) и results/summary.md
(таблицы для отчета).

Разброс - (max - min) / медиана: он показывает, где числу нельзя верить.
Медиана берется по всем измерениям клетки: 3 прогона по 7 измерений.

Время тела = медиана минус медиана пустой функции той же сигнатуры. Это
важно: у Go и Python вызов функции дороже самой битовой операции, и без
вычитания все функции выглядят одинаково. Пустые функции в CSV помечены
семейством `call`, пустой цикл без вызова - семейством `baseline`.
"""

import csv
import statistics
from collections import defaultdict

# Порядок в таблицах: как в задании, а не по алфавиту.
FUNCS = [
    "bswap32", "is_pow2", "parity32", "popcount32", "ctz32", "clz32",
    "next_pow2", "sign_extend", "sat_add32",
]
FAMILIES = ["bf", "branchy", "builtin"]
LANGS = ["python", "java", "go"]
DATASETS = ["l1", "l3"]

# Какая пустая функция соответствует сигнатуре: по ней и вычитаем вызов.
SIG = {
    "bswap32": "nop32", "parity32": "nop32", "popcount32": "nop32",
    "ctz32": "nop32", "clz32": "nop32",
    "is_pow2": "nop64to32",
    "next_pow2": "nop64to64",
    "sign_extend": "nopSE",
    "sat_add32": "nopSA",
}


def load():
    """(lang, dataset) -> {(func, family): [ns_per_op, ...]}"""
    rows = defaultdict(lambda: defaultdict(list))
    with open("results/bits.csv") as f:
        for r in csv.DictReader(f):
            key = (r["func"], r["family"])
            rows[(r["lang"], r["dataset"])][key].append(float(r["ns_per_op"]))
    return rows


def med(rows, key):
    v = rows.get(key)
    return statistics.median(v) if v else None


def spread(rows, key):
    v = rows.get(key)
    if not v:
        return None
    m = statistics.median(v)
    return (max(v) - min(v)) / m if m else 0.0


def fmt(x, digits=3):
    return "-" if x is None else f"{x:.{digits}f}"


def main():
    data = load()

    def call_overhead(lang, ds, fn):
        return med(data.get((lang, ds), {}), (SIG.get(fn, "nop32"), "call"))

    def body(lang, ds, fn, fam):
        """Медиана минус пустой вызов: абсолютная цена тела.

        Ноль означает «на уровне цикла»: тело короче, чем разброс. Так
        выходит у встроенных функций Java - JIT сводит их к одной инструкции,
        которая тонет в накладных расходах цикла.
        """
        m = med(data.get((lang, ds), {}), (fn, fam))
        c = call_overhead(lang, ds, fn)
        if m is None:
            return None
        if c is None:
            return m
        return max(m - c, 0.0)

    # --- summary.csv ---
    out_csv = []
    for lang in LANGS:
        for ds in DATASETS:
            rows = data.get((lang, ds), {})
            base = med(rows, ("loop", "baseline"))
            for fn in FUNCS:
                for fam in FAMILIES:
                    if (fn, fam) not in rows:
                        continue
                    m = med(rows, (fn, fam))
                    b = body(lang, ds, fn, fam)
                    s = spread(rows, (fn, fam))
                    c = call_overhead(lang, ds, fn)
                    out_csv.append({
                        "lang": lang, "dataset": ds, "func": fn, "family": fam,
                        "median_ns": f"{m:.4f}",
                        "call_ns": "" if c is None else f"{c:.4f}",
                        "body_ns": "" if b is None else f"{b:.4f}",
                        "spread": f"{s:.4f}",
                        "vs_loop": "" if not base else f"{m / base:.2f}",
                        "n_meas": len(rows[(fn, fam)]),
                    })
    with open("results/summary.csv", "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=["lang", "dataset", "func", "family",
                                          "median_ns", "call_ns", "body_ns",
                                          "spread", "vs_loop", "n_meas"])
        w.writeheader()
        w.writerows(out_csv)

    # --- summary.md ---
    md = []
    md.append("Сырые замеры - `results/bits.csv`. Медиана по 21 измерению "
              "(3 прогона x 7), `taskset -c 2`.")
    md.append("")
    md.append("`body` - медиана минус медиана пустой функции той же сигнатуры: "
              "это время самого")
    md.append("тела, без накладных расходов цикла. У Go и Python они дороже "
              "битовой операции,")
    md.append("поэтому без вычитания все функции выглядят одинаково. Ноль "
              "означает «на уровне")
    md.append("цикла»: тело короче разброса (так у встроенных функций Java).")
    md.append("")
    md.append("Отношения `branchy/bf` и `bf/builtin` считаны по медианам, а не "
              "по `body`: обе")
    md.append("сравниваемые клетки платят одни и те же накладные расходы, и в "
              "отношении они")
    md.append("сокращаются. Вычитать их из обеих - значит делить шум на шум.")
    md.append("")

    for ds, title in (
        ("l1", "набор в L1 (4096 элементов, 256 проходов)"),
        ("l3", "набор 4-8 МиБ на массив (не в L2, в L3, один проход)"),
    ):
        md.append(f"## {title}")
        md.append("")
        md.append("| функция | вариант | python, нс | java, нс | go, нс | "
                  "python, тело | java, тело | go, тело |")
        md.append("|---|---|---|---|---|---|---|---|")
        for fn in FUNCS:
            for fam in FAMILIES:
                cells, bodies = [], []
                any_cell = False
                for lang in LANGS:
                    rows = data.get((lang, ds), {})
                    m = med(rows, (fn, fam))
                    if m is None:
                        cells.append("-")
                        bodies.append("-")
                    else:
                        any_cell = True
                        cells.append(fmt(m, 2))
                        bodies.append(fmt(body(lang, ds, fn, fam), 2))
                if not any_cell:
                    continue
                md.append(f"| {fn} | {fam} | " + " | ".join(cells) + " | "
                          + " | ".join(bodies) + " |")
        md.append("")

    # --- отношения: то, ради чего все затевалось ---
    md.append("## Отношения по времени тела")
    md.append("")
    md.append("`branchy/bf` больше единицы - ветвящаяся версия медленнее. "
              "`bf/builtin` больше")
    md.append("единицы - ручная реализация медленнее встроенной. Прочерк - "
              "встроенной нет.")
    md.append("")
    md.append("| язык | набор | функция | branchy/bf | bf/builtin |")
    md.append("|---|---|---|---|---|")
    for lang in LANGS:
        for ds in DATASETS:
            for fn in FUNCS:
                bf = med(data.get((lang, ds), {}), (fn, "bf"))
                br = med(data.get((lang, ds), {}), (fn, "branchy"))
                hw = med(data.get((lang, ds), {}), (fn, "builtin"))
                if bf is None:
                    continue
                r1 = f"{br / bf:.2f}" if br else "-"
                r2 = f"{bf / hw:.2f}" if hw else "-"
                md.append(f"| {lang} | {ds} | {fn} | {r1} | {r2} |")
    md.append("")

    # --- разброс: где числу нельзя верить ---
    md.append("## Разброс")
    md.append("")
    md.append("`(max - min) / медиана` по 21 измерению, худшая клетка каждого "
              "языка на L1.")
    md.append("")
    md.append("| язык | функция | вариант | разброс |")
    md.append("|---|---|---|---|")
    for lang in LANGS:
        worst = []
        for fn in FUNCS:
            for fam in FAMILIES:
                s = spread(data.get((lang, "l1"), {}), (fn, fam))
                if s is not None:
                    worst.append((s, fn, fam))
        for s, fn, fam in sorted(worst, reverse=True)[:4]:
            md.append(f"| {lang} | {fn} | {fam} | {s:.0%} |")
    md.append("")

    with open("results/summary.md", "w") as f:
        f.write("\n".join(md) + "\n")
    print("\n".join(md[:20]))


if __name__ == "__main__":
    main()
