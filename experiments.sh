#!/bin/bash

set -e

echo "=== Partie 1 : Benchmarks ==="

bash src/part1/benchmark_part1.sh

echo ""
echo "=== Partie 2 : Benchmark TAS ==="

bash src/part2/benchmark_compare_lock.sh

echo ""
echo "=== Partie 2.3 : Benchmark TATAS ==="
bash src/part2/tatas/benchmark_tatas.sh

echo ""
echo "======================================"
echo "       RESULTATS DES BENCHMARKS"
echo "======================================"

for file in results/*.csv; do
    echo ""
    echo "=== $file ==="
    cat "$file"
done

echo ""
echo "=== Expériences terminées ==="
