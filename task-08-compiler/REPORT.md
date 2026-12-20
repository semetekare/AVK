# 8. Компилятор и неопределённое поведение

Замеры: Ryzen 9 7940HS, ядро 4 (`taskset -c 4`), GCC/G++ 16.2.1,
Clang 23.1.5, Valgrind 3.25.1. Команды ниже выполняются в Bash из каталога задания.
Все результаты программ с UB относятся только к конкретной сборке.

```sh
out=../.cache/task08
mkdir -p "$out"
```

## 1. Флаги оптимизации

[Сложение массивов](src/01-flags/optbench.c), миллион `int32_t`. После прогрева
пять измерений на запуск; в таблице медианы [сохранённой серии](results/flags.csv).

| Флаги | нс/элемент | `.text`, Б | Регистры в векторном цикле |
|---|---:|---:|---|
| `-O0` | 1,136 | 3188 | — |
| `-O1` | 0,280 | 2755 | — |
| `-O2` | 0,287 | 2705 | — |
| `-O3` | 0,181 | 3274 | `xmm` |
| `-O3 -march=native` | 0,164 | 3254 | `zmm` |

![Время сложения и размер секции .text](results/flags-time.png)

```sh
for n in 0 1 2 3; do gcc -std=c17 -O$n src/01-flags/optbench.c -o "$out/opt$n"; done
gcc -std=c17 -O3 -march=native src/01-flags/optbench.c -o "$out/native"
for p in opt0 opt1 opt2 opt3 native; do
    taskset -c 4 "$out/$p"
    size -A "$out/$p" | awk '$1 == ".text"'
done
objdump -d "$out/native"
```

С `-O1` перестали загружаться указатели со стека на каждой итерации.
В клоне `add_arrays` при `-O3` появились `paddd` и запись по четыре элемента.
Обычная версия функции проверяет расстояние между указателями (`cmp`, `jbe`):
для короткого массива или скалярного пути эта проверка может ухудшить время.
В `native` есть `vpaddd` с `zmm`: на CPU без нужного AVX-512 такой код не
запустится. Преимущество над `-O3` небольшое на фоне разброса (CV 6–10%).
Более широкий вектор не уменьшает объём чтения и записи.

В [отдельном примере](src/01-flags/fastmath.c), собранном с `gcc -O2 … -lm`
с флагом и без него, `-ffast-math` изменил результат: проверка `x != x` на NaN вместо 1 дала 0; компенсация Кэхэна
перестала влиять на сумму. Это меняет смысл расчёта с пропущенными данными
и может увеличить накопленную ошибку.

## 2. Семь примеров UB

```sh
for f in src/02-ub/*.c; do
    for opt in -O0 -O2; do
        gcc -std=c17 "$opt" "$f" -o "$out/ub" && "$out/ub"
    done
    for opt in -O1 -O2; do
        gcc -std=c17 "$opt" -g -fsanitize=undefined -fno-sanitize-recover=all "$f" -o "$out/ub" && "$out/ub"
    done
done
g++ -std=c++20 -O2 -fsanitize=undefined src/02-ub/ub02_cpp.cpp -o "$out/shift" && "$out/shift"
```

| Пример | `-O0` / `-O2` | UBSan при `-O1` и `-O2` |
|---|---|---|
| `INT_MAX + 1 > INT_MAX` | 1 / 1 | сравнение свёрнуто до инструментирования |
| `-1 << 8` | −256 / −256 | строка 6: `left shift of negative value` |
| `size_t(1) << 64` | 0 / 0 | строка 7: `shift exponent 64 is too large` |
| чтение по NULL раньше проверки | SIGSEGV / SIGSEGV | строка 6: `load of null pointer` |
| поиск с `i <= 10` в массиве из 10 | 0 / 1 | строка 9: `index 10 out of bounds` |
| запись через `short *` в `int` | 10 / 5 | нарушение правил типов не проверяется |
| чтение неинициализированного `int` | 0 / 0 | это проверяет MSan |

В C17 §6.5 п. 5 переполнение знакового типа — UB. Поэтому в `f(x)` вместо
сравнения остался `mov $1,%eax`. У функции с NULL исчезла поздняя проверка:
в `main` остались чтение с нулевого адреса и `ud2`. Цикл поиска заменился
константой 1: путь без совпадения доходил до чтения за массивом. Через
`short *` компилятор не обязан учитывать запись как изменение объекта `int`,
поэтому на `-O2` остался прежний результат 5. Сдвиг отрицательного числа
в C++20 определён по модулю 2ᴺ, где N — ширина типа; счётчик сдвига должен быть допустимым:
в примере также −256, но уже без сообщения UBSan.

## 3. ASan

```sh
for id in 01 02 03 04; do
    opt=-O1; if [ "$id" = 01 ]; then opt=-O0; fi
    gcc "$opt" -g -fno-omit-frame-pointer -fsanitize=address "src/03-asan/asan$id.c" -o "$out/asan" && "$out/asan"
done
clang -O0 -g -fsanitize=address -fsanitize-address-use-after-return=always src/03-asan/asan05.c -o "$out/uar"
ASAN_OPTIONS=detect_stack_use_after_return=1 "$out/uar"
```

| Файл и строка `SUMMARY` | Диагноз | Доступ и объект |
|---|---|---|
| `asan01.c:14` | `heap-buffer-overflow` | `WRITE of size 1`, 8 байт за блоком 16 байт |
| `asan02.c:13` | `stack-buffer-overflow` | `READ of size 4`, `local[100]` (400 байт) |
| `asan03.c:12` | `global-buffer-overflow` | `READ of size 4`, `a[100]` (400 байт) |
| `asan04.c:15` | `heap-use-after-free` | `READ of size 4`, начало блока 16 байт |
| `asan05.c:24` | `stack-use-after-return` | `READ of size 4`, локальный `int` из кадра завершившейся функции |

На `-O1` в первом примере GCC удалил запись, выделение и `free`: проверку
ставить уже некуда. При встраивании функции в пятом примере может пропасть
отдельный стековый кадр, поэтому для него использован `-O0`.

## 4. Инициализация, утечки и гонки

```sh
clang -O1 -g -fsanitize=memory -fPIE -pie src/04-msan/uninit.c -o "$out/msan" && "$out/msan"
gcc -O0 -g -fsanitize=address src/04-msan/leak.c -o "$out/lsan" && "$out/lsan"
clang++ -O1 -g -fsanitize=thread -pthread src/04-msan/race.cpp -o "$out/tsan" && "$out/tsan"
```

- MSan: `use-of-uninitialized-value` на условии в `branch`. ASan не ведёт
  учёт инициализации, поэтому здесь молчит. MSan и TSan собираются отдельно
  от ASan: эти режимы используют несовместимое инструментирование и рантаймы.
- LSan: `Direct leak of 10 byte(s)`. При `-O1` GCC убрал выделение целиком.
- TSan: `data race`, запись из `producer` пересекается с чтением из `consumer`.
  `volatile` не даёт ни атомарности, ни синхронизации между потоками.

## 5. Valgrind

```sh
for p in heap uninit stack global; do
    opt=-O0; case $p in stack|global) opt=-O1;; esac
    gcc "$opt" -g "src/05-valgrind/$p.c" -o "$out/$p" && valgrind "$out/$p"
done
gcc -O0 -g src/04-msan/leak.c -o "$out/leak" && valgrind --leak-check=full "$out/leak"
g++ -O1 -g -pthread src/04-msan/race.cpp -o "$out/race" && valgrind --tool=helgrind "$out/race"
valgrind "$out/lsan"
```

Memcheck: `Invalid write of size 4` в куче, `10 bytes … definitely lost`,
`Conditional jump … depends on uninitialised value(s)`. LSan показывает утечки,
а Memcheck также отслеживает доступ и определённость байтов. Он не знает точных
границ локального или глобального массива: для стека заметил неопределённый
`exit_group(status)`, для глобального массива ошибок не выдал. ASan поймал
оба выхода. На сборке с ASan Valgrind остановился с `ASan runtime does not come first`.
Helgrind сообщил `Possible data race`, затем упал с собственной ошибкой `Assertion 'found' failed`.

```sh
vg=src/05-valgrind
for flag in '' -fsanitize=address; do
    gcc -g -shared -fPIC $flag "$vg/lib.c" -o "$out/libfoo.so"
    gcc -g $flag "$vg/main.c" -L"$out" -lfoo -Wl,-rpath,"$(realpath "$out")" -o "$out/app"
    "$out/app"
    if [ -z "$flag" ]; then valgrind "$out/app"; fi
done
for flag in '' -fsanitize=address -fsanitize=undefined; do
    gcc -std=c17 -D_POSIX_C_SOURCE=199309L -O2 -g $flag "$vg/toolcost.c" -o "$out/cost"
    for rep in 1 2 3; do taskset -c 4 "$out/cost"; done
done
gcc -std=c17 -D_POSIX_C_SOURCE=199309L -O2 "$vg/toolcost.c" -o "$out/cost"
for rep in 1 2 3; do taskset -c 4 valgrind "$out/cost"; done
```

Запись за пределами блока в библиотеке видна ASan после её пересборки с
санитайзером. Memcheck увидел ошибку и в обычной сборке, поэтому полезен, если
библиотеку нельзя пересобрать. [Цена инструментов](results/tools.csv) на сумме
10⁸ элементов, медиана трёх запусков: обычная сборка — 0,0216 с; ASan — 0,0621 с
(2,87×); UBSan — 0,0624 с (2,89×); Memcheck — 0,2995 с (13,85×).

## 6–7. Алиасинг и контракты

```sh
for f in alias alias_restrict; do
    gcc -O2 -fopt-info-vec-all -S "src/06-alias/$f.c" -o "$out/$f.s"
    gcc -O2 -fno-strict-aliasing -S "src/06-alias/$f.c" -o "$out/$f-no-sa.s"
    gcc -O3 -S "src/06-alias/$f.c" -o "$out/$f-O3.s"
done
for f in overlap overlap_restrict; do
    gcc -O2 "src/06-alias/$f.c" -o "$out/$f" && "$out/$f"
done
c=src/07-contracts
for flag in '' -DNO_ASSUME; do
    g++ -std=c++23 -O2 $flag "$c/assume.cpp" -o "$out/assume" && "$out/assume"
done
gcc -O3 -g -fsanitize=alignment "$c/align.c" -o "$out/align" && "$out/align"
gcc -O2 -g -fsanitize=alignment "$c/align_classic.c" -o "$out/classic" && "$out/classic"
for flag in '' -DSAFE; do
    gcc -O2 $flag "$c/unreach.c" -o "$out/unreach" && "$out/unreach" 7
done
```

С `restrict` на `-O2` виден `paddd` без проверки перекрытия, без `restrict`
отдельная функция скалярная. На `-O3` у обычной версии два пути: проверка
расстояния между указателями (`subq`, `cmpq`, `jbe`) выбирает скалярный или
векторный цикл. `-fno-strict-aliasing` ничего не меняет: указатели одного типа.
При `dst = a + 1` обычная версия дала `1 2 4 8 16 …`, версия с `restrict` —
`1 2 4 6 8 …`. Перекрытие в последней нарушает её контракт.

| Контракт | Что изменилось в машинном коде | При нарушении |
|---|---|---|
| `[[assume(x >= 0)]]` | в `half` остался `sar` вместо `shr/add/sar` | `ud2` на `half(-1)`; без контракта результат 0 |
| `__builtin_assume_aligned(p, 32)` | `movaps` вместо `movups` | с адресом `buf + 4` в байтах — SIGSEGV, без сообщения UBSan; чтение `int` по адресу со смещением на байт UBSan заметил |
| `__builtin_unreachable()` | `lea` вместо проверки `cmp` и выбора `cmovnb` | `classify(7)` выдал 17; безопасная версия вернула −1 |

Контракт сообщает компилятору, какие пути можно считать невозможными.
`assert` проверяет условие при выполнении, если не задан `NDEBUG`.
`__builtin_expect` подсказывает вероятный исход, не запрещая другой.

## 8. Inline asm и TSC

```sh
for cc in gcc clang; do
    for f in asmadd tsc; do
        "$cc" -O2 "src/08-asm/$f.c" -o "$out/$f" && taskset -c 4 "$out/$f"
    done
    for f in tsc-novolatile tsc-memory; do
        "$cc" -O2 -S "src/08-asm/$f.c" -o "$out/$f-$cc.s"
    done
done
```

Сложение через `addq` дало 5 для `(2, 3)` и −2 для `(−5, 3)`; все восемь пар
без переполнения совпали с C и `__builtin_add_overflow`. Первый вход связан
с выходом ограничением `"0"`. В обычном C компилятор выбрал `lea` без записи
флагов; вариант с проверкой переполнения использовал `addq` и `jo`. Обычное
выражение может быть свёрнуто или векторизовано, чего компилятор не может
сделать с произвольной строкой asm.

`rdtsc` и `__rdtsc()` читают тот же счётчик в разные моменты. По дельтам
`CLOCK_MONOTONIC` его частота около 3,99 ГГц. Это не частота ядра под нагрузкой.
В сохранённых замерах пустой цикл занял 0,416 тика TSC на итерацию с GCC
и 0,820 с Clang; цикл с зависимыми чтением и записью — 0,841 и 0,830.
Развёртка пустого цикла у компиляторов различалась. `rdtsc` сам не упорядочивает
измеряемые операции относительно чтения. В опыте границы ограничены с
помощью `lfence`; `rdtscp` ждёт завершения предыдущих инструкций и загрузок,
но сам не останавливает последующие.

Без `volatile` Clang оставил один `rdtsc` и вернул нулевую разность
(`xorl %eax,%eax`), GCC оставил два чтения. Без пометки о побочном эффекте
компилятор вправе переиспользовать результат. С `"memory"` в опыте Clang
оставил оба чтения: это ограничивает перестановки памяти компилятором,
но не добавляет процессорный барьер.

Inline asm оправдан, если для нужной инструкции нет подходящего интринсика.
Для обычной арифметики C проще оптимизировать и переносить.
