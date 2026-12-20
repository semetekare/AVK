#!/usr/bin/env python3
"""Сводка по сохраненным CSV: ключевые точки, паспорт и закон Литтла.

    python3 scripts/summarize.py > results/summary.md
"""
import csv
import os
import statistics
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
TASK = os.path.dirname(HERE)
RES = os.path.join(TASK, "results")

MIB = 1024 * 1024


def read_csv(name):
    path = os.path.join(RES, name)
    if not os.path.exists(path):
        return []
    with open(path, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def numeric(rows, col, key):
    groups = defaultdict(list)
    for r in rows:
        try:
            groups[int(r[key])].append(float(r[col]))
        except (KeyError, TypeError, ValueError):
            continue
    return {k: statistics.median(v) for k, v in groups.items()}


def fmt_bytes(b):
    if b >= 1024**3:
        return f"{b // 1024**3} ГиБ"
    if b >= 1024**2:
        return f"{b // 1024**2} МиБ"
    return f"{b // 1024} КиБ"


def main():
    lat_rows = read_csv("latency.csv")
    bw_rows = read_csv("bandwidth.csv")
    ctl_rows = read_csv("byte-control.csv")

    ns = {}
    cyc = {}
    for r in lat_rows:
        b = int(r["bytes"])
        ns.setdefault(b, []).append(float(r["ns_min"]))
        cyc.setdefault(b, []).append(float(r["cycles_at_min"]) / float(r["steps"]))
    ns = {k: statistics.median(v) for k, v in ns.items()}
    cyc = {k: statistics.median(v) for k, v in cyc.items()}

    freq = statistics.median([cyc[b] / ns[b] for b in ns if ns[b] > 0])

    print("# Сводка замеров")
    print()
    print("Все числа — медианы по сериям запусков; для одного запуска это")
    print("минимум из пяти прогонов внутри процесса. Полные таблицы — в")
    print("`latency.csv`, `bandwidth.csv` и `byte-control.csv`.")
    print()
    print("## Латентность")
    print()
    print("| Размер | нс/обращение | тактов/обращение |")
    print("|---:|---:|---:|")
    key_sizes = [
        4096, 16384, 24576, 32768, 49152, 65536, 262144, 524288,
        1048576, 2097152, 4194304, 6291456, 8388608, 16777216,
        33554432, 67108864, 268435456, 536870912, 1073741824,
    ]
    for b in key_sizes:
        if b in ns:
            print(f"| {fmt_bytes(b)} | {ns[b]:.2f} | {cyc[b]:.1f} |")
    print()
    if lat_rows:
        l1s = [ns[b] for b in ns if b <= 32768]
        l2 = ns.get(262144)
        l3 = ns.get(4194304)
        dram = [ns[b] for b in ns if 64 * MIB <= b <= 512 * MIB]
        print(f"- L1 (до 32 КиБ): {statistics.median(l1s):.2f} нс, "
              f"{statistics.median([cyc[b] for b in cyc if b <= 32768]):.1f} такта.")
        if l2:
            print(f"- L2 (256 КиБ): {l2:.2f} нс, {cyc[262144]:.1f} такта.")
        if l3:
            print(f"- L3 (4 МиБ): {l3:.2f} нс, {cyc[4194304]:.1f} такта.")
        if dram:
            print(f"- DRAM (64–512 МиБ): {statistics.median(dram):.2f} нс, "
                  f"{statistics.median([cyc[b] for b in cyc if 64 * MIB <= b <= 512 * MIB]):.1f} такта.")
        b1g = 1024 * MIB
        if b1g in ns:
            print(f"- 1 ГиБ: {ns[b1g]:.2f} нс, {cyc[b1g]:.1f} такта.")
        print(f"- Частота по cycles/ns: {freq:.2f} ГГц.")
    print()
    print("## Пропускная способность")
    print()
    read = numeric([r for r in bw_rows if r["op"] == "read"], "gbps", "bytes")
    write = numeric([r for r in bw_rows if r["op"] == "write"], "gbps", "bytes")
    print("| Размер | чтение, ГБ/с | запись, ГБ/с |")
    print("|---:|---:|---:|")
    for b in key_sizes:
        if b in read or b in write:
            r = f"{read[b]:.2f}" if b in read else "—"
            w = f"{write[b]:.2f}" if b in write else "—"
            print(f"| {fmt_bytes(b)} | {r} | {w} |")
    print()
    if read and write:
        print(f"- Пик чтения в L1/L2: {max(read.values()):.1f} ГБ/с.")
        print(f"- DRAM, чтение (256 МиБ–1 ГиБ): "
              f"{statistics.median([v for b, v in read.items() if b >= 256 * MIB]):.2f} ГБ/с.")
        print(f"- DRAM, запись (256 МиБ–1 ГиБ): "
              f"{statistics.median([v for b, v in write.items() if b >= 256 * MIB]):.2f} ГБ/с.")

    print()
    print("## Контроль: байтовые циклы из условия")
    print()
    if ctl_rows:
        print("| Размер | операция | ГБ/с |")
        print("|---:|---|---:|")
        for r in ctl_rows:
            print(f"| {fmt_bytes(int(r['bytes']))} | {r['op']} | {float(r['gbps']):.2f} |")
    else:
        print("Нет результата.")

    print()
    print("## Закон Литтла")
    print()
    if lat_rows and bw_rows:
        dram_lat = statistics.median([ns[b] for b in ns if 64 * MIB <= b <= 512 * MIB])
        bw = statistics.median([v for b, v in read.items() if b >= 256 * MIB])
        n = bw * dram_lat / 64
        print(f"BW = {bw:.2f} ГБ/с, L = {dram_lat:.2f} нс, линия 64 Б.")
        print()
        print(f"N ≈ BW · L / 64 = {bw:.2f} · {dram_lat:.2f} / 64 ≈ {n:.0f}.")
        print()
        print("Этот расчет дает число линий в полете для потокового чтения,")
        print("т.е. с учетом аппаратной предвыборки, а не только спроса одного потока.")


if __name__ == "__main__":
    main()
