CC = gcc
CFLAGS = -O0 -Wall -Wextra -pthread

PART1_SRCS = src/part1/philosophes.c \
             src/part1/producer_consumer.c \
             src/part1/reader_writer.c

PART2_TAS_SRCS = src/part2/tas/philosophes_tas.c \
                 src/part2/tas/producer_consumer_tas.c \
                 src/part2/tas/reader_writer_tas.c

PART2_TATAS_SRCS = src/part2/tatas/philosophes_tatas.c \
                   src/part2/tatas/producer_consumer_tatas.c \
                   src/part2/tatas/reader_writer_tatas.c

PART2_COMPARE_TARGETS = compare_lock_tas compare_lock_tatas

TARGETS = $(PART1_SRCS:.c=) $(PART2_TAS_SRCS:.c=) $(PART2_TATAS_SRCS:.c=) $(PART2_COMPARE_TARGETS)


all: $(TARGETS)

%: %.c
	$(CC) $(CFLAGS) $< -o $@

compare_lock_tas: src/part2/compare_lock.c src/part2/tas/tas.h
	$(CC) $(CFLAGS) src/part2/compare_lock.c -o $@

compare_lock_tatas: src/part2/compare_lock.c src/part2/tatas/tatas.h
	$(CC) $(CFLAGS) -DUSE_TATAS src/part2/compare_lock.c -o $@

test: all
	chmod +x experiments.sh src/part1/benchmark_part1.sh src/part2/benchmark_compare_lock.sh
	./experiments.sh

clean:
	rm -f $(TARGETS)
	rm -rf results/

.PHONY: all test clean


plots:
	python3 graphes/generate_plot.py

.PHONY: all test clean 

all-experiments: test plots

.PHONY: all-experiments
