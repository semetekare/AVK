#!/usr/bin/env bash
# Снятие ассемблера: x86-64 (SSE и x87), FMA, суммы, субнормальные, RISC-V.
#
#     bash scripts/asm.sh
#
# RISC-V собирается clang'ом с кросс-целью: riscv64-linux-gnu-gcc на машине
# нет. Это только компиляция, без запуска: qemu-riscv64 тоже нет.

set -euo pipefail
cd "$(dirname "$0")/.."

CACHE=$PWD/../.cache
mkdir -p results/asm "$CACHE"

CC=${CC:-gcc}
CFLAGS=(-O2 -Wall -Wextra)

run() {
    echo "== $*"
    "$@"
}

run "$CC" "${CFLAGS[@]}" -S -masm=intel src/fp_examples.c -o results/asm/fp_examples_x86.s
run "$CC" "${CFLAGS[@]}" -mfpmath=387 -S -masm=intel src/fp_examples.c -o results/asm/fp_examples_x87.s
run "$CC" "${CFLAGS[@]}" -S -masm=intel src/fma.c -o results/asm/fma_x86.s
run "$CC" "${CFLAGS[@]}" -mfma -S -masm=intel src/fma.c -o results/asm/fma_mfma.s
run "$CC" "${CFLAGS[@]}" -mfma -ffast-math -S -masm=intel src/fma.c -o results/asm/fma_fast.s
run "$CC" "${CFLAGS[@]}" -fno-tree-vectorize -ffp-contract=off -S -masm=intel src/sums.c -o results/asm/sums_x86.s
run "$CC" "${CFLAGS[@]}" -ffast-math -S -masm=intel src/sums.c -o results/asm/sums_fast.s
run "$CC" "${CFLAGS[@]}" -S -masm=intel src/subnormal.c -o results/asm/subnormal_x86.s
run "$CC" "${CFLAGS[@]}" -ffast-math -S -masm=intel src/subnormal.c -o results/asm/subnormal_fast.s
run clang --target=riscv64-linux-gnu -march=rv64gc -O2 -S src/fp_examples_rv.c -o results/asm/fp_examples_rv.s
run clang --target=riscv64-linux-gnu -march=rv64gc -O0 -S src/fp_examples_rv.c -o results/asm/fp_examples_rv_O0.s

echo
echo "== проверки"
fail=0

# Тело функции из листинга: от "name": до первой .size после него.
body() {
    awk -v fn="\"$1\":" '$0 == fn { f = 1 } f { print } f && /^[[:space:]]*\.size/ { exit }' "$2"
}

has_in() {
    local fn=$1 pat=$2 file=$3 what=$4
    if body "$fn" "$file" | grep -qE "$pat"; then
        echo "  есть: $what"
    else
        echo "  НЕТ:  $what"
        fail=1
    fi
}

has() {
    if grep -qE "$1" "$2"; then
        echo "  есть: $3"
    else
        echo "  НЕТ:  $3"
        fail=1
    fi
}

hasnt() {
    if grep -qE "$1" "$2"; then
        echo "  ЛИШНЕЕ: $3"
        fail=1
    else
        echo "  нет:  $3"
    fi
}

echo "-- x86-64, SSE"
has_in f2c        'subss'                         results/asm/fp_examples_x86.s "f2c: subss"
has_in f2c        'mulss'                         results/asm/fp_examples_x86.s "f2c: mulss"
has_in sqrt_demo  'cvtsi2ss'                      results/asm/fp_examples_x86.s "sqrt_demo: cvtsi2ss"
has_in sqrt_demo  'comiss'                        results/asm/fp_examples_x86.s "sqrt_demo: comiss"
has_in sqrt_demo  'sqrtss'                        results/asm/fp_examples_x86.s "sqrt_demo: sqrtss"
has_in sqrt_demo  'cvttss2si'                     results/asm/fp_examples_x86.s "sqrt_demo: cvttss2si"
has_in e_const    'divsd'                         results/asm/fp_examples_x86.s "e_const: divsd"
has_in e_const    'addsd'                         results/asm/fp_examples_x86.s "e_const: addsd"
has_in e_const    'comisd'                        results/asm/fp_examples_x86.s "e_const: comisd"
has_in add_ld     'fld[[:space:]]+TBYTE PTR'      results/asm/fp_examples_x86.s "add_ld: fld TBYTE PTR"
has_in add_ld     'faddp[[:space:]]+st\(1\), st'  results/asm/fp_examples_x86.s "add_ld: faddp st(1), st"

echo "-- x86-64, -mfpmath=387"
has_in f2c        'fsub'                          results/asm/fp_examples_x87.s "f2c: fsub"
has_in f2c        'fmul'                          results/asm/fp_examples_x87.s "f2c: fmul"
has_in sqrt_demo  'fsqrt'                         results/asm/fp_examples_x87.s "sqrt_demo: fsqrt"
has_in e_const    'fdivp'                         results/asm/fp_examples_x87.s "e_const: fdivp"
has_in e_const    'fadd'                          results/asm/fp_examples_x87.s "e_const: fadd"
has_in e_const    'fcomi'                         results/asm/fp_examples_x87.s "e_const: fcomi"

echo "-- FMA"
has_in fma_expr_f 'mulss'                         results/asm/fma_x86.s "без FMA: mulss"
has_in fma_expr_f 'addss'                         results/asm/fma_x86.s "без FMA: addss"
has_in fma_expr_d 'mulsd'                         results/asm/fma_x86.s "без FMA: mulsd"
has_in fma_expr_d 'addsd'                         results/asm/fma_x86.s "без FMA: addsd"
hasnt  'vfmadd'                                   results/asm/fma_x86.s "без -mfma нет vfmadd"
has_in fma_expr_f 'vfmadd132ss'                   results/asm/fma_mfma.s "FMA: vfmadd132ss"
has_in fma_expr_d 'vfmadd132sd'                   results/asm/fma_mfma.s "FMA: vfmadd132sd"
has    'vfmadd132ss'                              results/asm/fma_fast.s "fast-math: vfmadd132ss"

echo "-- суммы"
hasnt  'addps|addpd|divps|divpd'                  results/asm/sums_x86.s "IEEE: без векторизации"
has    'addps|addpd'                              results/asm/sums_fast.s "fast-math: векторизация"
has    'addss'                                    results/asm/sums_x86.s "IEEE: скалярный addss"
has    'addsd'                                    results/asm/sums_x86.s "IEEE: скалярный addsd"

echo "-- выброшенный цикл"
if body dead_loop results/asm/subnormal_x86.s | grep -qE 'mulss|jne|jmp'; then
    echo "  НЕТ:  dead_loop все еще содержит цикл"
    fail=1
else
    echo "  есть: dead_loop без тела цикла (только ret)"
fi
has_in live_loop 'mulss'                          results/asm/subnormal_x86.s "live_loop: mulss"
if [ "$(grep -c 'mulss' results/asm/subnormal_x86.s)" = \
     "$(grep -c 'mulss' results/asm/subnormal_fast.s)" ]; then
    echo "  есть: одинаковое число mulss в IEEE и fast-math сборках субнормальных"
else
    echo "  РАСХОЖДЕНИЕ: fast-math изменил число mulss"
    fail=1
fi

echo "-- RISC-V, clang -O2"
for pat in 'fadd\.d' 'fdiv\.d' 'fle\.d' 'fmul\.s' 'fsqrt\.s' 'fcvt\.w\.s' \
           'fcvt\.s\.w' 'fsw' 'fmv\.w\.x' 'fld' 'call[[:space:]]+__addtf3'; do
    has "$pat" results/asm/fp_examples_rv.s "RISC-V: $pat"
done
has 'flw' results/asm/fp_examples_rv_O0.s "RISC-V -O0: flw"
has 'fsd' results/asm/fp_examples_rv_O0.s "RISC-V -O0: fsd"

echo
if [ "$fail" -eq 0 ]; then
    echo "все проверки ассемблера прошли"
else
    echo "есть расхождения в ассемблере"
fi
exit "$fail"
