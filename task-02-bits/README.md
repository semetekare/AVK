# Задание 2. Биты без ветвлений

Девять битовых функций, в теле которых нет ни одного `if` и ни одного цикла:
`bswap32`, `is_pow2`, `parity32`, `popcount32`, `ctz32`, `clz32`, `next_pow2`,
`sign_extend`, `sat_add32`. Три языка, замеры, ассемблер.
Отчет — [REPORT.md](REPORT.md).

## Запуск

```bash
bash scripts/check.sh             # сверка, секунды
bash scripts/check_branchfree.sh  # отсутствие переходов, ~10 секунд
bash scripts/run.sh               # замеры, сводка, графики, ~12 минут
```

По отдельности:

```bash
cd python && python3 bench.py check        # или bench
cd java   && javac Bits.java -d ../.cache/java
java -cp ../.cache/java Bits check         # или bench
cd go     && GOAMD64=v3 go build -o ../.cache/bits-go . && ../.cache/bits-go check
```

Ассемблер и байткод:

```bash
cd go && GOAMD64=v1 go build -gcflags=-S -o /dev/null . 2> ../results/asm/go-v1.s
cd go && GOAMD64=v3 go build -gcflags=-S -o /dev/null . 2> ../results/asm/go-v3.s
javap -c -p -cp ../.cache/java Bits
python3 -c 'import dis, sys; sys.path.insert(0, "python"); import bits; dis.dis(bits.is_pow2)'
```

## Что где

```
python/bits.py        девять функций + ветвящиеся версии + встроенные + части 5-6
python/bench.py       check и bench, печатает CSV
java/Bits.java        то же, все в одном файле, режимы check и bench
go/main.go            то же плюс режим asm (дергает функции частей 5-6 для дампа)
scripts/              check.sh, check_branchfree.sh, run.sh, summarize.py, plot.py, machine.sh
tests/expected.txt    эталон: граничные случаи из условия, выписанные руками
results/bits.csv      сырые замеры
results/summary.md    сводка: медианы, разброс, отношения
results/asm/          ассемблер Go (v1, v3), байткод Java и Python, счетчики
results/*.png         графики
```

## Проверка

`check.sh` делает три вещи:

1. Внутри каждого языка ручная реализация сверяется со встроенной
   (`math/bits`, `Integer.bitCount`, `int.bit_count`) — 662 сравнения.
2. 16 граничных случаев из условия сверяются с `tests/expected.txt`.
3. Вывод трех программ сравнивается побайтово: 683 строки должны совпасть.

`check_branchfree.sh` разбирает `dis` для Python, `javap -c` для Java и
`go build -gcflags=-S` для Go, печатает таблицу «функция × язык» и выходит с
ненулевым кодом, если переход есть. Заодно проверяет заведомо ветвящиеся
версии: если и в них переходов не найдено, скрипт падает.

## Границы

`is_pow2(0)` — `x & (x-1)` у нуля тоже 0, поэтому нужен второй множитель
«x не ноль». `sign_extend` при `b = 64` — без `& 63` сдвиг станет сдвигом на
0 и маска выйдет нулевой. `sat_add32` — складывать надо в 64 битах.
