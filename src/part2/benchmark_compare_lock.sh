#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$PROJECT_ROOT" || exit 1

mkdir -p results

echo "threads,run,time_seconds" > results/compare_lock_tas.csv

THREADS=(1 2 4 8 16 32)
REPETITIONS=5

measure_time() {
    local n="$1"
    local start end

    start=$(date +%s%N)

    ./compare_lock_tas "$n" > /dev/null 2>&1 || return 1

    end=$(date +%s%N)

    echo "scale=9; ($end - $start) / 1000000000" | bc
}

for n in "${THREADS[@]}"; do
    echo "Benchmark avec $n thread(s)..."

    for run in $(seq 1 "$REPETITIONS"); do
        time=$(measure_time "$n") || {
            echo "Erreur lors de l'exécution avec $n threads."
            exit 1
        }

        echo "$n,$run,$time" >> results/compare_lock_tas.csv
    done
done

echo "Benchmark terminé."
echo "Résultats enregistrés dans results/compare_lock_tas.csv"
