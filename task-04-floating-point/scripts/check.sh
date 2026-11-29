#!/usr/bin/env bash
# Быстрая проверка: сборка всех программ, сверка с tests/expected.txt,
# санитайзеры. Секунды.
#
#     bash scripts/check.sh
#
# Что проверяется:
#
#   1. print_float: шесть значений, поля выписаны в tests/expected.txt руками;
#   2. вариант с нарушением strict aliasing дает те же биты (на этой машине);
#   3. fp_examples: вывод совпадает с эталоном строка в строку;
#   4. fma: -O2 дает 0, -O2 -mfma дает -2^-46, биты сверяются;
#   5. суммы: четыре способа в float и double сходятся к эталону long double
#      и __float128, инварианты порядка ошибок выполняются;
#   6. субнормальные: значение действительно субнормальное, FTZ его обнуляет;
#   7. ASan + UBSan на всех программах.

set -uo pipefail
export LC_NUMERIC=C
cd "$(dirname "$0")/.."

CACHE=$PWD/../.cache
mkdir -p "$CACHE"
fail=0

section() {
    awk -v s="[$1]" '$0 == s { f = 1; next } /^\[/ { f = 0 } f && $0 != ""' tests/expected.txt
}

echo "== сборка"
gcc -O2 -Wall -Wextra -pedantic -Wstrict-aliasing=2 src/print_float.c \
    -o "$CACHE/print_float" || fail=1
gcc -O2 -Wall -Wextra -pedantic src/fp_examples.c -lm \
    -o "$CACHE/fp_examples" || fail=1
gcc -O2 -Wall -Wextra -pedantic -ffp-contract=off src/fma.c -lm \
    -o "$CACHE/fma_ieee" || fail=1
gcc -O2 -Wall -Wextra -pedantic -mfma src/fma.c -lm \
    -o "$CACHE/fma_fma" || fail=1
gcc -O2 -Wall -Wextra -fno-tree-vectorize -ffp-contract=off src/sums.c -lquadmath \
    -o "$CACHE/sums" || fail=1
gcc -O2 -Wall -Wextra -pedantic src/subnormal.c \
    -o "$CACHE/subnormal" || fail=1
gcc -O2 -Wall -Wextra -pedantic -fno-tree-vectorize -ffp-contract=off src/ops.c -lm \
    -o "$CACHE/ops" || fail=1

echo "== print_float: шесть значений"
"$CACHE/print_float" check > "$CACHE/pf.txt" || fail=1
section print_float > "$CACHE/pf-exp.txt"
if diff -u "$CACHE/pf-exp.txt" "$CACHE/pf.txt"; then
    echo "поля совпали: $(wc -l < "$CACHE/pf.txt") значений"
else
    echo "РАСХОЖДЕНИЕ в полях float"
    fail=1
fi

echo
echo "== strict aliasing: *(uint32_t *)&f"
gcc -O2 -Wstrict-aliasing=2 -DUSE_ALIAS src/print_float.c \
    -o "$CACHE/print_float_alias" 2> "$CACHE/alias-warn.txt" || fail=1
if [ -s "$CACHE/alias-warn.txt" ]; then
    echo "gcc предупредил:"
    sed 's/^/  /' "$CACHE/alias-warn.txt"
else
    echo "gcc промолчал (по стандарту это все равно UB)"
fi
"$CACHE/print_float_alias" check > "$CACHE/pf-alias.txt" || fail=1
if diff -q "$CACHE/pf.txt" "$CACHE/pf-alias.txt" >/dev/null; then
    echo "на этой сборке биты совпали: повезло, не гарантия"
else
    echo "биты разошлись: UB проявилось"
    diff -u "$CACHE/pf.txt" "$CACHE/pf-alias.txt" || true
    fail=1
fi

echo
echo "== fp_examples"
"$CACHE/fp_examples" > "$CACHE/fp.txt" || fail=1
section fp_examples > "$CACHE/fp-exp.txt"
if diff -u "$CACHE/fp-exp.txt" "$CACHE/fp.txt"; then
    echo "вывод совпал с эталоном: $(wc -l < "$CACHE/fp.txt") строк"
else
    echo "РАСХОЖДЕНИЕ в выводе fp_examples"
    fail=1
fi

echo
echo "== fma: -O2 против -O2 -mfma"
"$CACHE/fma_ieee" > "$CACHE/fma-ieee.txt" || fail=1
"$CACHE/fma_fma" > "$CACHE/fma-fma.txt" || fail=1
check_bits() {
    local got=$1 want=$2 what=$3
    if [ "$got" = "$want" ]; then
        echo "  $what: $got"
    else
        echo "  РАСХОЖДЕНИЕ $what: ждали $want, получили $got"
        fail=1
    fi
}
check_bits "$(grep -m1 '^float  expr' "$CACHE/fma-ieee.txt" | sed -E 's/.*bits=(0x[0-9a-f]+).*/\1/')" \
    "$(awk '/^ieee_float_expr/{print $2}' tests/expected.txt)" "float -O2"
check_bits "$(grep -m1 '^float  expr' "$CACHE/fma-fma.txt" | sed -E 's/.*bits=(0x[0-9a-f]+).*/\1/')" \
    "$(awk '/^fma_float_expr/{print $2}' tests/expected.txt)" "float -mfma"
check_bits "$(grep -m1 '^double expr' "$CACHE/fma-ieee.txt" | sed -E 's/.*bits=(0x[0-9a-f]+).*/\1/')" \
    "$(awk '/^ieee_double_expr/{print $2}' tests/expected.txt)" "double -O2"
check_bits "$(grep -m1 '^double expr' "$CACHE/fma-fma.txt" | sed -E 's/.*bits=(0x[0-9a-f]+).*/\1/')" \
    "$(awk '/^fma_double_expr/{print $2}' tests/expected.txt)" "double -mfma"

echo
echo "== суммы: float и double, эталон long double и __float128"
"$CACHE/sums" check > "$CACHE/sums-check.txt" || fail=1
cat "$CACHE/sums-check.txt"
while IFS= read -r line; do
    case "$line" in \#*|"") continue ;; esac
    if ! grep -Fqx "$line" "$CACHE/sums-check.txt"; then
        echo "РАСХОЖДЕНИЕ: нет строки «$line»"
        fail=1
    fi
done < <(section sums)

echo
echo "== субнормальные"
"$CACHE/subnormal" check > "$CACHE/subnormal-check.txt" || fail=1
cat "$CACHE/subnormal-check.txt"
if ! grep -qx 'PASS' "$CACHE/subnormal-check.txt"; then
    echo "РАСХОЖДЕНИЕ: субнормальные не подтвердились"
    fail=1
fi

echo
echo "== цена операций"
"$CACHE/ops" check > "$CACHE/ops-check.txt" || fail=1
cat "$CACHE/ops-check.txt"
if ! grep -qx 'PASS' "$CACHE/ops-check.txt"; then
    echo "РАСХОЖДЕНИЕ: замер операций не отработал"
    fail=1
fi

echo
echo "== санитайзеры (ASan + UBSan)"
san() {
    local name=$1 mode=$2
    shift 2
    if ! gcc -O1 -g -fsanitize=undefined,address -fno-sanitize=float-divide-by-zero \
        "$@" -o "$CACHE/san-$name" 2> "$CACHE/san-$name.build"; then
        echo "  $name: не собралось"
        cat "$CACHE/san-$name.build"
        fail=1
        return
    fi
    if "$CACHE/san-$name" $mode > "$CACHE/san-$name.out" 2> "$CACHE/san-$name.err"; then
        if [ -s "$CACHE/san-$name.err" ]; then
            echo "  $name: предупреждения санитайзера"
            cat "$CACHE/san-$name.err"
            fail=1
        else
            echo "  $name: чисто"
        fi
    else
        echo "  $name: ошибка при запуске"
        cat "$CACHE/san-$name.err"
        fail=1
    fi
}
san print_float "" src/print_float.c
san fp_examples "" src/fp_examples.c -lm
san fma "" src/fma.c -lm
san sums check -DSUMS_N=200000 src/sums.c -lquadmath
san subnormal check -DSUBNORMAL_N=2000000 src/subnormal.c
san ops check src/ops.c -lm

echo
if [ "$fail" -eq 0 ]; then
    echo "все совпало"
else
    echo "есть расхождения"
fi
exit "$fail"
