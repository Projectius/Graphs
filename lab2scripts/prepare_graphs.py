#!/usr/bin/env python3
"""Конвертация .mtx (любой: pattern/real, symmetric/general) в формат Galois .gr.

Использование: python prepare_graphs.py <graph-convert> <папка_с_mtx> <папка_для_gr>
"""
import subprocess
import warnings
import sys
from pathlib import Path

import numpy as np
import pandas as pd
import scipy.sparse as sp
from scipy.io import mmread
from scipy.sparse.csgraph import connected_components

warnings.filterwarnings("ignore")
graph_convert, mtx_dir, gr_dir = sys.argv[1], Path(sys.argv[2]), Path(sys.argv[3])
gr_dir.mkdir(parents=True, exist_ok=True)

rows = []
for mtx in sorted(mtx_dir.rglob("*.mtx")):
    name = mtx.stem
    A = sp.csr_matrix(mmread(mtx))
    if A.shape[0] != A.shape[1]:
        print(f"пропуск {name}: не квадратная матрица (не граф)")
        continue
    A.data[:] = 1
    A = A.maximum(A.T)                       # неориентированный граф: рёбра в обе стороны
    U = sp.triu(A, k=1).tocoo()              # без петель и дублей, каждое ребро один раз
    edges = np.column_stack([np.r_[U.row, U.col], np.r_[U.col, U.row]])

    el, gr = gr_dir / f"{name}.el", gr_dir / f"{name}.gr"
    np.savetxt(el, edges, fmt="%d")          # нумерация с 0, без заголовка
    subprocess.run([graph_convert, "--edgelist2gr", "--edgeType=void", str(el), str(gr)],
                   check=True, stdout=subprocess.DEVNULL)
    el.unlink()

    ncomp, labels = connected_components(A, directed=False)
    rows.append(dict(graph=name, n=A.shape[0], edges=len(U.row), arcs=len(edges),
                     components=ncomp, lcc_frac=np.bincount(labels).max() / A.shape[0]))
    print(rows[-1])

pd.DataFrame(rows).to_csv(gr_dir / "graphs_info.csv", index=False)
