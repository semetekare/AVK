#!/usr/bin/env bash
# Полный прогон: машина, проверки, ассемблер, замеры, сводка, графики.
#
#     bash scripts/run.sh
#
# Замеры повторяются REPS раз: один прогон по семь измерений на клетку гуляет
# на несколько процентов (турбо-частота, планировщик), три прогона это
# сглаживают. Все однопоточные, поэтому taskset -c 2.
#
# Порядок важен: check.sh и check_branchfree.sh идут первыми, потому что
# мерить имеет смысл только то, что прошло проверку.

set -euo pipefail
cd "$(dirname "$0")/.."

ROOT=$PWD
CACHE=$ROOT/../.cache
export GOCACHE="$CACHE/go-build"
export MPLCONFIGDIR="$CACHE/mpl"
mkdir -p results "$CACHE/java" "$CACHE/mpl"

REPS=3
ONE_CORE="taskset -c 2"
if ! command -v taskset >/dev/null; then
    ONE_CORE=""
fi

echo "== машина"
bash scripts/machine.sh > results/machine.txt
grep -m1 -E 'Имя модели|Model name' results/machine.txt || true

echo "== сверка"
bash scripts/check.sh

echo "== отсутствие переходов"
bash scripts/check_branchfree.sh > results/branchfree.txt
sed -n '/девять функций/,/чисто .* из/p' results/branchfree.txt
tail -1 results/branchfree.txt

echo "== стресс-прогон (замена санитайзера)"
for lang in python java go; do
    case $lang in
        python) out=$(cd python && python3 bench.py check 200000 quiet) ;;
        java)   out=$(java -cp "$CACHE/java" Bits check 200000 quiet) ;;
        go)     out=$("$CACHE/bits-go" check 200000 quiet) ;;
    esac
    echo "$lang: $(echo "$out" | tail -1)"
done

echo "== сборка"
javac java/Bits.java -d "$CACHE/java"
( cd go && GOAMD64=v3 go build -o "$CACHE/bits-go" . )

RAW=results/bits.csv
echo "lang,func,family,dataset,run,measure,ns_per_op,checksum" > "$RAW"

for rep in $(seq 1 "$REPS"); do
    echo "== прогон $rep из $REPS"

    # tail -n +2: каждая программа печатает свой заголовок CSV, а он уже есть
    ( cd python && $ONE_CORE python3 -u bench.py bench ) | tail -n +2 >> "$RAW"

    $ONE_CORE java -cp "$CACHE/java" Bits bench | tail -n +2 >> "$RAW"

    $ONE_CORE "$CACHE/bits-go" bench | tail -n +2 >> "$RAW"
done

echo "== деление на 7 и обмен (часть 6)"
DIV=results/div7.csv
echo "lang,func,run,measure,ns_per_op,checksum" > "$DIV"
for rep in $(seq 1 "$REPS"); do
    ( cd python && $ONE_CORE python3 bench.py bench6 ) | tail -n +2 >> "$DIV"
    $ONE_CORE java -cp "$CACHE/java" Bits bench6 | tail -n +2 >> "$DIV"
    $ONE_CORE "$CACHE/bits-go" bench6 | tail -n +2 >> "$DIV"
done

echo "== сводка"
python3 scripts/summarize.py > "$CACHE/summary.out"
head -3 "$CACHE/summary.out"

echo "== графики"
python3 scripts/plot.py
ls -1 results/*.png

echo
echo "готово:"
ls -1 results/
