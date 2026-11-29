# Пути к Galois. При необходимости переопределите: GALOIS_DIR=/путь ./run_bc.sh
GALOIS_DIR=${GALOIS_DIR:-$HOME/Galois}
BUILD_DIR=${BUILD_DIR:-$GALOIS_DIR/build}
BC_BIN=$BUILD_DIR/lonestar/analytics/cpu/betweennesscentrality/betweennesscentrality-cpu
GRAPH_CONVERT=$BUILD_DIR/tools/graph-convert/graph-convert
