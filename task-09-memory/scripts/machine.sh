#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

echo "# машина"
lscpu | grep -E '^(CPU\(s\)|On-line|Vendor ID|Model name|Thread|Core|Socket|CPU\(s\) scaling|CPU max MHz|CPU min MHz|L1d|L1i|L2|L3|Flags):' || true
echo
echo "# кэши (lscpu -C)"
lscpu -C
echo
echo "# линия кэша"
getconf LEVEL1_DCACHE_LINESIZE
echo
echo "# память"
free -h
echo
echo "# ОС и ядро"
uname -srmo
grep -E '^(NAME|PRETTY_NAME)=' /etc/os-release || true
echo
echo "# компиляторы и Python"
gcc --version | head -1
python3 --version
python3 -c 'import matplotlib; print("matplotlib", matplotlib.__version__)' 2>/dev/null || true
echo
echo "# perf"
perf --version | head -1
cat /proc/sys/kernel/perf_event_paranoid
echo
echo "# governor и частота"
cat /sys/devices/system/cpu/cpu4/cpufreq/scaling_governor 2>/dev/null || true
cat /sys/devices/system/cpu/cpu4/cpufreq/scaling_cur_freq 2>/dev/null || true
grep -m1 'cpu MHz' /proc/cpuinfo || true
echo
echo "# THP"
cat /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null || true
cat /sys/kernel/mm/transparent_hugepage/defrag 2>/dev/null || true
echo
echo "# загрузка и дата"
uptime
date -Is
