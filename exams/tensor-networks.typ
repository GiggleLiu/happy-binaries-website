// Tensor Networks
// For training students in the group. Key references: the group's lecture note
// (github.com/GiggleLiu/tutorial-tensornetwork, notes/tnet.typ), the group's papers on
// differentiable programming tensor networks (PRX 2019), tropical and generic tensor
// networks (PRL 2021, SIAM J. Sci. Comput. 2023) and contraction-order optimization,
// plus the standard MPS/DMRG literature and symmetric tensors in the TensorKit style.
// Structure, one problem per block:
//   13 einsum and contraction order -> 14 matrix product states
//   -> 15 differentiable and generic tensor networks -> 16 circuits, channels and QEC
//   -> 17 symmetries and tensor categories.
// Conventions: cost of a pairwise contraction = product of the sizes of all distinct indices
// of both tensors; TFIM H = -sum Z Z - g sum X; PTM R_ij = Tr(P_i E(P_j)) / 2.
// Figures: fig/make_tn_figures.py. Layout: template.typ. Answer keys: keys/ (private).
//
// Build: make exams (papers) and make exam-keys (private keys), from the repo root.

#import "template.typ": *
#let keys = load-keys(sys.inputs.at("keys", default: "false") == "true", () => { import "keys/tensor-networks.typ": keys; keys })
#let solution = solution-from(keys)

#show: exam.with(
  title: "Tensor Networks",
  info: [3 hours · 100 points],
  instructions: [
    Answer all questions. This is a closed-book test; a calculator is allowed.
    Parts I and II need no justification.
    In Part III, show your reasoning: most of the credit is for the idea, not the arithmetic.
    Logarithms are natural. Unless stated otherwise, every index of a tensor network has dimension $chi$.
  ],
)

#part[(12 points) Part I: True/false questions]
Mark each statement True (T) or False (F). Each question is worth 2 points.

#enum(
  [#tffill() Slicing $k$ bonds of dimension 2 splits a contraction into $2^k$ independent smaller contractions whose results are summed. It lowers the peak memory and never increases the total number of operations.
    #solution("1")],
  [#tffill() If every tensor in a network has nonnegative entries, there is no sign problem, so the network can always be contracted exactly in time polynomial in the number of tensors.
    #solution("2")],
  [#tffill() The left-canonical form of an MPS is unique: two left-canonical MPS of the same state with the same minimal bond dimensions have identical tensors.
    #solution("3")],
  [#tffill() Consider a local Hamiltonian on an open chain of $N$ sites, with bounded local terms, a unique ground state and a gap bounded below by a constant independent of $N$. Its ground state can be approximated to fidelity $1 - epsilon$ by an MPS whose bond dimension grows only polynomially in $N$ and $1 slash epsilon$.
    #solution("4")],
  [#tffill() Reverse-mode automatic differentiation gives the gradient of a real scalar loss with respect to all input tensors of a contraction in a number of operations bounded by a small constant times that of the forward contraction, however many inputs there are.
    #solution("5")],
  [#tffill() Exchanging two legs of a bosonic tensor is a transpose of the array. In a fermionic ($bb(Z)_2$-graded) tensor network, exchanging two adjacent legs also multiplies by $-1$ every block in which both legs carry odd parity.
    #solution("6")],
)

#part[(18 points) Part II: Fill in the blanks]
Each question is worth 3 points.

#enum(start: 7,
  [In the bulk of a long open chain, the minimal MPO bond dimension of the transverse-field Ising Hamiltonian $H = -sum_i Z_i Z_(i+1) - g sum_i X_i$ is #underscore(40pt). For the Heisenberg chain $H = sum_i bold(S)_i dot bold(S)_(i+1)$ it is #underscore(40pt).
    #solution("7")],
  [Across a cut into $k$ and $N - k$ qubits ($1 <= k < N$), the Schmidt rank of the GHZ state $(|0 dots 0⟩ + |1 dots 1⟩) slash sqrt(2)$ is #underscore(40pt). For the $W$ state $(|1 0 dots 0⟩ + |0 1 dots 0⟩ + dots + |0 dots 0 1⟩) slash sqrt(N)$ it is #underscore(40pt).
    #solution("8")],
  [A rank-$chi$ real $n times n$ matrix is written as $M = A B$ with $A$ of size $n times chi$ and $B$ of size $chi times n$. This uses $2 n chi$ numbers, but the set of such matrices has dimension #underscore(60pt). An open MPS with $N$ sites, physical dimension $d$ and all $N - 1$ bonds of dimension $chi <= d$ has, in the same sense, #underscore(60pt) redundant parameters.
    #solution("9")],
  [An MPS of bond dimension $chi$ has half-chain entanglement entropy at most #underscore(50pt). For the critical transverse-field Ising chain (central charge $c = 1 slash 2$) with open ends, this bound alone forces $chi$ to grow at least as $N^p$ with $p =$ #underscore(40pt).
    #solution("10")],
  [The norm $⟨psi|psi⟩$ of an open MPS ($N$ sites, physical dimension $d$, bond dimension $chi$) is contracted rung by rung from the left in the best pairwise order. The total cost scales as $O(N dot$ #underscore(50pt)$)$. Contracting all ket tensors first instead creates an intermediate with #underscore(50pt) entries.
    #solution("11")],
  [Fibonacci anyons have one nontrivial particle $tau$ with $tau times tau = 1 + tau$. Six $tau$ anyons can fuse to the vacuum in #underscore(40pt) linearly independent ways, and to a single $tau$ in #underscore(40pt) ways.
    #solution("12")],
)

#pagebreak()
#part[(70 points) Part III: Problems. Show all your work and justify your answers.]

#problem(13, 14)[*Einsum and contraction order.* A tensor network is a set of tensors with labelled indices. Indices shared by two tensors are summed; open indices form the output. The figure shows the network `ij,jkl,km,lmn->in`.]

#with-figure([
#enum(numbering: "(a)",
  [(4 pts) Write the output $T_(i n)$ as an explicit sum. The cost of one pairwise contraction is the product of the sizes of all distinct indices of both tensors. Find the total cost and the number of entries of the largest intermediate for the orders $((A B) C) D$ and $((C D) B) A$. Which pairs should never be contracted first, and why?],
  [(4 pts) Any contraction order is a binary tree whose leaves are the tensors. Explain why exhaustive search over trees is hopeless for a network of 500 tensors. Name one heuristic used in practice and describe it in one or two sentences. The optimal largest intermediate of a network is governed by a graph quantity: which one?],
  [(3 pts) For the $L times L$ grid with bond dimension $chi$, argue that every contraction order has an intermediate with at least $chi^L$ entries, up to constant factors in the exponent. Hint: follow the moment when half the tensors have been absorbed.],
  [(3 pts) The intermediate of (c) does not fit in memory. Explain how slicing $s$ bonds lowers the peak memory, what it does to the total operation count, and why the sliced contractions run well on many GPUs.],
)
], image("fig/tn_network.svg", width: 5.2cm), width: 5.4cm)

#solution("13", height: 1fr)

#pagebreak()

#problem(14, 14)[*Matrix product states.* An MPS of $N$ sites, physical dimension $d$ and bond dimension $chi$ writes $psi_(s_1 dots s_N) = A^(s_1)_1 A^(s_2)_2 dots A^(s_N)_N$ where $A^(s)_k$ is a $chi_(k-1) times chi_k$ matrix, $chi_0 = chi_N = 1$ and $chi_k <= chi$. The figure shows the ground state of the transverse-field Ising chain $H = -sum_i Z_i Z_(i+1) - g sum_i X_i$ with $N = 16$ open sites, computed exactly at two values of $g$: the Schmidt weights $s_alpha^2$ at the middle cut (left) and the entanglement entropy $S(ell) = -sum_alpha s_alpha^2 ln s_alpha^2$ at every cut (right).]

#align(center, image("fig/tn_tfim_spectra.svg", width: 12cm))

#enum(numbering: "(a)",
  [(3 pts) State the left-canonical condition on $A_k$ as an equation and draw it as a diagram. In mixed-canonical form, sites $1 dots k$ are left-canonical, sites $k + 1 dots N$ are right-canonical, and a centre matrix $C$ sits on bond $k$. Why are the singular values of $C$ the Schmidt coefficients of that cut?],
  [(4 pts) Show that truncating the centre to its $chi$ largest singular values gives a state $psi_chi$ with $norm(psi - psi_chi)^2 = epsilon = sum_(alpha > chi) s_alpha^2$ (fidelity $1 - epsilon$ after normalizing), and that no state of bond dimension $chi$ on that cut does better. One curve is $g = 1$ (the critical point) and the other is $g = 3$. Which is which? Using the left panel, estimate the $chi$ needed for $epsilon < 10^(-10)$ in each case.],
  [(4 pts) Time-evolving block decimation (TEBD) splits $H$ into even and odd bonds. Write the first-order Trotter step and state the order of its error per unit time. How is a two-site gate applied to an MPS, and what does each application cost in $chi$ and $d$? Why does imaginary-time evolution $e^(-tau H)|psi⟩$, renormalized as it goes, project onto the ground state, and what must hold for $|psi⟩$?],
  [(3 pts) DMRG minimizes $⟨psi|H|psi⟩ slash ⟨psi|psi⟩$ over the MPS one or two sites at a time. Each local step is an eigenvalue problem: for which matrix, and why is a Lanczos solver used rather than full diagonalization? Ground states in two dimensions obey an area law $S tilde W$ on a cylinder of width $W$. How must $chi$ scale with $W$?],
)

#solution("14", height: 1fr)

#pagebreak()

#problem(15, 14)[*Differentiable and generic tensor networks.* Contraction uses only multiplication and addition. Programs built from it can be differentiated, and the two operations can be replaced by those of another semiring.]

#enum(numbering: "(a)",
  [(4 pts) Let $C = A B$, i.e. `ij,jk->ik`, for real matrices $A$ and $B$, and let $cal(L)$ be a real scalar computed from $C$. Derive $overline(A) = partial cal(L) slash partial A$ and $overline(B)$ from $overline(C)$, and write both as einsums. State the general rule for the adjoint of one input of an einsum. What must reverse mode keep in memory, and how does checkpointing reduce it?],
  [(4 pts) The backward rule of the symmetric eigendecomposition $A = U Lambda U^T$ contains $F_(i j) = 1 slash (lambda_j - lambda_i)$ for $i != j$. When does it blow up? Fixed-point methods such as the corner-transfer-matrix renormalization group (CTMRG) run such decompositions inside an iteration $x_(t+1) = f(x_t, theta)$ until a fixed point $x^* = f(x^*, theta)$. Derive $d x^* slash d theta$ by implicit differentiation. Compare its memory cost with differentiating through all the unrolled iterations.],
  [(6 pts) An independent set of a graph is a set of vertices with no edge inside it. Give each vertex a variable $x_v in \{0, 1\}$, a vertex tensor $W_v = (1, w_v)$ and each edge a matrix $B = mat(1, 1; 1, 0)$, indexed by the two endpoint variables. The network is $sum_(\{x_v\}) product_v W_v (x_v) product_((u, v) in E) B(x_u, x_v)$; a vertex variable is shared by all tensors that touch it. (i) What does the ordinary contraction compute when all $w_v = z$, a formal variable? Do it for the "house" graph in the figure. (ii) Now use tropical numbers, with $W_v = (0, w_v)$ and $B = mat(0, 0; 0, -infinity)$. What does the contraction return? Call it $E_"max" (w)$ and give its value for the house graph with all $w_v = 1$. (iii) Show that $partial E_"max" slash partial w_v$ is the value of $x_v$ in the optimal set, when that set is unique. (iv) Rydberg atoms in tweezers cannot both be excited within the blockade radius. Explain how this physics, at positive detuning, relates to (ii).],
)
#align(center, image("fig/tn_house.svg", width: 2.2cm))

#solution("15", height: 1fr)

#pagebreak()

#problem(16, 14)[*Quantum circuits, channels and error correction.* Quantum states, gates, channels and the decoding of codes are all tensor networks.]

#with-figure([
#enum(numbering: "(a)",
  [(3 pts) Write the amplitude $⟨x|U|0^n⟩$ of an $n$-qubit circuit as a closed tensor network: what are its tensors? Why can a single amplitude be far cheaper than the full state vector? Draw the network of an expectation value $⟨psi|O|psi⟩$.],
  [(4 pts) Amplitude damping has Kraus operators $K_0 = mat(1, 0; 0, sqrt(1 - gamma))$ and $K_1 = mat(0, sqrt(gamma); 0, 0)$. Check that the channel preserves trace. Compute its Pauli transfer matrix $R_(i j) = tr(P_i cal(E)(P_j)) slash 2$, with $P in (I, X, Y, Z)$. Which entry shows that the channel is not unital, and what does it do physically?],
  [(7 pts) The figure shows the rotated $d = 3$ surface code: 9 data qubits, four $Z$-type checks $Z_"a" dots Z_"d"$ (blue) and four $X$-type checks $X_"a" dots X_"d"$ (red). (i) Count the independent stabilizers and the logical qubits. Why does each check commute with every check of the other type? (ii) $X$ errors hit qubits 1 and 4 (filled). Explain why only the circled check $Z_"c"$ flags, and why $Z_"a"$ does not. Find a minimum-weight correction and the net operator after correcting. Did decoding succeed? (iii) Maximum-likelihood decoding instead compares the total probability of each logical class, $P(L | s) prop sum_(S in cal(S)) P(E_0 L S)$, a sum over the stabilizer group. Why is it better than choosing the single most likely error? Why is this sum a tensor-network contraction? For depolarizing noise, why does one need approximate (boundary-MPS) contraction at large $d$?],
)
], image("fig/tn_surface_code.svg", width: 4.4cm), width: 4.6cm)

#solution("16", height: 1fr)

#pagebreak()

#problem(17, 14)[*Symmetries and tensor categories.* A tensor that commutes with a symmetry is block sparse. For non-abelian symmetries and anyons, each block is labelled by a fusion tree.]

#enum(numbering: "(a)",
  [(4 pts) In the XXZ chain the total $S^z$ is conserved. Let $h$ be the two-site XXZ bond operator. Show which entries of the gate $e^(-i h delta t)$ can be nonzero in the basis $(arrow.t arrow.t, arrow.t arrow.b, arrow.b arrow.t, arrow.b arrow.b)$, and give the block sizes. For an MPS tensor $A^s_(alpha beta)$ with charge $q_alpha$ flowing in on the left bond, $q_s$ in on the physical leg and $q_beta$ out on the right bond, state the selection rule. A bond of $chi = 300$ splits into three sectors of size 100. By what factor does block structure speed up its SVD?],
  [(5 pts) For SU(2), the Wigner–Eckart theorem factorizes an invariant tensor into a reduced tensor times Clebsch–Gordan coefficients. (i) How many independent SU(2)-invariant tensors have four spin-$1 slash 2$ legs? (ii) Show that $bold(S)_1 dot bold(S)_2$ ($hbar = 1$) on two spin-$1 slash 2$ sites is fixed by two numbers, and give them. (iii) A bond space has multiplicities $m_0 = 50$, $m_1 = 50$ and $m_2 = 20$ for spins $j = 0, 1, 2$. Give its dimension. For an SU(2)-invariant square matrix acting on this space, give the number of entries actually stored and estimate the speedup of its SVD.],
  [(5 pts) The figure shows an F-move, the change of basis between two fusion trees with the same outer legs. (i) Why is a leg permutation of a non-abelian symmetric tensor not just a transpose of its blocks? (ii) For Fibonacci anyons, $F^(tau tau tau)_tau = mat(phi^(-1), phi^(-1 slash 2); phi^(-1 slash 2), -phi^(-1))$ with $phi = (1 + sqrt(5)) slash 2$. Show that it is unitary and equal to its own inverse. (iii) Why is this framework, with F-symbols for recoupling and R-symbols for braiding, useful for anyonic chains and topological phases? Which of the two matters for fermionic PEPS in two dimensions?],
)
#align(center, image("fig/tn_fmove.svg", width: 8cm))

#solution("17", height: 1fr)
