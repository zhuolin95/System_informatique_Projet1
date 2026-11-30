CC = gcc
CFLAGS = -O0 -Wall -Wextra -pthread

PART1_SRCS = src/part1/philosophes.c \
             src/part1/producer_consumer.c \
             src/part1/reader_writer.c

PART2_SRCS = src/part2/compare_lock.c

SRCS = $(PART1_SRCS)
TARGETS = $(SRCS:.c=) compare_lock

all: $(TARGETS)

%: %.c
	$(CC) $(CFLAGS) $< -o $@

# Compilation du programme de test TAS.
compare_lock: src/part2/compare_lock.c src/part2/tas/tas.h
	$(CC) $(CFLAGS) src/part2/compare_lock.c -o compare_lock

test: all
	chmod +x experiments.sh src/part1/benchmark_part1.sh
	chmod +x src/part2/benchmark_compare_lock.sh
	./experiments.sh

clean:
	rm -f $(TARGETS)
	rm -rf results/

.PHONY: all test clean
