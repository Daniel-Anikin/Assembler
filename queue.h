#ifndef QUEUE_H
#define QUEUE_H

typedef struct Node {
    struct Node *prev;
    struct Node *next;
    int value;
} Node;

typedef struct {
    Node *head;          // первый узел
    Node *tail;          // последний узел
    Node *free_head;     // первый свободный узел
    int count;
    int capacity;
    Node nodes[];
} List;

List *create_list(int capacity);
void free_list(List *list);

int push_back(List *list, int value);
int push_front(List *list, int value);
int pop_front(List *list, int *value);
int pop_back(List *list, int *value);

int fill_random(List *list, int n);
void remove_even(List *list);
int count_even(const List *list);
int get_odd(const List *list, int *odd);

#endif
