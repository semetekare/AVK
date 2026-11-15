#!/usr/bin/env bash
# Быстрая сверка: все три языка проверяют девять функций на границах и на
# случайных входах и должны дать один и тот же ответ.
#
#     bash scripts/check.sh
#
# Три независимые проверки:
#
#   1. внутри каждого языка ручная реализация сверяется со встроенной
#      (math/bits, Integer.bitCount, int.bit_count) - 662 сравнения;
#   2. ответы на граничные случаи из задания сверяются с tests/expected.txt,
#      куда они выписаны из условия руками;
#   3. вывод трех программ сравнивается побайтово: одна семантика на всех
#      языках, включая формат.
#
# Плюс go vet: он ловит подозрительные сдвиги и сравнения беззнаковых величин.

set -uo pipefail
cd "$(dirname "$0")/.."

CACHE=$PWD/../.cache
export GOCACHE="$CACHE/go-build"
mkdir -p "$CACHE/java"

fail=0

echo "== python"
python3 python/bench.py check > "$CACHE/check-python.txt" || fail=1
tail -3 "$CACHE/check-python.txt"

echo
echo "== java"
javac java/Bits.java -d "$CACHE/java" || fail=1
java -cp "$CACHE/java" Bits check > "$CACHE/check-java.txt" || fail=1
tail -3 "$CACHE/check-java.txt"

echo
echo "== go"
(cd go && go vet .) || fail=1
(cd go && GOAMD64=v3 go build -o "$CACHE/bits-go" .) || fail=1
"$CACHE/bits-go" check > "$CACHE/check-go.txt" || fail=1
tail -3 "$CACHE/check-go.txt"

echo
echo "== расхождения внутри языков"
for lang in python java go; do
    line=$(grep -m1 '^# проверок' "$CACHE/check-$lang.txt")
    if [ -z "$line" ]; then
        echo "$lang: нет итоговой строки, проверка не отработала"
        fail=1
        continue
    fi
    case "$line" in
        *"расхождений 0") echo "$lang: $line" ;;
        *)
            echo "$lang: $line"
            fail=1
            ;;
    esac
done

echo
echo "== сверка с tests/expected.txt"
spec_fail=0
while IFS= read -r row; do
    case "$row" in \#*|"") continue ;; esac
    label=${row%% => *}
    want=${row##* => }
    for lang in python java go; do
        got=$(awk -v L="$label" 'index($0, L) == 1 {
                    s = substr($0, length(L) + 1)
                    gsub(/^ +| +$/, "", s)
                    print s
                    exit
              }' "$CACHE/check-$lang.txt")
        if [ "$got" != "$want" ]; then
            echo "РАСХОЖДЕНИЕ: $lang $label ждали $want, получили ${got:-нет строки}"
            spec_fail=1
        fi
    done
done < tests/expected.txt
if [ "$spec_fail" -eq 0 ]; then
    echo "все 16 строк совпали во всех трех языках"
else
    fail=1
fi

echo
echo "== три языка дают одинаковый вывод"
if diff -q "$CACHE/check-python.txt" "$CACHE/check-java.txt" >/dev/null &&
   diff -q "$CACHE/check-python.txt" "$CACHE/check-go.txt" >/dev/null; then
    lines=$(wc -l < "$CACHE/check-python.txt")
    echo "да: $lines строк побайтово одинаковы"
else
    echo "нет:"
    diff "$CACHE/check-python.txt" "$CACHE/check-java.txt" | head -20
    diff "$CACHE/check-python.txt" "$CACHE/check-go.txt" | head -20
    fail=1
fi

echo
if [ "$fail" -eq 0 ]; then
    echo "все совпало"
else
    echo "есть расхождения"
fi
exit "$fail"
