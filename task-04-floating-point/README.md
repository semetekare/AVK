# Задание 4. Плавающая точка и точность

Число с плавающей точкой как битовые поля, четыре порядка суммирования,
цена субнормальных чисел, FMA и `-ffast-math`, ассемблер x86-64 и RISC-V.
Отчет — [REPORT.md](REPORT.md).

## Запуск

```bash
bash scripts/check.sh   # сборка, сверка с эталоном, санитайзеры, секунды
bash scripts/run.sh     # замеры, сводка, графики, ~1 минута
bash scripts/asm.sh     # ассемблер x86-64 (SSE, x87, FMA) и RISC-V
```

По отдельности (из этой папки):

```bash
mkdir -p ../.cache
gcc -O2 src/fp_examples.c -lm -o ../.cache/fp_examples && ../.cache/fp_examples
gcc -O2 src/print_float.c -o ../.cache/print_float && ../.cache/print_float
gcc -O2 -fno-tree-vectorize -ffp-contract=off src/sums.c -lquadmath \
    -o ../.cache/sums && ../.cache/sums check
gcc -O2 src/subnormal.c -o ../.cache/subnormal && ../.cache/subnormal check
gcc -O2 -mfma src/fma.c -lm -o ../.cache/fma && ../.cache/fma
```

Ассемблер:

```bash
gcc -O2 -S -masm=intel src/fp_examples.c -o results/asm/fp_examples_x86.s
gcc -O2 -mfpmath=387 -S -masm=intel src/fp_examples.c -o results/asm/fp_examples_x87.s
gcc -O2 -mfma -S -masm=intel src/fma.c -o results/asm/fma_mfma.s
clang --target=riscv64-linux-gnu -march=rv64gc -O2 -S src/fp_examples_rv.c \
      -o results/asm/fp_examples_rv.s
```

## Что где

```
src/fp_examples.c     программа из задания, дословно (градусы, корень, e, x87)
src/fp_examples_rv.c  то же без системных заголовков: для кросс-сборки под RISC-V
src/print_float.c     разбор float по битам, 0.1+0.2, вариант с нарушением aliasing
src/sums.c            четыре суммы в float и double, эталоны long double и __float128
src/subnormal.c       субнормальные числа, FTZ/DAZ, -ffast-math, выброшенный цикл
src/fma.c             a*b+c с -mfma и без, поведение NaN под -ffast-math
src/ops.c             цена сложения, умножения, деления, корня и Кэхэна
scripts/              check.sh, run.sh, asm.sh, summarize.py, plot.py, machine.sh
tests/expected.txt    эталон: поля float, вывод fp_examples, биты FMA, эталоны сумм
results/              sums.csv, subnormal.csv, sweep.csv, ops.csv, summary.md,
                      deadloop.txt, machine.txt, asm/ (*.s и asm-check.txt), *.png
```

`src/ops.c` в списке из задания не было: четвертый вопрос требует замерить
деление, корень и Кэхэна, и без отдельной программы эти числа взять неоткуда.

## Проверка

`check.sh` собирает все программы и сверяет:

- шесть значений `print_float` с полями, выписанными в `tests/expected.txt`;
- вывод `fp_examples` строка в строку;
- биты `a*b+c`: `-O2` дает `0x00000000`, `-O2 -mfma` — `0xa8800000`;
- суммы: четыре способа в `float` и `double` против `long double` и
  `__float128`, плюс инварианты «назад точнее вперед», «попарно точнее
  вперед», «Кэхэн на два порядка точнее вперед»;
- субнормальные: значение действительно субнормальное, FTZ/DAZ его обнуляет;
- ASan + UBSan на всех программах.

`-ffast-math` в `check.sh` не используется: он ломает и NaN, и порядок
сложений, проверять им нечего.

## Границы

`riscv64-linux-gnu-gcc` и `qemu-riscv64` на машине нет, RISC-V-листинг снят
`clang --target=riscv64-linux-gnu`; запуска нет, только компиляция.
Подробности — в [REPORT.md](REPORT.md).
