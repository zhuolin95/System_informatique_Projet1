#!/bin/bash

mkdir -p results

echo "threads,run,time_seconds" > results/philosophes_tatas.csv
echo "threads,run,time_seconds" > results/producer_consumer_tatas.csv
echo "threads,run,time_seconds" > results/reader_writer_tatas.csv

THREADS=(2 4 8 16 32)
REPETITIONS=5

measure_time() {
    local start end

    start=$(date +%s%N)

    "$@" > /dev/null 2>&1

    end=$(date +%s%N)

    echo "scale=9; ($end - $start) / 1000000000" | bc
}

# Benchmark philosophes TATAS
for n in "${THREADS[@]}"; do
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time ./src/part2/tatas/philosophes_tatas "$n")
        echo "$n,$run,$time" >> results/philosophes_tatas.csv
    done
done

# Benchmark producer_consumer TATAS
for n in "${THREADS[@]}"; do
    half=$((n / 2))
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time ./src/part2/tatas/producer_consumer_tatas "$half" "$half")
        echo "$n,$run,$time" >> results/producer_consumer_tatas.csv
    done
done

# Benchmark reader_writer TATAS
for n in "${THREADS[@]}"; do
    half=$((n / 2))
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time ./src/part2/tatas/reader_writer_tatas "$half" "$half")
        echo "$n,$run,$time" >> results/reader_writer_tatas.csv
    done
done

echo "Benchmarks TATAS terminés."