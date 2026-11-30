#!/usr/bin/env bash
# Запуск betweenness centrality из Galois на всех .gr: алгоритмы x потоки x повторы -> results/results.csv
# Настройки через переменные окружения, например: THREADS="1 2 4" SOURCES=64 ./run_bc.sh
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

GR_DIR=${GR_DIR:-graphs/gr}
ALGOS=${ALGOS:-"Level Async Outer"}
SOURCES=${SOURCES:-256}        # число источников; 0 = все вершины (точный BC, долго)
REPEATS=${REPEATS:-3}
TIMEOUT=${TIMEOUT:-1800}       # секунд на один запуск
OUT=${OUT:-results/cluster_results.csv}

if [ -z "${THREADS:-}" ]; then  # по умолчанию 1, 2, 4, ... до числа ядер
  THREADS=""; t=1; max=$(nproc)
  while [ "$t" -lt "$max" ]; do THREADS="$THREADS $t"; t=$((t * 2)); done
  THREADS="$THREADS $max"
fi

run() {  # run <потоки> <команда...>
  if [ "${USE_SRUN:-0}" = 1 ]; then srun -n 1 -c "$1" "${@:2}"; else "${@:2}"; fi
}

mkdir -p "$(dirname "$OUT")"
{ date; uname -a; lscpu | grep -E 'Model name|^CPU\(s\)|Thread|Core|Socket|NUMA node\(s\)'; free -h | head -2; } \
  > "$(dirname "$OUT")/system_info.txt"
echo "graph,algo,threads,sources,rep,compute_ms,total_ms" > "$OUT"

for gr in "$GR_DIR"/*.gr; do
  g=$(basename "$gr" .gr)
  n=$(awk -F, -v g="$g" '$1==g {print $2}' "$GR_DIR/graphs_info.csv")
  src=$SOURCES; if [ "$SOURCES" -gt 0 ] && [ "$SOURCES" -gt "$n" ]; then src=$n; fi
  for algo in $ALGOS; do
    for t in $THREADS; do
      for rep in $(seq 1 "$REPEATS"); do
        if out=$(timeout "$TIMEOUT" bash -c "$(declare -f run); run $t \"$BC_BIN\" \"$gr\" -algo=$algo -t=$t -numOfSources=$src -symmetricGraph -noverify" 2>&1); then
          compute=$(echo "$out" | awk -F', ' '$3=="Timer_0" {print $5}')
          total=$(echo "$out" | awk -F', ' '$3=="TimerTotal" {print $5}')
          echo "$g,$algo,$t,$src,$rep,$compute,$total" | tee -a "$OUT"
        else
          echo "ОШИБКА/таймаут: $g $algo t=$t" >&2
        fi
      done
    done
  done
done
