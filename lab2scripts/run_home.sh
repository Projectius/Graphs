#!/usr/bin/env bash
# Полный сценарий дома: сборка -> проверка -> графы -> эксперименты -> графики.
# Синтетические .mtx из ноутбука положите в graphs/mtx/synthetic/
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

[ -x "$BC_BIN" ] || ./setup_galois.sh
#python check_bc.py "$BC_BIN" "$GRAPH_CONVERT"
./download_suitesparse.sh
python prepare_graphs.py "$GRAPH_CONVERT" graphs/mtx graphs/gr
#./run_bc.sh
#python plot_results.py
