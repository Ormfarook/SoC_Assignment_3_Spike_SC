import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

# usage: python3 plot_final.py miss_log.txt "ratio 50, pause 0" out_prefix
log, label, prefix = sys.argv[1], sys.argv[2], sys.argv[3]

t = np.loadtxt(log, usecols=0)
gaps = np.diff(t)

small = gaps[gaps <= 1]
large = gaps[gaps > 1]

def draw(data, title, out):
    plt.figure(figsize=(7, 4))
    if len(data) > 0:
        lo, hi = int(data.min()), int(data.max())
        bins = np.arange(lo, hi + 2) - 0.5 if hi - lo < 200 else 100
        plt.hist(data, bins=bins, color="steelblue")
    plt.yscale("log")
    plt.title(title)
    plt.xlabel("Time between misses (ns)")
    plt.ylabel("Number of misses")
    plt.tight_layout()
    plt.savefig(out, dpi=150)
    plt.close()

draw(small, "Back-to-back misses (" + label + ")", prefix + "_small.png")
draw(large, "Larger gaps between misses (" + label + ")", prefix + "_large.png")
print(len(gaps), "gaps,", len(small), "small,", len(large), "large")
