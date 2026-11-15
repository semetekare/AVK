#!/usr/bin/env bash
# Что за машина: модель, частоты, кэши, флаги, версии компиляторов.
# Пишется в results/machine.txt, чтобы отчет можно было перепроверить.
#
# Отдельно проверяется, есть ли hsdis: без него машинный код Java не виден,
# и это надо не выдумывать, а честно записать в отчет.

set -u

echo "# машина"
lscpu | grep -E '^(Имя модели|Model name|CPU\(s\)|Thread|Ядер|Core|CPU max|CPU min|L1d|L2|L3|Флаги|Flags)' | \
    sed 's/ \{2,\}/ /g'

echo
echo "# версии"
python3 -VV
java -version 2>&1 | head -1
javac -version
go version
echo "GOAMD64: $(go env GOAMD64), GOARCH: $(go env GOARCH)"

echo
echo "# частота сейчас"
grep -m1 'cpu MHz' /proc/cpuinfo

echo
echo "# hsdis (дизассемблер для -XX:+PrintAssembly)"
jbin=$(readlink -f "$(command -v java)")
found=""
for d in "$(dirname "$jbin")/../lib" "$(dirname "$jbin")/../jre/lib"; do
    for f in "$d"/hsdis-*.so "$d"/hsdis-*.dylib; do
        [ -f "$f" ] && found=$f
    done
done
if [ -n "$found" ]; then
    echo "есть: $found"
else
    echo "нет: hsdis не установлен, -XX:+PrintAssembly недоступен"
    echo "поэтому машинный код JIT не наблюдался; проверка косвенная (см. REPORT.md)"
fi

echo
echo "# taskset"
if command -v taskset >/dev/null; then
    echo "есть: $(taskset --version 2>&1 | head -1)"
else
    echo "нет: замеры без привязки к ядру, разброс будет больше"
fi
