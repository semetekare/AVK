#!/usr/bin/env bash
# Что за машина: модель, частоты, кэши, версии компиляторов.
# Пишется в results/machine.txt, чтобы отчет можно было перепроверить.

set -u

echo "# машина"
lscpu | grep -E '^(Имя модели|Model name|CPU\(s\)|Thread|Ядер|Core|CPU max|CPU min|L1d|L2|L3|Флаги|Flags)' | \
    sed 's/ \{2,\}/ /g'

echo
echo "# версии"
python3 -VV
java -version 2>&1 | head -1
go version
echo
echo "# частота сейчас"
grep -m1 'cpu MHz' /proc/cpuinfo
