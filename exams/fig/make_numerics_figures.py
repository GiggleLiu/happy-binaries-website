"""Figures for the "Numerical Methods behind fugu" exam (fugu-numerical-methods.typ).

convergence and sum_rule plot fugu output (fugu_data/, copied from fugu/paper/data).
Everything else is computed here: a small FE-DVR (same formulas as fugu's Appendix A),
Numerov tests, a two-level coupled-cluster toy model, a sloppy-model Jacobian,
a constructed Froissart doublet, and (for the cheat sheet) a quantum-defect
wavefunction, a two-channel Lu-Fano plot, a matching kink and a CV curve. Nothing is hand-drawn.
  python3 exams/fig/make_numerics_figures.py
"""
import json
import pathlib

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
from numpy.polynomial import legendre as L

OUT = pathlib.Path(__file__).parent
DATA = OUT / "fugu_data"
plt.rcParams.update({
    "font.family": "serif",
    "mathtext.fontset": "cm",
    "font.size": 9,
    "axes.linewidth": 0.7,
    "xtick.direction": "in",
    "ytick.direction": "in",
    "xtick.top": True,
    "ytick.right": True,
    "legend.frameon": False,
    "svg.fonttype": "path",
})
BLUE, VERM, ORANGE, GREEN, PURPLE, GREY = "#0072B2", "#D55E00", "#E69F00", "#009E73", "#CC79A7", "#777777"


def load(name):
    return json.loads((DATA / f"{name}.json").read_text())


def save(fig, name):
    fig.tight_layout(pad=0.3)
    fig.savefig(OUT / f"{name}.svg")
    plt.close(fig)


# ── FE-DVR (Appendix A of the fugu paper) ──────────────────────────────────
def gll(p):
    """Legendre-Gauss-Lobatto nodes, weights and derivative matrix on [-1, 1]."""
    Pp = L.Legendre.basis(p)
    xi = np.concatenate(([-1.0], np.sort(Pp.deriv().roots().real), [1.0]))
    Pv = Pp(xi)
    w = 2 / (p * (p + 1) * Pv**2)
    D = np.zeros((p + 1, p + 1))
    for j in range(p + 1):
        for k in range(p + 1):
            if j != k:
                D[j, k] = Pv[j] / (Pv[k] * (xi[j] - xi[k]))
    D[0, 0], D[p, p] = -p * (p + 1) / 4, p * (p + 1) / 4
    return xi, w, D


def fedvr(edges, p):
    """Interior nodes, weights and kinetic matrix T = 1/2 int phi_i' phi_j' (Dirichlet ends)."""
    xi, wr, D = gll(p)
    ne = len(edges) - 1
    nglob = ne * p + 1
    r = np.zeros(nglob)
    w = np.zeros(nglob)
    K = np.zeros((nglob, nglob))  # int chi_i' chi_j' (unnormalized)
    for e in range(ne):
        h = edges[e + 1] - edges[e]
        idx = np.arange(e * p, e * p + p + 1)
        r[idx] = 0.5 * (h * xi + edges[e] + edges[e + 1])
        w[idx] += 0.5 * h * wr
        Ke = (2 / h) * (D.T * wr) @ D
        K[np.ix_(idx, idx)] += Ke
    keep = slice(1, nglob - 1)
    r, w, K = r[keep], w[keep], K[keep, keep]
    T = 0.5 * K / np.sqrt(np.outer(w, w))
    return r, w, T


def fedvr_basis():
    p, edges = 4, np.array([0.0, 1.0, 2.2, 3.0])
    xi, _, _ = gll(p)
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(6.4, 2.4), gridspec_kw={"width_ratios": [1.6, 1]})
    x = np.linspace(-1, 1, 400)

    def lag(k):
        others = np.delete(xi, k)
        return np.prod([(x - o) / (xi[k] - o) for o in others], axis=0)

    cols = [BLUE, GREEN, ORANGE]
    for e in range(3):
        a, b = edges[e], edges[e + 1]
        rr = 0.5 * ((b - a) * x + a + b)
        nodes = 0.5 * ((b - a) * xi + a + b)
        for k in range(1, p):
            a1.plot(rr, lag(k), color=cols[e], lw=0.9)
        a1.plot(nodes, np.zeros_like(nodes), "o", color="k", ms=2.5)
    # bridge functions across b1 and b2
    for e in (0, 1):
        a, b, c = edges[e], edges[e + 1], edges[e + 2]
        r1 = 0.5 * ((b - a) * x + a + b)
        r2 = 0.5 * ((c - b) * x + b + c)
        a1.plot(np.concatenate([r1, r2]), np.concatenate([lag(p), lag(0)]), color=VERM, lw=1.6)
    for b in edges:
        a1.axvline(b, color=GREY, ls=":", lw=0.7)
    a1.text(1.0, 1.12, "$b_1$", ha="center", fontsize=8, color=GREY)
    a1.text(2.2, 1.12, "$b_2$", ha="center", fontsize=8, color=GREY)
    a1.set_ylim(-0.35, 1.25)
    a1.set_xlabel("$r$")
    a1.set_ylabel(r"$\chi_i(r)$")
    a1.set_title(r"(a) cardinal functions, $p = 4$; bridges in red", fontsize=9)

    edges6 = np.linspace(0, 6, 7)
    _, _, T = fedvr(edges6, 4)
    a2.spy(np.abs(T) > 1e-12, markersize=2.2, color=BLUE)
    a2.set_title(r"(b) nonzeros of $T$, 6 elements", fontsize=9)
    a2.set_xticks([]); a2.set_yticks([])
    save(fig, "fedvr_basis")


def hydrogen_check():
    """Sanity check of the FE-DVR: hydrogen 1s on a graded grid."""
    for p in (4, 6, 8):
        core = 0.003 * (6.0 / 0.003) ** (np.arange(1, 13) / 12)
        outer = 6.0 + (55 - 6.0) * (np.arange(1, 11) / 10) ** 1.35
        edges = np.concatenate(([0.0], core, outer))
        r, w, T = fedvr(edges, p)
        E = np.linalg.eigvalsh(T + np.diag(-1 / r))[0]
        print(f"  FE-DVR hydrogen p={p}: N={len(r)}, |E+0.5| = {abs(E + 0.5):.2e}")


# ── fugu convergence data ─────────────────────────────────────────────────
def convergence():
    rows = load("fig2_spectral_conv")
    p = [r["order_p"] for r in rows]
    fig, ax = plt.subplots(figsize=(3.1, 2.4))
    ax.semilogy(p, [r["h1_e1s_rel_err"] for r in rows], "o-", color=BLUE, ms=4, lw=1, label="A")
    ax.semilogy(p, [r["h1_alpha0_rel_err"] for r in rows], "s--", color=GREEN, ms=3.5, lw=1, label="B")
    ax.semilogy(p, [r["rb_e1s_rel_err"] for r in rows], "^-", color=VERM, ms=4, lw=1, label="C")
    ax.set_xlabel("polynomial order $p$ per element")
    ax.set_ylabel("relative error")
    ax.set_ylim(1e-14, 1e-3)
    ax.legend(loc="lower left", fontsize=8)
    save(fig, "convergence")


# ── Numerov: order and stability ──────────────────────────────────────────
def numerov(g, y0, y1, h):
    n = len(g)
    y = np.zeros(n)
    y[0], y[1] = y0, y1
    f = 1 - h * h * g / 12
    for i in range(1, n - 1):
        y[i + 1] = ((2 + 5 * h * h * g[i] / 6) * y[i] - f[i - 1] * y[i - 1]) / f[i + 1]
    return y


def numerov_figure():
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(6.4, 2.4))
    # (a) order: y'' = -y on [0, 10], exact sin x
    hs = np.logspace(-2.3, -0.5, 9)
    en, ec = [], []
    for h in hs:
        x = np.arange(0, 10 + h / 2, h)
        g = -np.ones_like(x)
        yn = numerov(g, 0.0, np.sin(h), h)
        yc = np.zeros_like(x); yc[1] = np.sin(h)
        for i in range(1, len(x) - 1):
            yc[i + 1] = 2 * yc[i] - yc[i - 1] - h * h * yc[i]
        en.append(np.max(np.abs(yn - np.sin(x))))
        ec.append(np.max(np.abs(yc - np.sin(x))))
    a1.loglog(hs, en, "o-", color=BLUE, ms=3.5, lw=1, label="Numerov")
    a1.loglog(hs, ec, "s--", color=VERM, ms=3.2, lw=1, label="central difference")
    a1.set_xlabel("step $h$")
    a1.set_ylabel(r"max error on $[0, 10]$")
    a1.set_title(r"(a) $y'' = -y$", fontsize=9)
    a1.legend(loc="lower right", fontsize=7.5)
    # (b) stability: y'' = y, wanted solution e^{-x}
    h = 0.05
    x = np.arange(0, 20 + h / 2, h)
    g = np.ones_like(x)
    out = numerov(g, 1.0, np.exp(-h) * (1 + 1e-12), h)
    inn = numerov(g[::-1], np.exp(-x[-1]), np.exp(-x[-2]) * (1 + 1e-12), h)[::-1]
    a2.semilogy(x, np.exp(-x), color="k", lw=2.4, alpha=0.25, label=r"exact $e^{-x}$")
    a2.semilogy(x, np.abs(out), color=VERM, lw=1.1, label="A")
    a2.semilogy(x, np.abs(inn), color=BLUE, lw=1.1, ls="--", label="B")
    a2.set_ylim(1e-10, 1e2)
    a2.set_xlabel("$x$")
    a2.set_ylabel("$|y(x)|$")
    a2.set_title(r"(b) $y'' = y$, two integration directions", fontsize=9)
    a2.legend(loc="lower left", fontsize=7.5)
    save(fig, "numerov")
    slope = np.polyfit(np.log(hs[:5]), np.log(en[:5]), 1)[0]
    print(f"  Numerov global order ~ {slope:.2f}")


# ── fugu sum-rule subtraction data ────────────────────────────────────────
def sum_rule():
    d = load("fig3_traps")["patenotte_sweep"]
    dn = [r["dn"] for r in d]
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(6.4, 2.3))
    a1.axhline(-536.2, color=GREY, ls=":", lw=0.9)
    a1.plot(dn, [r["naive_scalar_au"] for r in d], "s-", color=VERM, ms=3.5, lw=1, label="truncated sum")
    a1.plot(dn, [r["patenotte_scalar_au"] for r in d], "o-", color=BLUE, ms=3.5, lw=1, label="sum-rule subtracted")
    a1.set_xlabel(r"window $\pm\Delta n$")
    a1.set_ylabel(r"$\alpha_0$ ($a_0^3$)")
    a1.set_title(r"(a) scalar, Rb $70S$ at 1064 nm", fontsize=9)
    a1.legend(loc="lower right", fontsize=7.5)
    a2.semilogy(dn, [abs(r["naive_vector_au"]) for r in d], "s-", color=VERM, ms=3.5, lw=1)
    a2.semilogy(dn, [abs(r["patenotte_vector_au"]) for r in d], "o-", color=BLUE, ms=3.5, lw=1)
    a2.set_xlabel(r"window $\pm\Delta n$")
    a2.set_ylabel(r"$|\alpha_v|$ ($a_0^3$)")
    a2.set_title("(b) vector part", fontsize=9)
    save(fig, "sum_rule")


# ── Real vs imaginary frequency ───────────────────────────────────────────
def imag_freq():
    lines = [(12578.95, 4.231), (12816.55, 5.978), (23715.08, 0.325), (23792.59, 0.541)]
    cm = 1 / 219474.63
    wk = np.array([e * cm for e, _ in lines])
    fk = np.array([(2 / 6) * w * d * d for w, (_, d) in zip(wk, lines)])  # alpha = sum fk/(wk^2 - w^2)
    w = np.linspace(0, 0.14, 6001)
    re = 9.1 + sum(fk[i] / (wk[i] ** 2 - w**2) for i in range(4))
    im = 9.1 + sum(fk[i] / (wk[i] ** 2 + w**2) for i in range(4))
    fig, ax = plt.subplots(figsize=(3.3, 2.4))
    ax.axhline(0, color="k", lw=0.5)
    ax.plot(w, np.where(np.abs(re) < 3000, re, np.nan), color=VERM, lw=1.1, label=r"real axis $\alpha(\omega)$")
    ax.plot(w, im, color=BLUE, lw=1.4, label=r"imaginary axis $\alpha(i\omega)$")
    s = 2.5
    xq, _ = L.leggauss(24)
    wq = s * (1 + xq) / (1 - xq)
    wq = wq[wq < 0.14]
    ax.plot(wq, np.interp(wq, w, im), "|", color="k", ms=6)
    ax.set_xlim(0, 0.14)
    ax.set_ylim(-1500, 1500)
    ax.set_xlabel(r"$\omega$ ($E_h$)")
    ax.set_ylabel(r"$\alpha$ ($a_0^3$)")
    ax.legend(loc="upper right", fontsize=7.5)
    save(fig, "imag_freq")


# ── Size extensivity: CISD vs CC in N non-interacting two-level fragments ──
def size_extensivity():
    D, g = 1.0, 0.3
    N = np.arange(1, 21)
    exact = (D - np.sqrt(D * D + 4 * g * g)) / 2 * np.ones_like(N, dtype=float)
    cisd = (D - np.sqrt(D * D + 4 * N * g * g)) / 2 / N
    mp2 = -g * g / D * np.ones_like(N, dtype=float)
    fig, ax = plt.subplots(figsize=(3.2, 2.4))
    ax.plot(N, exact, "-", color=BLUE, lw=1.4, label="exact = CCD")
    ax.plot(N, mp2, ":", color=GREY, lw=1.2, label="MP2 = linearized CCD")
    ax.plot(N, cisd, "s-", color=VERM, ms=3, lw=1, label="CISD")
    ax.set_xlabel("number of fragments $N$")
    ax.set_ylabel(r"$E_{\rm corr}/N$")
    ax.set_xlim(0.5, 20.5)
    ax.legend(loc="lower right", fontsize=7.5)
    save(fig, "size_extensivity")
    print(f"  toy: exact {exact[0]:.6f}, CISD(N=2)/2 {cisd[1]:.6f}, MP2 {mp2[0]:.3f}")


# ── Sloppy Jacobian ───────────────────────────────────────────────────────
def svd_spectrum():
    t = np.linspace(0, 3, 14)
    a = np.array([1.0, 0.8, 0.6, 0.4])
    k = np.array([0.5, 1.0, 2.0, 4.0])
    J = np.concatenate([np.exp(-np.outer(t, k)), -(t[:, None] * a) * np.exp(-np.outer(t, k))], axis=1)
    s = np.linalg.svd(J, compute_uv=False)
    pr = s**2 / np.sum(s**2)
    reff = np.exp(-np.sum(pr * np.log(pr)))
    fig, ax = plt.subplots(figsize=(3.0, 2.4))
    ax.semilogy(np.arange(1, len(s) + 1), s, "o-", color=BLUE, ms=4, lw=1)
    ax.set_xlabel("index $i$")
    ax.set_ylabel(r"singular value $\sigma_i$")
    ax.set_xticks(range(1, 9))
    save(fig, "svd_spectrum")
    print(f"  sloppy model: sigma = {np.array2string(s, precision=2)}, cond = {s[0]/s[-1]:.1e}, r_eff = {reff:.2f}")


# ── Froissart doublet ─────────────────────────────────────────────────────
def froissart():
    xd = np.linspace(0, 1, 11)
    f = lambda x: 0.30 + 0.08 * x + 0.02 * np.sin(3 * x)
    pole, zero = 0.553, 0.553 + 2e-5
    r = lambda x: f(x) * (x - zero) / (x - pole + 1e-300)
    x = np.linspace(0, 1, 200001)
    fig, ax = plt.subplots(figsize=(3.3, 2.4))
    ax.plot(x, f(x), color=GREY, lw=2.4, alpha=0.4, label="smooth truth")
    ax.plot(x, np.where(np.abs(r(x)) < 2, r(x), np.nan), color=VERM, lw=1.0, label="rational fit")
    ax.plot(xd, f(xd) + 0 * xd, "o", color="k", ms=3.5, label="data")
    ax.set_ylim(0.0, 0.7)
    ax.set_xlabel("energy (scaled)")
    ax.set_ylabel(r"quantum defect $\mu$")
    ax.legend(loc="upper left", fontsize=7.5)
    save(fig, "froissart")
    print(f"  Froissart: max |r - f| at data = {np.max(np.abs(r(xd) - f(xd))):.1e}")


# ── Cheat-sheet extras ────────────────────────────────────────────────────
def matching():
    """Value-only (C0) vs value-and-slope (C1) matching of an inner and an outer wave."""
    x = np.linspace(0, 4 * np.pi, 2000)
    xm = 2.12 * np.pi
    phi0, dd = 0.3, 0.16
    outer = np.sin(x + phi0)
    inner_wrong = np.sin(x + phi0 + np.pi * dd)
    scale = np.sin(xm + phi0) / np.sin(xm + phi0 + np.pi * dd)
    fig, (a1, a2) = plt.subplots(1, 2, figsize=(6.4, 1.9), sharey=True)
    for ax, title in ((a1, r"(a) value only: kink at $r_m$"), (a2, r"(b) value and slope: smooth")):
        ax.axhline(0, color="k", lw=0.4)
        ax.axvline(xm, color=GREY, ls=":", lw=0.8)
        ax.plot(x[x >= xm], outer[x >= xm], color=BLUE, lw=1.4, label="outer (Rydberg)")
        ax.set_title(title, fontsize=9)
        ax.set_xticks([xm]); ax.set_xticklabels(["$r_m$"])
        ax.set_yticks([])
    a1.plot(x[x <= xm], scale * inner_wrong[x <= xm], color=VERM, lw=1.4, label="inner (core box)")
    a1.plot(x[x <= xm], outer[x <= xm], color=BLUE, lw=0.8, ls="--", alpha=0.6)
    a2.plot(x[x <= xm], outer[x <= xm], color=VERM, lw=1.4)
    a1.text(0.3, -1.25, r"amplitude off by $1-\pi\Delta\delta\cot\varphi$", fontsize=7.5, color=VERM)
    a1.set_ylim(-1.5, 1.9)
    a1.legend(loc="upper left", fontsize=7, ncol=2)
    save(fig, "matching")


def cv_curve():
    """Training vs leave-one-out error of polynomial fits of growing degree."""
    rng = np.random.default_rng(7)
    n = 24
    x = np.sort(rng.uniform(-1, 1, n))
    y = np.sin(2.5 * x) + 0.3 * x**2 + rng.normal(0, 0.08, n)
    degs = np.arange(0, 16)
    tr, loo = [], []
    for d in degs:
        V = L.legvander(x, d)
        coef, *_ = np.linalg.lstsq(V, y, rcond=None)
        r = y - V @ coef
        H = V @ np.linalg.pinv(V)
        h = np.clip(np.diag(H), 0, 1 - 1e-12)
        tr.append(np.sqrt(np.mean(r**2)))
        loo.append(np.sqrt(np.mean((r / (1 - h)) ** 2)))
    fig, ax = plt.subplots(figsize=(3.1, 2.2))
    ax.semilogy(degs, tr, "o-", color=BLUE, ms=3, lw=1, label="training error")
    ax.semilogy(degs, loo, "s-", color=VERM, ms=3, lw=1, label="leave-one-out error")
    ax.axhline(0.08, color=GREY, ls=":", lw=0.9)
    ax.text(10.5, 0.088, "noise level", fontsize=7, color=GREY)
    best = int(np.argmin(loo))
    ax.annotate("best model", (degs[best], loo[best]), (degs[best] + 2.5, loo[best] * 4), fontsize=7,
                arrowprops=dict(arrowstyle="->", lw=0.6))
    ax.set_xlabel("number of parameters (degree)")
    ax.set_ylabel("rms error")
    ax.legend(loc="upper center", fontsize=7)
    save(fig, "cv_curve")


# ── Cheat sheet: quantum defect as a phase shift (Numerov, model potential) ─
def numerov_out_model(V, E, r, l=0):
    h = r[1] - r[0]
    k2 = 2 * (E - V) - l * (l + 1) / r**2
    u = np.zeros_like(r)
    u[0], u[1] = r[0] ** (l + 1), r[1] ** (l + 1)
    f = 1 + h * h * k2 / 12
    for i in range(1, len(r) - 1):
        u[i + 1] = ((12 - 10 * f[i]) * u[i] - f[i - 1] * u[i - 1]) / f[i + 1]
    return u


def quantum_defect():
    Z, a = 11.0, 0.35  # sodium-like: core charge screened over ~a0/3
    r = np.linspace(1e-5, 260, 260001)
    Vm = -1 / r - (Z - 1) * np.exp(-r / a) / r
    Vc = -1 / r

    def tail(E):
        return numerov_out_model(Vm, E, r)[-1]

    # bracket the bound state with nu near 8.6 by bisection on the far-end sign
    lo, hi = -1 / (2 * 8.2**2), -1 / (2 * 8.9**2)
    flo = tail(lo)
    for _ in range(80):
        mid = 0.5 * (lo + hi)
        fm = tail(mid)
        if np.sign(fm) == np.sign(flo):
            lo, flo = mid, fm
        else:
            hi = mid
    E = 0.5 * (lo + hi)
    nu = 1 / np.sqrt(-2 * E)
    um = numerov_out_model(Vm, E, r)
    uc = numerov_out_model(Vc, E, r)
    m = (r > 20) & (r < 60)
    um /= np.max(np.abs(um[m]))
    uc /= np.max(np.abs(uc[m]))
    fig, ax = plt.subplots(figsize=(6.2, 2.3))
    ax.axhline(0, color="k", lw=0.5)
    ax.plot(r, uc, color=GREY, lw=1.0, ls="--", label=r"pure Coulomb $-1/r$, same energy")
    ax.plot(r, um, color=BLUE, lw=1.2, label="Coulomb + short-range core")
    ax.axvspan(0, 3, color=ORANGE, alpha=0.25, lw=0)
    ax.text(0.4, -2.6, "core", fontsize=7, color="#9a6a00")
    ax.set_xlim(0, 2 * nu**2 + 25)
    ax.set_ylim(-3, 3)
    ax.set_xlabel(r"$r$ ($a_0$)")
    ax.set_ylabel(r"$u(r)$ (arb.)")
    ax.legend(loc="upper left", fontsize=7.5)
    ax.text(0.98, 0.06, rf"$E=-1/2\nu^2,\ \nu={nu:.3f}$", transform=ax.transAxes, ha="right", fontsize=8)
    save(fig, "quantum_defect")
    return nu


# ── Cheat sheet: Lu-Fano plot of a two-channel MQDT model ───────────────────
def lu_fano():
    mu1, mu2, K12, dI = 0.38, 0.30, 0.45, 0.0020
    K11, K22 = np.tan(np.pi * mu1), np.tan(np.pi * mu2)
    x = np.linspace(0, 1, 4001)[1:-1]  # nu2 mod 1
    t1 = -K11 + K12**2 / (np.tan(np.pi * x) + K22)
    delta = (-np.arctan(t1) / np.pi) % 1  # delta1 = -nu1 mod 1
    # bound levels: scan E below the first threshold
    E = -1 / (2 * np.linspace(14, 60, 400001) ** 2)
    nu1, nu2 = 1 / np.sqrt(-2 * E), 1 / np.sqrt(2 * (dI - E))
    f = (np.sin(np.pi * nu1) + K11 * np.cos(np.pi * nu1)) * (np.sin(np.pi * nu2) + K22 * np.cos(np.pi * nu2)) \
        - K12**2 * np.cos(np.pi * nu1) * np.cos(np.pi * nu2)
    idx = np.where(np.sign(f[1:]) != np.sign(f[:-1]))[0]
    lv1, lv2 = nu1[idx], nu2[idx]
    fig, ax = plt.subplots(figsize=(2.9, 2.75))
    ax.axhline(mu1, color=GREY, ls=":", lw=0.9)
    ax.axvline(1 - mu2, color=GREY, ls=":", lw=0.9)
    jumps = np.where(np.abs(np.diff(delta)) > 0.5)[0]
    seg = np.split(np.arange(len(x)), jumps + 1)
    for s in seg:
        ax.plot(x[s], delta[s], color=BLUE, lw=1.2)
    ax.plot(lv2 % 1, (-lv1) % 1, "o", ms=2.6, color=VERM, mec="none")
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1)
    ax.set_xlabel(r"$\nu_2 \ \mathrm{mod}\ 1$")
    ax.set_ylabel(r"$\delta_1 \ \mathrm{mod}\ 1$")
    ax.set_aspect("equal")
    save(fig, "lu_fano")
    return len(idx)


if __name__ == "__main__":
    fedvr_basis()
    hydrogen_check()
    convergence()
    numerov_figure()
    sum_rule()
    imag_freq()
    size_extensivity()
    svd_spectrum()
    froissart()
    matching()
    cv_curve()
    quantum_defect()
    lu_fano()
