// Numerical Methods behind fugu
// Readiness test for reading the methods of the fugu package and its manuscript
// (Liu & Chen, "How to compute a real atom to high precision", PRX draft 2026).
// It tests the mathematics of the algorithms, not atomic physics. Four parts, one per field:
//   I   discretization and numerical linear algebra (Q1-6; fedvr.rs, dcb/bspline.rs; App. A, H)
//   II  many-body and response theory (Q7-12; ci_rpa.rs, divalent.rs, dcb/all_order.rs; App. B, C, E, H)
//   III ODEs and scattering (Q13-14; numerov.rs, seaton.rs, mqdt_fit.rs; App. D, F)
//   IV  fitting and validation (Q15-18; mqdt_fit.rs, uncertainty.rs; App. F, G)
// Solution ids passed to #solution are the original ids, not the printed question numbers.
//
// Figures: fig/make_numerics_figures.py. convergence and sum_rule plot fugu output
// (fig/fugu_data/); the rest are computed there from small models (the FE-DVR uses the
// paper's Appendix A formulas and reproduces fugu's node counts and hydrogen errors).
//
// Build: typst compile --root exams exams/fugu-numerical-methods.typ (keys: --input keys=true).

#import "template.typ": *
#let keys = load-keys(sys.inputs.at("keys", default: "false") == "true", () => { import "keys/fugu-numerical-methods.typ": keys; keys })
#let solution = solution-from(keys)
#import "@preview/cetz:0.4.2"
#let kw(it) = highlight(fill: rgb("#fff0a0"), extent: 1pt, it)

#show: exam.with(
  title: "Numerical Methods behind fugu: Discretization, Linear Algebra and Many-Body Theory",
  info: [3 hours · 100 points],
  instructions: [
    Answer all questions. This is a closed-book test; a calculator is allowed.
    Questions are grouped by field into four parts. True/false (T/F) and fill-in questions need no justification; give two significant figures unless the answer is exact. In the longer problems, show your reasoning: credit goes mostly to the mathematical argument (why a method works, what it costs, how it fails), not to algebra for its own sake.
    No atomic physics is assumed beyond the radial Schrödinger equation $-u''/2 + [l(l+1) slash 2r^2 + V(r)] u = E u$ in atomic units.
    $epsilon approx 2.2 times 10^(-16)$ is double-precision machine epsilon.
  ],
)

#part[Part I: Discretization and numerical linear algebra (35 points)]

#enum(start: 1,
  [#tffill() _(T/F, 2 pts)_ In a #kw[finite-element DVR] built on #kw[Gauss--Lobatto points], $⟨chi_i|V|chi_j⟩ = V(r_i) delta_(i j)$ holds exactly for every smooth potential $V$, because the quadrature is exact for the products $chi_i chi_j$.
    #solution("1")],
  [_(3 pts)_ A #kw[Gauss--Lobatto rule] with $p + 1 = 9$ points on an element (both endpoints included) integrates #kw[polynomials exactly up to degree] #underscore(40pt).
    #solution("7")],
  [_(3 pts)_ fugu's radial grid has $22$ elements of order $p = 8$ (9 Gauss--Lobatto points each, neighbours sharing their endpoint) and Dirichlet conditions $u(0) = u(r_max) = 0$. The #kw[number of basis functions] is #underscore(40pt).
    #solution("8")],
  [_(3 pts)_ The relativistic $1s$ error in Question 5(c) is $1.53 times 10^(-6)$ at $p = 8$ and $4.60 times 10^(-7)$ at $p = 10$. If it behaves as $p^(-s)$ (#kw[algebraic convergence]), then $s approx$ #underscore(40pt).
    #solution("9")],
)

#problem(5, 12)[*Finite-element DVR.* fugu splits $[0, r_max]$ into elements $[b_(e-1), b_e]$. On each element it places the $p + 1$ #kw[Gauss--Lobatto (GL) points] $r_(e,k)$ (both endpoints and the roots of $P'_p$) with weights $w_k$, and uses the #kw[Lagrange polynomials] $chi_k$ through them, so $chi_k (r_(e,q)) = delta_(k q)$. The function at a shared boundary $b_e$ is joined across the two elements into one #kw["bridge" function]. Wavefunctions are written as $u(r) = sum_i psi_i chi_i (r) slash sqrt(w_i)$, and every integral is evaluated with the same GL rule. Figure (a) shows the basis for $p = 4$; figure (b) shows the #kw[nonzero pattern] of the kinetic matrix $T$ for 6 elements.]

#align(center, image("fig/fedvr_basis.svg", width: 15cm))

#enum(numbering: "(a)",
  [(3 pts) Show that, under GL quadrature, the #kw[overlap matrix] is the identity and any local potential is diagonal, $V_(i j) = V(r_i) delta_(i j)$. Which integrals does the rule get wrong (compare the degree of $chi_i chi_j$ with Question 2)? Why is this #kw["DVR approximation"] (also called #kw[mass lumping]) harmless for convergence? Why must the GL points include the #kw[element endpoints]?],
  [(3 pts) #kw[Integrate by parts] (#kw[weak form]) to show that $T_(i j) = 1/2 integral chi'_i chi'_j thin d r slash sqrt(w_i w_j)$. Why is $T$ #kw[symmetric and positive definite]? Why is it enough for the bridge function to be continuous (#kw[$C^0$ conforming element]), with a jump in its derivative? Explain the block pattern in figure (b): which entries couple two elements, and how large are the blocks? How are the #kw[Dirichlet conditions] imposed?],
)
#with-figure(
  enum(numbering: "(a)", start: 3,
    [(3 pts) The plot shows relative errors against $p$ on a fixed graded mesh of 22 elements: (A) hydrogen energy and (B) hydrogen polarizability, non-relativistic; (C) the relativistic Rb $1s$ energy with a point nucleus, where $u(r) prop r^gamma$, $gamma = 0.963$, near $r = 0$. Explain the #kw[exponential decay] of A and B, their floor near $10^(-13)$, and the #kw[algebraic decay] of C (Question 4). Give two remedies that restore fast convergence for C: one changes the mesh (#kw[hp-FEM], #kw[geometric grading]), one changes the physics.],
  ),
  image("fig/convergence.svg", width: 5.6cm),
  width: 5.8cm,
)
#enum(numbering: "(a)", start: 4,
  [(3 pts) #kw[*Stiffness.*] The largest eigenvalue of $T$ scales as $p^4 slash h_min^2$, where $h_min$ is the smallest element. For $h_min = 0.0057$ and $p = 9$, fugu measured $lambda_max approx 5 times 10^7 E_h$. Estimate the absolute eigenvalue error of a #kw[backward-stable] dense eigensolver, $tilde epsilon ||T||$. Two eigenvectors whose eigenvalues are $Delta$ apart can #kw[lose orthogonality] by $tilde epsilon ||T|| slash Delta$. Why does a stiff, highly graded grid therefore need eigensolver checks? fugu checks the residual $||H psi - E psi||$ and $||V^T V - I||$, and repairs failures by #kw[shifted inverse iteration] plus two passes of #kw[modified Gram--Schmidt] (#kw[reorthogonalization]). Explain why each step helps.],
)

#solution("13", height: 1fr)

#pagebreak()

#problem(6, 12)[*Linear algebra of the mean field.*]

#enum(numbering: "(a)",
  [(3 pts) *Coulomb by #kw[Poisson equation].* The #kw[multipole potential] of a charge distribution $rho(r)$ is $y_k (r) slash r = integral_0^infinity r_<^k slash r_>^(k+1) rho(r') thin d r'$. Show that $y_k$ (a #kw[Green's function] integral) solves $(-d^2 slash d r^2 + k(k+1) slash r^2) y_k = (2k+1) rho slash r$ with $y_k (0) = 0$ and $y_k -> Q_k slash r^k$ at large $r$, where $Q_k = integral r'^k rho thin d r'$. fugu solves this #kw[boundary-value problem] with the FE-DVR matrix $A = 2T + "diag"(k(k+1) slash r_i^2)$ under zero Dirichlet conditions, then adds a multiple of $r^(k+1)$ (#kw[homogeneous solution]). Why is that term needed? Why is this more accurate than applying GL quadrature to the kernel $r_<^k slash r_>^(k+1)$ directly (look at its derivative at $r = r'$)? Precomputing $G^((k)) prop A^(-1)$ once, what does each new potential cost?],
  [(3 pts) *Damped self-consistency.* A #kw[self-consistent field (SCF) iteration] $x_(n+1) = F(x_n)$ for the potential is replaced by the #kw[damped update] $x_(n+1) = (1 - beta) x_n + beta F(x_n)$. Linearize about the #kw[fixed point]: show that a #kw[Jacobian eigenvalue] $mu$ of $F$ becomes $1 - beta + beta mu$. For $mu = -3$, show that the undamped iteration diverges, find the range of $beta$ that converges, and find the optimal $beta$. fugu's RPA solver uses $beta = 0.6$. Which real $mu$ does it tolerate? Why does a #kw[screening response] tend to have negative $mu$?],
  [(3 pts) *#kw[Generalized eigenproblems] and #kw[kinetic balance].* B-splines are not orthogonal, so a B-spline basis gives $H C = S C E$. Show how a #kw[Cholesky factorization] $S = L L^T$ turns this into a standard symmetric eigenproblem. Why is $S$ #kw[symmetric positive definite]? In the four-component radial Dirac problem, the small component must satisfy $Q approx (1 slash 2c)(d slash d r + kappa slash r) P$ in the non-relativistic limit. A #kw["dual kinetic balance"] basis builds that relation into the basis functions. Explain what goes wrong (#kw[variational collapse], #kw[spurious states]) in a basis that cannot represent this relation, and why one keeps only the eigenvalues with $E > -c^2$ (#kw["no-pair"]).],
  [(3 pts) *Eigenvector refinement.* Let $v = x + epsilon y$, with $x$ an exact unit eigenvector ($H x = lambda x$), $y perp x$, $||y|| = 1$. Show that the #kw[Rayleigh quotient] $v^T H v slash v^T v$ differs from $lambda$ by $O(epsilon^2)$. In #kw[shifted inverse iteration] $v <- (H - sigma)^(-1) v$, what is the #kw[convergence factor] per step, and why is a nearly singular $H - sigma$ a feature rather than a problem?],
)

#solution("14", height: 1fr)

#pagebreak()
#part[Part II: Many-body and response theory (34 points)]

#enum(start: 7,
  [#tffill() _(T/F, 2 pts)_ Let $H$ be any real symmetric $N times N$ matrix and $X$ any diagonal matrix. Then $sum_m (E_m - E_0) |⟨m|X|0⟩|^2 = 1/2 ⟨0|[X, [H, X]]|0⟩$ holds to round-off (#kw[double-commutator sum rule]), however crude the discretization that produced $H$.
    #solution("2")],
  [#tffill() _(T/F, 2 pts)_ Truncated #kw[configuration interaction] with single and double excitations (CISD) is #kw[size-extensive]: for two non-interacting copies of a system it gives exactly twice the correlation energy of one copy.
    #solution("4")],
  [_(3 pts)_ Complete the exact identity used to accelerate #kw[sums over states] at high frequency (#kw[partial fractions]): $display(Delta / (Delta^2 - omega^2) = -Delta / omega^2 +)$ #underscore(90pt).
    #solution("10")],
  [_(3 pts)_ #kw[Coupled cluster with singles and doubles (CCSD)] costs $O(N^6)$ and its #kw[perturbative triples correction (T)] costs $O(N^7)$ in the number of orbitals $N$. Doubling $N$ multiplies the CCSD cost by #underscore(30pt) and the (T) cost by #underscore(30pt).
    #solution("12")],
)

#problem(11, 12)[*Linear response and screening.* For a state $|0⟩$ of a one-electron Hamiltonian $H$ (an $N times N$ matrix), the #kw[dynamic polarizability] is
$ alpha(omega) = sum_(m != 0) (2 Delta_m |⟨m|z|0⟩|^2) / (Delta_m^2 - omega^2), quad Delta_m = E_m - E_0. $]

#enum(numbering: "(a)",
  [(3 pts) *#kw[Sternheimer equation] instead of sums.* Let $Q = 1 - |0⟩⟨0|$ and solve $(H - E_0 minus.plus omega)|psi^(plus.minus)⟩ = -Q z|0⟩$. Show that $-⟨0|z|psi^+⟩ - ⟨0|z|psi^-⟩$ reproduces $alpha(omega)$ exactly, including all #kw[discretized continuum] states. Why is $Q$ (#kw[projector]) necessary at $omega = 0$? For core orbitals fugu adds a large #kw[level shift] ($+50 E_h$) on the occupied subspace instead of an exact projection. Why does that also work? Compare the cost with #kw[full diagonalization] when $alpha$ is needed at many frequencies.],
  [(3 pts) *#kw[Sum rules] as bug detectors.* Prove Question 7 using only the #kw[completeness] of the eigenvectors of a finite matrix. For $H = T + V$ with $V$ and $X = "diag"(r_i)$ both diagonal, show that the right-hand side involves only $T$. Exchange makes $H$ #kw[nonlocal], $[V_"ex", X] != 0$. What happens to the textbook value "$= 1 slash 2$" (the #kw[Thomas--Reiche--Kuhn sum rule]), and why does the identity with the full $H$ still hold? Why does fugu report this identity at $10^(-14)$ for every $p$, rather than as a #kw[convergence test]?],
)

#align(center, image("fig/sum_rule.svg", width: 14cm))

#enum(numbering: "(a)", start: 3,
  [(3 pts) *#kw[High-frequency asymptotics].* The figure shows fugu's polarizability of a Rydberg state at a laser frequency $omega$ far above every $Delta_m$ in a window of $plus.minus Delta n$ neighbouring levels: (a) scalar, (b) vector. Using Question 9, show that the sum splits into $-(sum_m f_m) slash omega^2$, with $f_m = 2 Delta_m |z_(m 0)|^2$, plus a remainder of order $Delta^3 slash omega^4$. The exact #kw[oscillator-strength sum] $sum_m f_m$ over all states is known (Thomas--Reiche--Kuhn). Why does the #kw[truncated sum] converge so slowly and erratically, while subtracting the exact sum converges at $Delta n = 2$? The vector part has a leading $1 slash omega$ term proportional to $sum_m s_m |d_m|^2$, which vanishes for a #kw[complete set] because $[r_a, r_b] = 0$. Why is truncation even more harmful there?],
)

#with-figure(
  enum(numbering: "(a)", start: 4,
    [(3 pts) *Imaginary frequencies and screening.* The figure compares $alpha(omega)$ on the real axis with $alpha(i omega)$ for a few transitions. Why do #kw[$G W$] codes #kw[integrate over imaginary frequency]? fugu maps $omega = s(1+x) slash (1-x)$ and uses 24-point #kw[Gauss--Legendre] in $x$ (#kw[variable mapping]) (ticks). Why is this exponentially convergent here? The #kw[screened interaction] is $W = (I - gamma G Pi)^(-1) G = G + gamma G Pi G + gamma^2 G Pi G Pi G + dots$. When does the series converge (#kw[Neumann series], #kw[spectral radius]), and why compute the inverse instead? With $gamma_0 = 1 slash 2$, by what factor is the $n$-th order #kw[ring term] reduced (counting $G Pi G$ as second order)?],
  ),
  image("fig/imag_freq.svg", width: 5.8cm),
  width: 6cm,
)

#solution("15", height: 1fr)

#pagebreak()

#problem(12, 12)[*Correlation: CI, perturbation theory and coupled cluster.* A toy model: $N$ identical, #kw[non-interacting fragments]. Each has a reference state $|0⟩$ (energy 0) and one doubly excited state $|D⟩$ (energy $Delta$), coupled by $⟨D|H|0⟩ = g$. Take $Delta = 1$, $g = 0.3$. The figure shows the #kw[correlation energy] per fragment.]

#with-figure(
  enum(numbering: "(a)",
    [(3 pts) Find the exact correlation energy of one fragment and its #kw[second-order (MP2)] estimate. For $N$ fragments, #kw[truncated CISD] keeps the reference $|0 dots 0⟩$ and the states with *one* fragment excited, but not states with two excited fragments (those are quadruples). Show that CISD reduces to a $2 times 2$ problem with coupling $sqrt(N) g$, and find $E_"CISD" (N)$. How does $E_"CISD" slash N$ behave for large $N$ (#kw[size extensivity])? Why does this matter for an atomic core with 18 electron pairs?],
    [(3 pts) #kw[Coupled-cluster doubles (CCD)] writes $|Psi⟩ = e^T |0⟩$ (#kw[exponential ansatz]) with $T = t sum_i D_i^dagger$. Explain why $e^T$ automatically contains the doubly excited fragments. #kw[Projecting] on one fragment's $⟨D|$ gives $g + Delta t - g t^2 = 0$, with $E = N g t$. Show that CCD is exact for every $N$. #kw["Linearized" CCSD] (what fugu calls #kw[all-order SD]) drops the nonlinear terms. What does it give in this toy, and with what sign of error? In a real atom linearized CCSD still sums #kw[ladder and ring diagrams] to all orders. Explain.],
  ),
  image("fig/size_extensivity.svg", width: 5.6cm),
  width: 5.8cm,
)
#enum(numbering: "(a)", start: 3,
  [(3 pts) *Triples.* Explain why #kw[connected triple excitations] first affect the energy at #kw[fourth order in perturbation theory]. Why are they added #kw[non-iteratively as (T)] (#kw[CCSD(T)]), from the converged $T_2$ amplitudes, $E_((T)) tilde sum_"triples" |⟨T|V T_2|0⟩|^2 slash (E_0 - E_T)$? Count the indices (#kw[computational scaling]) to explain the $O(o^3 v^4)$ cost of (T) versus $O(o^2 v^4)$ per CCSD iteration ($o$ occupied, $v$ virtual orbitals). fugu's four-component engine stops at SD and attributes its residual errors to the omitted triples. Why is that a reasonable claim, and how would you test it?],
  [(3 pts) *Verification and convergence.* fugu checks every #kw[spherical-tensor (angular-reduced)] CC equation against a #kw[brute-force oracle] that stores #kw[Slater determinants as bit strings] (#kw[full CI], #kw[second quantization]) and applies the Hamiltonian directly. How many determinants are there for $N$ electrons in $M$ spin-orbitals? Evaluate it for 3 electrons in 20 spin-orbitals and for 11 electrons in 40. Why is the oracle only usable on tiny models, yet still decisive? The CC equations are solved with #kw[DIIS] (#kw[Pulay mixing]): from iterates $t_i$ with residuals $r_i$, choose $c$ minimizing $||sum_i c_i r_i||^2$ subject to $sum_i c_i = 1$. Derive the #kw[bordered linear system] (#kw[Lagrange multiplier]) for $c$. Why must the coefficients sum to 1?],
)

#solution("16", height: 1fr)

#pagebreak()
#part[Part III: ODEs and scattering (16 points)]

#enum(start: 13,
  [#tffill() _(T/F, 2 pts)_ For a bound state, integrating the radial equation *outward* from $r = 0$ deep into the #kw[classically forbidden region at large] $r$ is #kw[numerically stable], as long as the step size is small.
    #solution("3")],
)

#problem(14, 14)[*ODE integration, matching and channel elimination.* Rydberg wavefunctions extend to $r tilde 10^4$--$10^5$. fugu writes $r = x^2$, $u(r) = sqrt(x) thin y(x)$, and integrates $y'' = g(x) y$ on a uniform $x$ grid with #kw[Numerov's method]:
$ (1 - h^2 g_(k-1) slash 12) y_(k-1) = (2 + 5 h^2 g_k slash 6) y_k - (1 - h^2 g_(k+1) slash 12) y_(k+1). $]

#align(center, image("fig/numerov.svg", width: 14.5cm))

#enum(numbering: "(a)",
  [(3 pts) Derive the Numerov recurrence from #kw[Taylor expansions] of $y(x plus.minus h)$, replacing $y^((4)) = (g y)''$ by a second difference. What are the #kw[local and global error orders]? Check against figure (a), and compare with the plain #kw[central difference]. fugu integrates matrix elements with #kw[Simpson's rule] on the *same* grid points for every Rydberg state. Why are both choices consistent?],
  [(3 pts) Show that with $r = x^2$, $d slash d r = (1 slash 2x) d slash d x$, the choice $u = sqrt(x) thin y$ removes the #kw[first-derivative term] (#kw[Liouville transformation]), leaving $y'' = g y$. (You need not reproduce every term of $g$; show the $x^2 (V - E)$ scaling.) Near $E approx 0$ in a Coulomb field the #kw[local wavelength] (#kw[WKB]) grows as $sqrt(r)$. Why is a uniform grid in $x = sqrt(r)$ then close to optimal?],
  [(2 pts) Figure (b) integrates $y'' = y$ in two directions, both starting from $e^(-x)$ with a relative error of $10^(-12)$. Which curve integrates outward and which inward? Explain the growth with the two independent solutions (#kw[dominant and recessive solutions]). State the rule for bound states (#kw[shooting and matching]). Why does fugu stop the inward integration at a minimum radius $r_min$?],
  [(3 pts) *#kw[Matching] (#kw[R-matrix]).* An inner solution (from the core region) and an outer solution are joined at $r_m$. Write both as sine waves near $r_m$: the outer one $A sin phi$, the inner one $B sin(phi + pi Delta delta)$. Show that matching only the values gives $B slash A approx 1 - pi Delta delta cot phi$, and that matching value *and* derivative (#kw[$C^1$ continuity]) forces $Delta delta = 0$. To tune a parameter until the derivatives agree, fugu #kw[bisects] on $Delta phi = op("atan2")(u_m (u'_"in" - u'_"out"), thin u_m^2 + u'_"in" u'_"out")$ (units $a_0 = 1$; #kw[phase--amplitude (Prüfer) variables]). Why not bisect on the #kw[logarithmic derivative] difference $u'_"in" slash u_"in" - u'_"out" slash u_"out"$? Similarly, rewrite the #kw[quantization condition] $tan pi nu + tan pi mu = 0$ in a form free of poles.],
)

#enum(numbering: "(a)", start: 5,
  [(3 pts) *#kw[Schur complement] and #kw[monotonicity].* In #kw[multichannel quantum defect theory (MQDT)], bound states solve $det[K(E) + tan pi nu(E)] = 0$, where $K$ is a small symmetric #kw["reaction" matrix] fitted to measured energies, and $nu_i (E)$ grows smoothly with $E$. Split the channels into open ($o$) and closed ($c$) ones. Show that eliminating the closed block gives $K_"eff" = K_(o o) - K_(o c) (K_(c c) + tan pi nu_c)^(-1) K_(c o)$. For one closed channel with coupling vector $bold(g)$, absorb its diagonal element into the phase ($K_(c c) = 0$, $tan pi nu_c -> tan pi (nu_c - nu_p)$, with $nu_p$ a constant). Show that $K_"eff" = K_(o o) - bold(g) bold(g)^T cot(pi [nu_c - nu_p])$. Then use #kw[first-order perturbation theory for the eigenvalues] (#kw[Hellmann--Feynman]), $d lambda slash d E = bold(v)^T (d K_"eff" slash d E) bold(v)$, to show that every eigenvalue $lambda$ (hence every eigen-quantum defect $mu = arctan(lambda) slash pi$) increases with $E$ (#kw[Wigner causality], #kw[positive semidefinite]).],
)

#solution("17", height: 1fr)

#pagebreak()
#part[Part IV: Fitting and validation (15 points)]

#enum(start: 15,
  [#tffill() _(T/F, 2 pts)_ A #kw[rational function] fitted to samples of a smooth function can contain a pole between two samples while changing the fit at every sample by less than $10^(-4)$.
    #solution("5")],
  [#tffill() _(T/F, 2 pts)_ For linear least squares, the #kw[leave-one-out residual] of every data point is at least as large in magnitude as its training residual.
    #solution("6")],
  [_(3 pts)_ A Jacobian has #kw[singular values] $(2, 1, 1, 0)$. With $p_i = sigma_i^2 slash sum_j sigma_j^2$, its #kw[entropy effective rank] $r_"eff" = exp(-sum_i p_i ln p_i)$ is #underscore(40pt).
    #solution("11")],
)

#problem(18, 8)[*Fitting, identifiability and validation.* The MQDT reaction matrix $K(E)$ of Question 14(e) is fitted to measured energies.]

#with-figure(
  enum(numbering: "(a)",
    [(3 pts) *#kw[Froissart doublets].* The figure shows a #kw[rational fit] that agrees with all 11 data points to $2 times 10^(-4)$ but has a pole between two of them. Write the fit as $f(E)(E - z) slash (E - p)$ and explain why it changes the data so little when $|z - p|$ is tiny. Why does an #kw[unconstrained least-squares fit] with spare parameters (#kw[overfitting]) drift into such solutions? Which property from Question 14(e) forbids them, and how does it fix the #kw[number of poles] in an energy window?],
  ),
  image("fig/froissart.svg", width: 5.6cm),
  width: 5.8cm,
)
#with-figure(
  enum(numbering: "(a)", start: 2,
    [(2 pts) *#kw[Identifiability].* The plot shows the singular values of the #kw[weighted Jacobian] (#kw[SVD], #kw[sloppy models]) $J_(k i) = (partial E_k slash partial theta_i) slash u_k$ for an 8-parameter model fitted to 14 points (#kw[condition number] $2 times 10^5$, $r_"eff" approx 1.9$). Which parameter directions are actually determined by the data? What does the smallest $sigma$ say about the uncertainty along its singular vector? With 4 data points and 6 parameters, what must $sigma_5$ and $sigma_6$ be, and what should an honest fitter do (#kw[rank deficiency])?],
  ),
  image("fig/svd_spectrum.svg", width: 5.2cm),
  width: 5.4cm,
)
#grid(
  columns: (1fr, 4.6cm),
  column-gutter: 12pt,
  align: (left, center + horizon),
  enum(numbering: "(a)", start: 3,
    [(3 pts) *A lower bound from scores alone.* Fifteen fitting attempts were scored by $T^((a)) = ||bold(v)^((a)) - bold(y)||^2$ on 81 hidden targets $bold(y)$ (weighted). Without seeing $bold(y)$, the scores determine the #kw[orthogonal projection] of the best residual $bold(r) = bold(y) - bold(v)^((26))$ onto the span $cal(S)$ of the attempt differences: $||bold(r)_parallel||^2 = 124.10$, $||bold(r)_perp||^2 = 198.48$. A published model $bold(v)$ has $||bold(r)_parallel - Delta bold(v)_parallel||^2 = 119.14$ and $||Delta bold(v)_perp|| = 6.380$, where $Delta bold(v) = bold(v) - bold(v)^((26))$. Prove (#kw[Pythagoras], #kw[reverse triangle inequality]) $T(bold(v)) >= 119.14 + (||bold(r)_perp|| - ||Delta bold(v)_perp||)^2$ and evaluate #kw[$chi^2_"red"$] $= T slash 81$. Why does reusing the same 81-point validator for 15 scored attempts #kw["leak" information] about $bold(y)$ (#kw[adaptive data analysis]), and what protocol avoids it (#kw[sealed holdout])?],
  ),
  cetz.canvas(length: 1cm, {
    import cetz.draw: *
    line((-0.2, 0), (4.2, 0), stroke: 0.6pt)
    content((4.1, -0.3), text(size: 8pt)[$cal(S)$])
    line((0, 0), (3.2, 2.4), stroke: 1.1pt + rgb("#0072B2"), mark: (end: ">"))
    content((1.35, 1.45), text(size: 8pt, fill: rgb("#0072B2"))[$bold(r)$])
    line((3.2, 0), (3.2, 2.4), stroke: (dash: "dashed", thickness: 0.7pt))
    content((3.6, 1.2), text(size: 8pt)[$bold(r)_perp$])
    line((0, 0), (1.6, 0.9), stroke: 1.1pt + rgb("#D55E00"), mark: (end: ">"))
    content((1.25, 0.35), text(size: 8pt, fill: rgb("#D55E00"))[$Delta bold(v)$])
  }),
)

#solution("18", height: 1fr)

#pagebreak()
#align(center)[#text(size: 12.5pt, weight: "bold")[Useful formulas]]
#v(6pt)
#[
  #set text(size: 10pt)
  - Gauss--Lobatto on $[-1, 1]$ with $p + 1$ points: nodes $plus.minus 1$ and the roots of $P'_p$; weights $w_k = 2 slash [p(p+1) P_p (xi_k)^2]$. An element of width $h$ maps $r = (h xi + b_(e-1) + b_e) slash 2$, so $d r = (h slash 2) d xi$.
  - Spectral decomposition: $(H - z)^(-1) = sum_m |m⟩⟨m| slash (E_m - z)$ for a symmetric matrix with orthonormal eigenvectors $|m⟩$.
  - Thomas--Reiche--Kuhn, local one-electron $H$: $sum_m 2 Delta_m |⟨m|z|0⟩|^2 = 1$, since $[z, [H, z]] = 1$ when $H = p^2 slash 2 + V(bold(r))$.
  - Taylor: $y(x + h) + y(x - h) = 2 y + h^2 y'' + (h^4 slash 12) y^((4)) + O(h^6)$.
  - Block elimination: if $mat(A, B; C, D) mat(x; y) = 0$ with $D$ invertible, then $(A - B D^(-1) C) x = 0$.
  - $d slash d x thin cot(pi x) = -pi slash sin^2(pi x)$. $op("atan2")(y, x)$ is the angle of the point $(x, y)$, in $(-pi, pi]$.
  - Lagrange multipliers: minimize $c^T B c$ subject to $bold(1)^T c = 1$ via $nabla_c [c^T B c - 2 lambda (bold(1)^T c - 1)] = 0$.
  - $binom(M, N) = M! slash [N! (M-N)!]$.
]
