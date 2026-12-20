# perf-course

Решения заданий курса
[«Архитектура вычислительных комплексов»](https://savaleriy.github.io/tusur-engineers-csa/).

| задание | тема | код |
|---|---|---|
| [task-01-matmul](task-01-matmul/) | умножение матриц, шесть порядков циклов, Штрассен | Python, Java, Go, C |
| [task-02-bits](task-02-bits/) | битовые функции без ветвлений, ассемблер | Python, Java, Go |
| [task-03-asm](task-03-asm/) | чтение ассемблера x86-64 и RISC-V | — |
| [task-04-floating-point](task-04-floating-point/) | плавающая точка IEEE 754, суммы, субнормальные, FMA | C |
| [task-05-profiling](task-05-profiling/REPORT.md) | профилирование и оптимизация расчёта температуры | C |
| [task-06-pipeline-ilp](task-06-pipeline-ilp/REPORT.md) | конвейер, суммы и полиномы | C, asm |
| [task-07-branches](task-07-branches/REPORT.md) | ветвления, бинарный поиск и PGO | C |
| [task-08-compiler](task-08-compiler/REPORT.md) | оптимизации компилятора, UB и санитайзеры | C, C++ |
| [task-09-memory](task-09-memory/REPORT.md) | латентность и пропускная способность памяти | C |

В третьем задании своего кода нет: разбирается ассемблер программ из первого
задания, поэтому там только `REPORT.md`.

## Устройство

Одна папка на задание. Внутри — реализации, скрипты запуска, результаты
замеров и `REPORT.md` с ответами.

```
task-01-matmul/
├── python/ java/ go/   реализации: check (сверка) и bench (замеры)
├── c/                  шесть порядков, Штрассен
├── scripts/            check.sh, run.sh, summarize.py, plot.py
├── results/            matmul.csv, c-matmul*.csv, strassen*.csv, графики
└── REPORT.md           отчет

task-02-bits/
├── python/ java/ go/   девять функций, ветвящиеся версии, check и bench
├── scripts/            check.sh, check_branchfree.sh, run.sh, summarize.py,
│                       plot.py, machine.sh
├── results/            bits.csv, summary.md, asm/ (ассемблер и байткод), графики
└── REPORT.md           отчет

task-04-floating-point/
├── src/                print_float, sums, subnormal, fma, ops, fp_examples
│                       и fp_examples_rv — то же без системных заголовков
├── scripts/            check.sh, run.sh, asm.sh, summarize.py, plot.py,
│                       machine.sh
├── results/            sums.csv, subnormal.csv, sweep.csv, ops.csv, summary.md,
│                       asm/ (x86 SSE, x87, FMA, RISC-V), графики
└── REPORT.md           отчет
```

`check_branchfree.sh` во втором задании — отдельный скрипт: он разбирает
байткод и ассемблер и падает, если в теле функции есть переход.

`asm.sh` в четвертом задании снимает листинги и сам проверяет, что в них есть
нужные инструкции (`vfmadd132ss`, `faddp`, `fsqrt.s` и прочие); скрипт падает,
если их нет.

## Что нужно

Python 3.12+ с `matplotlib`, JDK 17+, Go 1.21+, GCC, `taskset` из util-linux
(без него замеры шумнее).

Четвертому заданию дополнительно нужны `libquadmath` (входит в GCC, флаг
`-lquadmath`) и `clang` с кросс-целью `riscv64-linux-gnu`: им снимается
RISC-V-листинг, потому что `riscv64-linux-gnu-gcc` в системе нет. Запускать
RISC-V-код не требуется, только компилировать.

Для заданий 5–9 команды сборки и запуска приведены в отчётах по ссылкам в таблице.

## Запуск

```bash
cd task-01-matmul
bash scripts/check.sh   # сверка реализаций, секунды
bash scripts/run.sh     # замеры, сводка, графики, ~15 минут

cd ../task-02-bits
bash scripts/check.sh             # сверка трех языков, секунды
bash scripts/check_branchfree.sh  # отсутствие переходов, секунды
bash scripts/run.sh               # замеры, сводка, графики, ~12 минут

cd ../task-04-floating-point
bash scripts/check.sh   # сборка, сверка с эталоном, санитайзеры, секунды
bash scripts/run.sh     # замеры, сводка, графики, ~1 минута
bash scripts/asm.sh     # листинги x86-64 (SSE, x87, FMA) и RISC-V
```

Сборки и объектники складываются в общий `.cache/` в корне репозитория, он в
`.gitignore`.
