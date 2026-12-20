// Часть 7, контракт 1: [[assume(x >= 0)]].
// Сборка:       g++ -std=c++23 -O2 assume.cpp -o assume
// Без контракта: g++ -std=c++23 -O2 -DNO_ASSUME assume.cpp -o assume_no
// Аргумент -1 задан константой: тогда компилятор видит нарушение обещания
// на конкретном пути и ставит ud2 (SIGILL), код возврата 132.
// В версии без контракта half(-1) возвращает 0 (деление с округлением к нулю).
#include <cstdio>

#ifdef NO_ASSUME
#define CONTRACT_NONNEG(x) ((void)0)
#else
#define CONTRACT_NONNEG(x) [[assume((x) >= 0)]]
#endif

int half(int x) {
    CONTRACT_NONNEG(x);
    return x / 2;
}

int main() {
    std::printf("half(-1) = %d\n", half(-1));
    return 0;
}
