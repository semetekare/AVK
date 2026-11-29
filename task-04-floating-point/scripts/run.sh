#!/usr/bin/env bash
# Полный прогон: машина, проверка, ассемблер, замеры, сводка, графики.
#
#     bash scripts/run.sh
#
# Замеры идут по пять прогонов на точку, медиана; привязка к ядру 4
# (сосед по заданию 5 меряет на 2-3, чтобы не мешать друг другу).
# Порядок важен: check.sh первым, потому что мерить имеет смысл только то,
# что прошло проверку.
#
# Файлы: results/sums.csv, results/subnormal.csv, results/ops.csv,
# results/deadloop.txt, results/summary.md, results/*.png.

set -euo pipefail
cd "$(dirname "$0")/.."

ROOT=$PWD
CACHE=$ROOT/../.cache
export MPLCONFIGDIR="$CACHE/mpl"
export LC_NUMERIC=C
mkdir -p results results/asm "$CACHE/mpl"

REPS=5
ONE_CORE="taskset -c 4"
if ! command -v taskset >/dev/null; then
    ONE_CORE=""
fi

echo "== машина"
bash scripts/machine.sh > results/machine.txt
grep -m1 -E 'Имя модели|Model name' results/machine.txt || true

echo "== проверка"
bash scripts/check.sh

echo "== ассемблер"
bash scripts/asm.sh > results/asm/asm-check.txt
tail -1 results/asm/asm-check.txt

echo "== сборка"
gcc -O2 -fno-tree-vectorize -ffp-contract=off src/sums.c -lquadmath -o "$CACHE/sums"
gcc -O2 -ffast-math src/sums.c -lquadmath -o "$CACHE/sums_fast"
gcc -O2 src/subnormal.c -o "$CACHE/subnormal"
gcc -O2 -ffast-math src/subnormal.c -o "$CACHE/subnormal_fast"
gcc -O2 -fno-tree-vectorize -ffp-contract=off src/ops.c -lm -o "$CACHE/ops"

echo "== суммы"
SUMS=results/sums.csv
echo "build,type,method,run,seconds,value,rel_error" > "$SUMS"
for rep in $(seq 1 "$REPS"); do
    $ONE_CORE "$CACHE/sums" bench >> "$SUMS"
    $ONE_CORE "$CACHE/sums_fast" bench >> "$SUMS"
done

echo "== субнормальные"
SUB=results/subnormal.csv
echo "config,profile,start,run,seconds,value,sink" > "$SUB"
for rep in $(seq 1 "$REPS"); do
    for cfg in base ftz+daz ftz daz; do
        $ONE_CORE "$CACHE/subnormal" bench "$cfg" >> "$SUB"
    done
    $ONE_CORE "$CACHE/subnormal_fast" bench default >> "$SUB"
done

echo "== зависимость от размера блока"
$ONE_CORE "$CACHE/subnormal" sweep > results/sweep.csv

echo "== выброшенный цикл"
$ONE_CORE "$CACHE/subnormal" dead > results/deadloop.txt
cat results/deadloop.txt

echo "== цена операций"
OPS=results/ops.csv
echo "type,op,run,ns_per_op,checksum" > "$OPS"
for rep in $(seq 1 "$REPS"); do
    $ONE_CORE "$CACHE/ops" bench >> "$OPS"
done

echo "== сводка"
python3 scripts/summarize.py

echo "== графики"
python3 scripts/plot.py
ls -1 results/*.png

echo
echo "готово:"
ls -1 results/
