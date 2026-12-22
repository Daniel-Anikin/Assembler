FASM = fasm
CC = gcc
CFLAGS = -Wall -Wextra -O2
LDFLAGS = -no-pie

all: queue

queue: main.o queue.o
	$(CC) $(LDFLAGS) -o $@ $^

main.o: main.c queue.h
	$(CC) $(CFLAGS) -c $< -o $@

queue.o: queue.asm
	$(FASM) $< $@

run: queue
	./queue

clean:
	rm -f queue main.o queue.o

.PHONY: all run clean
