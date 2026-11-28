"""Figures for the scientific-computing exam, computed from the course models.
  python3 exam/fig/make_scicomp_figures.py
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
rng = np.random.default_rng(5315)


def save(fig, name, png=False):
    fig.tight_layout(pad=0.3)
    fig.savefig(OUT / (name + (".png" if png else ".svg")), dpi=300 if png else None)
    plt.close(fig)


def lj_force(x):
    d = x[0] - x[1]; r = np.linalg.norm(d)
    f = 24 / r * (2 * r**-12 - r**-6) * d / r
    return np.array([f, -f])


def energy(x, v):
    r = np.linalg.norm(x[0] - x[1])
    return 0.5 * np.sum(v**2) + 4 * (r**-12 - r**-6)


def md_energy():
    """LJ dimer from rest at separation 1.2, dt = 0.01, 500 steps."""
    dt, n = 0.01, 500
    out = {}
    for name in ("euler", "verlet"):
        x = np.array([[0.0, 0.0], [1.2, 0.0]]); v = np.zeros((2, 2))
        e0 = energy(x, v); err = [0.0]; a = lj_force(x)
        for _ in range(n):
            if name == "euler":
                x, v = x + v * dt, v + a * dt
                a = lj_force(x)
            else:
                v = v + 0.5 * dt * a; x = x + dt * v; a = lj_force(x); v = v + 0.5 * dt * a
            err.append((energy(x, v) - e0) / abs(e0))
        out[name] = np.array(err)
    t = np.arange(n + 1) * dt
    print("euler final", out["euler"][-1], "verlet max", np.abs(out["verlet"]).max())
    fig, axs = plt.subplots(1, 2, figsize=(4.8, 1.8))
    axs[0].plot(t, out["euler"], "k-", lw=0.8); axs[0].set_title("A", fontsize=9, loc="left")
    axs[1].plot(t, out["verlet"] * 1e4, "k-", lw=0.8); axs[1].set_title("B", fontsize=9, loc="left")
    axs[0].set_ylabel(r"$(E - E_0)/|E_0|$"); axs[1].set_ylabel(r"$(E - E_0)/|E_0|$ $(\times 10^{-4})$")
    axs[1].set_ylim(-4.2, 2.2); axs[1].set_yticks([-4, -2, 0, 2])
    for ax in axs:
        ax.set_xlabel(r"time $t$"); ax.set_xlim(0, 5)
    save(fig, "md_energy")


def ising_snapshots():
    """Wolff-cluster equilibrium snapshots of the 2D Ising model, L = 96."""
    L = 96
    def wolff(s, T, steps):
        p = 1 - np.exp(-2 / T)
        for _ in range(steps):
            i, j = rng.integers(L, size=2); s0 = s[i, j]
            stack = [(i, j)]; s[i, j] = -s0
            while stack:
                a, b = stack.pop()
                for c, d in (((a + 1) % L, b), ((a - 1) % L, b), (a, (b + 1) % L), (a, (b - 1) % L)):
                    if s[c, d] == s0 and rng.random() < p:
                        s[c, d] = -s0; stack.append((c, d))
        return s
    imgs = {}
    for T, steps in ((1.9, 300), (2.269, 1500), (3.2, 6000)):
        s = np.where(rng.random((L, L)) < 0.5, 1, -1)
        imgs[T] = wolff(s, T, steps)
        print(T, abs(imgs[T].mean()))
    order = [(2.269, "A"), (3.2, "B"), (1.9, "C")]
    fig, axs = plt.subplots(1, 3, figsize=(4.8, 1.75))
    for ax, (T, lab) in zip(axs, order):
        ax.imshow(imgs[T], cmap="gray", interpolation="nearest")
        ax.set_xticks([]); ax.set_yticks([]); ax.text(0.04, 0.96, lab, transform=ax.transAxes, va="top", fontsize=9, color="r" if False else "k", bbox=dict(fc="w", ec="none", pad=1))
    save(fig, "ising_snapshots", png=True)


def flow_trajectories():
    """Exact flow-matching ODE paths, noise (s = 1) to a four-Gaussian mixture (s = 0)."""
    mus = np.array([[3, 0], [-3, 0], [0, 3], [0, -3]], float); s0 = 0.3

    def vel(x, s):
        m = (1 - s) * mus                       # component means of x_s
        var = (1 - s) ** 2 * s0**2 + s**2
        d2 = ((x[:, None, :] - m[None]) ** 2).sum(-1)
        w = np.exp(-(d2 - d2.min(1, keepdims=True)) / (2 * var)); w /= w.sum(1, keepdims=True)
        cond = -mus[None] + (s - (1 - s) * s0**2) / var * (x[:, None, :] - m[None])
        return (w[..., None] * cond).sum(1)

    z = rng.normal(size=(60, 2))
    ss = np.linspace(1, 0, 401); x = z.copy(); path = [x.copy()]
    for k in range(len(ss) - 1):
        x = x - (ss[k] - ss[k + 1]) * vel(x, ss[k]); path.append(x.copy())
    path = np.array(path)
    fig, ax = plt.subplots(figsize=(2.4, 2.4))
    for i in range(path.shape[1]):
        ax.plot(path[:, i, 0], path[:, i, 1], "-", color="0.55", lw=0.5)
    ax.plot(path[0, :, 0], path[0, :, 1], "o", ms=2.2, mfc="w", mec="k", mew=0.5)
    ax.plot(path[-1, :, 0], path[-1, :, 1], "ko", ms=2.2)
    ax.set_aspect("equal"); ax.set_xlim(-4.2, 4.2); ax.set_ylim(-4.2, 4.2)
    ax.set_xticks([-3, 0, 3]); ax.set_yticks([-3, 0, 3])
    save(fig, "flow_paths")


if __name__ == "__main__":
    md_energy(); ising_snapshots(); flow_trajectories(); print("done")
