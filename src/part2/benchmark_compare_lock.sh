#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

mkdir -p results

echo "threads,run,time_seconds" > results/compare_lock_tas.csv
echo "threads,run,time_seconds" > results/compare_lock_tatas.csv

THREADS=(1 2 4 8 16 32)
REPETITIONS=5

measure_time() {
    local bin="$1"
    local n="$2"
    local start end

    start=$(date +%s%N)

    "$bin" "$n" > /dev/null 2>&1 || return 1

    end=$(date +%s%N)

    echo "scale=9; ($end - $start) / 1000000000" | bc
}

echo "Benchmark compare_lock (TAS)..."
for n in "${THREADS[@]}"; do
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time "./compare_lock_tas" "$n") || {
            echo "Erreur lors de l'exécution de compare_lock_tas avec $n threads."
            exit 1
        }
        echo "$n,$run,$time" >> results/compare_lock_tas.csv
    done
done

echo "Benchmark compare_lock (TATAS)..."
for n in "${THREADS[@]}"; do
    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time "./compare_lock_tatas" "$n") || {
            echo "Erreur lors de l'exécution de compare_lock_tatas avec $n threads."
            exit 1
        }
        echo "$n,$run,$time" >> results/compare_lock_tatas.csv
    done
done

echo "Benchmark compare_lock terminé."