#!/usr/bin/env bash
# Замеры только C; исторический matmul.csv не перезаписывается.
set -euo pipefail
cd "$(dirname "$0")/.."
CACHE=$PWD/../.cache/task01-c
mkdir -p "$CACHE" results
pin=()
if [[ -n ${C_CPU:-} ]]; then
    pin=(taskset -c "$C_CPU")
fi

export LC_ALL=C
{
    lscpu
    gcc --version
    printf '\nCPU affinity: %s\n' "${C_CPU:-default}"
    printf 'matmul: -std=c11 -ffp-contract=off with -O0, -O2 or -O3 -march=native\n'
    printf 'strassen: -std=c11 -O2; cutoff sweep: 16 32 64 128 256; selected: 64\n'
} > results/c-machine.txt

for variant in o2 o0 native; do
    case $variant in
        o2) flags=(-O2); out=results/c-matmul.csv ;;
        o0) flags=(-O0); out=results/c-matmul-o0.csv ;;
        native) flags=(-O3 -march=native); out=results/c-matmul-native.csv ;;
    esac
    gcc -std=c11 -ffp-contract=off "${flags[@]}" c/matmul.c -o "$CACHE/matmul-$variant"
    "${pin[@]}" "$CACHE/matmul-$variant" check > "$CACHE/check-$variant.txt"
    "${pin[@]}" "$CACHE/matmul-$variant" > "$out"
done

gcc -std=c11 -O2 c/strassen.c -lm -o "$CACHE/strassen"
for cutoff in 16 32 64 128 256; do
    "${pin[@]}" "$CACHE/strassen" --cutoff "$cutoff" > "$CACHE/cutoff-$cutoff.csv"
done
cp "$CACHE/cutoff-64.csv" results/strassen.csv
awk 'FNR == 1 { if (NR == 1) print "cutoff," $0; next }
     { cutoff = FILENAME; sub(/.*cutoff-/, "", cutoff); sub(/\.csv$/, "", cutoff); print cutoff "," $0 }' \
    "$CACHE"/cutoff-{16,32,64,128,256}.csv > results/strassen-cutoffs.csv
