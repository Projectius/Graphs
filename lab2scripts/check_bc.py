#!/usr/bin/env python3
"""Проверка корректности: BC из Galois против NetworkX на маленьком графе.

Использование: python check_bc.py <betweennesscentrality-cpu> <graph-convert>
"""
import math
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import networkx as nx
import numpy as np
from scipy.io import mmwrite

bc_bin, convert_bin = sys.argv[1], sys.argv[2]
n = 800
G = nx.random_geometric_graph(n, math.sqrt(3 * math.log(n) / (math.pi * n)), seed=1)
ref = nx.betweenness_centrality(G, normalized=False)
ref = np.array([ref[i] for i in range(n)])

tmp = Path(tempfile.mkdtemp())
(tmp / "mtx").mkdir()
mmwrite(tmp / "mtx" / "small.mtx", nx.to_scipy_sparse_array(G, weight=None), field="pattern", symmetry="general")
subprocess.run([sys.executable, str(Path(__file__).with_name("prepare_graphs.py")),
                convert_bin, str(tmp / "mtx"), str(tmp / "gr")], check=True, stdout=subprocess.DEVNULL)

def run(algo, extra=()):
    return subprocess.run([bc_bin, str(tmp / "gr" / "small.gr"), f"-algo={algo}", "-t=2",
                           "-symmetricGraph", *extra], capture_output=True, text=True).stdout

out = run("Level", ["-output"])
vals = {int(a): float(b) for a, b in re.findall(r"^(\d+) ([\d.eE+-]+)$", out, re.M)}
mine = np.array([vals[i] for i in range(n)]) / 2      # Galois считает пары (s,t) в обе стороны
err = np.max(np.abs(mine - ref) / np.maximum(ref, 1))
print(f"Level vs NetworkX: макс. относительная ошибка = {err:.2e}", "OK" if err < 1e-3 else "ОШИБКА")

sums = {a: float(re.search(r"BC sum is ([\d.eE+-]+)", run(a)).group(1)) for a in ["Level", "Async", "Outer"]}
print("BC sum по алгоритмам:", sums)
print("Level/Async/Outer совпадают:", "OK" if max(sums.values()) / min(sums.values()) < 1 + 1e-4 else "ОШИБКА")
