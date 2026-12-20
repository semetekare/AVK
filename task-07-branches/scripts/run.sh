#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

CACHE=build
BENCH=build/bench
CPU=${CPU:-4}
TASKSET="taskset -c $CPU"
RUNS=${RUNS:-2}
bash scripts/check.sh
mkdir -p results
run_bench() {
    # shellcheck disable=SC2086
    $TASKSET "$BENCH" "$@"
}

echo "== A: порог P"
A=results/a-time.csv
echo "run,order,p,version,ns_per_elem,checksum" > "$A"
AS=results/a-small.csv
echo "run,n,order,p,version,ns_per_elem,checksum" > "$AS"
for run in $(seq 1 "${A_RUNS:-7}"); do
    if [ $((run % 2)) -eq 1 ]; then
        ps=$(seq 0 5 100)
    else
        ps=$(seq 100 -5 0)
    fi
    for p in $ps; do
        for order in random sorted; do
            run_bench a --p "$p" --order "$order" | sed "s/^/$run,/" >> "$A"
        done
    done
done
for run in $(seq 1 "${A_RUNS:-7}"); do
    for p in $(seq 0 10 100); do
        for order in random sorted; do
            run_bench a --small --p "$p" --order "$order" | sed "s/^/$run,/" >> "$AS"
        done
    done
done

echo "== B: маленькие функции"
B=results/b-small.csv
echo "run,func,variant,dataset,ns_per_call,checksum" > "$B"
BS=results/b-short.csv
echo "run,variant,dataset,ns_per_call,checksum" > "$BS"
for run in $(seq 1 "$RUNS"); do
    for func in absdiff relu max; do
        for ds in random constant alternating; do
            run_bench b --func "$func" --dataset "$ds" | sed "s/^/$run,/" >> "$B"
        done
    done
    for ds in pos nonpos null mixed; do
        run_bench b --short --dataset "$ds" | sed "s/^/$run,/" >> "$BS"
    done
done

echo "== C: приемы branchless"
CT=results/c-table.csv
echo "run,variant,dataset,ns_per_byte,checksum" > "$CT"
CS=results/c-split.csv
echo "run,variant,ns_per_order,checksum" > "$CS"
CF=results/c-flags.csv
echo "run,op,variant,ns_per_op,checksum" > "$CF"
for run in $(seq 1 "$RUNS"); do
    for ds in ascii letters mixed; do
        run_bench c --table --dataset "$ds" | sed "s/^/$run,/" >> "$CT"
    done
    run_bench c --split | sed "s/^/$run,/" >> "$CS"
    run_bench c --flags | sed "s/^/$run,/" >> "$CF"
done

echo "== D: бинарный поиск"
D=results/d-search.csv
echo "run,size,version,ns_per_query,iters_per_query,checksum" > "$D"
sizes=()
for k in $(seq 10 24); do sizes+=($((1 << k))); done
for run in $(seq 1 "$RUNS"); do
    if [ $((run % 2)) -eq 1 ]; then
        seq_sizes=("${sizes[@]}")
    else
        seq_sizes=()
        for ((i = ${#sizes[@]} - 1; i >= 0; i--)); do seq_sizes+=("${sizes[i]}"); done
    fi
    for size in "${seq_sizes[@]}"; do
        echo "  size $size" >&2
        run_bench d --size "$size" | sed "s/^/$run,/" >> "$D"
    done
done

echo "== E: косвенные вызовы"
E=results/e-calls.csv
echo "run,dispatch,sequence,ns_per_call,checksum" > "$E"
for run in $(seq 1 "$RUNS"); do
    for dispatch in direct switch table; do
        for seq in const cycle random; do
            run_bench e --dispatch "$dispatch" --sequence "$seq" | sed "s/^/$run,/" >> "$E"
        done
    done
done

echo "== E: выравнивание функций (-falign-functions)"
EA=results/e-align.csv
echo "run,build,ns_per_call,checksum" > "$EA"
for align in 1 64; do
    ${CC:-gcc} -std=c11 -O2 -fno-tree-vectorize -fwrapv -falign-functions=$align -o build/bench-align$align src/*.c
done
for run in $(seq 1 "$RUNS"); do
    for build in 1 64; do
        $TASKSET "$CACHE/bench-align$build" e --align --build "align$build" |
            sed "s/^/$run,/" >> "$EA"
    done
done
bash scripts/pgo.sh
MPLCONFIGDIR=build/mpl python3 scripts/plot.py
