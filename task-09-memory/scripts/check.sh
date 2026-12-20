#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

out=../.cache/task09
mkdir -p "$out"

gcc -O2 -std=c17 -Wall -Wextra src/memlat.c -lm -o "$out/memlat"
gcc -O3 -march=native -std=c17 -Wall -Wextra src/bw.c -o "$out/bw"

cpu=${CPU:-4}
echo "== memlat"
l1=$(taskset -c "$cpu" "$out/memlat" 4096 3 12345)
l2=$(taskset -c "$cpu" "$out/memlat" 65536 3 12345)
dram=$(taskset -c "$cpu" "$out/memlat" 67108864 3 12345)
echo "4 KiB:    $l1"
echo "64 KiB:   $l2"
echo "64 MiB:   $dram"

IFS=, read -r b1 st1 ns1 med1 cyc1 cv1 <<< "$l1"
IFS=, read -r b2 st2 ns2 med2 cyc2 cv2 <<< "$l2"
IFS=, read -r b3 st3 ns3 med3 cyc3 cv3 <<< "$dram"
awk -v ns1="$ns1" -v ns2="$ns2" -v ns3="$ns3" \
    -v cyc1="$cyc1" -v st1="$st1" 'BEGIN {
  if (!(ns1 > 0 && ns1 < 5)) { print "check: плохая латентность L1"; exit 1 }
  if (!(ns2 > ns1 && ns2 < 20)) { print "check: плохая латентность 64 KiB"; exit 1 }
  if (!(ns3 > 20 && ns3 < 1000)) { print "check: плохая латентность 64 MiB"; exit 1 }
  if (!(cyc1 > 0 && cyc1 / st1 > 1 && cyc1 / st1 < 20)) {
      print "check: счетчик тактов не похож на правду"; exit 1
  }
}'
echo "memlat: OK"

echo "== bw: контрольные суммы при reps=1, passes=1"
check_bw() {
    local bytes=$1 op=$2 want=$3
    local line got
    line=$(taskset -c "$cpu" "$out/bw" "$bytes" "$op" 1 1)
    got=$(cut -d, -f6 <<< "$line")
    if [ "$got" != "$want" ]; then
        echo "bw $op $bytes: сумма $got, ожидалось $want" >&2
        exit 1
    fi
    echo "$op $bytes: сумма $got OK"
}
# 4096 байт исходного заполнения a[i] = (i*37+11) mod 256
check_bw 4096 read 522240
check_bw 4096 read-byte 522240
# после записи слов проходом 0: a[i] = i
check_bw 4096 write 65536
# после байтовой записи проходом 0: a[i] = (17+i) mod 256
check_bw 4096 write-byte 522240
echo "check: OK"
