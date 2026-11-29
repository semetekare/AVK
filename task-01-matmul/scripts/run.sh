#!/usr/bin/env bash
# Полный прогон: проверка, замеры, сводка, графики.
#
# Замеры повторяются REPS раз: один прогон по семь измерений на клетку гуляет
# на 10-20% (турбо-частота, планировщик), три прогона это сглаживают.
# Последовательные варианты меряются на одном ядре, параллельные - на восьми:
# иначе восемь потоков делят одно ядро и параллельный вариант выглядит хуже.

set -euo pipefail
cd "$(dirname "$0")/.."
export GOCACHE="$PWD/../.cache/go-build"
export MPLCONFIGDIR="$PWD/../.cache/mpl"
mkdir -p results ../.cache/java ../.cache/mpl

REPS=3
ONE_CORE="taskset -c 2"
EIGHT_CORES="taskset -c 2-9"
if ! command -v taskset >/dev/null; then
    ONE_CORE=""
    EIGHT_CORES=""
fi

echo "== машина"
bash scripts/machine.sh > results/machine.txt
grep -m2 'Имя модели\|Model name' results/machine.txt || true

echo "== проверка"
bash scripts/check.sh

echo "== сборка"
javac java/Matmul.java -d ../.cache/java
(cd go && go build -o ../../.cache/matmul-go .)

# Сырые замеры: один CSV на все языки, колонки lang,method,n,run,seconds,...
RAW=results/matmul.csv
echo "lang,method,n,run,seconds,gflops,control" > "$RAW"

for rep in $(seq 1 "$REPS"); do
    echo "== прогон $rep из $REPS"

    (cd python && $ONE_CORE python3 bench.py bench) >> "$RAW"
    (cd python && $EIGHT_CORES python3 bench.py parallel) >> "$RAW"

    $ONE_CORE java -cp ../.cache/java Matmul bench >> "$RAW"
    $EIGHT_CORES java -cp ../.cache/java Matmul parallel >> "$RAW"

    $ONE_CORE ../.cache/matmul-go bench >> "$RAW"
    $EIGHT_CORES ../.cache/matmul-go parallel >> "$RAW"
done

echo "== развертка по размерам"
{ echo "rep,n,b_kib,ijk_gflops,ikj_gflops"
  for rep in $(seq 1 "$REPS"); do
      $ONE_CORE java -cp ../.cache/java Matmul sweep | tail -n +2 | sed "s/^/$rep,/"
  done
} > results/sweep.csv

echo "== замеры C"
if [[ -n $ONE_CORE ]]; then
    C_CPU=2 bash scripts/run_c.sh
else
    C_CPU= bash scripts/run_c.sh
fi

echo "== сводка"
python3 scripts/summarize.py

echo "== графики"
python3 scripts/plot.py
ls -1 results/*.png
