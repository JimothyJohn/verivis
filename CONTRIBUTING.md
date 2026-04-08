# Contributing to Verivis

Verivis turns dense technical papers into interactive, formally verified visual
explanations. Contributions from humans and AI agents are both welcome and
expected — the project is designed to be extended by either.

This guide covers everything you need to know to contribute effectively.

---

## Table of Contents

- [Project Philosophy](#project-philosophy)
- [Types of Contributions](#types-of-contributions)
- [Getting Started](#getting-started)
- [Adding a New Paper](#adding-a-new-paper)
- [Visualization Standards](#visualization-standards)
- [Proof Standards](#proof-standards)
- [Numerical Verification Standards](#numerical-verification-standards)
- [Design System](#design-system)
- [Code Style](#code-style)
- [Pull Request Process](#pull-request-process)
- [For AI Agents](#for-ai-agents)

---

## Project Philosophy

These principles are non-negotiable. Every contribution must respect them:

1. **No build step for viewing.** Every HTML file must work when opened directly
   in a browser. No webpack, no npm, no bundlers. Google Fonts via CDN is the
   only external dependency allowed in the frontend.

2. **Proofs are honest.** Every `sorry` and `axiom` in Lean is documented with
   *why* it exists. Never claim something is "proved" when it's axiomatized.
   See [PROOFS.md](PROOFS.md) for examples of how to document partial proofs.

3. **Numbers are checked twice.** Once in Lean (structural), once in Python
   (computational). If the two disagree, that's a bug — not a rounding issue
   to hand-wave away.

4. **Each article stands alone.** You should be able to understand any single
   entry without reading the others. Cross-links enhance but don't require.

5. **The chain grows forward.** Start with foundational papers, build toward
   applications. Don't skip prerequisites.

6. **Correct over pretty.** If a visualization is beautiful but misleading,
   fix the correctness first. Never sacrifice mathematical accuracy for
   aesthetics.

7. **Interactivity teaches.** Every visualization section must have at least
   one control that produces an "aha" moment when you interact with it. If a
   section doesn't need interactivity, it should be text, not a canvas.

---

## Types of Contributions

### New Paper Entry (large)

Add an entirely new paper to the Verivis chain. This is the highest-impact
contribution and involves visualization, proofs, and numerical verification.
See [Adding a New Paper](#adding-a-new-paper) below.

### Proof Improvement (medium)

Replace a `sorry` in the Lean proofs with a real proof. These are explicitly
cataloged in [PROOFS.md](PROOFS.md) under "Structurally Formalized (with sorry)".
Each one lists exactly *why* the sorry exists and what Mathlib infrastructure
is needed.

### Visualization Enhancement (medium)

Improve an existing interactive section — better explanations, additional
controls, accessibility improvements, mobile responsiveness, or performance
optimization.

### Numerical Check (small)

Add new numerical verification checks for claims in existing papers that
aren't yet covered. Every constant, bound, and benchmark value that appears
in a visualization should have a corresponding check.

### Bug Fix (small)

Fix incorrect numbers, broken interactions, rendering issues, or proof errors.
Mathematical correctness bugs are the highest priority.

### Cross-Link (small)

Connect concepts across existing entries. Add links between papers that
reference shared ideas (e.g., both Shannon and TurboQuant use rate-distortion
theory).

### Design System (small)

Improve `verivis.css`, `verivis-theme.js`, or shared component patterns. All
pages must stay visually consistent, so design changes affect everything.

---

## Getting Started

### Prerequisites

| Component | Requirement | Notes |
|-----------|-------------|-------|
| Visualizations | Any modern browser | All self-contained HTML |
| Numerical verification | Python 3.6+ | stdlib only, no pip install |
| Formal proofs | macOS or Linux | ~1GB disk for Mathlib cache |

### Clone and Verify

```bash
git clone https://github.com/JimothyJohn/quantization.git
cd quantization

# Run numerical checks (instant, no deps)
python3 proofs/scripts/verify_numerical.py

# Build Lean proofs (first run installs Lean via elan, downloads Mathlib)
./proofs/scripts/setup.sh

# View the site
open docs/index.html
```

### Project Structure

```
docs/                          # GitHub Pages — interactive visualizations
  index.html                   # Landing page (Verivis home)
  turboquant.html              # TurboQuant interactive guide
  verivis.css                  # Shared design system (colors, fonts, components)
  verivis-theme.js             # Shared dark/light mode toggle
proofs/                        # Lean 4 formal verification
  Quantization/                # One module per proof domain
    Constants.lean             # Arithmetic: pi, gaps, bias factors
    Rotation.lean              # Orthogonal transforms preserve MSE
    LloydMax.lean              # Scalar quantization optimality
    QJL.lean                   # 1-bit quantization properties
    InnerProduct.lean          # Two-stage unbiasedness
    Bounds.lean                # Distortion bounds
    All.lean                   # Import all modules
  scripts/
    setup.sh                   # Install Lean + build + run
    verify_numerical.py        # 71 independent numerical checks
  lakefile.lean                # Lean 4 build config (Mathlib dependency)
  lean-toolchain               # Lean version pin
todos/                         # Working notes and visual overviews
  TURBOQUANT.md                # ASCII diagram summary of the paper
  TODO.md                      # Generalization roadmap
PROOFS.md                      # Proof coverage documentation
CONTRIBUTING.md                # This file
README.md                      # Project overview
```

---

## Adding a New Paper

This is the most involved contribution. Follow these steps in order.

### Step 1: Choose a Paper

The paper should connect to at least one existing entry in the chain. Strong
candidates form dependency relationships:

- **Direct dependencies of TurboQuant** (highest priority):
  - Shannon (1959) — *Coding theorems for a discrete source with a fidelity
    criterion.* The foundational lower bound.
  - QJL (Zandieh et al., 2024) — *1-bit Quantized JL Transform.* Used in
    TurboQuant's Stage 2.
  - Lloyd-Max (1960/1982) — *Least squares quantization in PCM.* The scalar
    quantizer.

- **Applications** (expanding the graph):
  - Attention Is All You Need (Vaswani, 2017) — the KV cache mechanism that
    TurboQuant compresses.
  - GPTQ, SmoothQuant, etc. — alternative quantization approaches to contrast.

- **Cross-discipline** (the interesting part):
  - Johnson-Lindenstrauss Lemma — foundation for QJL.
  - Product Quantization (Jegou et al., 2010) — the NN search baseline.
  - Zador (1964) — high-resolution VQ theory.

Open an issue with the title "New entry: [Paper Name]" to claim a paper and
discuss scope before starting work.

### Step 2: Create a Visual Overview

Write `todos/PAPERNAME.md` with ASCII diagrams showing the paper's key ideas.
This serves as your implementation plan. See `todos/TURBOQUANT.md` for the
format — it should cover:

- The core problem in one picture
- The algorithm / technique step by step
- Key theorems and constants
- What the interactive sections will demonstrate

### Step 3: Build the Visualization

Create `docs/papername.html`. It must:

- Import the shared design system: `<link rel="stylesheet" href="verivis.css">`
- Import the shared theme toggle: `<script src="verivis-theme.js"></script>`
- Include the theme toggle button:
  `<button class="theme-toggle" id="themeToggle">dark</button>`
- Include a back link to the landing page: `<a class="back" href="index.html">`
- Use numbered sections (`1.`, `2.`, etc.) with Crimson Pro headings
- Have at least one interactive canvas per section
- Use the `C('--c-green')` helper pattern for theme-aware canvas colors
- Hook into theme changes: `window.onThemeChange = function() { redrawAll(); };`
- Work correctly when opened as a local file (no server required)
- Be responsive down to 600px viewport width

Every visualization section should follow this template:

```html
<section class="tq-section" id="sN">
  <div class="section-head">
    <span class="section-num">N.</span>
    <h2 class="section-title">Section Title</h2>
  </div>
  <p class="section-desc">
    One-paragraph explanation of what this section demonstrates.
  </p>
  <div class="ctrl-row">
    <!-- Controls: sliders, buttons, toggles -->
  </div>
  <div class="panel">
    <div class="canvas-box" style="height:220px">
      <canvas id="sNcanvas"></canvas>
    </div>
    <div class="metric-row" id="sNmetrics"></div>
  </div>
  <div class="insight">
    <strong>Key insight:</strong> The one sentence someone should remember.
  </div>
</section>
```

### Step 4: Write Numerical Verification

Add checks to `proofs/scripts/verify_numerical.py` (or create a new script
in the same directory). Every constant, bound, ratio, and benchmark value
that appears in your visualization must have a corresponding check.

Rules:

- Python 3.6+ stdlib only — no numpy, no scipy, no pip dependencies
- Use `math` module for constants and special functions
- Tolerance of 1e-4 for floating-point comparisons is standard
- Group checks by category with clear labels
- Print PASS/FAIL for each check and a summary at the end

### Step 5: Formalize in Lean 4

Create a new module directory: `proofs/Quantization/PaperName/` or add
theorems to existing files if they naturally belong there.

Formalization strategy:

1. **State all theorems first** with `sorry` — getting the types right matters
   most
2. **Prove what's tractable** — arithmetic identities, algebraic
   manipulations, ordering relationships
3. **Axiomatize deep results** — if a theorem requires measure theory or
   probability infrastructure that Mathlib doesn't have, state it as an `axiom`
   with a comment citing the source
4. **Document everything** — update [PROOFS.md](PROOFS.md) with what's proved,
   what's sorry'd, and what's axiomatized

### Step 6: Update the Landing Page

Add your entry to `docs/index.html`:

- New entry card in the Entries section
- New node + edges in the concept graph
- New references in the References section

### Step 7: Update Documentation

- Add your entry to `README.md`'s project structure table and description
- Update `PROOFS.md` if you added any formal proofs
- Make sure `proofs/Quantization/All.lean` imports your new modules

---

## Visualization Standards

### Canvas Drawing

All canvas drawing must be theme-aware. Use the `C()` helper to read CSS
custom properties at draw time:

```javascript
// Read theme-aware colors
function C(name) {
  return getComputedStyle(document.documentElement).getPropertyValue(name).trim();
}

// Use them in draw calls
ctx.strokeStyle = C('--c-blue');
ctx.fillStyle = C('--canvas-text');
```

Available canvas color tokens:

| Token | Light | Dark | Use for |
|-------|-------|------|---------|
| `--c-green` | `#2d6a4f` | `#5aab82` | Primary data, "original" values |
| `--c-blue` | `#1a4b8b` | `#6a9fd8` | Secondary data, transformed values |
| `--c-purple` | `#6b3fa0` | `#a78bfa` | Tertiary data, reconstructions |
| `--c-amber` | `#a06800` | `#e0a030` | Warnings, residuals, PDF curves |
| `--c-red` | `#8b1a1a` | `#d44040` | Errors, bias, problems |
| `--canvas-line` | `rgba(0,0,0,0.08)` | `rgba(255,255,255,0.06)` | Grid lines, axes |
| `--canvas-text` | `rgba(0,0,0,0.4)` | `rgba(255,255,255,0.3)` | Axis labels |

### HiDPI Support

Always set up canvases with device pixel ratio scaling:

```javascript
function setupCanvas(canvas) {
  const dpr = window.devicePixelRatio || 1;
  const rect = canvas.getBoundingClientRect();
  canvas.width = rect.width * dpr;
  canvas.height = rect.height * dpr;
  const ctx = canvas.getContext('2d');
  ctx.scale(dpr, dpr);
  return { ctx, w: rect.width, h: rect.height };
}
```

### Interactivity Requirements

- Every section must auto-render on page load (no "click to start")
- Sliders should update the visualization in real time via `input` events
- Expensive computations (like Section 6's Monte Carlo) can render on load
  with modest defaults, then recompute on explicit button press
- All visualizations must redraw on window resize and theme change

### Accessibility

- Canvas elements should describe their content via surrounding text, not
  just `aria-label` (screen readers can't see canvas content)
- Controls must be keyboard-navigable
- Color should not be the sole differentiator — use dashed lines, different
  shapes, or labels alongside color coding
- Respect `prefers-reduced-motion` for any animations

---

## Proof Standards

### Lean Style

- Use Lean 4 with Mathlib
- Pin the Lean version in `lean-toolchain` — don't change it without discussion
- Follow Mathlib naming conventions for theorem names
- Every theorem needs a docstring explaining what it proves in plain English

```lean
/-- The gap between TurboQuant's MSE and Shannon's lower bound is less than 3.
    This bounds the multiplicative overhead of the algorithm. -/
theorem gap_lt_three : 3 * Real.sqrt π / 2 < 3 := by
  ...
```

### Sorry Policy

Using `sorry` is acceptable when:

- The proof requires Mathlib infrastructure that doesn't exist yet (measure
  theory, probability distributions, integration)
- The theorem is a well-known classical result (cite the source)
- The full proof would be thousands of lines for a widely-accepted fact

Using `sorry` is NOT acceptable when:

- The proof is straightforward arithmetic or algebra
- Mathlib already has the necessary lemmas
- You just didn't feel like finishing the proof

Every `sorry` must be documented in [PROOFS.md](PROOFS.md) with:

- What specific Mathlib lemma or infrastructure is missing
- A citation for the mathematical result
- Whether it could plausibly be removed with reasonable effort

### Axiom Policy

Reserve `axiom` for deep results from the literature that would require
substantial formalization effort (hundreds or thousands of lines):

```lean
/-- Shannon's rate-distortion lower bound for the unit sphere.
    Source: Shannon 1959, "Coding theorems for a discrete source with a
    fidelity criterion." This is a foundational result in information theory
    that has been textbook material for 60+ years. -/
axiom shannon_lb_sphere (b : ℕ) (hb : 0 < b) :
    ∀ Q : Quantizer b, mse Q ≥ 1 / (4 : ℝ) ^ b
```

---

## Numerical Verification Standards

### Format

```python
# Category header
print("\n=== Category Name ===")

# Individual check
expected = 2.65868
actual = 3 * math.sqrt(math.pi) / 2
status = "PASS" if abs(actual - expected) < 1e-4 else "FAIL"
print(f"  {status}: Gap constant 3*sqrt(pi)/2 = {actual:.5f} (expected {expected})")
```

### What to Check

- Every named constant in the paper
- Every bound and inequality (check both directions)
- Asymptotic relationships at concrete values
- Benchmark numbers from the paper's tables
- Properties that the visualization relies on (e.g., "centroids are symmetric
  around zero")

### What NOT to Check

- Implementation details of the visualization (that's testing, not verification)
- Approximate values that the paper presents as approximate
- Random simulation results (these vary by seed)

---

## Design System

All pages share `verivis.css` and `verivis-theme.js`. If you need to modify
the design system, your changes affect every page — test them all.

### Fonts

- **Crimson Pro** — body text, headings, section titles (serif, scholarly)
- **JetBrains Mono** — labels, metrics, controls, code-like elements (monospace)

Do not introduce additional fonts.

### Color Palette

The palette is intentionally restrained. Light mode uses muted, scholarly
tones. Dark mode uses softer, desaturated versions of the same hues. See
the token table in [Visualization Standards](#canvas-drawing) for the full
list.

Do not introduce new colors without modifying `verivis.css` tokens. Hardcoded
hex values in page-specific CSS or JS are a bug.

### Component Patterns

Use the existing CSS classes from `verivis.css`:

- `.btn` / `.btn.active` — all buttons
- `.ctrl-row` / `.ctrl-group` — slider + button rows
- `.panel` / `.canvas-box` — container for canvases
- `.metric-row` / `.metric` — numeric readouts below canvases
- `.insight` — callout box with key takeaway
- `.legend-row` / `.legend-item` / `.legend-dot` — color legends
- `.pipeline` / `.pipe-stage` / `.pipe-arrow` — step-by-step diagrams
- `.theorem-box` — theorem-style callout
- `.ref-list` — numbered reference list

### Theme Toggle

Every page must include:

```html
<button class="theme-toggle" id="themeToggle">dark</button>
<!-- ... page content ... -->
<script src="verivis-theme.js"></script>
```

The toggle persists the user's preference to `localStorage('verivis-theme')`
and syncs across all pages. Each page can hook into theme changes:

```javascript
window.onThemeChange = function() {
  // Redraw canvases, update colors, etc.
};
```

---

## Code Style

### HTML

- Self-contained — no external JS libraries, no build tools
- Inline `<style>` for page-specific CSS, shared styles via `verivis.css`
- Semantic HTML where reasonable, but don't over-engineer — `<div>` with a
  class is fine
- Canvas `id`s follow the pattern `s{section}canvas` or `s{section}c{index}`

### JavaScript

- Vanilla JS only — no frameworks, no jQuery, no TypeScript
- Favor clarity over cleverness — this code needs to be readable by people
  learning the math
- Group code by section with clear comment banners
- Math utility functions go at the top of the script
- Cache expensive computations (Lloyd-Max results, orthogonal matrices)
- Use `const` and `let`, never `var`

### CSS

- CSS custom properties for all colors — no hardcoded hex in page styles
- Transitions on `background` and `color` for smooth theme switching
- Mobile breakpoint at 800px for article pages, 600px for the landing page

### Python

- Python 3.6+ stdlib only
- No type annotations required (keep it readable for scientists)
- Print results as you go — the script is its own documentation

---

## Pull Request Process

### Before You Start

1. Check existing issues and PRs to avoid duplicate work
2. For new papers: open an issue first to discuss scope
3. For proof improvements: mention which `sorry` you're targeting

### PR Requirements

- [ ] All 71+ numerical checks pass: `python3 proofs/scripts/verify_numerical.py`
- [ ] Lean proofs build: `./proofs/scripts/setup.sh`
- [ ] Visualizations render correctly in both light and dark mode
- [ ] Theme toggle works and persists across page navigation
- [ ] No hardcoded colors — all canvas drawing uses `C('--token')` pattern
- [ ] Responsive down to 600px width
- [ ] All sections auto-render on page load
- [ ] `PROOFS.md` updated if any formal proofs changed
- [ ] `README.md` updated if project structure changed

### PR Format

```
## Summary

What this PR does in 1-3 bullet points.

## Verification

- Numerical checks: 71/71 passing (or N/N if you added new ones)
- Lean proofs: builds clean / N sorry remaining (list them)
- Tested in: Chrome, Firefox, Safari (list what you checked)

## Screenshots

[Light mode screenshot]
[Dark mode screenshot]
```

### Review Criteria

1. **Mathematical correctness** — this is the most important thing. A pretty
   visualization with wrong numbers is worse than no visualization.
2. **Proof honesty** — are `sorry` and `axiom` uses documented and justified?
3. **Visual consistency** — does it look like it belongs in Verivis?
4. **Interactivity quality** — does dragging the slider produce an insight?
5. **Code clarity** — could someone learning the math follow the code?

---

## For AI Agents

This section is specifically for LLM-based coding agents (Claude Code, Cursor,
Copilot Workspace, etc.) contributing to Verivis. The project is designed to be
agent-friendly.

### Understanding the Architecture

- **No build system.** You can edit any HTML file and see the result immediately
  by opening it in a browser. There is no compile step, no bundling, no
  package.json.
- **Single-file visualizations.** Each article is one HTML file that imports
  `verivis.css` and `verivis-theme.js`. All JavaScript for an article is inline
  in that file.
- **Lean proofs are independent of visualizations.** You can work on proofs
  without touching HTML and vice versa. The numerical verification script is
  the bridge — it checks the same values that both the proofs and
  visualizations use.

### Recommended Workflow

1. **Read the paper first.** Before writing any code, read the source paper
   (linked in the entry's header). Understand the theorems, constants, and
   algorithm before trying to visualize or formalize them.

2. **Start with numerical verification.** Write the Python checks first. This
   forces you to identify every concrete claim in the paper and pin down the
   exact values. These values then drive both the visualization and the proofs.

3. **Build the visualization section by section.** Don't try to build all 6
   sections at once. Get Section 1 working end-to-end (controls, canvas,
   metrics, insight), verify it looks correct, then move to Section 2.

4. **Formalize proofs last.** The Lean proofs are the hardest part. Get the
   visualization and numerical checks working first so you have a concrete
   reference for what the theorems should say.

### Common Mistakes

- **Hardcoding colors.** Use `C('--c-blue')` not `'#1a4b8b'`. The colors
  change between light and dark mode.
- **Forgetting to redraw on theme change.** Set `window.onThemeChange` to
  call your redraw function, or canvases will show stale colors after toggling.
- **Not setting up HiDPI.** Always use the `setupCanvas()` pattern with
  `devicePixelRatio`. Without it, canvases look blurry on Retina displays.
- **Adding npm dependencies.** There are none. There will be none. Everything
  runs from a single HTML file with no build step.
- **Claiming a `sorry` is proved when it's not.** If you can't fully eliminate
  a `sorry`, that's fine — document it. Don't replace `sorry` with an incorrect
  proof.
- **Skipping numerical verification.** Every constant matters. If a
  visualization shows "gap = 2.66x", there must be a Python check that verifies
  3*sqrt(pi)/2 ≈ 2.659.

### Testing Your Changes

```bash
# Always run before submitting
python3 proofs/scripts/verify_numerical.py

# If you touched Lean files
./proofs/scripts/setup.sh

# Manual checks
# 1. Open docs/index.html — toggle dark/light, click through to your entry
# 2. Open your entry — toggle dark/light, resize to mobile width
# 3. Verify every control updates the visualization
# 4. Check that all sections render on page load without interaction
```

### File Editing Tips

- `verivis.css` is the single source of truth for colors and shared components.
  If you need a new color, add it there as a CSS custom property in both light
  and dark themes.
- `verivis-theme.js` should rarely need changes. It exposes `window.getTheme()`
  and `window.setTheme()` and calls `window.onThemeChange()` on toggle.
- When adding a new entry to the concept graph in `index.html`, add both a
  node object and edge objects. The graph is force-free (manual positioning) —
  set `x` and `y` as fractions of canvas width/height.

---

## Questions?

Open an issue on
[GitHub](https://github.com/JimothyJohn/quantization/issues). For
questions about the math (not the code), cite the specific theorem or section
number from the paper so we can discuss precisely.
