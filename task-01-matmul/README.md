# Задание 1. Одна задача — пять ответов

Умножение матриц `C = A * B`: шесть перестановок циклов `i`, `j`, `k` на трех
языках, замеры, разбор. Отчет — [REPORT.md](REPORT.md).

## Запуск

```bash
bash scripts/check.sh   # все три языка считают 16x16 и 40x40, сверка с эталоном
bash scripts/run.sh     # замеры (3 прогона), сводка, графики, ~15 минут
```

По отдельности:

```bash
cd python && python3 bench.py check          # или bench, parallel
cd java   && javac Matmul.java -d ../.cache/java
java -cp ../.cache/java Matmul check         # или bench, parallel, sweep
cd go     && go build -o ../.cache/matmul-go . && ../.cache/matmul-go check
```

## Что где

```
python/matmul.py     шесть порядков + блочный, локальные имена, sum(map)
python/bench.py      check и bench, печатает CSV
java/Matmul.java     то же плюс плоский массив, потоки, sweep по размерам
go/main.go           то же плюс развертка цикла и горутины
scripts/             check.sh, run.sh, summarize.py, plot.py, machine.sh
tests/expected.txt   эталон: сумма и c[7][7] на целочисленных 16x16
results/             matmul.csv, sweep.csv, summary.md, графики, machine.txt
```

## Проверка

`tests/expected.txt` — значения, посчитанные независимо: сумма всех элементов
и `c[7][7]` для матриц 16×16 из целых чисел. На целых сложение точное, поэтому
все реализации обязаны совпасть бит в бит. Дополнительно `check` сверяет
матрицы целиком на 40×40 с блоком 8: на 16×16 блочные варианты не разбиваются
на блоки и ошибку в разбиении не показывают.
