// Modern Atomic and Optical Physics II
// Based on the Physics 285b lecture notes by M. D. Lukin (notes by L. Childress, 2016),
// Zotero item BBYNHWWY. Coverage: two-level atom, master equation, cavity QED (Ch. 2, 3, 9);
// EIT and slow light (Ch. 4, 5); adiabatic passage and STIRAP (Ch. 7);
// laser cooling and trapped ions (Ch. 8, 10); BEC and Bose-Hubbard (Ch. 11).
// Layout: template.typ (shared by all exams). Answer keys: keys/ (private, git-ignored).
//
// Build: make exams (papers) and make exam-keys (private keys), from the repo root.

#import "template.typ": *
#let keys = load-keys(sys.inputs.at("keys", default: "false") == "true", () => { import "keys/modern-amo-ii.typ": keys; keys })
#let solution = solution-from(keys)
#import "@preview/cetz:0.4.2"

#show: exam.with(
  title: "Modern Atomic and Optical Physics II",
  info: [3 hours · 100 points],
  instructions: [
    Answer all questions. This is a closed-book test. A basic scientific calculator is allowed.
    Constants and formulas are on the last page.
    Parts I and II need no justification.
    In Part III, show your reasoning: most of the credit is for the physics.
    Where an expression shows no $hbar$, we set $hbar = 1$, so frequencies stand for energies.
    The laser detuning is $delta = omega_L - omega_0$ throughout.
  ],
)

#part[(12 points) Part I: True/false questions]
Mark each statement True (T) or False (F). Each question is worth 2 points.

#enum(
  [#tffill() A far-detuned laser beam tuned below the atomic resonance ("red detuned", $delta < 0$) attracts ground-state atoms towards its intensity maximum.
    #solution("1")],
  [#tffill() Sub-Doppler polarization-gradient (Sisyphus) cooling works for an atom with a single, non-degenerate ground state.
    #solution("2")],
  [#tffill() Spontaneous emission can be suppressed by placing the atom inside a closed cavity that has no mode resonant with the transition.
    #solution("3")],
  [#tffill() Collect the resonance fluorescence of a single driven two-level atom into one mode, with no background light. Its intensity correlation function $g^((2))(0) = ⟨a^dagger a^dagger a a⟩ slash ⟨a^dagger a⟩^2$ is zero.
    #solution("4")],
  [#tffill() Evaporative cooling can raise the phase-space density even though it removes most of the atoms.
    #solution("5")],
  [#tffill() The resonant absorption cross-section of an atom is of the order of its geometric size $pi a_0^2$.
    #solution("6")],
)

#part[(18 points) Part II: Fill in the blanks]
Each question is worth 3 points.

#enum(start: 7,
  [The Rb D2 cycling transition has an excited-state lifetime $tau = 26 "ns"$. However strongly it is driven, one atom scatters at most #underscore(60pt) photons per second.
    #solution("7")],
  [A #super[87]Rb atom ($m = 1.443 times 10^(-25) "kg"$) moves at $300 "m/s"$. To stop it with a counter-propagating resonant $780 "nm"$ beam, it must scatter about #underscore(60pt) photons.
    #solution("8")],
  [A two-level atom is driven on resonance in the strong-driving regime $Omega >> gamma$. Its fluorescence spectrum is the Mollow triplet: a central peak at $omega_L$ and two side peaks at $omega_L plus.minus$ #underscore(50pt).
    #solution("9")],
  [For a photon-number state $|n⟩$ with $n >= 1$, the correlation function of Question 4 is $g^((2))(0) =$ #underscore(60pt).
    #solution("10")],
  [A two-level atom (decay rate $gamma$) sits in a far-detuned laser beam, $|delta| >> Omega, gamma$. Its ground state feels a light shift $U$, and it scatters photons at rate $Gamma_"sc"$. In terms of $gamma$ and $delta$, the ratio $hbar Gamma_"sc" slash |U| =$ #underscore(50pt).
    #solution("11")],
  [In a 3D harmonic trap of fixed frequencies, the condensation temperature of an ideal Bose gas scales as $T_c prop N^p$ with the atom number $N$. The exponent is $p =$ #underscore(50pt).
    #solution("12")],
)

#pagebreak()
#part[(70 points) Part III: Problems. Show all your work and justify your answers.]

#problem(13, 14)[*A two-level atom and its electromagnetic environment.* A two-level atom ($|g⟩$, $|e⟩$, transition frequency $omega_0$, dipole matrix element $d$) decays by spontaneous emission at rate $gamma$. Work in the frame rotating at $omega_0$, where the undriven atom has $H = 0$.]

#enum(numbering: "(a)",
  [(4 pts) Use the master equation (formula sheet) with one jump operator $L = sqrt(gamma) sigma$, where $sigma = |g⟩⟨e|$. Derive the equations of motion for $rho_(e e)$ and $rho_(e g)$. Show that the population decay time is $T_1 = 1 slash gamma$ and the coherence decay time is $T_2 = 2 slash gamma$. Now add pure dephasing, with jump operator $L_phi = sqrt(2 gamma_phi) |e⟩⟨e|$. Which of $T_1$, $T_2$ changes, and how? Explain why $T_2 <= 2 T_1$ always.],
  [(4 pts) Fermi's golden rule gives $gamma = omega_0^3 d^2 slash (3 pi epsilon_0 hbar c^3)$. Explain where the factor $omega_0^3$ comes from. The Rb D2 line ($780 "nm"$) has $tau = 26 "ns"$. Estimate the lifetime of an electric-dipole transition with the same $d$ at $6.8 "GHz"$. The real $6.8 "GHz"$ hyperfine transition of #super[87]Rb is a magnetic-dipole transition. Its matrix element is smaller by a factor of order $alpha approx 1 slash 137$. What does this imply for qubits stored in hyperfine levels?],
  [(6 pts) The atom now sits in a resonant, open optical cavity of mode volume $V$ and quality factor $Q$. Photons leave the cavity at the energy decay rate $kappa = omega_0 slash Q$. The single-photon coupling is $g = d sqrt(omega_0 slash 2 epsilon_0 hbar V)$. "Open" means the atom still decays into free space at rate $gamma$. Conditioned on no photon being lost, the single-excitation amplitudes of $c_(e 0) |e, 0⟩ + c_(g 1) |g, 1⟩$ obey, on resonance,
  $ dot(c)_(e 0) = -(gamma slash 2) c_(e 0) - i g c_(g 1), quad dot(c)_(g 1) = -(kappa slash 2) c_(g 1) - i g c_(e 0). $
  (i) Take the bad-cavity limit $kappa >> g, gamma$. Eliminate the cavity adiabatically ($dot(c)_(g 1) approx 0$). Show that the atom decays at rate $gamma + 4 g^2 slash kappa$. Show that the cavity part, divided by $gamma$, is the Purcell factor $F_P = (3 slash 4 pi^2) Q lambda^3 slash V$.
  (ii) Now set $gamma = kappa = 0$. Find the eigenstates and energies of the Jaynes--Cummings Hamiltonian $H = g(|e, 0⟩⟨g, 1| + |g, 1⟩⟨e, 0|)$. Find $P_e (t)$ for an atom that starts in $|e, 0⟩$. For $g >> kappa, gamma$, at what rate does the envelope of $P_e (t)$ decay? Why does the Wigner--Weisskopf picture (Markovian, exponential decay) fail here?],
)

#solution("13", height: 1fr)

#pagebreak()

#grid(
  columns: (1fr, 4.4cm),
  column-gutter: 12pt,
  [
    #problem(14, 14)[*Electromagnetically induced transparency (EIT).* A gas of $Lambda$ atoms (figure) has atomic density $n_a$ and length $L$. A weak probe $Omega_p$ drives $|1⟩ <-> |3⟩$. A strong control field $Omega_c$ drives $|2⟩ <-> |3⟩$. On resonance, the rotating-frame Hamiltonian is $H = -(Omega_p slash 2)|3⟩⟨1| - (Omega_c slash 2)|3⟩⟨2| + "h.c."$ The excited state decays at rate $gamma$. The ground-state coherence $rho_(12)$ decays at rate $gamma_(12) << gamma$. Without the control field, the probe intensity falls as $e^(-"OD")$. Here $"OD" = n_a sigma_0 L$ is the optical depth and $sigma_0$ is the resonant cross-section.]
  ],
  [
    #align(center)[
      #cetz.canvas(length: 1cm, {
        import cetz.draw: *
        line((0, 0), (1.2, 0), stroke: 1pt)
        line((2.4, 0.4), (3.6, 0.4), stroke: 1pt)
        line((1.2, 3.0), (2.4, 3.0), stroke: 1pt)
        content((0.6, -0.25), text(size: 8.5pt)[$|1⟩$])
        content((3.0, 0.15), text(size: 8.5pt)[$|2⟩$])
        content((1.8, 3.28), text(size: 8.5pt)[$|3⟩$])
        line((0.7, 0.05), (1.5, 2.95), stroke: 0.8pt, mark: (start: ">", end: ">"))
        content((0.62, 1.6), anchor: "east", text(size: 8.5pt)[$Omega_p$])
        line((2.9, 0.45), (2.1, 2.95), stroke: 1.4pt, mark: (start: ">", end: ">"))
        content((2.95, 1.8), anchor: "west", text(size: 8.5pt)[$Omega_c$])
        line((1.8, 2.9), (1.8, 2.2), stroke: (thickness: 0.6pt, dash: "dashed"), mark: (end: ">"))
        content((1.85, 2.45), anchor: "west", text(size: 8pt)[$gamma$])
      })
    ]
  ],
)
#enum(numbering: "(a)",
  [(4 pts) Show that $|D⟩ = (Omega_c |1⟩ - Omega_p |2⟩) slash sqrt(Omega_c^2 + Omega_p^2)$ is an eigenstate of $H$ with no amplitude in $|3⟩$. Explain why an atom in $|D⟩$ neither absorbs nor scatters light. What role does $gamma_(12)$ play?],
  [(4 pts) For a weak probe detuned by $delta$ from $|1⟩ <-> |3⟩$ (control still resonant), linear response gives the probe susceptibility
  $ k chi(delta) = n_a sigma_0 gamma / 2 dot i / (gamma slash 2 - i delta + (Omega_c^2 slash 4) slash (gamma_(12) - i delta)), $
  with the field obeying $partial_z cal(E) = i (k slash 2) chi cal(E)$. The figure below shows $"Im" chi$ (absorption) and $"Re" chi$ (dispersion), control off (dashed) and on (solid). Explain the solid curves near $delta = 0$: the dip in $"Im" chi$, its width, and the slope of $"Re" chi$. The refractive index is $n_r = 1 + "Re" chi slash 2$, and the group velocity is $v_g = c slash (n_r + omega thin d n_r slash d omega)$. Show that for $gamma_(12) -> 0$ and $v_g << c$, $v_g approx Omega_c^2 slash (n_a sigma_0 gamma)$. How does $v_g$ depend on $Omega_c$ and on the density?],
  [(3 pts) A probe pulse of duration $1 thin mu"s"$ enters a medium where $v_g = 17 "m/s"$. How long is the pulse inside the medium? Where is most of its energy? Explain how slowly turning off $Omega_c$ stores the pulse in the atoms. Why must the switching be adiabatic?],
  [(3 pts) Use (b) to write the delay $tau_d = L slash v_g$ in terms of OD. Expand $k "Im" chi$ to order $delta^2$ near $delta = 0$ (with $gamma_(12) -> 0$). Show that the transmission window has width $Delta omega_"EIT" tilde Omega_c^2 slash (gamma sqrt("OD"))$. Show that the number of pulse durations that fit into the delay scales as $sqrt("OD")$, independent of $Omega_c$. What is the key resource for an EIT quantum memory?],
)

#align(center, image("fig/eit_spectrum.svg", width: 10.5cm))

#solution("14", height: 1fr)

#pagebreak()

#problem(15, 14)[*Adiabatic passage.*]

#enum(numbering: "(a)",
  [(6 pts) *Rapid adiabatic passage.* A two-level atom has $H = -delta(t) |e⟩⟨e| + (Omega slash 2)(|e⟩⟨g| + |g⟩⟨e|)$. The Rabi frequency $Omega > 0$ is fixed. The detuning is swept as $delta(t) = alpha t$, with $alpha > 0$, from $t = -infinity$ to $+infinity$. The atom starts in $|g⟩$. Define the mixing angle $theta in [0, pi slash 2]$ by $tan 2 theta = Omega slash delta$. (i) Find the instantaneous eigenvalues $E_plus.minus$ and eigenstates. Show that following the lower state $E_-$ transfers $|g⟩ -> |e⟩$. (ii) Adiabatic following requires $|⟨+|partial_t|-⟩| << E_+ - E_-$. Show that this means $alpha << Omega^2$. (iii) Why is this transfer insensitive to the exact value of $Omega$, unlike a $pi$ pulse?],
  [(4 pts) *STIRAP* (stimulated Raman adiabatic passage). In the $Lambda$ system of Problem 14, with both fields resonant, rename the fields: pump $Omega_P (t)$ on $|1⟩ <-> |3⟩$ and Stokes $Omega_S (t)$ on $|2⟩ <-> |3⟩$. The dark state is $|D⟩ = cos theta |1⟩ - sin theta |2⟩$ with $tan theta = Omega_P slash Omega_S$. Show that the sequence "Stokes first, then pump, with overlap" transfers all population from $|1⟩$ to $|2⟩$. Describe how $P_1$, $P_2$ and $P_3$ evolve in time. Why must the pulses overlap? Why is this order called counter-intuitive?],
  [(4 pts) *Errors from decay.* Non-adiabatic coupling mixes in the bright state. This populates $|3⟩$ with amplitude $|c_3| tilde |dot(theta)| slash Omega$, where $Omega = sqrt(Omega_P^2 + Omega_S^2)$. For a transfer of duration $tau$, estimate the probability of a spontaneous emission from $|3⟩$. Show that efficient STIRAP requires $Omega^2 tau >> gamma$. Compare with the condition for adiabatic following in a closed system, $Omega tau >> 1$. Which is harder to meet when $gamma >> Omega$? Explain physically why.],
)

#solution("15", height: 1fr)

#pagebreak()

#problem(16, 14)[*Cooling atoms and ions.*]

#enum(numbering: "(a)",
  [(4 pts) *Doppler limit.* In 1D optical molasses, two counter-propagating beams have detuning $delta < 0$. Each beam has a low saturation parameter $s = 2 Omega^2 slash gamma^2 << 1$. Treat spontaneous emission as 1D, so each emitted photon kicks the atom by $plus.minus hbar k$. The Langevin description gives a friction force $F = -beta v$ with $beta = -8 hbar k^2 s (delta slash gamma) slash [1 + (2 delta slash gamma)^2]^2$. The momentum diffusion constant, defined by $d⟨p^2⟩ slash d t = 2 D$, is $D = hbar^2 k^2 gamma s slash [1 + (2 delta slash gamma)^2]$. Explain the two physical sources of $D$. Using $k_B T = D slash beta$, find $T(delta)$, its minimum, and the detuning where it occurs. Evaluate the minimum for Rb ($gamma = 2 pi times 6.1 "MHz"$).],
  [(6 pts) *Trapped ion.* A two-level ion sits in a harmonic trap of frequency $nu$. A laser with wave vector $k$ along the trap axis drives it. In the frame rotating at the laser frequency, $H = -delta sigma^dagger sigma + nu a^dagger a + (Omega slash 2)(sigma^dagger e^(i k hat(x)) + "h.c.")$, with $sigma = |g⟩⟨e|$. Here $hat(x) = x_0 (a + a^dagger)$, $x_0 = sqrt(hbar slash 2 m nu)$, and $eta = k x_0$ is the Lamb--Dicke parameter. The ion starts in $|g⟩$. (i) Go to the interaction picture with respect to $-delta sigma^dagger sigma + nu a^dagger a$, and expand to first order in $eta$. Show that there are three resonances, at $delta = 0, plus.minus nu$, with Rabi frequencies $Omega$, $eta sqrt(n) Omega$ and $eta sqrt(n + 1) Omega$. Which is which? (ii) A short, weak probe pulse gives $P_e prop$ (Rabi frequency)#super[2]. Show that for any motional state with mean phonon number $overline(n)$, the red-to-blue sideband ratio is $overline(n) slash (overline(n) + 1)$. The figure shows red- and blue-sideband scans taken with such a pulse after sideband cooling. Estimate $overline(n)$. (iii) Estimate $eta$ for #super[40]Ca#super[+] at $729 "nm"$ with $nu slash 2 pi = 1 "MHz"$.],
  [(4 pts) *Sideband cooling.* The laser is tuned to the red sideband, $delta = -nu$. The mean phonon number obeys $dot(overline(n)) = -(A_- - A_+) overline(n) + A_+$, where $A_-$ ($A_+$) is the rate of transitions that remove (add) a phonon. Find the steady state. Consider only heating by off-resonant excitation of the blue sideband, which is detuned by $2 nu$. Ignore heating from off-resonant carrier excitation followed by photon recoil. An excitation detuned by $Delta$ has the line shape $(gamma slash 2)^2 slash [Delta^2 + (gamma slash 2)^2]$. Show that $overline(n)_"ss" tilde (gamma slash 4 nu)^2$ for $nu >> gamma$. What further condition on $eta$ is needed for ground-state cooling, and why?],
)

#align(center, image("fig/ion_sidebands.svg", width: 7.5cm))

#solution("16", height: 1fr)

#pagebreak()

#problem(17, 14)[*Bose--Einstein condensates and optical lattices.*]

#enum(numbering: "(a)",
  [(4 pts) At low energy, the interaction between two atoms is set by the $s$-wave scattering length $a$. It can be replaced by the pseudopotential $U_0 delta(bold(r))$ with $U_0 = 4 pi hbar^2 a slash m$. Explain why one parameter suffices. Take repulsive interactions ($a > 0$) and an isotropic harmonic trap $V(bold(r)) = m omega^2 r^2 slash 2$. Start from the Gross--Pitaevskii equation $mu psi = [-hbar^2 nabla^2 slash 2m + V(bold(r)) + U_0 |psi|^2] psi$. Find the density profile when the kinetic term is negligible (Thomas--Fermi approximation). Give the cloud radius $R$ in terms of the chemical potential $mu$. Normalizing to $N$ atoms gives $mu = (hbar omega slash 2)(15 N a slash a_"ho")^(2 slash 5)$, with $a_"ho" = sqrt(hbar slash m omega)$. Show that neglecting the kinetic term is justified when $N a slash a_"ho" >> 1$.],
  [(4 pts) *Bogoliubov spectrum.* A uniform condensate of density $n_0$ has the excitation spectrum $epsilon(p) = sqrt(c_s^2 p^2 + (p^2 slash 2m)^2)$, with sound speed $c_s = sqrt(U_0 n_0 slash m)$. Identify the two regimes and the crossover momentum. Use Landau's argument to show that an impurity of mass $M$ moving at speed $v < c_s$ cannot create excitations. Why is an ideal Bose gas not a superfluid? What happens for $a < 0$?],
  [(6 pts) *Optical lattice.* Bosons in a deep 3D cubic lattice of depth $V_0$ are described by the Bose--Hubbard model $H = -J sum_(⟨i j⟩) (b_i^dagger b_j + "h.c.") + (U slash 2) sum_i n_i (n_i - 1)$. Here $J, U > 0$, and each nearest-neighbour pair $⟨i j⟩$ is counted once. Each site holds one localized orbital, the Wannier function. (i) How do $J$ and $U$ depend on $V_0$ (in units of the recoil energy $E_r$), and why? (ii) Take two sites with two atoms. Find the ground state for $U = 0$ and for $J = 0$. Compute the variance of the atom number on the left site in each case. (iii) Now take a large lattice at one atom per site. Describe the superfluid and Mott-insulator ground states: number fluctuations, phase coherence, excitation gap. In a time-of-flight image, the lattice is switched off and the cloud expands freely. The image then shows the initial momentum distribution $n(bold(k)) = |tilde(w)(bold(k))|^2 sum_(i, j) e^(i bold(k) dot (bold(r)_i - bold(r)_j)) ⟨b_i^dagger b_j⟩$, where $tilde(w)$ is the Fourier transform of the Wannier function. The figure shows the two phases. Which is the superfluid? Explain both images.],
)

#align(center, image("fig/time_of_flight.png", width: 7cm))

#solution("17", height: 1fr)

#pagebreak()
#align(center)[#text(size: 12.5pt, weight: "bold")[Useful constants and formulas]]
#v(6pt)
#[
  #set text(size: 10pt)
  $hbar = 1.055 times 10^(-34) "J s"$, $h = 6.626 times 10^(-34) "J s"$, $k_B = 1.381 times 10^(-23) "J/K"$, $c = 2.998 times 10^8 "m/s"$, $epsilon_0 = 8.854 times 10^(-12) "F/m"$, $u = 1.661 times 10^(-27) "kg"$, $a_0 = 5.292 times 10^(-11) "m"$.

  - Detuning: $delta = omega_L - omega_0$ (laser minus atom).
  - Master equation: $dot(rho) = -i[H, rho] + sum_k (L_k rho L_k^dagger - 1/2 {L_k^dagger L_k, rho})$.
  - Two-level steady state: $rho_(e e) = (s slash 2) slash (1 + s + 4 delta^2 slash gamma^2)$, with saturation parameter $s = 2 Omega^2 slash gamma^2$.
  - Propagation of a weak field: $partial_z cal(E) = i (k slash 2) chi cal(E)$; intensity absorption coefficient $k "Im" chi$.
  - Jaynes--Cummings: $H = omega_c a^dagger a + omega_0 sigma^dagger sigma + g(a sigma^dagger + a^dagger sigma)$, $sigma = |g⟩⟨e|$, $omega_c$ the cavity frequency.
  - Photon momentum $hbar k = h slash lambda$; recoil energy $E_r = hbar^2 k^2 slash 2m$.
  - Condensation: $n lambda_"dB"^3 = 2.612$, $lambda_"dB" = h slash sqrt(2 pi m k_B T)$.
]
