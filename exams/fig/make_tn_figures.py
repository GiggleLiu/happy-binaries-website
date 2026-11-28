"""Figures for the tensor-network exam.
  python3 exams/fig/make_tn_figures.py
The Schmidt spectra are computed by exact diagonalization of the transverse-field
Ising chain; the other figures are drawn in the diagrammatic language of the field.
"""
import pathlib
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.ticker
import numpy as np
import scipy.sparse as sp
import scipy.sparse.linalg as spla

OUT = pathlib.Path(__file__).parent
plt.rcParams.update({"font.family": "serif", "mathtext.fontset": "cm", "font.size": 9,
                     "axes.linewidth": 0.7, "xtick.direction": "in", "ytick.direction": "in",
                     "xtick.top": True, "ytick.right": True, "legend.frameon": False,
                     "svg.fonttype": "path"})
INK, MARK, BLUE, GREY = "#1d2433", "#b4432f", "#1f5c8b", "#9aa0a8"


def save(fig, name):
    fig.tight_layout(pad=0.3)
    fig.savefig(OUT / (name + ".svg"))
    plt.close(fig)


# ---------------------------------------------------------------- TFIM spectra
def tfim(n, g):
    """H = -sum Z_i Z_{i+1} - g sum X_i, open chain."""
    X = sp.csr_matrix([[0, 1], [1, 0]], dtype=float)
    Z = sp.csr_matrix([[1, 0], [0, -1]], dtype=float)
    I = sp.identity(2, format="csr")

    def op(o, i):
        m = sp.identity(1, format="csr")
        for k in range(n):
            m = sp.kron(m, o if k == i else I, format="csr")
        return m
    H = sp.csr_matrix((2**n, 2**n))
    for i in range(n - 1):
        H -= op(Z, i) @ op(Z, i + 1)
    for i in range(n):
        H -= g * op(X, i)
    w, v = spla.eigsh(H, k=1, which="SA")
    return v[:, 0]


def schmidt(psi, n, cut):
    s = np.linalg.svd(psi.reshape(2**cut, 2**(n - cut)), compute_uv=False)
    return s[s > 1e-16]


def entropy(s):
    p = s**2
    p = p[p > 1e-30]
    return -np.sum(p * np.log(p))


def tfim_spectra():
    n = 16
    fig, axs = plt.subplots(1, 2, figsize=(5.4, 2.0))
    for g, ls, lab in ((1.0, "o-", "A"), (3.0, "s--", "B")):
        psi = tfim(n, g)
        s = schmidt(psi, n, n // 2)
        k = min(len(s), 16)
        axs[0].semilogy(np.arange(1, k + 1), s[:k]**2, ls, color=INK, ms=2.6, lw=0.7, mfc="white", label=lab)
        S = [entropy(schmidt(psi, n, c)) for c in range(1, n)]
        axs[1].plot(range(1, n), S, ls, color=INK, ms=2.6, lw=0.7, mfc="white", label=lab)
        w = s**2
        for chi in range(1, len(w) + 1):
            if w[chi:].sum() < 1e-10:
                break
        print(f"g={g}: S_mid={S[n//2-1]:.4f}  first weights {np.round(w[:6], 8)}  chi(eps<1e-10)={chi}"
              f"  eps(chi=4)={w[4:].sum():.2e}  eps(chi=8)={w[8:].sum():.2e}")
    axs[0].set_xlabel(r"index $\alpha$"); axs[0].set_ylabel(r"$s_\alpha^2$ (middle cut)")
    axs[0].axhline(1e-10, color=GREY, lw=0.6, ls=":", zorder=0)
    axs[0].set_ylim(1e-14, 2); axs[0].set_xlim(0.5, 16.5)
    axs[0].set_xticks(range(2, 17, 2)); axs[0].set_yticks([10.0**e for e in range(-14, 1, 2)])
    axs[0].yaxis.set_minor_locator(matplotlib.ticker.LogLocator(base=10, subs=(1.0,), numticks=20))
    axs[0].yaxis.set_minor_formatter(matplotlib.ticker.NullFormatter())
    axs[1].set_xlabel(r"cut position $\ell$"); axs[1].set_ylabel(r"$S(\ell)$")
    axs[1].set_xlim(0, 16); axs[1].set_ylim(0, None)
    axs[0].legend(loc="upper right", fontsize=8); axs[1].legend(loc="center", fontsize=8)
    save(fig, "tn_tfim_spectra")


# ---------------------------------------------------------------- tensor diagrams
def node(ax, xy, name, r=0.22, fc="white"):
    ax.add_patch(plt.Circle(xy, r, fc=fc, ec=INK, lw=1.0, zorder=3))
    ax.text(*xy, name, ha="center", va="center", zorder=4, fontsize=10)


def leg(ax, a, b, lab, off=(0, 0.12), color=INK):
    ax.plot([a[0], b[0]], [a[1], b[1]], color=color, lw=1.2, zorder=1)
    m = ((a[0] + b[0]) / 2 + off[0], (a[1] + b[1]) / 2 + off[1])
    ax.text(*m, f"${lab}$", ha="center", va="center", fontsize=9, color=BLUE)


def network():
    """ij,jkl,km,lmn->in"""
    fig, ax = plt.subplots(figsize=(3.0, 1.7))  # network
    P = {"A": (0, 0), "B": (1.3, 0), "C": (2.3, 0.75), "D": (2.6, -0.45)}
    leg(ax, (-0.9, 0), P["A"], "i")
    leg(ax, P["A"], P["B"], "j")
    leg(ax, P["B"], P["C"], "k", off=(-0.12, 0.1))
    leg(ax, P["B"], P["D"], "l", off=(0, -0.15))
    leg(ax, P["C"], P["D"], "m", off=(0.15, 0.05))
    leg(ax, P["D"], (3.5, -0.45), "n")
    for k, v in P.items():
        node(ax, v, k)
    ax.set_xlim(-1.0, 3.6); ax.set_ylim(-0.8, 1.1); ax.set_aspect("equal"); ax.axis("off")
    save(fig, "tn_network")


def house():
    fig, ax = plt.subplots(figsize=(1.5, 1.7))
    P = {1: (0, 1), 2: (1, 1), 3: (1, 0), 4: (0, 0), 5: (0.5, 1.75)}
    E = [(1, 2), (2, 3), (3, 4), (4, 1), (1, 5), (2, 5)]
    for a, b in E:
        ax.plot(*zip(P[a], P[b]), color=INK, lw=1.2, zorder=1)
    for k, v in P.items():
        node(ax, v, str(k), r=0.17)
    ax.set_xlim(-0.3, 1.3); ax.set_ylim(-0.3, 2.05); ax.set_aspect("equal"); ax.axis("off")
    save(fig, "tn_house")


def surface_code():
    """Rotated d = 3 surface code. Data qubits (r, c) at x = c, y = -r.
    Z checks: faces (0,1), (1,0); boundaries {(0,0),(1,0)} left, {(1,2),(2,2)} right.
    X checks: faces (0,0), (1,1); boundaries {(0,1),(0,2)} top, {(2,0),(2,1)} bottom.
    The error is X on (0,0) and (1,0)."""
    fig, ax = plt.subplots(figsize=(2.6, 2.6))
    xy = lambda r, c: (c, -r)
    zc, xc = "#c9d9ea", "#f1d3c9"
    def face(r, c, col, lab):
        ax.add_patch(plt.Rectangle((c, -r - 1), 1, 1, fc=col, ec=INK, lw=0.6, zorder=0))
        ax.text(c + 0.5, -r - 0.5, lab, ha="center", va="center", fontsize=8)
    def half(pts, centre, col, lab, lx, ly):
        poly = plt.Polygon([xy(*pts[0]), xy(*pts[1]), centre], fc=col, ec=INK, lw=0.6, zorder=0)
        ax.add_patch(poly)
        ax.text(lx, ly, lab, ha="center", va="center", fontsize=8)
    face(0, 0, xc, r"$X_\mathrm{a}$"); face(1, 1, xc, r"$X_\mathrm{b}$")
    face(0, 1, zc, r"$Z_\mathrm{b}$"); face(1, 0, zc, r"$Z_\mathrm{c}$")
    half([(0, 0), (1, 0)], (-0.6, -0.5), zc, r"$Z_\mathrm{a}$", -0.33, -0.5)
    half([(1, 2), (2, 2)], (2.6, -1.5), zc, r"$Z_\mathrm{d}$", 2.33, -1.5)
    half([(0, 1), (0, 2)], (1.5, 0.6), xc, r"$X_\mathrm{c}$", 1.5, 0.3)
    half([(2, 0), (2, 1)], (0.5, -2.6), xc, r"$X_\mathrm{d}$", 0.5, -2.3)
    err = {(0, 0), (1, 0)}
    for r in range(3):
        for c in range(3):
            q = 3 * r + c + 1
            hit = (r, c) in err
            ax.add_patch(plt.Circle(xy(r, c), 0.16, fc=MARK if hit else "white", ec=INK, lw=0.9, zorder=3))
            ax.text(*xy(r, c), str(q), ha="center", va="center", fontsize=7.5, zorder=4,
                    color="white" if hit else INK)
    # flagged check
    ax.add_patch(plt.Circle((0.5, -1.5), 0.3, fc="none", ec=MARK, lw=1.2, ls="--", zorder=2))
    ax.set_xlim(-0.75, 2.75); ax.set_ylim(-2.75, 0.75); ax.set_aspect("equal"); ax.axis("off")
    save(fig, "tn_surface_code")


def fmove():
    """F-move of a fusion tree: ((a b)_e c)_d  ->  sum_f F (a (b c)_f)_d."""
    fig, ax = plt.subplots(figsize=(4.2, 1.6))
    def tree(x0, left):
        top = [(x0 - 1, 1), (x0, 1), (x0 + 1, 1)]
        for (x, y), l in zip(top, "abc"):
            ax.text(x, y + 0.12, f"${l}$", ha="center", va="bottom", fontsize=11)
        v = (x0, -0.35)
        ax.plot([x0, x0], [-0.95, v[1]], color=INK, lw=1.3)
        ax.text(x0 + 0.12, -0.85, "$d$", fontsize=11)
        mid = (x0 - 0.5, 0.33) if left else (x0 + 0.5, 0.33)
        pair = top[:2] if left else top[1:]
        lone = top[2] if left else top[0]
        for p in pair:
            ax.plot([p[0], mid[0]], [p[1], mid[1]], color=INK, lw=1.3)
        ax.plot([mid[0], v[0]], [mid[1], v[1]], color=INK, lw=1.3)
        ax.plot([lone[0], v[0]], [lone[1], v[1]], color=INK, lw=1.3)
        cx, cy = (mid[0] + v[0]) / 2, (mid[1] + v[1]) / 2
        ax.text(cx + (-0.22 if left else 0.22), cy - 0.08, "$e$" if left else "$f$",
                ha="center", fontsize=11, color=BLUE)
    tree(0, True); tree(4.6, False)
    ax.text(2.3, 0.0, r"$=\ \sum_f\,[F^{abc}_d]_{ef}$", ha="center", va="center", fontsize=11)
    ax.set_xlim(-1.4, 6.0); ax.set_ylim(-1.05, 1.45); ax.set_aspect("equal"); ax.axis("off")
    save(fig, "tn_fmove")


if __name__ == "__main__":
    tfim_spectra(); network(); house(); surface_code(); fmove()
