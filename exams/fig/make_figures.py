"""Physical figures for the three exams.

Every figure is computed from the physics it shows (no hand-drawn curves):
  python3 exam/fig/make_figures.py
writes SVG (line plots) and PNG (images) next to this file.
"""
import pathlib

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

OUT = pathlib.Path(__file__).parent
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
rng = np.random.default_rng(2026)


def save(fig, name, png=False):
    fig.tight_layout(pad=0.3)
    fig.savefig(OUT / (name + (".png" if png else ".svg")), dpi=300 if png else None)
    plt.close(fig)


# ── AMO lab ───────────────────────────────────────────────────────────────
def tweezer_image():
    """Single-shot fluorescence image of a 10x10 tweezer array after loading."""
    n, pitch, sigma = 10, 12, 1.7
    size = n * pitch
    yy, xx = np.mgrid[0:size, 0:size]
    occ = rng.random((n, n)) < 0.5
    img = np.full((size, size), 3.0)
    for i in range(n):
        for j in range(n):
            if occ[i, j]:
                cx, cy = pitch * (j + 0.5), pitch * (i + 0.5)
                img += 60 * np.exp(-((xx - cx) ** 2 + (yy - cy) ** 2) / (2 * sigma**2))
    img = rng.poisson(img) + rng.normal(0, 2, img.shape)
    fig, ax = plt.subplots(figsize=(2.3, 2.3))
    ax.imshow(img, cmap="gray", vmin=0, vmax=np.percentile(img, 99.7))
    ax.set_xticks([]); ax.set_yticks([])
    save(fig, "tweezer_array", png=True)


def blockade_rabi():
    """Rydberg excitation of one atom vs a blockaded pair, Omega/2pi = 1 MHz."""
    om = 2 * np.pi * 1.0  # rad/us
    t = np.linspace(0, 2.0, 400)
    td = np.linspace(0, 2.0, 41)
    damp = lambda x: np.exp(-x / 2.5)
    p1 = lambda x: 0.5 - 0.5 * damp(x) * np.cos(om * x)
    p2 = lambda x: 0.5 - 0.5 * damp(x) * np.cos(np.sqrt(2) * om * x)
    fig, ax = plt.subplots(figsize=(3.2, 2.0))
    ax.plot(t, p1(t), "k-", lw=0.8)
    ax.plot(t, p2(t), "k--", lw=0.8)
    ax.plot(td, np.clip(p1(td) + rng.normal(0, 0.03, td.size), 0, 1), "ko", ms=3, mfc="w", label="one atom")
    ax.plot(td, np.clip(p2(td) + rng.normal(0, 0.03, td.size), 0, 1), "ks", ms=3, label=r"two atoms, $R < R_b$")
    ax.set_xlabel(r"pulse duration $t$ ($\mu$s)")
    ax.set_ylabel(r"Rydberg atoms $\langle n_r \rangle$")
    ax.set_ylim(-0.05, 1.12); ax.set_xlim(0, 2)
    ax.legend(loc="lower center", bbox_to_anchor=(0.5, 1.0), ncol=2, fontsize=7.5, handletextpad=0.3, columnspacing=1.0)
    save(fig, "blockade_rabi")


def ramsey():
    """Ramsey signal with Gaussian dephasing at 40 uK (T2* = 2.25 ms / 2), delta/2pi = 2 kHz."""
    t2s, f = np.sqrt(2) / (2 * np.pi * 0.2), 2.0  # ms, kHz; sigma/2pi = 200 Hz at 40 uK
    T = np.linspace(0, 3, 600)
    Td = np.linspace(0, 3, 61)
    sig = lambda x: 0.5 * (1 + np.exp(-(x / t2s) ** 2) * np.cos(2 * np.pi * f * x))
    fig, ax = plt.subplots(figsize=(3.2, 1.9))
    ax.plot(T, sig(T), "k-", lw=0.7)
    ax.plot(Td, np.clip(sig(Td) + rng.normal(0, 0.025, Td.size), 0, 1), "ko", ms=2.6, mfc="w")
    ax.set_xlabel(r"free evolution time $T$ (ms)")
    ax.set_ylabel(r"$P_1$")
    ax.set_xlim(0, 3); ax.set_ylim(-0.05, 1.05)
    save(fig, "ramsey")


# ── Modern AMO II ─────────────────────────────────────────────────────────
def eit():
    """Probe susceptibility of a Lambda system, control off and on."""
    d = np.linspace(-3, 3, 2000)  # probe detuning / gamma
    def chi(oc, g12=0.002):
        return 1j / (0.5 - 1j * d + (oc**2 / 4) / (g12 - 1j * d))
    fig, axs = plt.subplots(1, 2, figsize=(4.6, 1.8), sharex=True)
    for oc, ls, lab in ((0.0, "--", r"$\Omega_c = 0$"), (0.8, "-", r"$\Omega_c = 0.8\,\gamma$")):
        c = chi(oc)
        axs[0].plot(d, c.imag, "k", ls=ls, lw=0.8, label=lab)
        axs[1].plot(d, c.real, "k", ls=ls, lw=0.8)
    axs[0].set_ylabel(r"Im $\chi$ (arb.)"); axs[1].set_ylabel(r"Re $\chi$ (arb.)")
    for ax in axs:
        ax.set_xlabel(r"probe detuning $\delta/\gamma$")
        ax.set_yticks([])
    axs[0].legend(fontsize=7, loc="upper left")
    save(fig, "eit_spectrum")


def sidebands():
    """Red and blue sideband scans of a thermal ion (nbar = 0.25, eta = 0.1).

    A weak square pulse of length t drives each resonance coherently: for
    phonon number n, P_e = O^2/(O^2+D^2) sin^2(sqrt(O^2+D^2) t/2), with
    O = Omega (carrier), eta sqrt(n) Omega (red), eta sqrt(n+1) Omega (blue).
    The sideband pulse area eta*Omega*t/2 = 0.35 keeps P_e small (weak probe).
    """
    nbar, eta, nu = 0.25, 0.1, 1.0
    t = 100.0 / nu                      # long pulse: Fourier width << nu
    Om = 2 * 0.35 / (eta * t)           # carrier Rabi frequency (<< nu)
    n = np.arange(40)
    pn = nbar**n / (nbar + 1) ** (n + 1)
    def pe(d):
        tot = np.zeros_like(d)
        for x0, O in ((0.0, Om * np.ones_like(n, float)),
                      (-nu, eta * np.sqrt(n) * Om), (nu, eta * np.sqrt(n + 1) * Om)):
            D = d[:, None] - x0
            W2 = O[None, :] ** 2 + D**2 + 1e-300  # red n=0 has O=0
            tot += np.sum(pn * O**2 / W2 * np.sin(np.sqrt(W2) * t / 2) ** 2, axis=1)
        return tot
    fig, axs = plt.subplots(1, 2, figsize=(3.6, 1.8), sharey=True)
    for ax, c in zip(axs, (-1.0, 1.0)):
        d = np.linspace(c - 0.12, c + 0.12, 1500)
        dd = np.linspace(c - 0.12, c + 0.12, 41)
        pd = pe(dd) + rng.normal(0, 0.004, dd.size)
        ax.plot(d, pe(d), "k-", lw=0.7)
        ax.plot(dd, np.clip(pd, 0, 1), "ko", ms=2.2, mfc="w")
        ax.set_xlim(c - 0.12, c + 0.12)
        ax.set_xticks([c - 0.08, c, c + 0.08])
        ax.set_xlabel(r"$\delta/\nu$")
    axs[0].set_ylim(-0.005, 0.17)
    axs[0].set_ylabel(r"$P_e$")
    axs[0].set_title("red sideband", fontsize=8)
    axs[1].set_title("blue sideband", fontsize=8)
    save(fig, "ion_sidebands")


def time_of_flight():
    """Momentum distributions of lattice bosons for two coherence lengths."""
    L = 21
    k = np.linspace(-3 * np.pi, 3 * np.pi, 301)
    KX, KY = np.meshgrid(k, k)
    wannier = np.exp(-(KX**2 + KY**2) / (2 * (4.5) ** 2))

    def nk(xi):
        # Finite chain: sum_{i,j} e^{-|i-j|/xi} e^{ik(i-j)}, i.e. each
        # separation d weighted by its multiplicity L - |d|. The matrix
        # e^{-|i-j|/xi} is positive definite, so n(k) >= 0.
        d = np.arange(-(L - 1), L)
        g = (L - np.abs(d)) * np.exp(-np.abs(d) / xi)
        s = np.array([np.sum(g * np.cos(kk * d)) for kk in k])
        return wannier * np.outer(s, s)

    fig, axs = plt.subplots(1, 2, figsize=(4.0, 2.1))
    for ax, xi, lab in zip(axs, (0.35, 8.0), ("A", "B")):
        img = nk(xi)
        ax.imshow(img / img.max(), cmap="gray", extent=[k[0], k[-1], k[0], k[-1]])
        ax.set_xticks([]); ax.set_yticks([])
        ax.text(0.05, 0.93, lab, color="w", transform=ax.transAxes, fontsize=9, va="top")
    save(fig, "time_of_flight", png=True)


# ── HTS ───────────────────────────────────────────────────────────────────
def phase_diagram():
    """Generic hole-doped cuprate phase diagram."""
    p = np.linspace(0, 0.32, 400)
    tn = 325 * np.clip(1 - (p / 0.025) ** 2, 0, None)
    tc = np.clip(95 * (1 - 82.6 * (p - 0.16) ** 2), 0, None)
    tstar = np.clip(480 * (1 - p / 0.22), 0, None)  # enters the dome on the overdoped side
    fig, ax = plt.subplots(figsize=(3.0, 2.1))
    ax.plot(p[tn > 0], tn[tn > 0], "k-", lw=1.0)
    ax.fill_between(p, 0, tc, color="0.82", lw=0)
    ax.plot(p, tc, "k-", lw=1.0)
    m = (tstar > tc)
    ax.plot(p[m], tstar[m], "k--", lw=0.9)
    ax.text(0.002, 25, "AF", fontsize=7.5)
    ax.text(0.135, 35, "SC", fontsize=8)
    ax.text(0.075, 230, r"$T^*$", fontsize=8)
    ax.text(0.25, 160, "metal", fontsize=8)
    ax.set_xlabel(r"hole doping $p$")
    ax.set_ylabel(r"$T$ (K)")
    ax.set_xlim(0, 0.32); ax.set_ylim(0, 420)
    save(fig, "cuprate_phase_diagram")


def arpes_map():
    """Spectral weight at E_F of a d-wave superconductor (t' = -0.3t, mu = -t gives p = 0.145)."""
    t, tp, mu = 1.0, -0.3, -1.0
    k = np.linspace(-np.pi, np.pi, 501)
    KX, KY = np.meshgrid(k, k)
    xi = -2 * t * (np.cos(KX) + np.cos(KY)) - 4 * tp * np.cos(KX) * np.cos(KY) - mu
    gap = 0.35 * (np.cos(KX) - np.cos(KY)) / 2
    G = 0.03
    A = G / (xi**2 + gap**2 + G**2)
    fig, ax = plt.subplots(figsize=(2.3, 2.3))
    ax.imshow(A, cmap="gray_r", origin="lower", extent=[-1, 1, -1, 1], vmax=0.35 * A.max())
    ax.set_xticks([-1, 0, 1]); ax.set_yticks([-1, 0, 1])
    ax.set_xticklabels([r"$-\pi$", "0", r"$\pi$"]); ax.set_yticklabels([r"$-\pi$", "0", r"$\pi$"])
    ax.set_xlabel(r"$k_x$"); ax.set_ylabel(r"$k_y$")
    save(fig, "arpes_map", png=True)


def dmft_spectra():
    """Local spectral functions of the half-filled Hubbard model at three U (schematic DMFT form)."""
    w = np.linspace(-3, 3, 1200)
    D = 1.0  # half bandwidth

    def semicircle(x, d):
        return np.where(np.abs(x) < d, 2 / (np.pi * d**2) * np.sqrt(np.clip(d**2 - x**2, 0, None)), 0)

    def hubbard(x, U, s):
        g = lambda c: np.exp(-((x - c) ** 2) / (2 * s**2)) / (np.sqrt(2 * np.pi) * s)
        return 0.5 * (g(U / 2) + g(-U / 2))

    kern = np.exp(-(np.linspace(-0.4, 0.4, 161)) ** 2 / (2 * 0.06**2))
    kern /= kern.sum()
    smooth = lambda a: np.convolve(a, kern, mode="same")
    Z = 0.35
    curves = {
        "1": smooth(Z * semicircle(w, Z * D) + (1 - Z) * hubbard(w, 2.4, 0.4)),
        "2": smooth(hubbard(w, 3.6, 0.45)),
        "3": smooth(semicircle(w, D)),
    }
    fig, axs = plt.subplots(3, 1, figsize=(2.8, 3.0), sharex=True)
    for ax, (lab, a) in zip(axs, curves.items()):
        ax.fill_between(w, a, color="0.85", lw=0)
        ax.plot(w, a, "k-", lw=0.8)
        ax.set_yticks([]); ax.set_ylim(0, 0.95)
        ax.text(0.02, 0.8, lab, transform=ax.transAxes, fontsize=9)
    axs[-1].set_xlabel(r"$\omega / D$")
    axs[1].set_ylabel(r"$A(\omega)$")
    save(fig, "dmft_spectra")


if __name__ == "__main__":
    for f in (tweezer_image, blockade_rabi, ramsey, eit, sidebands, time_of_flight,
              phase_diagram, arpes_map, dmft_spectra):
        f()
    print("done")
