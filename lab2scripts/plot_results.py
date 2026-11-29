#!/usr/bin/env python3
"""Графики времени и ускорения по results/results.csv -> results/*.png"""
import sys
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd

csv = Path(sys.argv[1] if len(sys.argv) > 1 else "results/results.csv")
df = pd.read_csv(csv)
med = df.groupby(["graph", "algo", "threads"], as_index=False)["compute_ms"].median()
med["speedup"] = med.groupby(["graph", "algo"])["compute_ms"].transform(lambda s: s.iloc[0] / s)
med.to_csv(csv.parent / "summary.csv", index=False)

graphs = med["graph"].unique()
fig, axs = plt.subplots(2, len(graphs), figsize=(4 * len(graphs), 7), squeeze=False)
for j, g in enumerate(graphs):
    for algo, d in med[med.graph == g].groupby("algo"):
        axs[0, j].plot(d.threads, d.compute_ms / 1000, "o-", label=algo)
        axs[1, j].plot(d.threads, d.speedup, "o-", label=algo)
    t = sorted(med[med.graph == g].threads.unique())
    axs[1, j].plot(t, [x / t[0] for x in t], "k--", label="идеал")
    axs[0, j].set(title=g, xlabel="потоки", ylabel="время, с", yscale="log")
    axs[1, j].set(xlabel="потоки", ylabel="ускорение")
    for ax in axs[:, j]:
        ax.set_xscale("log", base=2)
        ax.grid(alpha=0.3)
axs[0, 0].legend()
plt.tight_layout()
plt.savefig(csv.parent / "plot_time_speedup.png", dpi=150)
print(med.to_string(index=False))
