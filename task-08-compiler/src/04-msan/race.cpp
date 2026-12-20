/* race: гонка двух потоков на volatile bool (TSan).
 *
 * Поток-производитель выставляет ready и flag, поток-потребитель
 * крутится в цикле с usleep и читает flag, затем читает ready.
 * volatile запрещает кэшировать значение в регистре, но не делает
 * доступ атомарным и не создает отношение happens-before, поэтому
 * TSan видит data race.
 */
#include <thread>
#include <unistd.h>

volatile bool flag = false;
volatile bool ready = false;

static void producer()
{
    usleep(50000);
    ready = true;
    flag = true;
}

static void consumer()
{
    while (!flag) {
        usleep(1000);
    }
    if (ready) {
        usleep(1000);
    }
}

int main()
{
    std::thread t1(producer);
    std::thread t2(consumer);

    t1.join();
    t2.join();
    return 0;
}
