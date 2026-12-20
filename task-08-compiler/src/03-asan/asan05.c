/* asan05: указатель на локальную переменную, stack-use-after-return.
 *
 * make() возвращает адрес своей локальной x. После возврата вызывающий
 * разыменовывает указатель. Нужен Clang с
 * -fsanitize-address-use-after-return=always и
 * ASAN_OPTIONS=detect_stack_use_after_return=1.
 *
 * На -O1 make() встраивается в main, x становится обычной локальной
 * переменной main, и диагностика пропадает.
 */
#include <stdio.h>

static int *make(void)
{
    int x = 7;

    return &x;
}

int main(void)
{
    int *p = make();

    printf("%d\n", *p);
    return 0;
}
