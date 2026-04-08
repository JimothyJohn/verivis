# Verivis — Generalization Plan

A roadmap for turning this project from a one-off TurboQuant visualization
into a repeatable framework for any technical paper, across any discipline.

---

## 1. Article Scaffolding System

Right now, adding a new paper means manually creating HTML, Lean files, and
a verification script by hand. The framework needs a structured way to spin
up a new entry.

### 1.1 Article Manifest Format

Define a `manifest.yaml` (or `.json`) per article that declares its metadata,
claims, and structure. Everything else generates from this.

```yaml
id: turboquant
title: "TurboQuant: Online Vector Quantization with Near-optimal Distortion Rate"
authors: [Zandieh, Daliri, Hadian, Mirrokni]
arxiv: "2504.19874"
year: 2025
domain: information-theory
tags: [quantization, llm, kv-cache, vector-search]

depends_on:
  - id: shannon-source-coding
    relationship: "lower bound foundation"
  - id: qjl
    relationship: "1-bit quantizer used in Stage 2"

constants:
  - name: gap_constant
    symbol: "3√π/2"
    value: 2.65868
    context: "Multiplicative gap between TurboQuant MSE and Shannon lower bound"

  - name: shannon_lb
    symbol: "1/4^b"
    formula: "lambda b: 1 / 4**b"
    context: "Information-theoretic lower bound on MSE distortion"

claims:
  - id: thm1_mse_bound
    type: upper_bound
    statement: "D_mse ≤ (3√π/2) / 4^b"
    proof_status: lean_partial  # lean_full | lean_partial | lean_stated | numerical_only
    numerical_checks: [mse_b1, mse_b2, mse_b3, mse_b4]

  - id: thm2_unbiased
    type: equality
    statement: "E[⟨y, x̃⟩] = ⟨y, x⟩"
    proof_status: lean_full

sections:
  - id: rotation
    title: "The Rotation Trick"
    concepts: [random-rotation, beta-distribution, concentration-of-measure]
  - id: lloyd-max
    title: "Optimal Scalar Quantization"
    concepts: [k-means-1d, voronoi, panter-dite]
  # ...
```

### 1.2 Scaffolding CLI

A script (Python or shell) that reads a manifest and generates:

- `docs/{id}.html` — skeleton with section structure, canvas IDs, control patterns
- `proofs/Article_{Id}/` — Lean module stubs with theorem statements from claims
- `proofs/scripts/verify_{id}.py` — numerical check stubs from constants + claims
- `todos/{ID}.md` — overview template with sections pre-filled
- Landing page entry in `docs/index.html`

```bash
./scripts/scaffold.sh --manifest articles/turboquant.yaml
```

This eliminates the copy-paste tax of adding a new paper.

### 1.3 Article Registry

A top-level `articles/` directory with one manifest per paper. The build system
reads all manifests to generate the landing page, dependency graph, and cross-links.

```
articles/
  turboquant.yaml
  qjl.yaml
  shannon-source-coding.yaml
  attention-is-all-you-need.yaml
```

---

## 2. Visualization Component Library

Every article HTML currently builds everything from scratch. Factor out
reusable visualization primitives.

### 2.1 Shared CSS Framework

Extract the current design system into `docs/shared/verivis.css`:

- Color palette (CSS variables)
- Panel, card, control, canvas-box components
- Section layout patterns (head, desc, controls, canvas, metrics, insight)
- Pipeline diagram layout
- Responsive breakpoints
- Grain overlay, font imports

Each article imports this one file and only adds article-specific overrides.

### 2.2 Canvas Drawing Library

Extract into `docs/shared/verivis-canvas.js`:

```javascript
// Bar charts (used in turboquant pipeline stages)
Verivis.barChart(canvas, values, { color, ghost, ghostColor })

// Scatter plots (used in bias visualization)
Verivis.scatter(canvas, points, { idealSlope, fitSlope, axisLabels })

// Distribution curves (used in Lloyd-Max, rotation histogram)
Verivis.distribution(canvas, pdfFn, { bins, overlay, centroids, bounds })

// Line charts with log scale (used in distortion rate)
Verivis.logChart(canvas, series, { xLabel, yLabel, annotations })

// Signal waveforms (used in signals.html)
Verivis.waveform(canvas, signal, { quantized, errorShading, stepped })

// Error bar visualization (total squared error)
Verivis.errorBar(canvas, value, maxValue, { color, label })

// Horizontal bar chart (cosine similarity)
Verivis.hBar(canvas, items, { labelWidth })
```

### 2.3 Interactive Control Primitives

Standardized control widgets that bind to draw functions:

```javascript
Verivis.slider(container, { id, label, min, max, step, value, onChange })
Verivis.toggleGroup(container, { label, options, active, onChange })
Verivis.button(container, { label, onClick })
```

### 2.4 Math Utility Library

Extract into `docs/shared/verivis-math.js`:

- `Verivis.math.mulberry32(seed)` — seeded PRNG
- `Verivis.math.gaussianPair(rng)` — Box-Muller
- `Verivis.math.randomUnitVec(d, rng)` — unit vector generation
- `Verivis.math.randomOrthogonal(d, rng)` — orthogonal matrix via QR
- `Verivis.math.matVec(M, v)`, `matTVec`, `dot`, `vecSub`, `vecAdd`, `vecNorm`
- `Verivis.math.betaPDF(x, d)`, `Verivis.math.normalPDF(x, mu, sigma)`
- `Verivis.math.lloydMax(pdfFn, bits, support)` — generic Lloyd-Max solver
- `Verivis.math.dft(signal, numBins)` — discrete Fourier transform
- `Verivis.math.cosineSim(a, b)` — cosine similarity
- `Verivis.math.logGamma(z)` — Lanczos approximation

These are currently copy-pasted between files.

---

## 3. Proof Framework Generalization

### 3.1 Multi-Article Lean Project

Restructure proofs to support multiple articles in one Lake project:

```
proofs/
  lakefile.lean
  lean-toolchain
  Verivis/
    Common/
      Constants.lean      # Shared: π, e, log, common inequalities
      LinearAlgebra.lean  # Shared: matrix ops, norms, inner products
      Probability.lean    # Shared: expectations, variance, distributions
    TurboQuant/
      Constants.lean
      Rotation.lean
      LloydMax.lean
      QJL.lean
      InnerProduct.lean
      Bounds.lean
    NextPaper/
      ...
```

The `Verivis.Common` module grows as shared infrastructure. Each article
imports what it needs.

### 3.2 Proof Template Generator

Given a claim from the manifest:

```yaml
- id: thm1_mse_bound
  type: upper_bound
  lhs: "D_mse"
  rhs: "(3 * √π / 2) / 4^b"
  variables: { b: "ℕ", hb: "0 < b" }
```

Generate a Lean stub:

```lean
/-- Theorem 1: MSE distortion upper bound -/
theorem thm1_mse_bound (b : ℕ) (hb : 0 < b) :
    D_mse b ≤ 3 * Real.sqrt π / 2 / 4 ^ b := by
  sorry -- TODO: prove
```

### 3.3 Numerical Verification Framework

Replace the monolithic `verify_numerical.py` with a structured test runner:

```python
# proofs/scripts/verify.py
from verivis_verify import Suite, check, check_ineq

turboquant = Suite("TurboQuant")

@turboquant.section("Fundamental Constants")
def test_constants():
    check("Gap constant 3√π/2", 3 * sqrt(pi) / 2, 2.65868, tol=1e-4)
    check("1-bit bias 2/π", 2 / pi, 0.63662, tol=1e-4)

@turboquant.section("Shannon Lower Bounds")
def test_shannon():
    for b in range(1, 7):
        check(f"LB at b={b}", 1 / 4**b, 4**(-b))
```

The framework auto-discovers test suites from all `articles/*/verify.py` files.

### 3.4 Proof Status Dashboard

Auto-generate a status page showing:

| Article | Theorems | Fully Proved | Partial | Axiomatized | Numerical |
|---------|----------|-------------|---------|-------------|-----------|
| TurboQuant | 12 | 8 | 3 | 4 | 71/71 |
| QJL | — | — | — | — | — |

This reads from Lean build output (counting `sorry` vs clean proofs) and
numerical test results.

---

## 4. Cross-Article Linking

### 4.1 Concept Graph

Build a directed graph of concepts across articles:

```
shannon-source-coding
  └── distortion-rate-function
        └── turboquant (uses as lower bound)
              ├── random-rotation → beta-distribution → lloyd-max
              └── qjl (uses for residual quantization)
                    └── johnson-lindenstrauss-lemma

attention-is-all-you-need
  └── kv-cache
        └── turboquant (applies to KV cache compression)
```

### 4.2 Interactive Concept Map Page

A `docs/graph.html` page that visualizes the concept graph:

- Nodes = articles, colored by domain
- Edges = dependency relationships with labels
- Click a node → navigate to that article's visualization
- Hover → show the relationship type

Use a force-directed layout (d3-force or custom canvas implementation
to keep it dependency-free).

### 4.3 Inline Cross-References

Within article visualizations, concepts that appear in other articles
should be clickable links. For example, in TurboQuant Section 6,
"Shannon lower bound" links to a future Shannon source coding entry.

Pattern: `<a class="concept-link" href="shannon.html#distortion-rate">Shannon lower bound</a>`

### 4.4 Shared Theorem Registry

A JSON file listing all proved theorems across all articles:

```json
{
  "theorems": [
    {
      "id": "turboquant.gap_lt_three",
      "statement": "3√π/2 < 3",
      "article": "turboquant",
      "file": "proofs/Verivis/TurboQuant/Constants.lean",
      "status": "proved",
      "used_by": ["turboquant.upper_ge_lower"]
    }
  ]
}
```

This enables querying: "show me all proved bounds involving π"
or "what depends on Shannon's lower bound?"

---

## 5. Build System

### 5.1 Static Site Generator

Replace the manual `docs/` copying with a lightweight build:

```bash
./scripts/build.sh
```

Which:

1. Reads all manifests from `articles/`
2. Generates `docs/index.html` landing page with all article cards
3. Copies/compiles article HTML into `docs/`
4. Generates `docs/graph.html` concept map
5. Generates proof status dashboard
6. Validates all internal links

No heavy dependencies — just shell + Python.

### 5.2 CI Pipeline

GitHub Actions workflow:

```yaml
on: [push, pull_request]
jobs:
  verify:
    steps:
      - run: python3 proofs/scripts/verify.py          # All numerical checks
      - run: ./proofs/scripts/setup.sh --lean           # Build Lean proofs
      - run: ./scripts/build.sh                         # Build site
      - uses: actions/deploy-pages                       # Deploy to GH Pages
```

Every PR runs the full numerical verification suite. Lean proofs build
on merge to main (too slow for every PR).

### 5.3 Link Checker

Validate that:

- All article cards in `docs/index.html` point to existing files
- All `concept-link` hrefs resolve
- All theorem cross-references exist in the registry
- No broken anchor links within pages

---

## 6. Content Pipeline for New Articles

### 6.1 Paper Ingestion Workflow

Standardized steps for adding any paper:

1. **Read the paper** — identify key claims, constants, algorithms
2. **Write the manifest** — `articles/{id}.yaml` with all claims and dependencies
3. **Scaffold** — `./scripts/scaffold.sh --manifest articles/{id}.yaml`
4. **Visual overview** — fill in `todos/{ID}.md` with ASCII diagrams
5. **Interactive viz** — implement the HTML sections (most effort here)
6. **Numerical verification** — fill in check stubs with paper values
7. **Lean proofs** — formalize what's tractable, axiomatize the rest
8. **Cross-link** — update concept graph, add inline references
9. **Review** — run CI, check proof status, deploy

### 6.2 Candidate Papers for the Chain

Papers that build on or connect to TurboQuant, forming a natural chain:

**Direct dependencies (should be next):**

- **Shannon (1959)** — *Coding theorems for a discrete source with a fidelity criterion*
  The foundational lower bound. Visualize rate-distortion theory.

- **QJL (Zandieh et al., 2024)** — *1-bit Quantized JL Transform*
  Already used in Stage 2. Visualize the JL lemma, sign quantization, unbiasedness.

- **Lloyd-Max (1960/1982)** — *Least squares quantization in PCM*
  The scalar quantizer. Visualize iterative convergence, compare to uniform.

**Applications (expanding the graph):**

- **Attention Is All You Need (Vaswani, 2017)** — visualize the KV cache mechanism
  that TurboQuant compresses. Connect to the "why this matters" story.

- **GPTQ (Frantar et al., 2022)** — weight quantization with Hessian information.
  Contrast offline (data-dependent) vs TurboQuant's online approach.

- **SmoothQuant (Xiao et al., 2023)** — activation-aware quantization.
  Different trade-off: modify the model vs compress the cache.

**Cross-discipline connections (the interesting part):**

- **Zador (1964)** — high-resolution VQ theory. Connect to lattice quantization,
  Gersho's conjecture. Pure math angle.

- **Johnson-Lindenstrauss Lemma (1984)** — dimensionality reduction.
  Foundation for QJL. Connects to random projections, compressed sensing.

- **Product Quantization (Jegou et al., 2010)** — the NN search baseline.
  Visualize codebook learning vs TurboQuant's codebook-free approach.

### 6.3 Domain Expansion Targets

The framework isn't limited to quantization or ML. Future chains could cover:

- **Cryptography**: Diffie-Hellman → RSA → elliptic curves → post-quantum
- **Optimization**: gradient descent → Adam → second-order methods → natural gradient
- **Information theory**: entropy → channel capacity → rate-distortion → network information theory
- **Linear algebra**: SVD → PCA → random projections → sketching algorithms
- **Physics ↔ ML**: statistical mechanics → Boltzmann machines → diffusion models

Each chain starts with a foundational paper and builds forward.

---

## 7. Quality of Life Improvements

### 7.1 Dark/Light Theme Toggle

Add a theme toggle to the landing page. The current dark theme is great for
focused reading but a light variant helps with:

- Printing / PDF export
- Embedding in slides or docs
- Accessibility preferences

### 7.2 Guided Tour Mode

For each article visualization, add an optional step-by-step walkthrough:

- Highlights one section at a time
- Auto-sets controls to demonstrate the key insight
- Shows explanatory tooltips
- "Next" button advances through the story

Useful for presentations and first-time visitors who don't know
what to interact with.

### 7.3 Export & Embed

- **Screenshot**: button that captures the current canvas state as PNG
- **Embed code**: generate an iframe snippet for embedding a single section
  in blog posts or slides
- **PDF export**: render the full article (all sections at default settings)
  to a static PDF for offline reading

### 7.4 Mobile Optimization

Current responsive CSS works but the canvases are small on mobile.
Consider:

- Collapsible sections (accordion) instead of vertical scroll
- Swipe between pipeline stages
- Full-width canvases with no side panels
- Touch-friendly sliders (larger thumb targets)

### 7.5 Performance

- **Lazy section rendering**: only draw canvases when they scroll into view
  (IntersectionObserver). Currently all sections render on load.
- **Web Workers for heavy computation**: move Lloyd-Max, matrix operations,
  and the Section 6 distortion rate computation off the main thread.
- **Canvas resolution switching**: use lower DPR on mobile to reduce
  pixel count by 4x.

### 7.6 Accessibility

- Screen reader descriptions for canvas visualizations (aria-label with
  the key insight, not just "canvas")
- Keyboard navigation for toggle buttons and pipeline stages
- High-contrast mode for color vision deficiency
- Reduce-motion support (skip animations)

---

## 8. Community & Contribution

### 8.1 Contribution Guide

`CONTRIBUTING.md` explaining:

- How to claim a paper to work on
- The manifest format and scaffolding workflow
- Visualization style guidelines (match the existing aesthetic)
- Proof standards (what must be proved vs what can be axiomatized)
- Numerical verification requirements (every constant checked)

### 8.2 Article Review Process

Before merging a new article:

1. Manifest reviewed for accuracy against the paper
2. All numerical checks pass
3. Lean proofs build (sorry count documented)
4. Visualization reviewed for clarity and correctness
5. Cross-links validated
6. Mobile responsiveness checked

### 8.3 Issue Templates

GitHub issue templates for:

- "New article request" — propose a paper, explain why it fits the chain
- "Proof improvement" — replace a `sorry` with a real proof
- "Visualization bug" — incorrect rendering or wrong numbers
- "Cross-link suggestion" — connect two existing articles

---

## 9. Priority Order

What to build first, based on impact and effort:

| Priority | Item | Effort | Impact |
|----------|------|--------|--------|
| **P0** | Shared CSS framework (7.1 prerequisite) | S | High — eliminates duplication |
| **P0** | Canvas drawing library | M | High — 3x faster to build new articles |
| **P0** | Math utility library | S | High — already copy-pasted everywhere |
| **P1** | Article manifest format | M | High — defines the contract |
| **P1** | Scaffolding CLI | M | High — removes boilerplate |
| **P1** | Multi-article Lean project structure | S | Medium — needed before 2nd article |
| **P1** | Numerical verification framework | S | Medium — structured test runner |
| **P2** | Second article (QJL or Shannon) | L | Very high — validates the framework |
| **P2** | Cross-article concept graph | M | High — the "chain" part |
| **P2** | CI pipeline | S | Medium — catches regressions |
| **P3** | Landing page auto-generation | S | Low — manual is fine for now |
| **P3** | Guided tour mode | M | Medium — great for presentations |
| **P3** | Proof status dashboard | M | Medium — motivates contributions |
| **P3** | Mobile optimization | M | Medium — grows the audience |
| **P4** | Theme toggle | S | Low — nice to have |
| **P4** | Export/embed | M | Low — niche use case |
| **P4** | Domain expansion beyond ML | L | Very high but long-term |

**S** = small (< 1 day), **M** = medium (2-5 days), **L** = large (1-2 weeks)

---

## 10. Design Principles

Rules to follow as the framework grows:

1. **No build step for viewing** — every HTML file must work when opened directly
   in a browser. No webpack, no npm, no bundlers. Google Fonts is the only CDN.

2. **Proofs are honest** — every `sorry` and `axiom` is documented with why.
   Never claim something is "proved" when it's axiomatized.

3. **Numbers are checked twice** — once in Lean (structural), once in Python
   (computational). Disagreement between the two is a bug.

4. **Each article stands alone** — you should be able to understand any single
   article without reading the others. Cross-links enhance but don't require.

5. **The chain grows forward** — start with foundational papers, build toward
   applications. Don't skip prerequisites.

6. **Aesthetic consistency** — every article should feel like it belongs in the
   same collection. Use the shared design system. Vary color accents per article
   but keep the structural patterns.

7. **Interactivity teaches** — every visualization must have at least one control
   that produces an "aha" moment when you drag it. If a section doesn't need
   interactivity, it should be text, not a canvas.

8. **Correct over pretty** — if a visualization is beautiful but misleading,
   fix the correctness. Never sacrifice mathematical accuracy for aesthetics.
