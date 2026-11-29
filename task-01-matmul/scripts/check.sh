#!/usr/bin/env bash
# Быстрая проверка: все четыре языка считают тестовые матрицы 16x16
# из целых чисел и должны выдать одно и то же.
# Эталон лежит в tests/expected.txt и посчитан независимо, на бумаге.

set -uo pipefail
export LC_NUMERIC=C
cd "$(dirname "$0")/.."
export GOCACHE="$PWD/../.cache/go-build"
export PYTHONPYCACHEPREFIX="$PWD/../.cache/pycache"
mkdir -p ../.cache

fail=0

echo "== python"
python3 python/bench.py check > ../.cache/check-python.txt || fail=1
cat ../.cache/check-python.txt

echo
echo "== java"
javac java/Matmul.java -d ../.cache/java || fail=1
java -cp ../.cache/java Matmul check > ../.cache/check-java.txt || fail=1
cat ../.cache/check-java.txt

echo
echo "== go"
(cd go && go build -o ../../.cache/matmul-go .) || fail=1
../.cache/matmul-go check > ../.cache/check-go.txt || fail=1
cat ../.cache/check-go.txt

echo
echo "== c"
if gcc -std=c11 -O2 -ffp-contract=off -Wall -Wextra -pedantic c/matmul.c -o ../.cache/matmul-c; then
    ../.cache/matmul-c check > ../.cache/check-c.txt || fail=1
    cat ../.cache/check-c.txt
else
    fail=1
fi

echo
echo "== сверка с эталоном"
while read -r lang method sum c77; do
    # строки с решеткой - комментарии в expected.txt
    case "$lang" in \#*|"") continue ;; esac
    case "$lang" in
        python) f=../.cache/check-python.txt ;;
        java)   f=../.cache/check-java.txt ;;
        go)     f=../.cache/check-go.txt ;;
        c)      f=../.cache/check-c.txt ;;
    esac
    line=$(grep -E "^${method} +sum=" "$f")
    got_sum=$(echo "$line" | sed -E 's/.*sum=([0-9.]+).*/\1/')
    got_c77=$(echo "$line" | sed -E 's/.*c77=([0-9.]+).*/\1/')
    if [ "$got_sum" != "$sum" ] || [ "$got_c77" != "$c77" ]; then
        echo "РАСХОЖДЕНИЕ: $lang/$method ждали sum=$sum c77=$c77, получили sum=$got_sum c77=$got_c77"
        fail=1
    fi
done < tests/expected.txt

if grep -q "РАСХОЖДЕНИЕ" ../.cache/check-{python,java,go,c}.txt; then
    echo "есть расхождения при сверке матриц 40x40"
    fail=1
fi

if [ "$fail" -eq 0 ]; then
    echo "все совпало"
else
    echo "есть расхождения"
fi
exit "$fail"
