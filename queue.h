#ifndef QUEUE_H
#define QUEUE_H

typedef struct {
    int head;       // индекс первого числа
    int tail;       // индекс для записи следующего числа
    int count;      // сколько чисел сейчас в очереди
    int capacity;   // сколько чисел помещается
    int data[];
} Queue;

Queue *create_queue(int capacity);
void free_queue(Queue *q);

// Возвращают 1 при успехе и 0, если операция невозможна.
int push_back(Queue *q, int value);
int pop_front(Queue *q, int *value);
int fill_random(Queue *q, int n);

void remove_even(Queue *q);
int count_even(const Queue *q);

// В массиве odd должно быть место для q->count чисел.
// Функция возвращает длину полученного списка.
int get_odd(const Queue *q, int *odd);

#endif
