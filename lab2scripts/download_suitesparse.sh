#!/usr/bin/env bash
# Скачивает 5 графов из SuiteSparse в graphs/mtx/suitesparse
cd "$(dirname "$0")"
DEST=graphs/mtx/suitesparse
GRAPHS="SNAP/ca-AstroPh SNAP/ca-CondMat SNAP/email-Enron DIMACS10/delaunay_n15 DIMACS10/luxembourg_osm"
BASES="https://suitesparse-collection-website.herokuapp.com/MM https://sparse.tamu.edu/MM https://www.cise.ufl.edu/research/sparse/MM"
mkdir -p "$DEST"
tmp=$(mktemp)
for g in $GRAPHS; do
  name=${g#*/}
  if [ -n "$(find "$DEST" -name "$name.mtx")" ]; then echo "уже есть: $g"; continue; fi
  ok=0
  for b in $BASES; do
    if curl -fL --retry 2 -o "$tmp" "$b/$g.tar.gz" && tar -xzf "$tmp" -C "$DEST"; then ok=1; echo "скачан: $g"; break; fi
  done
  [ $ok = 1 ] || echo "НЕ СКАЧАЛСЯ: $g. Скачайте вручную (Matrix Market) со страницы https://sparse.tamu.edu/$g и положите .mtx в $DEST"
done
rm -f "$tmp"
