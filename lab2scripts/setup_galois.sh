#!/usr/bin/env bash
# Сборка Galois: только graph-convert и betweenness centrality.
# Нужно: git, cmake>=3.13, g++ (C++17), boost, llvm (dev), fmt, libnuma, zstd.
#   CachyOS/Arch: sudo pacman -S --needed base-devel git cmake boost llvm fmt numactl zstd
#   Ubuntu:       sudo apt install git cmake g++ libboost-all-dev llvm-dev libfmt-dev libnuma-dev libzstd-dev
#   Кластер:      module avail  ->  module load gcc cmake boost llvm (названия зависят от кластера)
set -euo pipefail
cd "$(dirname "$0")"
source ./config.sh

[ -d "$GALOIS_DIR" ] || git clone --depth 1 https://github.com/IntelligentSoftwareSystems/Galois "$GALOIS_DIR"
#-DCMAKE_CXX_FLAGS="-include cstdint" если новый gcc жалуется на отсутствие cstdint
cmake -S "$GALOIS_DIR" -B "$BUILD_DIR" -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS="-include cstdint"
cmake --build "$BUILD_DIR" --target graph-convert betweennesscentrality-cpu -j "${JOBS:-$(nproc)}"
ls -l "$BC_BIN" "$GRAPH_CONVERT"
