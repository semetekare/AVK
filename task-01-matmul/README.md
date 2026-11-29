# Задание 1. Одна задача — шесть порядков

Умножение матриц `C = A * B`: шесть перестановок циклов `i`, `j`, `k` на четырех
языках и Штрассен на C. Отчет — [REPORT.md](REPORT.md).

## Запуск

```bash
bash scripts/check.sh   # все четыре языка, сверка с эталоном
bash scripts/run.sh     # замеры (3 прогона), сводка, графики, ~15 минут
C_CPU=0 bash scripts/run_c.sh  # только C и пять порогов Штрассена
```

Отдельно C (из этой папки):

```bash
mkdir -p ../.cache
gcc -std=c11 -O2 -ffp-contract=off c/matmul.c -o ../.cache/matmul-c
gcc -std=c11 -O2 c/strassen.c -lm -o ../.cache/strassen-c
../.cache/matmul-c check
../.cache/strassen-c --cutoff 64 128 256 512 1024
```

После прогона только C: `python3 scripts/summarize.py` и
`MPLCONFIGDIR="$PWD/../.cache/mpl" python3 scripts/plot.py`.

Остальные реализации:

```bash
(cd python && python3 bench.py check)        # или bench, parallel
javac java/Matmul.java -d ../.cache/java
java -cp ../.cache/java Matmul check         # или bench, parallel, sweep
(cd go && go build -o ../../.cache/matmul-go .)
../.cache/matmul-go check
```

## Что где

```
python/matmul.py     шесть порядков + блочный, локальные имена, sum(map)
python/bench.py      check и bench, печатает CSV
java/Matmul.java     то же плюс плоский массив, потоки, sweep по размерам
go/main.go           то же плюс развертка цикла и горутины
c/matmul.c           шесть порядков, check и bench
c/strassen.c         naive и рекурсивный Штрассен, добивка нулями
scripts/             check.sh, run.sh, run_c.sh, summarize.py, plot.py, machine.sh
tests/expected.txt   эталон: сумма и c[7][7] на целочисленных 16x16
results/             matmul.csv, c-matmul*.csv, strassen*.csv, sweep.csv,
                     summary.md, графики, machine.txt, c-machine.txt
```

## Проверка

`tests/expected.txt` — значения, посчитанные независимо: сумма всех элементов
и `c[7][7]` для матриц 16×16 из целых чисел. На целых сложение точное, поэтому
все реализации обязаны совпасть бит в бит. Дополнительно `check` сверяет
матрицы целиком на 40×40 с блоком 8: на 16×16 блочные варианты не разбиваются
на блоки и ошибку в разбиении не показывают.
