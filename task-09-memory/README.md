# Задание 9. Латентность и пропускная способность памяти

[Отчёт и графики](REPORT.md) · [Исходники](src/) · [Замеры](results/) · [Фрагменты ASM](results/asm/)

Из каталога задания, Linux, GCC, Python с matplotlib, perf и taskset:

```bash
bash scripts/check.sh            # сборка и проверка контрольных сумм
bash scripts/run.sh latency      # pointer chasing, 30 размеров, минуты
bash scripts/run.sh bandwidth    # чтение и запись, 30 размеров, минута
python3 scripts/plot.py          # два графика из сохранённых CSV
python3 scripts/summarize.py > results/summary.md
bash scripts/thp.sh > results/thp.csv   # сколько дал THP, необязательно
```

`run.sh` без аргумента делает оба замера. По умолчанию `CPU=4`, `REPS=5`.
Число шагов в `memlat` подбирается под 0.25 с на замер, минимум миллион.
`bw` сам выбирает число проходов под 0.1 с. Сборка и бинарники лежат в
`../.cache/task09`.

`memlat` считает такты через `perf_event_open`; если событие недоступно,
столбец тактов будет нулевым. `bw` в режимах `read-byte` и `write-byte`
повторяет байтовые циклы из условия, в остальных режимах читает и пишет
64-битные слова.
