#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

mode=${1:-all}
case "$mode" in
    latency|bandwidth|all) ;;
    *) echo "usage: $0 [latency|bandwidth|all]" >&2; exit 2 ;;
esac

cpu=${CPU:-4}
reps=${REPS:-5}
out=../.cache/task09
mkdir -p "$out" results results/asm
bash scripts/check.sh
bash scripts/machine.sh > results/machine.txt

# Степени двойки от 4 КиБ до 1 ГиБ и точки около границ кэшей.
sizes=(
    4096 8192 16384 24576 32768 49152 65536 98304
    131072 262144 524288 786432 1048576 1572864 2097152 3145728
    4194304 6291456 8388608 12582912 16777216 20971520 25165824
    33554432 50331648 67108864 134217728 268435456 536870912 1073741824
)

if [ "$mode" = latency ] || [ "$mode" = all ]; then
    echo "== латентность"
    L=results/latency.csv
    echo "run,bytes,steps,ns_min,ns_med,cycles_at_min,cv_pct" > "$L"
    for run in 1; do
        for s in "${sizes[@]}"; do
            line=$(taskset -c "$cpu" "$out/memlat" "$s" "$reps")
            echo "$run,$line" >> "$L"
        done
    done
    echo "латентность: $L"
fi

if [ "$mode" = bandwidth ] || [ "$mode" = all ]; then
    echo "== пропускная способность"
    B=results/bandwidth.csv
    echo "run,bytes,op,passes,reps,gbps,checksum,sink" > "$B"
    for run in 1; do
        for s in "${sizes[@]}"; do
            for op in read write; do
                line=$(taskset -c "$cpu" "$out/bw" "$s" "$op" "$reps")
                echo "$run,$line" >> "$B"
            done
        done
    done
    echo "пропускная способность: $B"

    # Контроль: байтовые циклы из условия на трех размерах.
    C=results/byte-control.csv
    echo "run,bytes,op,passes,reps,gbps,checksum,sink" > "$C"
    for s in 1048576 16777216 1073741824; do
        for op in read-byte write-byte; do
            line=$(taskset -c "$cpu" "$out/bw" "$s" "$op" "$reps")
            echo "1,$line" >> "$C"
        done
    done
    echo "байтовый контроль: $C"
fi

if [ "$mode" = all ] || [ "$mode" = bandwidth ]; then
    echo "== ассемблер"
    gcc -O2 -std=c17 -S src/memlat.c -o results/asm/memlat.s
    gcc -O3 -march=native -std=c17 -S src/bw.c -o results/asm/bw.s
    objdump -d --disassemble=chase "$out/memlat" > results/asm/memlat-chase.txt || true
    objdump -d --disassemble=sum_words "$out/bw" > results/asm/bw-sum-words.txt || true
    objdump -d --disassemble=fill_words "$out/bw" > results/asm/bw-fill-words.txt || true
    objdump -d --disassemble=sum_bytes "$out/bw" > results/asm/bw-sum-bytes.txt || true
fi
