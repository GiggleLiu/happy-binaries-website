"""Figures for the scientific-computing engineering exam.
  python3 exams/fig/make_eng_figures.py
"""
import pathlib
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

OUT = pathlib.Path(__file__).parent
plt.rcParams.update({"font.family": "serif", "mathtext.fontset": "cm", "font.size": 9,
                     "axes.linewidth": 0.7, "xtick.direction": "in", "ytick.direction": "in",
                     "xtick.top": True, "ytick.right": True, "legend.frameon": False,
                     "svg.fonttype": "path"})
INK, MARK, BLUE = "#1d2433", "#b4432f", "#1f5c8b"


def save(fig, name):
    fig.tight_layout(pad=0.3)
    fig.savefig(OUT / (name + ".svg"), bbox_inches="tight")
    plt.close(fig)


def roofline():
    """GPU with P = 10 TFLOP/s (FP64) and B = 2 TB/s; three measured kernels."""
    P, B = 10.0, 2.0
    I = np.logspace(-2, 3, 400)
    fig, ax = plt.subplots(figsize=(2.9, 2.3))
    ax.loglog(I, np.minimum(P, B * I), color=INK, lw=1.2)
    ax.set_xlim(0.01, 1000); ax.set_ylim(0.01, 30)
    fig.tight_layout(pad=0.3)
    (x0, y0), (x1, y1) = ax.transData.transform([(0.05, B * 0.05), (1.0, B * 1.0)])
    angle = np.degrees(np.arctan2(y1 - y0, x1 - x0))
    ax.text(0.3, B * 0.3 * 2.0, "memory roof", rotation=angle, rotation_mode="anchor",
            fontsize=8, color=INK, ha="center", va="bottom")
    ax.text(60, P * 1.25, "compute roof", fontsize=8, color=INK, ha="center")
    pts = {"A": (2 / 24, 0.15), "B": (341, 8.5), "C": (4 / 16, 0.19)}
    for k, (x, y) in pts.items():
        ax.plot(x, y, "o", color=MARK, ms=4)
        ax.text(x * 1.25, y * 0.62, k, fontsize=9, color=MARK)
    ax.set_xlim(0.01, 1000); ax.set_ylim(0.01, 30)
    ax.set_xlabel("intensity $I$ (FLOP/byte)"); ax.grid(True, which="major", lw=0.3, color="#cccccc")
    ax.set_ylabel("performance (TFLOP/s)")
    save(fig, "eng_roofline")


def flame():
    """Sampling profile of a Metropolis Ising code (percent of samples)."""
    frames = [  # (level, start, width, name)
        (0, 0, 100, "main"),
        (1, 0, 92, "sweep!"), (1, 92, 6, "measure"), (1, 98, 2, ""),
        (2, 0, 40, "rand"), (2, 40, 28, "exp"), (2, 68, 16, "local_field"),
        (2, 92, 5, "magnetization"),
    ]
    fig, ax = plt.subplots(figsize=(5.6, 1.45))
    shades = ["#e9e3d8", "#f1d3c9", "#e6b7a8"]
    for lev, x0, w, name in frames:
        ax.add_patch(plt.Rectangle((x0, lev), w, 0.92, fc=shades[lev], ec=INK, lw=0.6))
        if 10 <= w < 20:
            ax.text(x0 + w / 2, lev + 0.46, f"{name}\n{w}%", ha="center", va="center", fontsize=6.5, family="monospace", linespacing=1.2)
        elif w >= 20:
            ax.text(x0 + w / 2, lev + 0.46, f"{name}  {w}%", ha="center", va="center", fontsize=7, family="monospace")
        elif w >= 5:
            ax.text(x0 + w / 2, lev + 0.46, f"{w}%", ha="center", va="center", fontsize=6.5, family="monospace")
    ax.annotate("magnetization", (94.5, 2.95), (94.5, 3.5), fontsize=7, family="monospace", ha="center",
                va="bottom", arrowprops=dict(arrowstyle="-", lw=0.5, color=INK))
    ax.annotate("measure", (97.4, 1.92), (102, 2.8), fontsize=7, family="monospace", ha="left", va="center",
                arrowprops=dict(arrowstyle="-", lw=0.5, color=INK), annotation_clip=False)
    ax.annotate("io 2%", (99, 1.5), (102, 1.3), fontsize=7, family="monospace", ha="left", va="center",
                arrowprops=dict(arrowstyle="-", lw=0.5, color=INK), annotation_clip=False)
    ax.set_xlim(0, 100); ax.set_ylim(0, 3.95)
    ax.set_yticks([]); ax.set_xlabel("share of samples (%)")
    for s in ("left", "right", "top"):
        ax.spines[s].set_visible(False)
    ax.tick_params(top=False)
    save(fig, "eng_flame")


if __name__ == "__main__":
    roofline(); flame()
