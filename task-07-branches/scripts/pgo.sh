#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build results
cc=${CC:-gcc}
src=(src/main.c src/common.c src/part-f.c)
flags=(-std=c11 -O2 -fno-tree-vectorize -fwrapv)
pin=(taskset -c "${CPU:-4}")
configs=(a-random-p50 a-sorted-p50 b-absdiff-random d-branchless-65536 e-switch-random)
"$cc" "${flags[@]}" -o build/normal "${src[@]}"
for mode in representative sorted; do
    dir=$(mktemp -d build/pgo.XXXXXX)
    out=${OUTPUT_DIR:-results}/f-pgo.csv
    if [[ $mode == sorted ]]; then out=${OUTPUT_DIR:-results}/f-pgo-bad.csv; fi
    # Одно и то же имя бинарника на обоих шагах профилирования.
    "$cc" "${flags[@]}" -fprofile-generate -o "$dir/bench" "${src[@]}"
    "${pin[@]}" "$dir/bench" f --workload --mode "$mode" --seconds 3
    "$cc" "${flags[@]}" -fprofile-use -fno-tree-vectorize -Werror=missing-profile -o "$dir/bench" "${src[@]}"
    "$dir/bench" f --check > "$dir/check.txt"
    diff -u <(build/normal f --check) "$dir/check.txt"
    echo 'run,build,config,ns_per_op,checksum' > "$out"
    for run in $(seq 1 "${RUNS:-2}"); do
        for cfg in "${configs[@]}"; do
            "${pin[@]}" build/normal f --config "$cfg" --build normal | sed "s/^/$run,/" >> "$out"
            "${pin[@]}" "$dir/bench" f --config "$cfg" --build pgo | sed "s/^/$run,/" >> "$out"
        done
    done
done
