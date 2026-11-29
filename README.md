# perf-course

Решения заданий курса
[«Архитектура вычислительных комплексов»](https://savaleriy.github.io/tusur-engineers-csa/).

| задание | тема | код |
|---|---|---|
| [task-01-matmul](task-01-matmul/) | умножение матриц, шесть порядков циклов, Штрассен | Python, Java, Go, C |
| [task-02-bits](task-02-bits/) | битовые функции без ветвлений, ассемблер | Python, Java, Go |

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
```

`check_branchfree.sh` во втором задании — отдельный скрипт: он разбирает
байткод и ассемблер и падает, если в теле функции есть переход.

## Что нужно

Python 3.12+ с `matplotlib`, JDK 17+, Go 1.21+, GCC, `taskset` из util-linux
(без него замеры шумнее).

## Запуск

```bash
cd task-01-matmul
bash scripts/check.sh   # сверка реализаций, секунды
bash scripts/run.sh     # замеры, сводка, графики, ~15 минут

cd ../task-02-bits
bash scripts/check.sh             # сверка трех языков, секунды
bash scripts/check_branchfree.sh  # отсутствие переходов, секунды
bash scripts/run.sh               # замеры, сводка, графики, ~12 минут
```
