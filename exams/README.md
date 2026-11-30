# Exams ("Grill me")

Sources of the exams on the [Grill me](https://www.jinguo-group.science/grill-me/) page.
This folder is the single source of truth: the PDFs in `public/assets/exams/` are built from it.

| File | Exam |
|---|---|
| `neutral-atom-qc.typ` | Atomic Physics for Neutral-Atom Quantum Computing |
| `modern-amo-ii.typ` | Modern Atomic and Optical Physics II |
| `hts-theory.typ` | Theory and Computation of High-Temperature Superconductors |
| `scientific-computing-algorithms.typ` | Scientific Computing I: Algorithms |
| `scientific-computing-engineering.typ` | Scientific Computing II: Engineering |
| `tensor-networks.typ` | Tensor Networks |
| `fugu-numerical-methods.typ` | Numerical Methods behind fugu (cheat sheet: `fugu-numerical-methods-cheatsheet.typ`) |

- `template.typ`: the shared layout (Part I true/false, Part II fill in the blanks, Part III problems).
- `fig/`: figures, computed by `make_figures.py`, `make_scicomp_figures.py`, `make_eng_figures.py` and `make_tn_figures.py`, `make_numerics_figures.py`.
  `make_setup_figure.py` draws the Sr source and needs the device geometry from the motcap-rs repo.
- `keys/`: answer keys, one dictionary per exam keyed by question number. **Git-ignored**, so solutions are never published. Back this folder up privately.

```bash
make exams         # student PDFs -> public/assets/exams/
make exam-keys     # answer-key PDFs -> exams/keys/ (needs exams/keys/*.typ)
make exam-figures  # regenerate figures
```

A question marked `#solution("13")` shows key `"13"` from `keys/<exam>.typ` when built with `--input keys=true`.
Without the key file the student paper still compiles.
