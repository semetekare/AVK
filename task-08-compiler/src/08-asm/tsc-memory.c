/* То же, что tsc-novolatile.c, но с "memory" clobber.
 * Сборка: gcc -O2 -S tsc-memory.c -o asm-tsc-memory.s
 *         clang -O2 -S tsc-memory.c -o asm-tsc-memory-clang.s
 * "memory" запрещает компилятору переставлять через барьер обращения
 * к памяти и держать их значения в регистрах, но сам счетчик TSC
 * упорядоченным не делает: это забота lfence/rdtscp. */

unsigned long long tsc_asm_mem(void)
{
    unsigned lo, hi;
    __asm__ volatile("rdtsc" : "=a"(lo), "=d"(hi) : : "memory");
    return ((unsigned long long)hi << 32) | lo;
}

unsigned long long span_memory(unsigned long long *out)
{
    unsigned long long t0 = tsc_asm_mem();
    *out = t0 + 1;
    unsigned long long t1 = tsc_asm_mem();
    return t1 - t0;
}
