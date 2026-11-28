"""Exam version of the Sr source drawing: only the parts Problem 14 uses, labelled by name.

Reuses the device geometry of ~/agentic/motcap-rs/research/scripts (device.py, devplot.py).
  python3 exams/fig/make_setup_figure.py   ->  exams/fig/setup_side_view.svg
"""
import pathlib
import sys

SCRIPTS = pathlib.Path.home() / "agentic/motcap-rs/research/scripts"
sys.path.insert(0, str(SCRIPTS))

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

from device import APP, BEAMS, INK, STYLE, WARP
from devplot import Scene

# (label, 3D point in m, label offset in plot mm)
LABELS = [
    ("oven", (0.990, 0.6, 0.205), (-34, -6)),
    ("slower beam", (0.980, 0.6, 0.380), (-30, 12)),
    ("2D MOT", (0.983, 0.6, 0.322), (-40, 20)),
    ("2 mm tube", (1.012, 0.6, 0.309), (28, -42)),
    ("push beam", (1.100, 0.6, 0.310), (0, 30)),
    ("3D MOT", (1.411, 0.6, 0.340), (10, 40)),
]


def main():
    plt.rcParams.update({"svg.fonttype": "path", "font.family": "serif", "mathtext.fontset": "cm"})
    fig, ax = plt.subplots(figsize=(6.4, 2.7))
    sc = Scene(ax, APP, view="xz", lim_mm=(900, 1500, 160, 450), style=STYLE, warp=WARP)
    sc.draw(colours=BEAMS, beam_half_len_m={"blue-push": (-0.06, 0.50)}, coil=True, oven=True)
    sc.break_marks(310, "43 cm flight (shortened)")
    for side in ("top", "right", "left", "bottom"):
        ax.spines[side].set_visible(False)
    ax.set_xticks([]); ax.set_yticks([]); ax.set_xlabel(""); ax.set_ylabel("")
    ax.set_ylim(170, 430)
    for text, at, (dx, dy) in LABELS:
        x, y = sc.p(at)
        ax.annotate(text, (x, y), (x + dx, y + dy), fontsize=8, color=INK, ha="center", va="center",
                    arrowprops=dict(arrowstyle="-", color=INK, lw=0.5, shrinkA=2, shrinkB=1), zorder=10)
    ax.annotate("", (sc.X(1180), 252), (sc.X(1180), 272), arrowprops=dict(arrowstyle="->", color=INK, lw=0.7))
    ax.text(sc.X(1180) + 3, 260, r"$g$", fontsize=9, color=INK)
    x0, y0 = sc.X(1462), 196
    ax.plot([x0, x0 + 20], [y0, y0], color=INK, lw=1.2)
    ax.text(x0 + 10, y0 + 3, "20 mm", fontsize=7, color=INK, ha="center", va="bottom")
    fig.subplots_adjust(left=0.01, right=0.99, top=0.99, bottom=0.01)
    fig.savefig(pathlib.Path(__file__).parent / "setup_side_view.svg")


if __name__ == "__main__":
    main()
