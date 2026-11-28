// Theory and Computation of High-Temperature Superconductors
// Audience: students entering condensed-matter theory and computation (first-year graduate level).
// Purpose: a public self-study test; the solutions are written as worked explanations.
// Layout: template.typ (shared by all exams). Answer keys: keys/ (private, git-ignored).
//
// Structure follows the standard course sequence, one problem per chapter:
//   13 density functional theory (Martin) -> 14 Hubbard model and mean field (Fazekas, Coleman)
//   -> 15 superconductivity and pairing symmetry (Coleman; Tsuei & Kirtley) -> 16 DMFT (Georges et al.)
//   -> 17 numerical methods (ED, QMC, DMRG, benchmarks). Parts I and II follow the same order.
// Sources behind the topic choice:
//   Martin, "Electronic Structure"; Bruus & Flensberg; Coleman, "Introduction to Many-Body Physics";
//   Georges et al., RMP 68, 13 (1996); Kotliar et al., RMP 78, 865 (2006);
//   Zhang & Rice, PRB 37, 3759 (1988); Zaanen, Sawatzky & Allen, PRL 55, 418 (1985);
//   Hirsch, PRB 31, 4403 (1985); LeBlanc et al., PRX 5, 041041 (2015); Zheng et al., Science 358, 1155 (2017);
//   Arovas et al. and Qin et al., Annu. Rev. CMP 13 (2022); Keimer et al., Nature 518, 179 (2015);
//   Emery & Kivelson, Nature 374, 434 (1995); Tsuei & Kirtley, RMP 72, 969 (2000).
//
// Build: make exams (papers) and make exam-keys (private keys), from the repo root.

#import "template.typ": *
#let keys = load-keys(sys.inputs.at("keys", default: "false") == "true", () => { import "keys/hts-theory.typ": keys; keys })
#let solution = solution-from(keys)

#show: exam.with(
  title: "Theory and Computation of High-Temperature Superconductors",
  info: [3 hours · 100 points],
  instructions: [
    Answer all questions. This is a closed-book test; data and formulas are on the last page.
    Parts I and II need no justification.
    In Part III, show your reasoning: most of the credit is for the physics. Use extra sheets if needed.
    Set $hbar = k_B = 1$ and the lattice constant to 1, and use Gaussian units ($4 pi epsilon_0 = 1$), unless stated otherwise.
  ],
)

#part[(12 points) Part I: True/false questions]
Mark each statement True (T) or False (F). Each question is worth 2 points.

#enum(
  [#tffill() For a single electron, such as the hydrogen atom, the local density approximation (LDA) to the exchange--correlation energy exactly cancels the Hartree energy.
    #solution("1")],
  [#tffill() For the Hubbard model on two sites with two electrons and $U >> t$, the spin singlet lies below the triplet by $2t^2 slash U$.
    #solution("2")],
  [#tffill() A strictly two-dimensional Heisenberg antiferromagnet with isotropic, short-range exchange has no Néel order at any $T > 0$.
    #solution("3")],
  [#tffill() A few percent of non-magnetic impurities strongly suppress $T_c$ of a d-wave superconductor.
    #solution("4")],
  [#tffill() In a Fermi liquid, the quasiparticle weight $Z$ can exceed 1.
    #solution("5")],
  [#tffill() Determinant quantum Monte Carlo (DQMC) of the repulsive Hubbard model at half filling, with the standard spin-channel Hubbard--Stratonovich decoupling, has no sign problem on a bipartite lattice with nearest-neighbour hopping only.
    #solution("6")],
)

#part[(18 points) Part II: Fill in the blanks]
Each question is worth 3 points.

#enum(start: 7,
  [For the three-dimensional uniform electron gas, on which the LDA is built, the exchange energy per electron scales with the density as $epsilon_x prop -n^p$, with $p =$ #underscore(50pt).
    #solution("7")],
  [Define the exchange--correlation hole as $n_"xc" (bold(r), bold(r)') = n_2(bold(r), bold(r)') slash n(bold(r)) - n(bold(r)')$, where $n_2$ is the pair density. Then $integral n_"xc" (bold(r), bold(r)') d^3 r' =$ #underscore(50pt).
    #solution("8")],
  [In Hartree--Fock theory, the paramagnetic metal of the Hubbard model becomes ferromagnetic when $U rho(E_F) >$ #underscore(40pt), where $rho(E_F)$ is the density of states per spin per site at the Fermi level.
    #solution("9")],
  [The Néel state of a 3D Heisenberg antiferromagnet breaks SU(2) spin symmetry down to U(1). The number of linearly dispersing Goldstone modes is #underscore(40pt).
    #solution("10")],
  [At hole doping $p$ (electron density $1 - p$ per site), Luttinger's theorem says the hole-like Fermi surface of a paramagnetic single-band metal around $(pi, pi)$ encloses a fraction #underscore(60pt) of the Brillouin zone.
    #solution("11")],
  [In a three-dimensional Fermi liquid, the quasiparticle scattering rate at the Fermi level grows with temperature as $T^alpha$, with $alpha =$ #underscore(40pt).
    #solution("12")],
)

#pagebreak()
#part[(70 points) Part III: Problems. Show all your work and justify your answers.]

#problem(13, 14)[*Density functional theory (DFT).* Kohn--Sham (KS) DFT is the usual starting point for a real material. Take La#sub[2]CuO#sub[4] as the example. It contains CuO#sub[2] planes with one hole per Cu ($3d^9$) in the $d_(x^2-y^2)$ orbital, hybridised with O $2p_sigma$. It is an antiferromagnetic insulator with $T_N = 325 "K"$ and an optical gap of about $2 "eV"$.]

#enum(numbering: "(a)",
  [(4 pts) Write the KS equations and the effective potential, and say which part the local density approximation (LDA) approximates. What does exact DFT guarantee, and what does it not guarantee about the KS eigenvalues? Why do LDA bands nevertheless agree well with photoemission for high-density simple metals such as Al?],
  [(5 pts) A plane-wave code keeps all plane waves with kinetic energy below a cutoff $E_"cut"$. Show that the number of basis functions is $N_"pw" prop Omega E_"cut"^(3 slash 2)$, where $Omega$ is the unit-cell volume. Why do O $2p$ and Cu $3d$ states need a high cutoff, and what do pseudopotentials do? Why does a metal need a denser $bold(k)$-point mesh than an insulator? Smearing the occupations speeds up convergence; what does it cost?],
  [(5 pts) Explain why spin-unpolarised LDA predicts La#sub[2]CuO#sub[4] to be a metal. DFT+U adds a Hubbard-like energy $E_U = (U slash 2) sum_(m sigma) n_(m sigma)(1 - n_(m sigma))$ for the occupations $n_(m sigma)$ of the Cu $d$ orbitals $m$ with spin $sigma$. Show that the orbital potential is $V_(m sigma) = U(1 slash 2 - n_(m sigma))$ and find the splitting between a filled and an empty orbital. Why does DFT+U open a gap only if spin-symmetry-breaking (magnetic) order, such as antiferromagnetism, is allowed? What does this tell you about the method?],
)

#solution("13", height: 1fr)

#pagebreak()

#problem(14, 14)[*The Hubbard model and its mean-field theory.* Spectroscopy on La#sub[2]CuO#sub[4] gives a Cu--O charge-transfer energy $Delta_(p d) approx 3 "eV"$ (cost to move a hole from Cu to O) and an on-site Cu repulsion $U_(d d) approx 8 "eV"$. The low-energy model is the half-filled Hubbard model on the square lattice, $H = sum_(bold(k) sigma) epsilon_bold(k) n_(bold(k) sigma) + U sum_i (n_(i arrow.t) - 1 slash 2)(n_(i arrow.b) - 1 slash 2)$, with $epsilon_bold(k) = -2t(cos k_x + cos k_y)$. The $-1 slash 2$ shifts put the chemical potential at $mu = 0$. Let $bold(Q) = (pi, pi)$, and $sigma = +1 (-1)$ for spin up (down).]

#enum(numbering: "(a)",
  [(3 pts) In the Zaanen--Sawatzky--Allen classification, is La#sub[2]CuO#sub[4] a Mott--Hubbard or a charge-transfer insulator? On which orbitals do doped holes go? Explain briefly why a one-band Hubbard model can still describe the low-energy physics (Zhang--Rice singlet), and which energy plays the role of $U$.],
  [(5 pts) In the Hartree decoupling, take $⟨n_(i sigma)⟩ = 1 slash 2 + sigma e^(i bold(Q) dot bold(r)_i) m slash 2$ (Néel order with staggered moment $m$). Show that the mean field couples $bold(k)$ to $bold(k) + bold(Q)$ with amplitude $Delta = U m slash 2$. Use $epsilon_(bold(k) + bold(Q)) = -epsilon_bold(k)$ to find the quasiparticle bands $plus.minus E_bold(k)$ (with $E_bold(k) >= 0$) and the gap.],
  [(6 pts) Self-consistency reads $1 slash U = (1 slash N) sum_bold(k) tanh(E_bold(k) slash 2T) slash 2E_bold(k)$, with the sum over the full Brillouin zone. (i) For $t -> 0$, show $m = tanh(U m slash 4T)$; find the gap at $T = 0$ and the mean-field Néel temperature. (ii) At $T = 0$ and small $U$, show that a solution exists for every $U > 0$. Near $epsilon = 0$ the square-lattice density of states per spin has a van Hove singularity, $rho(epsilon) approx ln(16t slash |epsilon|) slash (2pi^2 t)$; use it to find how $Delta$ depends on $U$. (iii) For $t = 0.35 "eV"$, $U = 3.8 "eV"$, estimate the Hartree--Fock $T_N$ from (i). Compare it with $J = 4t^2 slash U$ and with the measured $325 "K"$. Which physical distinction does Hartree--Fock miss?],
)

#solution("14", height: 1fr)

#pagebreak()

#with-figure(
  problem(15, 14)[*Superconductivity and pairing symmetry.* The figure shows the generic phase diagram of hole-doped cuprates: antiferromagnet (AF), superconducting dome (SC) and pseudogap temperature $T^*$, below which a partial gap appears in the normal state. The linearised gap equation is $Delta_bold(k) = -(1 slash N) sum_(bold(k)') V_(bold(k) bold(k)') F_(bold(k)') Delta_(bold(k)')$ with $F_bold(k) = tanh(xi_bold(k) slash 2T) slash 2 xi_bold(k) > 0$.],
  image("fig/cuprate_phase_diagram.svg", width: 6cm),
  width: 6cm,
)

#enum(numbering: "(a)",
  [(4 pts) Take an attraction $V_(bold(k) bold(k)') = -V$ ($V > 0$) for states within $omega_D$ of $E_F$, and a constant density of states per spin $rho$. Show that at $T = 0$ the full gap equation gives $Delta_0 approx 2 omega_D e^(-1 slash rho V)$ in weak coupling ($rho V << 1$). Why can no finite order of perturbation theory in $V$ produce this result? What does it predict for the isotope effect?],
  [(5 pts) Near the antiferromagnet, spin fluctuations give a repulsive interaction $V_(bold(k) bold(k)') > 0$ peaked at $bold(k) - bold(k)' approx bold(Q) = (pi, pi)$. Show that a constant gap has no solution, while a gap with $Delta_(bold(k) + bold(Q)) = -Delta_bold(k)$ can have one. Check that $Delta_bold(k) prop cos k_x - cos k_y$ has this property. On the square-lattice cuprate Fermi surface near half filling, where is this gap largest, and where does it vanish? The image below shows the angle-resolved photoemission (ARPES) intensity at $E_F$ in the superconducting state, at low temperature; darker means higher intensity. Explain its pattern.],
  [(5 pts) An underdoped sample has a maximum gap $Delta_0 = 40 "meV"$ but a 2D phase stiffness (the energy cost of twisting the superconducting phase) of only $rho_s (0) = 5 "meV"$ per layer. Estimate the mean-field $T_c$ using $2 Delta_0 slash T_c = 4.28$ (d wave). Estimate an upper bound from the Berezinskii--Kosterlitz--Thouless (BKT) condition $T_"BKT" = (pi slash 2) rho_s (T_"BKT")$. Which sets $T_c$? Interpret the range between the two, and relate it to $T_c prop rho_s (0)$ in underdoped cuprates (Uemura). Where is this range on the phase diagram?],
)

#align(center, image("fig/arpes_map.png", width: 4.2cm))

#solution("15", height: 1fr)

#pagebreak()

#problem(16, 14)[*Dynamical mean-field theory (DMFT).* DMFT maps the Hubbard model onto a single impurity site coupled to a self-consistent bath of non-interacting electrons. The self-energy is taken to be local, $Sigma(bold(k), i omega_n) -> Sigma(i omega_n)$.]

#enum(numbering: "(a)",
  [(4 pts) Write the DMFT self-consistency loop: how the local Green's function is obtained from $Sigma$, how the Weiss field $cal(G)_0$ (the impurity's Green's function without its own interaction, which encodes the bath) is defined, what the impurity solver computes, and how $Sigma$ is updated. Which step is expensive? In which limit is DMFT exact, and how must $t$ scale in that limit? What exactly stays finite?],
  [(4 pts) Consider the paramagnetic Hubbard model on a Bethe lattice of half-bandwidth $D$ at $T = 0$. Here the interaction is written as $U sum_i n_(i arrow.t) n_(i arrow.b)$, without the shifts of Problem 14, so half filling means $mu = U slash 2$. Near $omega = 0$ the converged self-energy has $"Re" Sigma(omega) approx U slash 2 - 1.5 omega$. Find the quasiparticle weight $Z$ and $m^* slash m$. The figure shows the local spectral function $A(omega)$ versus $omega slash D$ at three values of $U$, in random order. Order them by $U$ and identify the quasiparticle peak and the Hubbard bands. Why is $A(0)$ the same in panels 1 and 3? Where does the weight go as $U$ grows?],
  [(3 pts) Quantum Monte Carlo (QMC) impurity solvers give $G(i omega_n)$ on the imaginary (Matsubara) axis. Real-frequency spectra require inverting $G(i omega_n) = integral d omega A(omega) slash (i omega_n - omega)$. Why is this ill-posed? Name one standard remedy and its main weakness.],
  [(3 pts) Why can single-site DMFT describe the Mott insulator but not d-wave superconductivity, or a pseudogap that opens only near $(pi, 0)$? What is the smallest cluster that can hold a d-wave order parameter, and what is the price of larger clusters?],
)

#align(center, image("fig/dmft_spectra.svg", width: 5.5cm))

#solution("16", height: 1fr)

#pagebreak()

#problem(17, 14)[*Numerical methods for correlated electrons.* Is the ground state of the Hubbard model at hole doping $p = 1 slash 8$, $U = 8t$ striped (charge and spin density modulated along one direction) or a uniform d-wave superconductor? The competing states differ in energy by only $0.001$--$0.01 t$ per site.]

#enum(numbering: "(a)",
  [(4 pts) Exact diagonalisation (ED) stores the full many-body state vector. Each Hubbard site has 4 states. Find the dimension of the half-filled, $S^z = 0$ sector for $N = 16$ and $N = 20$ sites, and the memory of one vector of real double-precision (8-byte) numbers. Compare with the spin-1/2 Heisenberg model on the same clusters. Why can ED not decide the stripe question?],
  [(4 pts) In determinant quantum Monte Carlo (DQMC), the cost per sweep is $prop beta N^3$ and the average sign is $⟨s⟩ approx e^(-beta N Delta f)$, with $Delta f > 0$. How many samples are needed for a fixed statistical error? A run on $N$ sites has $⟨s⟩ = 0.1$; by what factor does the total cost grow if $N$ is doubled at the same $beta$? Why is this qualitatively worse than the $N^3$ factor?],
  [(4 pts) A matrix-product state (MPS) with bond dimension $chi$ can carry entanglement entropy $S <= ln chi$ across a cut. The density-matrix renormalisation group (DMRG) optimises an MPS at cost $prop chi^3$. Explain why the cost grows exponentially with the width $W$ of a cylinder. DMRG energies per site on a width-6 cylinder are $-0.7600 t$ at truncation error $2 times 10^(-5)$ and $-0.7630 t$ at $10^(-5)$ (the truncation error is the discarded weight of the reduced density matrix). Extrapolate linearly to zero truncation error, and compare the size of the extrapolation with the energy differences above. Why can the finite width bias the stripe question?],
  [(2 pts) Benchmarks of this ground state pair DMRG with constrained-path auxiliary-field QMC (AFQMC). AFQMC avoids the sign problem by discarding random walkers whose overlap with a trial wavefunction would change sign. What does this constraint cost? Why does agreement between DMRG and AFQMC carry more weight than a smaller error bar from either one?],
)

#solution("17", height: 1fr)

#pagebreak()
#align(center)[#text(size: 12.5pt, weight: "bold")[Data and formulas]]
#v(6pt)
#[
  #set text(size: 10pt)
  - La#sub[2]CuO#sub[4]: $T_N = 325 "K"$, optical gap $approx 2 "eV"$. One-band Hubbard parameters: $t approx 0.35 "eV"$, $U approx 3.8 "eV" approx 11 t$, giving $J approx 130 "meV"$. Units: $1 "eV" = 11605 "K"$.
  - Large-$U$ Hubbard model at half filling: Heisenberg model with $J = 4t^2 slash U$.
  - Gap equation: $Delta_bold(k) = -(1 slash N) sum_(bold(k)') V_(bold(k) bold(k)') Delta_(bold(k)') tanh(E_(bold(k)') slash 2T) slash 2E_(bold(k)')$, $E_bold(k) = sqrt(xi_bold(k)^2 + |Delta_bold(k)|^2)$. Weak coupling: $2 Delta_0 slash T_c = 3.53$ (s wave), $4.28$ (d wave, maximum gap). $"arsinh" x = ln(x + sqrt(x^2 + 1))$.
  - BKT: $T_"BKT" = (pi slash 2) rho_s (T_"BKT")$, for $F = (rho_s slash 2) integral |nabla theta|^2 d^2 r$.
  - Green's function: $G(bold(k), i omega_n) = [i omega_n + mu - epsilon_bold(k) - Sigma(bold(k), i omega_n)]^(-1)$, $omega_n = (2n + 1) pi T$. Quasiparticle weight $Z = [1 - partial_omega "Re" Sigma(omega)]_(omega = 0)^(-1)$; for a local $Sigma$, $m^* slash m = 1 slash Z$.
  - $binom(16, 8) = 12870$, $binom(20, 10) = 184756$.
]
