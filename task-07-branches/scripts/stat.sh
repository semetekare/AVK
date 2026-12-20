#!/usr/bin/env bash
# perf stat по конфигурациям: branch-misses, cycles, instructions.
# Чтобы исключить генерацию, измеряем каждый вариант дважды, с
# passes = N и passes = 1, и вклад генерации вычитается:
#
#   gen + N*pass  и  gen + 1*pass  ->  pass = (C_N - C_1) / (N - 1)
#
set -euo pipefail
export LC_ALL=C
cd "$(dirname "$0")/.."

ROOT=../..
PERF_ROOT="$ROOT/.cache/perf/root"
export PATH="$PERF_ROOT/usr/bin:$PATH"
export LD_LIBRARY_PATH="$PERF_ROOT/usr/lib:${LD_LIBRARY_PATH:-}"
BENCH=build/bench
bash scripts/check.sh
mkdir -p results
TMP=build
if ! command -v perf >/dev/null 2>&1; then
    echo "perf не найден в PATH; смотри README" >&2
    exit 1
fi
if ! perf stat -e cycles:u true >/dev/null 2>&1; then
    echo "perf не может читать cycles:u (perf_event_paranoid?)" >&2
    exit 1
fi

EVENTS=task-clock:u,branches:u,branch-misses:u,cycles:u,instructions:u
REPS=${PERF_REPS:-5}
field() {
    awk -F, -v e="$2" '$3==e {v=$1} END {print v}' "$1"
}

# one_run <passes> <args...> -> пишет "passes total sum extra" и счетчики
# в глобальные переменные через файл $TMP/last.
one_run() {
    local passes=$1
    shift
    local out="$TMP/out" pf="$TMP/perf" err="$TMP/err"
    if ! perf stat -r "$REPS" -x, -e "$EVENTS" -o "$pf" -- \
            taskset -c "${CPU:-4}" "$BENCH" "$@" --passes "$passes" > "$out" 2> "$err"; then
        echo "perf упал: $* --passes $passes" >&2
        cat "$err" >&2
        return 1
    fi
    {
        tail -1 "$out"
        echo "$(field "$pf" branch-misses:u) $(field "$pf" cycles:u) \
$(field "$pf" instructions:u) $(field "$pf" branches:u) \
$(field "$pf" task-clock:u)"
    } > "$TMP/last"
}

# run_perf <nops> <passes> <prefix...> -- <args...>
# Печатает: prefix,passes,branch_misses,cycles,instructions,branches,
#           ns_per_op,freq_ghz,cv_note
# Все счетчики и время пересчитаны на один прогон ядра, генерация вычтена.
run_perf() {
    local nops=$1
    local N=$2
    shift 2
    local prefix=()
    while [ "$1" != "--" ]; do prefix+=("$1"); shift; done
    shift

    # Часть D печатает четыре поля (passes,total,checksum,iters), остальные
    # три. Четвертое поле есть только у D, поэтому iters пустой у прочих.
    one_run "$N" "$@"
    local passes total sum iters
    IFS=, read -r passes total sum iters < <(head -1 "$TMP/last")
    local bm1 cy1 in1 br1 tc1
    read -r bm1 cy1 in1 br1 tc1 < <(tail -1 "$TMP/last")
    if [ -z "${passes:-}" ] || [ -z "${total:-}" ]; then
        echo "нет вывода --stat: $(head -1 "$TMP/last")" >&2
        return 1
    fi

    one_run 1 "$@"
    local p1 t1 s1 i1
    IFS=, read -r p1 t1 s1 i1 < <(head -1 "$TMP/last")
    local bm0 cy0 in0 br0 tc0
    read -r bm0 cy0 in0 br0 tc0 < <(tail -1 "$TMP/last")

    awk -v pre="$(IFS=,; echo "${prefix[*]}")" -v p="$passes" \
        -v t="$total" -v it="$iters" -v t1="$t1" \
        -v bm1="$bm1" -v cy1="$cy1" -v in1="$in1" -v br1="$br1" -v tc1="$tc1" \
        -v bm0="$bm0" -v cy0="$cy0" -v in0="$in0" -v br0="$br0" -v tc0="$tc0" \
        -v n="$nops" 'BEGIN {
            k = p - 1;
            if (k < 1) k = 1;
            dt = t - t1;
            if (dt <= 0) dt = t;
            # Все величины на одну операцию (элемент, вызов, запрос).
            ns = dt * 1e9 / k / n;
            dcy = (cy1 - cy0) / k / n;
            # Частота по самим счетчикам: такты за прогон делить на
            # миллисекунды того же прогона, а не на паспортные гигагерцы.
            dtc = (tc1 - tc0) / k;
            freq = (dtc > 0) ? ((cy1 - cy0) / k) / (dtc / 1000.0) / 1e9 : 0;
            # Отрицательная разность означает, что промахов меньше шума
            # вычитания: истинное значение около нуля, а не минус.
            dm = (bm1 - bm0) / k / n; if (dm < 0) dm = 0;
            di = (in1 - in0) / k / n; if (di < 0) di = 0;
            db = (br1 - br0) / k / n; if (db < 0) db = 0;
            printf "%s,%d", pre, p;
            if (it != "") printf ",%.3f", it;
            printf ",%.3f,%.3f,%.3f,%.3f,%.6f,%.3f\n",
                   dm, dcy, di, db, ns, freq;
        }'
}

echo "== A: branch-misses, P=0/50/100"
A=results/a-miss.csv
echo "order,p,version,passes,misses_per_elem,cycles_per_elem,insn_per_elem,branches_per_elem,ns_per_elem,freq_ghz" > "$A"
for order in random sorted; do
    for p in 0 50 100; do
        for v in if tern arith mul all; do
            run_perf 1000000 200 "$order" "$p" "$v" -- \
                a --stat --p "$p" --order "$order" --version "$v" >> "$A"
        done
    done
done

echo "== B: branch-misses по функциям"
B=results/b-miss.csv
echo "func,variant,dataset,passes,misses_per_call,cycles_per_call,insn_per_call,branches_per_call,ns_per_call,freq_ghz" > "$B"
for f in absdiff relu max; do
    for d in random constant alternating; do
        for v in if tern mask; do
            run_perf 1048576 200 "$f" "$v" "$d" -- \
                b --stat --func "$f" --dataset "$d" --variant "$v" >> "$B"
        done
    done
done

echo "== D: branch-misses по размерам"
D=results/d-miss.csv
echo "size,version,passes,iters_per_query,misses_per_query,cycles_per_query,insn_per_query,branches_per_query,ns_per_query,freq_ghz" > "$D"
for size in 1024 65536 1048576 16777216; do
    # Число прогонов подобрано так, чтобы один замер занимал 0.5-3 с:
    # на 2^24 прогон стоит около секунды, на 2^10 - десять миллисекунд.
    case "$size" in
        1024)     P=50 ;;
        65536)    P=20 ;;
        1048576)  P=10 ;;
        *)        P=3 ;;
    esac
    for v in classic branchless prefetch eytzinger; do
        run_perf 1000000 "$P" "$size" "$v" -- \
            d --stat --size "$size" --version "$v" >> "$D"
    done
done

echo "== E: косвенные вызовы"
E=results/e-miss.csv
echo "dispatch,sequence,passes,misses_per_call,cycles_per_call,insn_per_call,branches_per_call,ns_per_call,freq_ghz" > "$E"
for d in direct switch table; do
    for s in const cycle random; do
        run_perf 1048576 200 "$d" "$s" -- \
            e --stat --dispatch "$d" --sequence "$s" >> "$E"
    done
done
