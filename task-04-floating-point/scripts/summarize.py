"""Сводка по замерам задания 4.

    python3 scripts/summarize.py

Читает results/sums.csv, results/subnormal.csv, results/ops.csv и
results/deadloop.txt, пишет results/summary.md (таблицы для отчета) и
results/summary.csv (длинный формат, по нему строятся графики).

Все числа — медианы по пяти прогонам. Разброс считается как
(max - min) / медиана: он показывает, где числу нельзя верить.
"""

import csv
import statistics
from collections import defaultdict

METHODS = ["forward", "backward", "pairwise", "kahan"]
CONFIGS = ["base", "ftz", "daz", "ftz+daz", "default"]
OPS = ["add", "mul", "div", "sqrt", "kahan"]


def median_spread(values):
    med = statistics.median(values)
    return med, (max(values) - min(values)) / med if med else 0.0


def read_sums():
    """(build, type, method) -> список замеров."""
    rows = defaultdict(list)
    with open("results/sums.csv") as f:
        for r in csv.DictReader(f):
            rows[(r["build"], r["type"], r["method"])].append(
                (float(r["seconds"]), r["value"], float(r["rel_error"]))
            )
    return rows


def read_subnormal():
    rows = defaultdict(list)
    with open("results/subnormal.csv") as f:
        for r in csv.DictReader(f):
            rows[(r["config"], r["profile"], r["start"])].append(float(r["seconds"]))
    return rows


def read_sweep():
    rows = defaultdict(list)
    with open("results/sweep.csv") as f:
        for r in csv.DictReader(f):
            rows[(r["config"], int(r["block"]), r["start"])].append(float(r["seconds"]))
    return rows


def read_ops():
    rows = defaultdict(list)
    with open("results/ops.csv") as f:
        for r in csv.DictReader(f):
            rows[(r["type"], r["op"])].append(float(r["ns_per_op"]))
    return rows


def table_sums(sums, out, rows):
    out.append("### Суммы, n = 10^7")
    out.append("")
    out.append("| тип | способ | сборка | значение | отн. ошибка | медиана, с | разброс |")
    out.append("|---|---|---|---:|---:|---:|---:|")

    for build in ("ieee", "fast"):
        for typ in ("float", "double"):
            for m in METHODS:
                times = [t for t, _, _ in sums[(build, typ, m)]]
                med, spread = median_spread(times)
                value = sums[(build, typ, m)][0][1]
                err = sums[(build, typ, m)][0][2]
                out.append(
                    f"| {typ} | {m} | {build} | {value} | {err:+.3e} | {med:.4f} | {spread:.1%} |"
                )
                rows.append(["sums", typ, m, build, "", f"{med:.6f}",
                             f"{spread:.4f}", value, f"{err:.6e}"])
    out.append("")

    # Отношения, о которых спрашивает задание.
    out.append("Отношения (IEEE-сборка):")
    out.append("")
    out.append("| тип | |ошибка forward| / |ошибка kahan| | время kahan / время forward |")
    out.append("|---|---:|---:|")
    for typ in ("float", "double"):
        ef = abs(float(sums[("ieee", typ, "forward")][0][2]))
        ek = abs(float(sums[("ieee", typ, "kahan")][0][2]))
        tf = median_spread([t for t, _, _ in sums[("ieee", typ, "forward")]])[0]
        tk = median_spread([t for t, _, _ in sums[("ieee", typ, "kahan")]])[0]
        out.append(f"| {typ} | {ef / ek:.1f} | {tk / tf:.2f} |")
        rows.append(["sums_ratio", typ, "error_forward_over_kahan", "ieee", "",
                     "", "", "", f"{ef / ek:.6e}"])
        rows.append(["sums_ratio", typ, "time_kahan_over_forward", "ieee", "",
                     "", "", "", f"{tk / tf:.6e}"])
    out.append("")

    # Что сделал -ffast-math.
    out.append("Что изменил `-ffast-math` (значение и ошибка):")
    out.append("")
    out.append("| тип | способ | IEEE | fast-math |")
    out.append("|---|---|---|---|")
    for typ in ("float", "double"):
        for m in METHODS:
            v1 = sums[("ieee", typ, m)][0][1]
            v2 = sums[("fast", typ, m)][0][1]
            e1 = float(sums[("ieee", typ, m)][0][2])
            e2 = float(sums[("fast", typ, m)][0][2])
            out.append(f"| {typ} | {m} | {v1} ({e1:+.3e}) | {v2} ({e2:+.3e}) |")
    out.append("")


def table_subnormal(sub, out, rows):
    out.append("### Субнормальные числа, 10^8 умножений")
    out.append("")
    out.append("`default` — сборка с `-ffast-math`, MXCSR не трогается;")
    out.append("`base`, `ftz`, `daz`, `ftz+daz` — обычная сборка с явным `_mm_setcsr`.")
    out.append("")
    out.append("| конфигурация | профиль | старт | медиана, с | разброс |")
    out.append("|---|---|---|---:|---:|")
    for cfg in CONFIGS:
        for profile in ("keep", "decay"):
            for start in ("subnormal", "normal"):
                med, spread = median_spread(sub[(cfg, profile, start)])
                out.append(f"| {cfg} | {profile} | {start} | {med:.4f} | {spread:.1%} |")
                rows.append(["subnormal", start, profile, cfg, start,
                             f"{med:.6f}", f"{spread:.4f}", "", ""])
    out.append("")

    out.append("Отношение «субнормальный старт / нормальный старт»:")
    out.append("")
    out.append("| конфигурация | профиль keep | профиль decay |")
    out.append("|---|---:|---:|")
    for cfg in CONFIGS:
        a = median_spread(sub[(cfg, "keep", "subnormal")])[0]
        b = median_spread(sub[(cfg, "keep", "normal")])[0]
        c = median_spread(sub[(cfg, "decay", "subnormal")])[0]
        d = median_spread(sub[(cfg, "decay", "normal")])[0]
        out.append(f"| {cfg} | {a / b:.3f} | {c / d:.3f} |")
        rows.append(["subnormal_ratio", "keep", "sub_over_normal", cfg, "",
                     "", "", "", f"{a / b:.6f}"])
        rows.append(["subnormal_ratio", "decay", "sub_over_normal", cfg, "",
                     "", "", "", f"{c / d:.6f}"])
    out.append("")


def table_sweep(sweep, out, rows):
    out.append("### Остаток штрафа в зависимости от блока между сбросами")
    out.append("")
    out.append("| конфигурация | блок | субнормальный старт, с | нормальный старт, с | отношение |")
    out.append("|---|---:|---:|---:|---:|")
    for cfg in ("base", "ftz"):
        for block in sorted({b for c, b, _ in sweep if c == cfg}):
            a = statistics.median(sweep[(cfg, block, "subnormal")])
            b = statistics.median(sweep[(cfg, block, "normal")])
            out.append(f"| {cfg} | {block} | {a:.4f} | {b:.4f} | {a / b:.3f} |")
            rows.append(["sweep", cfg, "subnormal", str(block), "subnormal",
                         f"{a:.6f}", "", "", ""])
            rows.append(["sweep", cfg, "normal", str(block), "normal",
                         f"{b:.6f}", "", "", ""])
    out.append("")


def table_ops(ops, out, rows):
    out.append("### Цена операций, задержка зависимой цепочки")
    out.append("")
    out.append("| тип | операция | нс/оп | разброс | к сложению |")
    out.append("|---|---|---:|---:|---:|")
    for typ in ("float", "double"):
        base = median_spread(ops[(typ, "add")])[0]
        for op in OPS:
            med, spread = median_spread(ops[(typ, op)])
            out.append(f"| {typ} | {op} | {med:.3f} | {spread:.1%} | {med / base:.2f} |")
            rows.append(["ops", typ, op, "", "", "", f"{spread:.4f}", "", f"{med:.6f}"])
    out.append("")


def table_dead(out):
    out.append("### Выброшенный цикл")
    out.append("")
    try:
        with open("results/deadloop.txt") as f:
            lines = [line.rstrip() for line in f if line.strip()]
    except FileNotFoundError:
        lines = ["(нет results/deadloop.txt)"]
    out.append("```")
    out.extend(lines)
    out.append("```")
    out.append("")


def main():
    sums = read_sums()
    sub = read_subnormal()
    ops = read_ops()
    sweep = read_sweep()

    out = ["# Сводка замеров", ""]
    rows = []
    table_sums(sums, out, rows)
    table_subnormal(sub, out, rows)
    table_sweep(sweep, out, rows)
    table_ops(ops, out, rows)
    table_dead(out)

    with open("results/summary.md", "w") as f:
        f.write("\n".join(out) + "\n")
    print("\n".join(out))

    with open("results/summary.csv", "w", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(["table", "type", "method", "config", "start",
                    "median_seconds", "spread", "value", "rel_error_or_ns"])
        w.writerows(rows)


if __name__ == "__main__":
    main()
