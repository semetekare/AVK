#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."
out=../.cache/task09
mkdir -p "$out"
gcc -O2 -std=c17 -Wall -Wextra src/thp.c -o "$out/thp"
echo "bytes,anon_huge_kb,rss_kb,huge_percent"
for s in 4096 65536 1048576 8388608 16777216 134217728 536870912 1073741824; do
    "$out/thp" "$s"
done
