#include <limits.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "queue.h"

#define CAPACITY 100

static int read_int(const char *prompt, int *value)
{
    char line[64], *end;
    for (;;) {
        printf("%s", prompt);
        fflush(stdout);
        if (!fgets(line, sizeof(line), stdin))
            return 0;

        if (!strchr(line, '\n') && !feof(stdin)) {
            int c;
            while ((c = getchar()) != '\n' && c != EOF) {}
        } else {
            long x = strtol(line, &end, 10);
            if (end != line && x >= INT_MIN && x <= INT_MAX &&
                end[strspn(end, " \t\r\n")] == '\0') {
                *value = (int)x;
                return 1;
            }
        }
        puts("Введите целое число в диапазоне от -2147483648 до 2147483647.");
    }
}

static void print_list(const List *list)
{
    printf("\nСписок (%d/%d)  ", list->count, list->capacity);
    if (list->count == 0) {
        puts("пуст");
        return;
    }
    putchar('[');
    for (const Node *p = list->head; p; p = p->next)
        printf("%s%d", p == list->head ? "" : " <-> ", p->value);
    puts("]");
}

int main(void)
{
    List *list = create_list(CAPACITY);
    if (!list) {
        puts("Не удалось выделить память для списка.");
        return 1;
    }
    srand(time(NULL));

    int action, x, n, odd[CAPACITY];
    puts("1 - Добавить число в конец");
    puts("2 - Удалить число из начала");
    puts("3 - Добавить случайные числа от 0 до 99");
    puts("4 - Удалить все чётные числа");
    puts("5 - Подсчитать чётные числа");
    puts("6 - Получить список нечётных чисел");
    puts("7 - Удалить число с конца");
    puts("8 - Добавить число в начало");
    puts("0 - Выход");

    for (;;) {
        print_list(list);
        if (!read_int("Действие > ", &action) || action == 0)
            break;

        switch (action) {
        case 1:
            if (!read_int("Число > ", &x))
                goto finish;
            if (!push_back(list, x))
                puts("Список заполнен.");
            break;
        case 2:
            if (pop_front(list, &x))
                printf("Удалено число %d.\n", x);
            else
                puts("Список пуст.");
            break;
        case 3:
            if (!read_int("Сколько чисел добавить? ", &n))
                goto finish;
            if (n <= 0)
                puts("Количество должно быть положительным.");
            else if (!fill_random(list, n))
                printf("Недостаточно места. Свободных мест — %d.\n", list->capacity - list->count);
            break;
        case 4:
            n = list->count;
            remove_even(list);
            printf("Удалено чётных чисел — %d.\n", n - list->count);
            break;
        case 5:
            printf("Количество чётных чисел — %d.\n", count_even(list));
            break;
        case 6:
            n = get_odd(list, odd);
            if (n == 0)
                puts("Нечётных чисел нет.");
            else {
                printf("Нечётные числа  [");
                for (int i = 0; i < n; i++)
                    printf("%s%d", i ? ", " : "", odd[i]);
                puts("]");
            }
            break;
        case 7:
            if (pop_back(list, &x))
                printf("Удалено число %d.\n", x);
            else
                puts("Список пуст.");
            break;
        case 8:
            if (!read_int("Число > ", &x))
                goto finish;
            if (!push_front(list, x))
                puts("Список заполнен.");
            break;
        default:
            puts("Выберите пункт от 0 до 8.");
        }
    }

finish:
    free_list(list);
    return 0;
}
