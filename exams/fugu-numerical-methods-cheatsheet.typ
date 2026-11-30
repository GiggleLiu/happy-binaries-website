// Cheat sheet for "Numerical Methods behind fugu" (fugu-numerical-methods.typ).
// One page per exam part: I discretization and linear algebra, II many-body and response,
// III ODEs and scattering, IV fitting and validation.
// Figures: fig/make_numerics_figures.py (+ lu_fano, quantum_defect from fig/make_atomic_figures.py).
// Build: typst compile --root exams exams/fugu-numerical-methods-cheatsheet.typ

#import "@preview/cetz:0.4.2"

#set document(title: "Numerical Methods behind fugu: Cheat Sheet")
#set page(paper: "a4", margin: (x: 1.05cm, top: 0.95cm, bottom: 1.0cm),
  footer: context [#set text(size: 7pt, fill: luma(45%)); Numerical methods behind fugu · cheat sheet #h(1fr) #counter(page).display() / 4])
#set text(font: "New Computer Modern", size: 8.4pt)
#set par(justify: true, leading: 0.48em, spacing: 0.55em)
#set list(spacing: 0.35em, indent: 0pt, body-indent: 4pt)
#set math.mat(delim: "[")

#let C1 = rgb("#0072B2")
#let C2 = rgb("#A8467E")
#let C3 = rgb("#00876C")
#let C4 = rgb("#C25400")

#let header(num, title, sub, col) = block(width: 100%, fill: col, inset: (x: 8pt, y: 5pt), radius: 3pt, below: 6pt)[
  #text(fill: white, size: 13pt, weight: "bold")[Part #num · #title] #h(1fr) #text(fill: white, size: 7.5pt)[#sub]]
#let card(title, col, body) = block(width: 100%, stroke: (left: 2pt + col), fill: col.lighten(93%),
  inset: (left: 6pt, right: 5pt, y: 4pt), radius: (right: 2pt), above: 0pt, below: 5pt, breakable: false)[
  #text(weight: "bold", fill: col.darken(25%))[#title] #h(4pt) #body]
#let why(body) = text(fill: luma(30%))[_Why:_ #body]
#let fig(path, w: 100%) = align(center, image(path, width: w))
#let two(a, b) = grid(columns: (1fr, 1fr), column-gutter: 8pt, a, b)

// ══════════════════════════════════════════════════════════════════════
// PAGE I
#header("I", "Discretization and numerical linear algebra", "Q1–6 · fedvr.rs, dcb/bspline.rs · App. A, H", C1)

#fig("fig/fedvr_basis.svg", w: 92%)
#v(-2pt)

#two(
  [
    #card("Gauss–Lobatto quadrature", C1)[Nodes $xi = plus.minus 1$ and the roots of $P'_p$; weights $w_k = 2 slash [p(p+1) P_p (xi_k)^2]$. Exact for polynomials of degree $<= 2p - 1$ (two fewer than Gauss–Legendre, the price of fixed endpoints). Element map $r = (h xi + b_(e-1) + b_e) slash 2$.
    #why[endpoint nodes give every element boundary a node, which is what lets elements be glued.]]

    #card("The DVR trick", C1)[Cardinal basis $chi_i (r_j) = delta_(i j)$, normalized $phi_i = chi_i slash sqrt(w_i)$. Evaluate every integral with the same rule:
    - overlap $S approx I$ and potential $V_(i j) approx V(r_i) delta_(i j)$ ($chi_i chi_j$ has degree $2p$: *approximate*, "mass lumping");
    - kinetic $T_(i j) = 1/2 integral chi'_i chi'_j slash sqrt(w_i w_j)$: degree $2p - 2$, *exact*.
    #why[no potential integrals and a standard eigenproblem; the lumping error is as small as the quadrature error, so spectral accuracy survives.]]

    #card("Assembly and boundary conditions", C1)[Each element gives a dense $(p+1)^2$ block; blocks overlap only at the shared bridge node (figure b). $C^0$ continuity is enough: the weak form $1/2 integral u'^2$ only needs $u'$ square-integrable, so kinks are allowed (jumps are not). Dirichlet $u(0) = u(r_max) = 0$: drop the endpoint functions, so $N = N_"el" p - 1$ ($22 times 8 - 1 = 175$).]

    #card("Convergence: smooth vs singular", C1)[Analytic solution: error $tilde e^(-c p)$ (spectral), until the round-off floor. Singular solution, e.g. the point-nucleus Dirac $u prop r^gamma$, $gamma = sqrt(1 - (Z alpha)^2)$: only $p^(-s)$ (algebraic). Fixes: geometric grading towards the singularity with growing $p$ (*hp*-FEM, exponential again), or remove the singularity physically (finite nucleus).
    #grid(columns: (1fr, 3.3cm), column-gutter: 4pt, align: horizon,
      [Read the slope: straight on semilog = exponential; straight on log–log = algebraic. Check exact identities (sum rules) separately: they hold at *every* $p$ and catch bugs, not truncation.],
      image("fig/convergence.svg", width: 3.3cm))]
  ],
  [
    #card("Coulomb integrals by solving Poisson", C1)[$y_k slash r = integral r_<^k slash r_>^(k+1) rho thin d r'$ solves $(-d_r^2 + k(k+1) slash r^2) y_k = (2k+1) rho slash r$. Solve with the zero-Dirichlet matrix $A = 2T + "diag"(k(k+1) slash r_i^2)$, then add the homogeneous piece $(r slash r_max)^(k+1) Q_k slash r_max^k$ for the exact multipole tail. Precompute $G^((k)) prop A^(-1)$ once ($O(N^3)$); each Hartree/exchange potential is then a matrix–vector product ($O(N^2)$).
    #why[the kernel is kinked at $r = r'$, so quadrature on it loses spectral accuracy; the boundary-value problem has a smooth source.]]

    #card("Stiffness and eigensolver hygiene", C1)[$lambda_max (T) approx 0.3 p^4 slash h_min^2$: about $5 times 10^7 E_h$ for $h_min = 0.0057$, $p = 9$.
    - backward-stable eigenvalue error $tilde epsilon ||H|| approx 10^(-8) E_h$;
    - eigenvectors $Delta$ apart lose orthogonality by $tilde epsilon ||H|| slash Delta$;
    - repairs: residual and $||V^T V - I||$ checks; shift-invert iteration (rate $|lambda - sigma| slash |lambda' - sigma|$); Gram–Schmidt *twice*; Rayleigh–Ritz inside clusters.
    Rayleigh quotient: eigenvector error $epsilon$ gives eigenvalue error $O(epsilon^2)$.]

    #card("Generalized eigenproblems and kinetic balance", C1)[
    #grid(columns: (1fr, 2.9cm), column-gutter: 5pt, align: horizon,
      [Non-orthogonal B-splines give $H C = S C E$. With $S = L L^T$ (SPD because the splines are independent): $(L^(-1) H L^(-T))(L^T C) = (L^T C) E$. Four-component Dirac: the small component must be $Q approx (1 slash 2c)(d_r + kappa slash r) P$. A basis that cannot represent this gets the kinetic energy wrong, and spurious levels fall into the gap ("variational collapse"). Dual kinetic balance builds the relation into the basis; keep only $E > -c^2$ ("no-pair").],
      cetz.canvas(length: 0.5cm, {
        import cetz.draw: *
        rect((0, 3.2), (4, 5.2), fill: rgb("#d8e8f5"), stroke: none)
        content((2, 4.3), text(size: 6.5pt)[$e^-$ continuum])
        for y in (2.2, 2.65, 2.9, 3.05) { line((0.4, y), (3.6, y), stroke: 0.6pt + C1) }
        content((2, 1.7), text(size: 6pt)[bound states])
        line((0.2, 0.2), (3.8, 0.2), stroke: (paint: rgb("#C25400"), dash: "dashed", thickness: 0.8pt))
        content((2, 0.65), text(size: 6pt, fill: rgb("#C25400"))[spurious level])
        rect((0, -3.6), (4, -1.4), fill: rgb("#f5dccd"), stroke: none)
        content((2, -2.5), text(size: 6.5pt)[$e^+$ continuum])
        content((2, -0.6), text(size: 6pt)[gap $approx 2c^2$])
        line((-0.3, -3.6), (-0.3, 5.2), stroke: 0.5pt, mark: (end: ">"))
        content((-0.3, 5.6), text(size: 6pt)[$E$])
      }))]

    #card("Damped fixed-point (SCF, RPA) iterations", C1)[$x <- (1 - beta) x + beta F(x)$ maps a Jacobian eigenvalue $mu$ to $1 - beta + beta mu$. For real $mu < 1$ it converges iff $0 < beta < 2 slash (1 - mu)$; the best is $beta = 1 slash (1 - mu)$. Screening opposes its cause, so $mu < 0$; strongly polarizable cores have large $|mu|$, so they need damping (fugu: $beta = 0.6$ tolerates $-2.3 < mu < 1$).]
  ],
)

#pagebreak()
// ══════════════════════════════════════════════════════════════════════
#set text(size: 9.3pt)
// PAGE II
#header("II", "Many-body and response theory", "Q7–12 · ci_rpa.rs, divalent.rs, dcb/all_order.rs · App. B, C, E, H", C2)

#align(center, cetz.canvas(length: 0.86cm, {
  import cetz.draw: *
  let box(x, title, sub, cost) = {
    rect((x - 1.25, -0.45), (x + 1.25, 0.55), radius: 0.12, fill: rgb("#f4e3ee"), stroke: 0.6pt + rgb("#A8467E"))
    content((x, 0.22), text(size: 7.6pt, weight: "bold")[#title])
    content((x, -0.15), text(size: 6.3pt)[#sub])
    content((x, -0.78), text(size: 6.3pt, fill: luma(35%))[#cost])
  }
  box(0, "Hartree–Fock", "one determinant", $N^4$)
  box(2.75, "MBPT(2), Σ", "pair excitations", $N^5$)
  box(5.5, "RPA / GW", "bubble chains", [$N^4$–$N^6$])
  box(8.25, "CI", "exact diag., truncated", [exp. (full)])
  box(11.0, "CCSD", [$e^T$ ansatz], $N^6$)
  box(13.75, "(T)", "triples, once", $N^7$)
  for x in (1.25, 4.0, 6.75, 9.5, 12.25) { line((x + 0.02, 0.05), (x + 0.48, 0.05), stroke: 0.7pt, mark: (end: ">")) }
}))
#v(2pt)

#two(
  [
    #card("Second quantization in one box", C2)[$a_p^dagger$ creates an electron in spin-orbital $p$; $\{a_p, a_q^dagger\} = delta_(p q)$. A Slater determinant is a bit string of occupations; the sign of $a_p^dagger$ is $(-1)^("occupied orbitals before " p)$. A two-body $H$ connects determinants that differ in at most two orbitals (Slater–Condon). Full CI has $binom(M, N)$ determinants: $binom(20, 3) = 1140$, $binom(40, 11) approx 2 times 10^9$. A bit-string oracle on tiny systems checks every angular factor and phase of the reduced equations.]

    #card("Response without sums over states (Sternheimer)", C2)[Solve $(H - E_0 minus.plus omega)|psi^(plus.minus)⟩ = -Q z|0⟩$, $Q = 1 - |0⟩⟨0|$. Then $alpha = -⟨z|psi^+⟩ - ⟨z|psi^-⟩ = sum_m 2 Delta_m |z_(m 0)|^2 slash (Delta_m^2 - omega^2)$ over the *whole* basis, discretized continuum included. $Q$ (or a big level shift on occupied states) removes the null space and enforces Pauli. RPA/TDHF: add the induced potential $delta V[delta psi]$ and iterate to self-consistency.
    #why[one linear solve per frequency; ideal when the right-hand side changes self-consistently.]]

    #card("Sum rules and high-frequency asymptotics", C2)[In *any* finite basis: $sum_m (E_m - E_0)|X_(m 0)|^2 = 1/2 ⟨0|[X,[H,X]]|0⟩$. For local $H$ the right side is $1 slash 2$ (Thomas–Reiche–Kuhn, $sum f = 1$); for nonlocal exchange it is not, but the identity still holds, which makes it a bug detector. At high frequency: $Delta slash (Delta^2 - omega^2) = -Delta slash omega^2 + Delta^3 slash [omega^2 (Delta^2 - omega^2)]$, so $alpha -> -1 slash omega^2 + $ a fast remainder. Truncated sums miss part of $sum f$ and converge erratically.
    #fig("fig/sum_rule.svg", w: 100%)]
  ],
  [
    #card("Screening, GW and the imaginary axis", C2)[
    #align(center, cetz.canvas(length: 0.6cm, {
      import cetz.draw: *
      let dash(a, b) = line(a, b, stroke: (dash: "dashed", thickness: 0.8pt))
      line((0, 0), (1, 0), stroke: 2pt + rgb("#A8467E")); content((1.5, 0), $=$)
      dash((2, 0), (3, 0)); content((3.5, 0), $+$)
      dash((4, 0), (4.7, 0)); circle((5.1, 0), radius: 0.4); dash((5.5, 0), (6.2, 0)); content((6.7, 0), $+$)
      dash((7.2, 0), (7.7, 0)); circle((8.05, 0), radius: 0.35); dash((8.4, 0), (8.9, 0)); circle((9.25, 0), radius: 0.35); dash((9.6, 0), (10.1, 0))
      content((10.7, 0), $+ dots$)
      content((0.5, -0.6), text(size: 6.5pt)[$W$]); content((2.5, -0.6), text(size: 6.5pt)[$v$]); content((5.1, -0.75), text(size: 6.5pt)[$Pi$])
    }))
    $W = (1 - v Pi)^(-1) v$: the series converges only if $rho(v Pi) < 1$, but the inverse resums all orders. On the imaginary axis $Pi(i omega) <= 0$ is smooth and pole-free, so $1 - v Pi$ is never singular. Quadrature: $omega = s(1+x) slash (1-x)$ plus Gauss–Legendre (exponential); add residues for poles that cross the contour. *Self-screening*: in a compact shell, rings of order $n >= 3$ include the electron screening itself. fugu weights them by $gamma_0^(n-2)$, $gamma_0 = 1 - 1 slash (2s+1) = 1 slash 2$.
    #grid(columns: (1fr, 4.3cm), column-gutter: 4pt, align: horizon,
      [Quasiparticles: $Sigma(E)$ is energy dependent, so solve $E = epsilon + Sigma(E)$ and renormalize by $Z = (1 - partial Sigma slash partial E)^(-1 slash 2)$. Brueckner orbitals diagonalize $h + Sigma$.],
      image("fig/imag_freq.svg", width: 4.3cm))]

    #card("CI vs coupled cluster: size extensivity", C2)[
    #grid(columns: (1fr, 4.4cm), column-gutter: 4pt, align: horizon,
      [Toy: $N$ independent pairs, each $|0⟩ <-> |D⟩$ with gap $Delta$ and coupling $g$. CISD drops "two pairs excited" (quadruples): $E_"CISD" slash N approx -g slash sqrt(N) -> 0$. CC: $e^T = product_i (1 + t D_i^dagger)$ is exact. Only *linked* diagrams enter the energy.],
      image("fig/size_extensivity.svg", width: 4.4cm))
    Linearized CCSD ("all-order SD") keeps every linear term (ladders and rings to all orders) but drops $T^2$; in the toy it equals MP2 and over-correlates.]

    #card("Triples (T) and convergence engineering", C2)[$V$ is two-body, so triples reach the energy only through $T_2$: fourth order. (T) builds $t_3$ once from the converged $T_2$: cost $o^3 v^4$ (CCSD: $o^2 v^4$ per iteration; full CCSDT: $o^3 v^5$). Doubling $N$: CCSD $times 64$, (T) $times 128$. DIIS: minimize $||sum c_i r_i||$ subject to $sum c_i = 1$, i.e. $mat(B, bold(1); bold(1)^T, 0) mat(c; -lambda) = mat(0; 1)$ with $B_(i j) = r_i dot r_j$. It is an affine extrapolation, GMRES-like for linear problems.]
  ],
)

#pagebreak()
// ══════════════════════════════════════════════════════════════════════
#set text(size: 9.5pt)
// PAGE III
#header("III", "ODEs and scattering", "Q13–14 · numerov.rs, seaton.rs, mqdt_fit.rs · App. D, F", C3)

#fig("fig/numerov.svg", w: 88%)
#v(-2pt)

#two(
  [
    #card("Numerov in three lines", C3)[For $y'' = g y$: $y_(k+1) + y_(k-1) = 2 y_k + h^2 y''_k + (h^4 slash 12) y^((4))_k + O(h^6)$, with $y^((4)) = (g y)''$ replaced by a second difference:
    #text(size: 8.3pt)[$ (1 - h^2 g_(k+1) slash 12) y_(k+1) = (2 + 5 h^2 g_k slash 6) y_k - (1 - h^2 g_(k-1) slash 12) y_(k-1) $]
    Local error $O(h^6)$, global $O(h^4)$ (figure a: slope 4 vs 2). Pair it with Simpson's rule (also 4th order) on the *same* grid for every state: no interpolation, consistent errors.]

    #card("Change of variables (Liouville)", C3)[$r = x^2$, $u = sqrt(x) thin y$ removes the first-derivative term:
    $ y'' = [(4 l(l+1) + 3 slash 4) slash x^2 - 8 Z + 8 x^2 (V - E)] y. $
    A uniform $x$-step gives $Delta r = 2 sqrt(r) thin h$, proportional to the Coulomb wavelength $2 pi sqrt(r slash 2Z)$: constant points per wavelength from the core to $10^5 a_0$.]

    #card("Stability: integrate where the solution grows", C3)[Two independent solutions, dominant and recessive. Errors excite the dominant one. Inward from large $r$ the wanted $e^(-kappa r)$ grows, so it is stable; outward it is swamped like $epsilon e^(2 kappa r)$ (figure b). Near $r = 0$ the roles flip ($r^(l+1)$ vs $r^(-l)$): integrate outward there. Join in the middle (shooting and matching).]

    #card("Quantum defect = phase shift", C3)[Outside a short-range core, $u = f cos pi mu + g sin pi mu$ (regular and irregular Coulomb functions). The solution decays iff $sin pi (nu + mu) = 0$, i.e. $E = -1 slash 2(n - delta)^2$. Use the $sin$ form: $tan pi nu + tan pi mu = 0$ has poles. $delta$ barely depends on $E$, because inside the core the kinetic energy $tilde Z slash r >> |E|$. Below: same energy, with and without a core. The pure-Coulomb solution blows up because $nu$ is not an integer.
    #fig("fig/quantum_defect.svg")]
  ],
  [
    #card("Matching inner and outer solutions (R-matrix)", C3)[
    #fig("fig/matching.svg", w: 100%)
    Continuity of the log-derivative $b = r u' slash u$ at $r_m$ fixes the phase. Value-only matching rescales the inner amplitude by $1 - pi Delta delta cot phi$, a kink that biases every core-overlap integral (it vanishes only at an antinode). To tune a parameter until the slopes agree, bisect on the bounded angle $op("atan2")(u(u'_"in" - u'_"out"), thin u^2 + u'_"in" u'_"out")$, never on $u'/u$, which has poles at the nodes.]

    #card("Continuum states (phase–amplitude)", C3)[Energy-normalized: $u = sqrt(2 slash pi) thin w sin(phi_C + pi delta)$, with Milne amplitude $w'' + k^2 w = w^(-3)$, started from WKB $w_0 = k^(-1 slash 2)$. Smooth $w$ and $phi$ avoid integrating fast oscillations; the threshold check is hydrogen photoionization.]

    #card("MQDT: channels, Schur complement, causality", C3)[
    #grid(columns: (1fr, 4.2cm), column-gutter: 4pt, align: horizon,
      [Bound states: $det[K + tan pi nu] = 0$. Eliminate closed channels: $K_"eff" = K_(o o) - K_(o c)(K_(c c) + tan pi nu_c)^(-1) K_(c o) = K_(o o) - bold(g) bold(g)^T cot pi(nu_c - nu_p)$. Since $d K_"eff" slash d E succ.eq 0$, Hellmann–Feynman gives $d lambda slash d E = bold(v)^T K'_"eff" bold(v) >= 0$, so the eigen-defects $mu = arctan(lambda) slash pi$ rise with $E$ (Wigner causality, Herglotz-type). The number of poles in a window = the integers crossed by $nu_c - nu_p$.],
      image("fig/lu_fano.svg", width: 4.2cm))
    Lu–Fano plot: each perturber adds exactly one level, and $delta$ steps up by 1.]
  ],
)

#pagebreak()
// ══════════════════════════════════════════════════════════════════════
#set text(size: 10pt)
// PAGE IV
#header("IV", "Fitting and validation", "Q15–18 · mqdt_fit.rs, uncertainty.rs · App. F, G", C4)

#grid(columns: (1fr, 1fr, 1fr), column-gutter: 6pt, align: center + horizon,
  image("fig/cv_curve.svg", width: 100%),
  image("fig/froissart.svg", width: 100%),
  image("fig/svd_spectrum.svg", width: 92%),
)
#v(2pt)

#two(
  [
    #card("Least squares and model complexity", C4)[$chi^2 = sum_k ((y_k - f_k) slash u_k)^2$; for an honest model $chi^2_"red" = chi^2 slash (N - P) approx 1$. Hat matrix $H = J (J^T J)^(-1) J^T$, leverage $h_(k k) in [0, 1)$. Leave-one-out residual $r_k slash (1 - h_(k k)) >= |r_k|$: free to compute, never smaller. Training error always falls with more parameters; held-out error has a minimum (left figure). Choose the complexity there, or by blocked cross-validation that keeps whole spectral regions out.]

    #card("Identifiability: read the singular values", C4)[$J = U Sigma V^T$ with weighted $J_(k i) = (partial f_k slash partial theta_i) slash u_k$. The uncertainty along $bold(v)_i$ is $tilde 1 slash sigma_i$, the condition number is $sigma_1 slash sigma_P$, and the effective rank is $r_"eff" = exp(-sum p_i ln p_i)$, $p_i = sigma_i^2 slash sum sigma^2$ (e.g. $(2,1,1,0) -> 2.4$). *Sloppy* models: $sigma$ spread over decades (right figure: 8 parameters, about 2 determined). With $N_"data" < P$ some $sigma = 0$: a null space of perfect refits. Refuse, or add information.]

    #card("Rational fits and Froissart doublets", C4)[$f(E)(E - z) slash (E - p)$ with $|z - p|$ tiny changes the data by $tilde |z - p| slash "dist"$: invisible at the samples, but a fake pole between them (middle figure). Spare parameters plus noise drift into such nearly flat directions of $chi^2$. Cure: a structure that forbids them, e.g. positive-semidefinite pole residues, so every pole raises $mu$ and the pole count is fixed in advance; plus a slope guard. (Background: Padé and AAA rational approximation.)]
  ],
  [
    #card("Calibrated error bars: z-scores and coverage", C4)[$z_i = (hat(y)_i - y_i) slash sqrt(u_"pred"^2 + u_"ref"^2)$. Honest Gaussian bars: $⟨z^2⟩ = 1$, about $68%$ inside $|z| <= 1$ and $95%$ inside $2$. rms $z = 0.45$ means the bars are $approx 2 times$ too wide (conservative); rms $z >> 1$ means overconfident. Audit coverage without clipping, and separate experimental from theoretical references.]

    #card("A lower bound from scores alone", C4)[
    #grid(columns: (1fr, 3.6cm), column-gutter: 4pt, align: horizon,
      [Scores $T^((a)) = ||bold(v)^((a)) - bold(y)||^2$ reveal $⟨bold(d), bold(r)⟩$ for every difference $bold(d)$, so they fix the projection of the hidden residual onto $cal(S) = "span"\{bold(d)\}$. For any candidate: $T = ||bold(r)_parallel - Delta bold(v)_parallel||^2 + ||bold(r)_perp - Delta bold(v)_perp||^2 >= T_parallel + (||bold(r)_perp|| - ||Delta bold(v)_perp||)^2$ (Pythagoras plus the reverse triangle inequality). fugu: $chi^2_"red" >= 178.6 slash 81 = 2.20$ for the published Sr fit.],
      cetz.canvas(length: 0.85cm, {
        import cetz.draw: *
        line((-0.2, 0), (4.2, 0), stroke: 0.6pt)
        content((4.0, -0.35), text(size: 7pt)[$cal(S)$])
        line((0, 0), (3.2, 2.4), stroke: 1.1pt + rgb("#0072B2"), mark: (end: ">"))
        content((1.3, 1.5), text(size: 7pt, fill: rgb("#0072B2"))[$bold(r)$])
        line((3.2, 0), (3.2, 2.4), stroke: (dash: "dashed", thickness: 0.7pt))
        content((3.65, 1.2), text(size: 7pt)[$bold(r)_perp$])
        line((0, 0), (1.6, 0.9), stroke: 1.1pt + rgb("#C25400"), mark: (end: ">"))
        content((1.35, 0.3), text(size: 7pt, fill: rgb("#C25400"))[$Delta bold(v)$])
      }))]

    #card("Leakage and the three-tier protocol", C4)[Each score is a linear measurement of the hidden data, so tuning against a reused validator is fitting the validator (adaptive data analysis).
    #align(center, cetz.canvas(length: 0.78cm, {
      import cetz.draw: *
      let tier(y, w, label, sub, col) = {
        rect((-w, y), (w, y + 0.9), fill: col, stroke: none, radius: 0.08)
        content((0, y + 0.58), text(size: 7pt, weight: "bold", fill: white)[#label])
        content((0, y + 0.22), text(size: 6pt, fill: white)[#sub])
      }
      tier(1.9, 2.6, "1 · algebraic invariants", "exact at every p; catch bugs", rgb("#C25400"))
      tier(0.95, 3.6, "2 · development vs sealed holdout", "holdout opened once per frozen candidate", rgb("#d9773a"))
      tier(0, 4.6, "3 · live benchmark suite", "z-scores against experiment and theory", rgb("#e89a63"))
    }))
    The order matters: invariants first (is the code right?), then generalization (is the model right?), then calibrated error bars (how wrong is it?).]
  ],
)
