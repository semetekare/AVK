/* Два чтения rdtsc без volatile.
 * Сборка: gcc -O2 -S tsc-novolatile.c -o asm-tsc-gcc-O2-novolatile.s
 *         clang -O2 -S tsc-novolatile.c -o asm-tsc-clang-O2-novolatile.s
 * Ассемблер без volatile: компилятор вправе считать asm чистым выражением
 * с теми же входами (здесь входов нет) и оставить одно чтение на два. */

unsigned long long tsc_asm_nv(void)
{
    unsigned lo, hi;
    __asm__("rdtsc" : "=a"(lo), "=d"(hi));
    return ((unsigned long long)hi << 32) | lo;
}

/* Между чтениями есть запись по указателю: она не дает свернуть все тело,
 * но не мешает слить сами чтения. */
unsigned long long span_novolatile(unsigned long long *out)
{
    unsigned long long t0 = tsc_asm_nv();
    *out = t0 + 1;
    unsigned long long t1 = tsc_asm_nv();
    return t1 - t0;
}
