// Atomic Physics for Neutral-Atom Quantum Computing
// Layout: template.typ (shared by all exams). Answer keys: keys/ (private, git-ignored).
// Structure follows the textbook sequence, one problem per chapter:
//   13 atom-light interaction (Foot ch. on two-level atoms and light shifts)
//   -> 14 laser cooling and trapping (Foot; Metcalf & van der Straten)
//   -> 15 Rydberg atoms -> 16 Rydberg blockade and gates (Saffman, Walker & Molmer, RMP 2010)
//   -> 17 coherence and measurement. Parts I and II follow roughly the same order.
//
// Figure: fig/setup_side_view.svg from fig/make_setup_figure.py (device geometry of the motcap
// tutorial, only the parts Problem 14 uses, labelled by name).
//
// Build: make exams (papers) and make exam-keys (private keys), from the repo root.

#import "template.typ": *
#let keys = load-keys(sys.inputs.at("keys", default: "false") == "true", () => { import "keys/neutral-atom-qc.typ": keys; keys })
#let solution = solution-from(keys)

#show: exam.with(
  title: "Atomic Physics for Neutral-Atom Quantum Computing",
  info: [3 hours · 100 points],
  instructions: [
    Answer all questions. This is a closed-book test; a calculator is allowed.
    Constants, atomic data and formulas are on the last page.
    Parts I and II need no justification. In Part II, give two significant figures unless the answer is exact.
    In Part III, show your reasoning; one significant figure is enough for estimates.
    Throughout, $Omega$, $Delta$, $Gamma$, $delta$ and $omega$ are angular frequencies; a frequency in Hz is written as, e.g., $Delta slash 2 pi$.
  ],
)

#part[(12 points) Part I: True/false questions]
Mark each statement True (T) or False (F). Each question is worth 2 points.

#enum(
  [#tffill() A tweezer tuned to the blue of a two-level atom's resonance traps ground-state atoms at its intensity maximum.
    #solution("1")],
  [#tffill() In a red-detuned laser beam, the ground and excited states of a two-level atom are both shifted down in energy.
    #solution("2")],
  [#tffill() The Doppler temperature $T_D$ depends on the wavelength of the cooling light.
    #solution("3")],
  [#tffill() #super[88]Sr can be cooled below its Doppler temperature by polarization-gradient cooling on the $461 "nm"$ blue line.
    #solution("4")],
  [#tffill() An atom excited to a Rydberg state stays trapped at the focus of an $850 "nm"$ tweezer, like a ground-state atom.
    #solution("5")],
  [#tffill() Estimating a probability $P_1 approx 1 slash 2$ to a statistical uncertainty of $0.01$ takes about 2500 repetitions of the experiment.
    #solution("6")],
)

#part[(18 points) Part II: Fill in the blanks]
Each question is worth 3 points.

#enum(start: 7,
  [An atom moves at $1 "m/s"$ toward a $461 "nm"$ laser beam. In the atom's frame, the laser frequency is shifted by #underscore(60pt) MHz (give the sign).
    #solution("7")],
  [The Doppler temperature of the #super[88]Sr blue line is $T_D =$ #underscore(60pt) mK.
    #solution("8")],
  [A two-level atom on the Rb D2 line is driven at saturation parameter $s = 3$. As the laser frequency is scanned, the scattering rate has a full width at half maximum of #underscore(60pt) MHz.
    #solution("9")],
  [The binding energy of the Rb $70S$ state is $|E_(70)| slash h =$ #underscore(60pt) GHz.
    #solution("10")],
  [At a Förster resonance, two dipole-coupled pair states of Rydberg atoms are degenerate. The interaction then scales with distance as $1 slash R^k$ with $k =$ #underscore(40pt).
    #solution("11")],
  [An atom emits photons isotropically. An imaging lens with numerical aperture $"NA" = 0.5$ collects a fraction #underscore(60pt) of them.
    #solution("12")],
)

#pagebreak()
#part[(70 points) Part III: Problems. Show all your work and justify your answers.]

#problem(13, 14)[*Atom--light interaction.* An atom with levels $|g⟩$, $|e⟩$ is driven by a laser with Rabi frequency $Omega$ and detuning $Delta = omega_L - omega_0$. In the rotating frame, $H = -hbar Delta |e⟩⟨e| + (hbar Omega slash 2)(|e⟩⟨g| + |g⟩⟨e|)$.]

#enum(numbering: "(a)",
  [(4 pts) Starting from $|g⟩$, show that $P_e (t) = (Omega^2 slash Omega'^2) sin^2(Omega' t slash 2)$ with $Omega' = sqrt(Omega^2 + Delta^2)$. A $pi$ pulse ($t = pi slash Omega$) is calibrated on resonance. Show that the transfer error is second order both in a small relative error $epsilon$ of $Omega$ and in a small detuning $Delta slash Omega$. Why second order?],
  [(4 pts) Far from resonance ($|Delta| >> Omega, Gamma$), the ground state has light shift $U = hbar Omega^2 slash 4 Delta$. Use the scattering rate on the last page to show that $R_"sc" approx Gamma Omega^2 slash 4 Delta^2$ and $hbar R_"sc" slash U_0 = Gamma slash |Delta|$, where $U_0 = |U|$ is the trap depth. Estimate $R_"sc"$ for #super[87]Rb in an $850 "nm"$ tweezer with $U_0 slash h = 20.8 "MHz"$. Treat the atom as two-level on the D2 line.],
  [(3 pts) The tweezer is a Gaussian beam with waist $w_0$, so $U(r, z) = -U_0 I(r, z) slash I_0$. Expand to second order in $r$ and $z$ to find the radial and axial trap frequencies $omega_r$ and $omega_z$. Show that $omega_z slash omega_r = lambda slash (sqrt(2) pi w_0)$ and evaluate it for $w_0 = 1 mu"m"$, $lambda = 850 "nm"$. Why does a hot atom oscillate at lower frequencies?],
  [(3 pts) The qubit states $|0⟩$, $|1⟩$ are hyperfine levels split by $omega_"hf"$. They are detuned from the excited state by $Delta$ and $Delta + omega_"hf"$; assume both couple with the same $Omega$. Show that their light shifts differ by $hbar delta_0 approx U_0 omega_"hf" slash |Delta|$. Estimate $delta_0 slash 2 pi$ for the trap of part (b). Why does $delta_0$ matter for the qubit?],
)

#solution("13", height: 1fr)

#pagebreak()

#problem(14, 14)[*Laser cooling and trapping.* The figure shows a typical #super[88]Sr cold-atom source. Atoms rise from the oven and are slowed by the downward slower beam before they reach the 2D MOT, 7 cm above the oven. The push beam then sends them through a 2 mm tube and over a 43 cm flight into the 3D MOT. The flight is drawn shortened.]

#figure(
  image("fig/setup_side_view.svg", width: 92%),
  numbering: none,
)

#enum(numbering: "(a)",
  [(4 pts) Two counter-propagating beams, each with detuning $Delta < 0$ and saturation $s << 1$, act on an atom of velocity $v$. Write the total force as the sum of two scattering forces, each Lorentzian in the Doppler-shifted detuning. Show that it is linear in $v$ near $v = 0$ and estimate the capture velocity. What do you gain and lose by making $|Delta|$ larger?],
  [(5 pts) The largest radiation-pressure deceleration is $a_max = hbar k Gamma slash 2 m$. Estimate it for the Sr blue line, in units of $g$. Find the minimum stopping distance of a $300 "m/s"$ atom and compare it with the 7 cm. What must be added so that the atom stays resonant while it slows? The push beam launches atoms horizontally at $20 "m/s"$. How far do they fall during the 43 cm flight? Why does gravity matter there but not during slowing?],
)
#with-figure(
  enum(numbering: "(a)", start: 3,
    [(5 pts) The image shows one loading attempt of a $10 times 10$ tweezer array from the 3D MOT. Estimate the filling fraction and explain its value. The atoms are then rearranged into $N$ target sites. This needs about $N slash 2$ moves, each failing with probability $epsilon$. Background-gas collisions also remove each atom at rate $1 slash tau_"vac"$ during the sequence time $t$. Write the probability $P$ of a defect-free array. For $P gt.tilde 1 slash e$ with $t = 0.1 "s"$, what do $epsilon$ and $tau_"vac"$ need as $N$ grows to $10^4$? Name one strategy that relaxes these requirements.],
  ),
  image("fig/tweezer_array.png", width: 3.6cm),
  width: 3.8cm,
)

#solution("14", height: 1fr)

#pagebreak()

#problem(15, 14)[*Rydberg atoms.* #super[87]Rb is excited from $5S_(1 slash 2)$ to an $n S$ Rydberg state through the intermediate state $6P_(3 slash 2)$, which decays at rate $Gamma_e = 1 slash tau_(6P)$. The lasers at 420 nm (Rabi frequency $Omega_1$) and 1013 nm ($Omega_2$) are detuned by $Delta$ from $6P_(3 slash 2)$.]

#enum(numbering: "(a)",
  [(4 pts) Give the scaling with $n^*$ of the binding energy, the orbit radius, the dipole moment between neighbouring Rydberg states, and the radiative lifetime, with a one-line reason for each. Use second-order perturbation theory to show that $C_6 prop (n^*)^11$.],
  [(4 pts) The effective Rabi frequency is $Omega_"eff" = Omega_1 Omega_2 slash 2 Delta$, and the mean $6P$ population is $(Omega_1^2 + Omega_2^2) slash 8 Delta^2$. Find the probability of scattering a photon from $6P$ during a $pi$ pulse, as a function of $Delta$ and $Omega_1 slash Omega_2$. Which ratio is best? What prevents making $|Delta|$ arbitrarily large?],
  [(3 pts) Higher $n$ gives stronger interactions but more sensitivity to stray electric fields (polarisability $prop (n^*)^7$). At room temperature, blackbody radiation also drives transitions to neighbouring Rydberg states. By what factor does the stray-field Stark shift grow from $n = 70$ to $n = 100$? Why does the room-temperature lifetime grow more slowly with $n$ than the radiative lifetime? Why do experiments mostly use $n approx 50$--$80$?],
  [(3 pts) The blockade radius is defined by $C_6 slash R_b^6 = hbar Omega_"eff"$. Evaluate it for $70S$ with $Omega_"eff" slash 2 pi = 2 "MHz"$. By what factor must $Omega_"eff"$ change to halve $R_b$, and, at fixed $Delta$, how much more laser power does that take? What does this imply for how $R_b$ is set in practice?],
)

#solution("15", height: 1fr)

#pagebreak()

#problem(16, 14)[*Rydberg blockade and entangling gates.* Two atoms are each driven resonantly $|1⟩ <-> |r⟩$ with Rabi frequency $Omega$; the state $|0⟩$ is not coupled. When both atoms are in $|r⟩$ the energy is raised by $V = C_6 slash R^6$.]

#enum(numbering: "(a)",
  [(5 pts) For input $|11⟩$, write $H$ in the basis $\{|11⟩, |W⟩, |r r⟩\}$ with $|W⟩ = (|1 r⟩ + |r 1⟩) slash sqrt(2)$. Show that $|11⟩ <-> |W⟩$ couples with matrix element $hbar sqrt(2) Omega slash 2$, and that the antisymmetric state $(|1 r⟩ - |r 1⟩) slash sqrt(2)$ is not coupled. For $V >> hbar Omega$, at what frequency does the pair oscillate? Check your answer against the data in the figure below. Estimate the largest population of $|r r⟩$.],
  [(3 pts) *Jaksch protocol*: a $pi$ pulse on the control atom, a $2 pi$ pulse on the target, and a second $pi$ pulse on the control with the same laser phase. Assume $V >> hbar Omega$. A resonant $2 pi$ rotation returns a state with a sign $-1$. Find the sign ($plus.minus 1$) acquired by $|00⟩$, $|01⟩$, $|10⟩$, $|11⟩$ (control first). Show that the gate equals the controlled-Z gate, $"CZ" = "diag"(1, 1, 1, -1)$, up to single-qubit $Z = "diag"(1, -1)$ gates. Where exactly is the blockade used?],
  [(6 pts) *Error budget.* Rydberg decay gives an error $epsilon_d = A slash (Omega tau)$, and imperfect blockade gives $epsilon_b = B hbar^2 Omega^2 slash V^2$, where $A$, $B$ are constants of order one and $tau$ is the Rydberg lifetime. Explain the physical origin of each scaling. Find the optimal $Omega$ and show that the minimum error scales as $(hbar slash V tau)^(2 slash 3)$. Evaluate it for $A = B = 1$, $tau = 150 mu"s"$, $V slash h = 100 "MHz"$. Which helps more: doubling $V$ or doubling $tau$? By what factor is the error multiplied?],
)

#align(center, image("fig/blockade_rabi.svg", width: 7.5cm))

#solution("16", height: 1fr)

#pagebreak()

#problem(17, 14)[*Coherence and measurement.* The qubit is stored in two hyperfine ground states of #super[87]Rb, $|0⟩$ and $|1⟩$, in the tweezer of Problem 13. A Ramsey sequence ($pi slash 2$ pulse, wait $T$, $pi slash 2$ pulse) with detuning $delta$ gives $P_1 = (1 + cos delta T) slash 2$.]

#enum(numbering: "(a)",
  [(6 pts) *Thermal dephasing.* Atoms at temperature $T_a$ sample different trap intensities, so their qubit frequencies differ. Model $delta$ as Gaussian with mean $macron(delta)$ and standard deviation $sigma approx delta_0 k_B T_a slash U_0$ ($delta_0$ from Problem 13(d)). Show that $⟨P_1⟩ = [1 + C(T) cos macron(delta) T] slash 2$ with contrast $C(T) = e^(-sigma^2 T^2 slash 2)$. Evaluate $T_2^*$, defined by $C = 1 slash e$, for $delta_0 slash 2 pi = 5 "kHz"$, $U_0 slash k_B = 1 "mK"$, $T_a = 20 mu"K"$. The figure below shows a Ramsey signal from a hotter sample in the same trap. Read off $T_2^*$ and $macron(delta) slash 2 pi$, and estimate the sample temperature. If the trap is lowered adiabatically to $U_0 slash 4$ before the sequence, does $T_2^*$ get longer or shorter, and by what factor?],
  [(4 pts) *Spin echo.* A $pi$ pulse at $T slash 2$ reverses the sign of the phase accumulated afterwards. For frequency noise $delta(t)$ with correlation time $tau_c$, explain when the echo removes it and when it does not. In a tweezer array, the echo extends the coherence from milliseconds to hundreds of milliseconds. What does this tell you about the dominant noise? How would you suppress faster noise?],
  [(4 pts) *Readout.* Each scattered $780 "nm"$ photon heats the atom by about $2 E_r$. Find $E_r slash k_B$, and the number of photons that would heat an uncooled atom out of a $1 "mK"$ trap. Detecting 100 photons with $2%$ total efficiency needs how many scattered photons? Is cooling during imaging required? Error correction images some atoms in the middle of a computation while their neighbours must keep their state. Why can the imaging light harm a neighbour? Give one remedy.],
)

#align(center, image("fig/ramsey.svg", width: 7.5cm))

#solution("17", height: 1fr)

#pagebreak()
#align(center)[#text(size: 12.5pt, weight: "bold")[Constants, atomic data and formulas]]
#v(6pt)
#[
  #set text(size: 10pt)
  $h = 6.63 times 10^(-34) "J s"$, $hbar = 1.055 times 10^(-34) "J s"$, $c = 3.00 times 10^8 "m/s"$, $k_B = 1.38 times 10^(-23) "J/K"$, $g = 9.81 "m/s"^2$, $k_B dot 1 "mK" = h dot 20.8 "MHz"$.

  #v(4pt)
  #table(
    columns: (auto, 1fr),
    inset: 4pt,
    stroke: 0.4pt,
    table.cell(colspan: 2)[*#super[87]Rb*, $m = 1.44 times 10^(-25) "kg"$],
    [D2 line $5S_(1 slash 2) -> 5P_(3 slash 2)$], [$lambda = 780 "nm"$, $Gamma slash 2 pi = 6.1 "MHz"$],
    [$6P_(3 slash 2)$], [lifetime $tau_(6P) = 120 "ns"$],
    [Qubit], [hyperfine splitting $omega_"hf" slash 2 pi = 6.8 "GHz"$],
    [$n S$ series], [quantum defect $delta_S = 3.13$],
    [$70S$], [$C_6 slash h = 860 "GHz" mu"m"^6$; lifetime at 300 K: $150 mu"s"$],
    table.cell(colspan: 2)[*#super[88]Sr*, $m = 1.46 times 10^(-25) "kg"$],
    [Blue line $""^1S_0 -> ""^1P_1$], [$lambda = 461 "nm"$, $Gamma slash 2 pi = 30.2 "MHz"$],
  )

  - Scattering rate: $R_"sc" = (Gamma slash 2) dot s slash (1 + s + 4 Delta^2 slash Gamma^2)$, $s = I slash I_"sat" = 2 Omega^2 slash Gamma^2$.
  - Gaussian beam: $I(r, z) = I_0 [w_0 slash w(z)]^2 e^(-2 r^2 slash w(z)^2)$, $w(z) = w_0 sqrt(1 + z^2 slash z_R^2)$, $z_R = pi w_0^2 slash lambda$.
  - Rydberg energies: $E_n = -h R_infinity c slash (n^*)^2$, $n^* = n - delta_ell$, $R_infinity c = 3.29 times 10^15 "Hz"$.
  - Recoil: $v_r = hbar k slash m$, $E_r = hbar^2 k^2 slash 2m$.
]
