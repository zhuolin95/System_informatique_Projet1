#!/bin/bash

mkdir -p results

echo "threads,run,time_seconds" > results/philosophes_tas.csv
echo "threads,run,time_seconds" > results/producer_consumer_tas.csv
echo "threads,run,time_seconds" > results/reader_writer_tas.csv

THREADS=(2 4 8 16 32)
REPETITIONS=5

measure_time() {
    local start end

    start=$(date +%s%N)

    "$@" > /dev/null 2>&1

    end=$(date +%s%N)

    echo "scale=9; ($end - $start) / 1000000000" | bc
}

# Benchmark philosophes TAS
for n in "${THREADS[@]}"; do
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time ./src/part2/tas/philosophes_tas "$n")
        echo "$n,$run,$time" >> results/philosophes_tas.csv
    done
done

# Benchmark producer_consumer TAS
for n in "${THREADS[@]}"; do
    half=$((n / 2))
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time ./src/part2/tas/producer_consumer_tas "$half" "$half")
        echo "$n,$run,$time" >> results/producer_consumer_tas.csv
    done
done

# Benchmark reader_writer TAS
for n in "${THREADS[@]}"; do
    half=$((n / 2))
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time ./src/part2/tas/reader_writer_tas "$half" "$half")
        echo "$n,$run,$time" >> results/reader_writer_tas.csv
    done
done

echo "Benchmarks TAS terminés."