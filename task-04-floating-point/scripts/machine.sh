#!/usr/bin/env bash
# Что за машина: модель, частоты, кэши, флаги, версии компиляторов.
# Пишется в results/machine.txt, чтобы отчет можно было перепроверить.

set -u

CACHE=$PWD/../.cache
mkdir -p "$CACHE"

echo "# машина"
uname -a
lscpu | grep -E '^(Имя модели|Model name|CPU\(s\)|Thread|Ядер|Core|CPU max|CPU min|L1d|L2|L3|Флаги|Flags)' | \
    sed 's/ \{2,\}/ /g'

echo
echo "# версии"
gcc --version | head -1
gcc -dumpmachine
clang --version | head -1
ld --version | head -1
python3 -VV
taskset --version 2>&1 | head -1

echo
echo "# размеры типов и эталоны"
cat > "$CACHE/machine-probe.c" <<'PROBE'
#include <stdio.h>
#include <quadmath.h>
int main(void) {
    printf("sizeof(float)=%zu\n", sizeof(float));
    printf("sizeof(double)=%zu\n", sizeof(double));
    printf("sizeof(long double)=%zu\n", sizeof(long double));
    printf("sizeof(__float128)=%zu\n", sizeof(__float128));
    printf("__LDBL_MANT_DIG__=%d\n", __LDBL_MANT_DIG__);
    printf("__FLT128_MANT_DIG__=%d\n", __FLT128_MANT_DIG__);
    return 0;
}
PROBE
if gcc -O2 "$CACHE/machine-probe.c" -lquadmath -o "$CACHE/machine-probe" 2>"$CACHE/machine-probe.err"; then
    "$CACHE/machine-probe"
else
    echo "проба размеров не собралась:"
    cat "$CACHE/machine-probe.err"
fi

echo
echo "# RISC-V"
if command -v riscv64-linux-gnu-gcc >/dev/null; then
    echo "riscv64-linux-gnu-gcc: $(riscv64-linux-gnu-gcc --version | head -1)"
else
    echo "riscv64-linux-gnu-gcc: нет"
fi
if command -v qemu-riscv64 >/dev/null; then
    echo "qemu-riscv64: $(qemu-riscv64 --version | head -1)"
else
    echo "qemu-riscv64: нет"
fi
if clang --target=riscv64-linux-gnu -march=rv64gc -x c -c /dev/null -o "$CACHE/rv-probe.o" 2>"$CACHE/rv-probe.err"; then
    echo "clang --target=riscv64-linux-gnu: работает"
else
    echo "clang --target=riscv64-linux-gnu: не работает"
    cat "$CACHE/rv-probe.err"
fi

echo
echo "# частота сейчас"
grep -m1 'cpu MHz' /proc/cpuinfo
echo "taskset: замеры на ядре 4 (сосед по заданию 5 — на 2-3)"
