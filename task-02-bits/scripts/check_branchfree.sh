#!/usr/bin/env bash
# Доказательство отсутствия переходов в девяти функциях.
#
#     bash scripts/check_branchfree.sh
#
# Для каждого языка снимается то представление, которое у него есть:
#
#   python  байткод      dis по функции
#   java    байткод      javap -c -p
#   go      машинный код go build -gcflags=-S, две сборки: GOAMD64=v1 и v3
#
# В теле каждой из девяти функций не должно быть ни условных переходов, ни
# безусловных. Скрипт печатает таблицу «функция x язык -> вердикт» и выходит
# с ненулевым кодом, если хоть где-то переход есть.
#
# Кроме таблицы скрипт делает контрольный опыт: те же проверки на заведомо
# ветвящихся версиях (*_branchy) и на обертках над math/bits, которые на
# GOAMD64=v1 разворачиваются в проверку runtime.x86HasPOPCNT с JEQ. Если
# контроль окажется «чистым», значит проверка ничего не проверяет, и это
# тоже ненулевой код возврата.
#
# Заодно скрипт кладет дампы ассемблера в results/asm/ и считает число
# инструкций в теле каждой функции на v1 и на v3 (часть 4 задания).

set -uo pipefail
cd "$(dirname "$0")/.."

ROOT=$PWD
CACHE=$ROOT/../.cache
export GOCACHE="$CACHE/go-build"
mkdir -p "$CACHE/bf" "$CACHE/java" results/asm

FUNCS="bswap32 is_pow2 parity32 popcount32 ctz32 clz32 next_pow2 sign_extend sat_add32"
BRANCHY="bswap32_branchy is_pow2_branchy parity32_branchy popcount32_branchy ctz32_branchy clz32_branchy next_pow2_branchy sign_extend_branchy sat_add32_branchy"
HW="hw_bswap32 hw_is_pow2 hw_parity32 hw_popcount32 hw_ctz32 hw_clz32"

# printf считает ширину в байтах, а «чисто» - в буквах, поэтому поля
# добиваем сами: ${#s} в UTF-8 локали дает число букв.
pad() {
    local s=$1 w=$2 n
    n=$((w - ${#s}))
    printf '%s' "$s"
    [ "$n" -gt 0 ] && printf '%*s' "$n" ''
}

# --- python: байткод ---

export FUNCS BRANCHY HW
python3 - > "$CACHE/bf/python.txt" <<'PY'
"""Пишет строки «функция|инструкций|переходы» по байткоду CPython."""
import dis
import os
import sys

sys.path.insert(0, "python")
import bits  # noqa: E402

# Ровно то, что требует задание.
JUMP_PREFIX = ("POP_JUMP", "JUMP", "FOR_ITER", "GET_ITER", "SEND")

names = (os.environ["FUNCS"].split() + os.environ["BRANCHY"].split()
         + os.environ["HW"].split())
for name in names:
    fn = getattr(bits, name, None)
    if fn is None:
        print(f"{name}|-|нет функции")
        continue
    ops = [i.opname for i in dis.get_instructions(fn)]
    bad = [o for o in ops if o.startswith(JUMP_PREFIX)]
    print(f"{name}|{len(ops)}|{','.join(bad) if bad else '-'}")
PY

# --- java: байткод ---

cat > "$CACHE/bf/java.awk" <<'AWK'
# Разбор javap -c -p: заголовок метода, затем строки «  N: мнемоника».
BEGIN { n = split(want, w, " ") }
{
    if (match($0, /^  [a-zA-Z].*\(.*\);$/)) {
        line = $0
        sub(/\(.*/, "", line)
        k = split(line, f, " ")
        name = f[k]
        infn = 0
        for (i = 1; i <= n; i++) if (w[i] == name) infn = 1
        if (infn) order[++cnt] = name
        next
    }
    if (infn && match($0, /^ +[0-9]+: [a-z0-9_]+/)) {
        s = substr($0, RSTART, RLENGTH)
        sub(/^ +[0-9]+: /, "", s)
        count[order[cnt]]++
        if (s ~ /^if/ || s ~ /^goto/ || s ~ /^jsr/ || s == "ret" ||
            s == "tableswitch" || s == "lookupswitch" || s == "athrow") {
            bad[order[cnt]] = (bad[order[cnt]] == "" ? s : bad[order[cnt]] "," s)
        }
    }
}
END {
    for (i = 1; i <= cnt; i++) {
        nm = order[i]
        printf "%s|%d|%s\n", nm, count[nm], (bad[nm] == "" ? "-" : bad[nm])
    }
}
AWK

javac java/Bits.java -d "$CACHE/java" || { echo "javac не собрал Bits.java"; exit 2; }
javap -c -p -cp "$CACHE/java" Bits > "$CACHE/bf/javap.txt"
awk -v want="$FUNCS $BRANCHY $HW" -f "$CACHE/bf/java.awk" \
    "$CACHE/bf/javap.txt" > "$CACHE/bf/java.txt"

# --- go: машинный код ---

cat > "$CACHE/bf/go.awk" <<'AWK'
# Разбор go build -gcflags=-S. Заголовок функции: «main.NAME STEXT ...»,
# инструкции: «\t0x0000 00000 (path:line)\tMNEMONIC\targs». Путь содержит
# пробелы, поэтому до мнемоники доходим по последнему «)\t».
BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) wanted[w[i]] = 1 }
/^main\.[A-Za-z0-9_]+ STEXT/ {
    name = $1
    sub(/^main\./, "", name)
    infn = (name in wanted)
    if (infn) order[++cnt] = name
    next
}
infn && /^\t0x[0-9a-f]+ [0-9]+ \(/ {
    s = $0
    i = index(s, ")\t")
    if (i > 0) s = substr(s, i + 2)
    split(s, p, "\t")
    mn = p[1]
    if (mn == "TEXT" || mn == "FUNCDATA" || mn == "PCDATA") next
    count[name]++
    # В Go переходы - это все J-мнемоники (JMP и Jcc) плюс CALL и UD2.
    # RET не в счет: это возврат из функции, он есть в любом теле.
    if (mn ~ /^J/ || mn == "CALL" || mn == "UD2") {
        bad[name] = (bad[name] == "" ? mn : bad[name] "," mn)
    }
}
END {
    for (i = 1; i <= cnt; i++) {
        nm = order[i]
        printf "%s|%d|%s\n", nm, count[nm], (bad[nm] == "" ? "-" : bad[nm])
    }
}
AWK

go_dump() {  # $1 = уровень GOAMD64, $2 = файл (сырой дамп в .cache)
    ( cd go && GOAMD64="$1" go build -gcflags=-S -o /dev/null . ) 2> "$2"
    if [ ! -s "$2" ]; then
        echo "go build -gcflags=-S ничего не выдал ($1)" >&2
        return 1
    fi
}

# В репозиторий идет только то, что читают глазами: тела функций частей 1, 2,
# 5 и 6 без FUNCDATA/PCDATA и без столбца байтов. Сырой дамп целиком (2 МБ,
# весь рантайм) остается в .cache - он нужен разбору, но не читателю.
trim() {  # $1 = сырой дамп, $2 = файл в results/asm
    awk -v want="$FUNCS $BRANCHY $HW f_and f_or f_shl f_sar f_shr f_xor d7 m7 d7v m7v swap3_xor swap3_add swap3_tmp" '
        BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) wanted[w[i]] = 1 }
        /^main\.[A-Za-z0-9_]+ STEXT/ {
            name = $1
            sub(/^main\./, "", name)
            infn = (name in wanted)
            if (infn) print ""
            next
        }
        infn && /^\t0x[0-9a-f]+ [0-9]+ \(/ {
            s = $0
            i = index(s, ")\t")
            if (i > 0) s = substr(s, i + 2)
            split(s, p, "\t")
            if (p[1] == "TEXT") { print "# " name ": " p[2]; next }
            if (p[1] == "FUNCDATA" || p[1] == "PCDATA") next
            print "    " s
        }
    ' "$1" > "$2"
}

go_dump v1 "$CACHE/bf/go-v1.s" || exit 2
go_dump v3 "$CACHE/bf/go-v3.s" || exit 2
trim "$CACHE/bf/go-v1.s" results/asm/go-v1.s
trim "$CACHE/bf/go-v3.s" results/asm/go-v3.s

for v in v1 v3; do
    awk -v want="$FUNCS $BRANCHY $HW" -f "$CACHE/bf/go.awk" \
        "$CACHE/bf/go-$v.s" > "$CACHE/bf/go-$v.txt"
done

# Байткод двух других языков - тоже в results/asm: это то представление,
# по которому их и проверяли.
{
    for f in $FUNCS; do
        javap -c -p -cp "$CACHE/java" Bits |
            awk -v fn="$f" '
                $0 ~ "^  [a-zA-Z].*\\(" { infn = (index($0, " " fn "(") > 0) }
                infn' 
    done
} > results/asm/javap.txt

{
    python3 - <<'PYEOF'
import dis
import sys
sys.path.insert(0, "python")
import bits

for name in ("bswap32", "is_pow2", "parity32", "popcount32", "ctz32", "clz32",
             "next_pow2", "sign_extend", "sat_add32"):
    print(f"# {name}")
    dis.dis(getattr(bits, name))
    print()
PYEOF
} > results/asm/python-dis.txt

# --- таблица ---

verdict() {  # $1 = файл, $2 = функция -> «чисто (N)» или «переход: JNE»
    local line count bad
    line=$(grep -m1 "^$2|" "$1")
    if [ -z "$line" ]; then
        echo "нет в дампе"
        return
    fi
    count=${line#*|}
    count=${count%%|*}
    bad=${line##*|}
    if [ "$bad" = "-" ]; then
        echo "чисто ($count)"
    else
        echo "переход: $bad"
    fi
}

fail=0
echo "== девять функций: переходы в теле"
printf '%s' "$(pad "функция" 14) $(pad "python" 15) $(pad "java" 15)"
printf ' %s %s\n' "$(pad "go v1" 15)" "$(pad "go v3" 15)"
printf '%s' "$(pad "--------------" 14) $(pad "---------------" 15)"
printf ' %s %s %s\n' "$(pad "---------------" 15)" "$(pad "---------------" 15)" \
    "$(pad "---------------" 15)"
clean=0
total=0
for f in $FUNCS; do
    py=$(verdict "$CACHE/bf/python.txt" "$f")
    jv=$(verdict "$CACHE/bf/java.txt" "$f")
    g1=$(verdict "$CACHE/bf/go-v1.txt" "$f")
    g3=$(verdict "$CACHE/bf/go-v3.txt" "$f")
    printf '%s' "$(pad "$f" 14) $(pad "$py" 15) $(pad "$jv" 15)"
    printf ' %s %s\n' "$(pad "$g1" 15)" "$(pad "$g3" 15)"
    for cell in "$py" "$jv" "$g1" "$g3"; do
        total=$((total + 1))
        case "$cell" in
            чисто*) clean=$((clean + 1)) ;;
            *) fail=1 ;;
        esac
    done
done
echo
echo "чисто $clean из $total"

# --- контрольный опыт: заведомо ветвящиеся версии должны быть грязными ---

echo
echo "== контроль: заведомо ветвящиеся версии должны дать переход"
dirty=0
control=0
for f in $BRANCHY; do
    for lang in python java go-v1 go-v3; do
        cell=$(verdict "$CACHE/bf/$lang.txt" "$f")
        control=$((control + 1))
        case "$cell" in
            переход*) dirty=$((dirty + 1)) ;;
            *)
                echo "КОНТРОЛЬ НЕ ПРОШЕЛ: $lang/$f -> $cell (ожидался переход)"
                fail=1
                ;;
        esac
    done
done
echo "переход найден в $dirty из $control ветвящихся версий"

# Обертки над math/bits: на v1 у POPCNT есть проверка runtime.x86HasPOPCNT
# с JEQ, на v3 ее нет. Это не наш код, но именно на нем видно, что проверка
# не пустая: она ловит переход, который компилятор вставил сам.
for f in hw_popcount32 hw_parity32 hw_is_pow2; do
    cell=$(verdict "$CACHE/bf/go-v1.txt" "$f")
    case "$cell" in
        переход*) echo "контроль: go v1/$f -> $cell (так и должно быть)" ;;
        *)
            echo "КОНТРОЛЬ НЕ ПРОШЕЛ: go v1/$f -> $cell (ждали переход)"
            fail=1
            ;;
    esac
done

# --- часть 4: число инструкций и что дал GOAMD64=v3 ---

{
    echo "func,v1,v3"
    for f in $FUNCS $HW; do
        c1=$(grep -m1 "^$f|" "$CACHE/bf/go-v1.txt" | cut -d'|' -f2)
        c3=$(grep -m1 "^$f|" "$CACHE/bf/go-v3.txt" | cut -d'|' -f2)
        echo "$f,${c1:--},${c3:--}"
    done
} > results/asm/counts.csv

echo
echo "== инструкций в теле функции (Go, включая RET)"
printf '%s %s %s\n' "$(pad "функция" 14)" "$(pad "v1" 6)" "$(pad "v3" 6)"
printf '%s %s %s\n' "$(pad "--------------" 14)" "$(pad "------" 6)" "$(pad "------" 6)"
tail -n +2 results/asm/counts.csv | while IFS=, read -r f c1 c3; do
    printf '%s %s %s\n' "$(pad "$f" 14)" "$(pad "$c1" 6)" "$(pad "$c3" 6)"
done

echo
# Какие функции содержат интересную инструкцию: разбираем уже обрезанный
# дамп, где перед телом стоит строка «# имя: main.имя(SB), ...».
where_is() {  # $1 = файл, $2 = префикс мнемоники
    awk -v pat="^    $2" '
        /^# [a-z0-9_]+: main\./ {
            f = $2; sub(/:$/, "", f)
            next
        }
        $0 ~ pat {
            m = $1
            seen[f] = (seen[f] == "" ? m : seen[f] "+" m)
        }
        END {
            n = 0
            for (f in seen) { printf "%s (%s) ", f, seen[f]; n++ }
            if (n == 0) printf "(нет)"
        }' "$1"
}

echo "== расширенный набор: где в дампе v3 стоят нужные инструкции"
for mn in POPCNT LZCNT TZCNT BSWAP BLSR BLSI ANDN SHLX SHRX; do
    printf '%s %s\n' "$(pad "$mn" 8)" "$(where_is results/asm/go-v3.s "$mn")"
done

echo
echo "== те же инструкции в дампе v1"
for mn in POPCNT LZCNT TZCNT BSWAP; do
    printf '%s %s\n' "$(pad "$mn" 8)" "$(where_is results/asm/go-v1.s "$mn")"
done

echo
echo "== тела функций, о которых спрашивает задание (одной строкой)"
body_of() {  # $1 = файл, $2 = функция
    awk -v fn="$2" '
        index($0, "# " fn ": main." fn "(SB)") == 1 { p = 1; next }
        /^# / { p = 0 }
        p { printf "%s ", $1 }
    ' "$1" | sed 's/ $//'
}
for f in popcount32 clz32 ctz32 bswap32 hw_popcount32 hw_clz32 hw_ctz32 hw_bswap32; do
    echo "--- $f"
    for v in v1 v3; do
        printf '  %-3s %s\n' "$v" "$(body_of "results/asm/go-$v.s" "$f")"
    done
done

echo
echo "дампы: results/asm/go-v1.s, results/asm/go-v3.s, счетчики: results/asm/counts.csv"

echo
if [ "$fail" -eq 0 ]; then
    echo "переходов в девяти функциях нет"
else
    echo "есть переходы или не прошел контроль"
fi
exit "$fail"
