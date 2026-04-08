# Verivis

**A living chain of interactive proofs — linking ideas across disciplines through visualization and formal verification.**

---

From the Latin *verus* (truth) and *vis* (to see) — **Verivis** is a template for
transforming dense technical papers into interconnected, interactive visual
explanations backed by machine-checked mathematical proofs.

The goal: build a universal chain of thought where every claim is visualized so it
can be *understood*, verified so it can be *trusted*, and linked so it can be *connected*
to ideas in other fields.

## Philosophy

Academic papers compress years of insight into 10 pages of notation. The knowledge
is correct but locked behind a wall of prerequisites. Meanwhile, blog posts make
ideas accessible but strip out the rigor that makes them trustworthy.

This project sits at the intersection:

- **Interactive visualizations** that let you *see* the math working in real time
- **Formal proofs** (Lean 4 + Mathlib) that machine-check every quantitative claim
- **Numerical verification** that independently validates every constant and bound
- **A chain structure** where each paper links to the concepts it builds on

The first entry in Verivis is **vector quantization** — specifically
[TurboQuant](https://arxiv.org/abs/2504.19874) (Zandieh et al., 2025),
a near-optimal algorithm for compressing high-dimensional vectors in LLMs.

## Live Demo

**[View the interactive visualizations](https://jimothyjohn.github.io/quantization/)**

### TurboQuant — Near-Optimal Vector Quantization

Six interactive sections walking through the paper:

1. **The Rotation Trick** — random rotation makes any vector's coordinates follow a Beta distribution
2. **Lloyd-Max Quantization** — optimal centroid placement on the known distribution
3. **Full Pipeline** — rotate, quantize, rotate back, measure error
4. **The Bias Problem** — MSE-optimal quantizers are biased for inner products
5. **Two-Stage Solution** — MSE + QJL on the residual = unbiased estimator
6. **Distortion Rate** — live computation vs Shannon lower bound

## Proof Suite

Every number in the visualizations is verified two ways:

### Numerical Verification (71/71 passing)

```bash
python3 proofs/scripts/verify_numerical.py
```

No dependencies needed. Checks every constant, bound, gap ratio, benchmark score,
and compression factor from the paper.

### Lean 4 Formal Proofs

```bash
./proofs/scripts/setup.sh
```

Installs Lean 4 via elan (if needed) and builds 25+ machine-checked theorems covering
distortion bounds, gap analysis, unbiasedness of the two-stage estimator, Voronoi
optimality, and the pigeonhole argument for inner product lower bounds.

See [PROOFS.md](PROOFS.md) for the full catalog of what's proved, what's axiomatized,
and why.

## Using This as a Template

The structure is designed to be replicated for any technical paper:

```
docs/                    # GitHub Pages — interactive visualizations
  index.html             # Landing page linking all entries
  signals.html           # Fundamentals visualization
  turboquant.html        # Paper-specific deep dive
proofs/                  # Lean 4 formal verification
  Quantization/          # One module per proof domain
  scripts/
    setup.sh             # Install + build + run
    verify_numerical.py  # Independent numerical checks
todos/                   # Working notes and overviews
  TURBOQUANT.md          # ASCII visual summary of the paper
PROOFS.md                # Detailed writeup of proof coverage
```

To add a new paper to the chain:

1. Create a visual overview in `todos/PAPERNAME.md`
2. Build an interactive HTML visualization in `docs/`
3. Add Lean proof modules in `proofs/`
4. Write numerical verification checks
5. Link it from the landing page

The chain grows as each new paper references and builds on the concepts
visualized by previous entries.

## Project Structure

| Path | Purpose |
|------|---------|
| `docs/index.html` | Landing page (GitHub Pages root) |
| `docs/turboquant.html` | TurboQuant interactive guide |
| `proofs/Quantization/*.lean` | Lean 4 formal proofs |
| `proofs/scripts/setup.sh` | Install Lean + build proofs |
| `proofs/scripts/verify_numerical.py` | 71 numerical checks |
| `todos/TURBOQUANT.md` | ASCII visual overview of the paper |
| `PROOFS.md` | Proof coverage documentation |

## Requirements

- **Visualizations**: Any modern browser (all self-contained HTML, no build step)
- **Numerical verification**: Python 3.6+ (stdlib only)
- **Formal proofs**: macOS or Linux, ~1GB disk for Mathlib cache

## References

- Zandieh, Daliri, Hadian, Mirrokni. *TurboQuant: Online Vector Quantization with Near-optimal Distortion Rate.* arXiv:2504.19874, 2025.
- Shannon. *Coding theorems for a discrete source with a fidelity criterion.* IRE Nat. Conv. Rec, 1959.
- Lloyd. *Least squares quantization in PCM.* IEEE Trans. Information Theory, 1982.
- Zandieh, Daliri, Han. *QJL: 1-bit Quantized JL Transform for KV Cache Quantization with Zero Overhead.* arXiv:2406.03482, 2024.
