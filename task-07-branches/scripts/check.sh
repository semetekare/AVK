#!/usr/bin/env bash
# Сборка и проверка корректности: все версии считают одно и то же.
# Контрольные суммы лежат в tests/expected.txt и не зависят от времени.

set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
mkdir -p build
${CC:-gcc} -std=c11 -O2 -fno-tree-vectorize -Wall -Wextra -fwrapv -o build/bench src/*.c
build/bench check > build/check.txt
diff -u tests/expected.txt build/check.txt
echo "Контрольные суммы совпали"
