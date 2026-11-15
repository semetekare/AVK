# perf-course

Решения заданий курса
[«Архитектура вычислительных комплексов»](https://savaleriy.github.io/tusur-engineers-csa/).

| задание | тема | код |
|---|---|---|
| [task-01-matmul](task-01-matmul/) | умножение матриц, шесть порядков циклов | Python, Java, Go |

## Устройство

Одна папка на задание. Внутри — реализации, скрипты запуска, результаты
замеров и `REPORT.md` с ответами.

```
task-01-matmul/
├── python/ java/ go/   реализации: check (сверка) и bench (замеры)
├── scripts/            check.sh, run.sh, summarize.py, plot.py
├── results/            matmul.csv (сырые замеры), summary.md, графики
└── REPORT.md           отчет
```

## Что нужно

Python 3.12+ с `matplotlib`, JDK 17+, Go 1.21+, `taskset` из util-linux
(без него замеры шумнее).

## Запуск

```bash
cd task-01-matmul
bash scripts/check.sh   # сверка реализаций, секунды
bash scripts/run.sh     # замеры, сводка, графики, ~15 минут
```
