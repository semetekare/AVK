# Задание 7. Ветвления и раскладка кода

[Отчёт и графики](REPORT.md) · [Исходники](src/) · [Замеры](results/) · [Фрагменты ASM](results/asm/)

Из каталога задания, Linux, GCC, Python с matplotlib, perf и taskset:

```bash
bash scripts/check.sh       # сборка в build/ и сверка контрольных сумм
python3 scripts/plot.py     # три графика из сохранённых CSV
bash scripts/run.sh         # заново снять время A–F, включая обе сборки PGO
bash scripts/stat.sh        # отдельно снять счётчики A, B, D, E
```

Два последних сценария перезаписывают соответствующие CSV. По умолчанию `CPU=4`.
Для отдельной проверки: `build/bench a --p 50 --order random`.
Для просмотра кода: `gcc -O2 -fno-tree-vectorize -fwrapv -S -masm=intel src/part-a.c -o build/a.s`.
