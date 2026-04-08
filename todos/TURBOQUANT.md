# TurboQuant: Visual Overview

> Paper: *TurboQuant: Online Vector Quantization with Near-optimal Distortion Rate*
> Zandieh, Daliri, Hadian, Mirrokni — Google Research / NYU / DeepMind (Apr 2025)
> arXiv:2504.19874v1

---

## The Problem in One Picture

```
  Original vector x (32-bit float, d dimensions)
  ┌─────────────────────────────────────────────┐
  │ 0.0234  -0.1891  0.0412  0.3011  -0.0087 …│  <-- huge, slow to move around
  └─────────────────────────────────────────────┘
                        │
                    Quantize Q(x)
                        │
                        v
  ┌─────────────────────────────────────────────┐
  │   01  10  01  11  00  …                     │  <-- tiny, b bits per coord
  └─────────────────────────────────────────────┘
                        │
                   Dequantize Q⁻¹
                        │
                        v
  ┌─────────────────────────────────────────────┐
  │ 0.0251  -0.1780  0.0389  0.2900  -0.0100 …│  <-- approximate reconstruction
  └─────────────────────────────────────────────┘

  Goal: make the reconstruction as close as possible
        measured by MSE ‖x - x̃‖² and inner product error |<y,x> - <y,x̃>|²
```

---

## Why This Matters (Where Vectors Live in LLMs)

```
  ┌──────────────────────────────────────────────────────────┐
  │                    Transformer Layer                      │
  │                                                          │
  │   Input ──> [Q, K, V projections] ──> Attention ──> Out  │
  │                   │    │                                  │
  │                   │    └──── stored in KV Cache           │
  │                   │         (grows with context length!)  │
  │                   │                                       │
  │              ┌────┴─────────────────────────┐             │
  │              │        KV Cache              │             │
  │              │  Token 1: K₁, V₁  (d floats) │            │
  │              │  Token 2: K₂, V₂             │            │
  │              │  ...                         │             │
  │              │  Token N: Kₙ, Vₙ             │            │
  │              │                              │             │
  │              │  Memory: O(N × d × 32 bits)  │  <-- bottleneck!
  │              └──────────────────────────────┘             │
  └──────────────────────────────────────────────────────────┘

  With TurboQuant at 3.5 bits:  memory shrinks ~9x
  With TurboQuant at 2.5 bits:  memory shrinks ~13x
  ...with virtually no quality loss
```

---

## The Core Trick: Random Rotation Makes Everything Nice

```
  Step 1: Take any worst-case vector x on the unit sphere

  Step 2: Multiply by random rotation matrix Π

       y = Π · x       (y is now uniformly random on the sphere)

  Step 3: Each coordinate yⱼ follows a Beta distribution
          (converges to Gaussian N(0, 1/d) in high dimensions)

       Distribution of a single coordinate:
       ─────────────────────────────────
                      ╱╲
                    ╱    ╲
                  ╱        ╲         ← Beta(·), looks Gaussian
                ╱            ╲          for large d
              ╱                ╲
       ─────╱────────────────────╲─────
           -1/√d      0       1/√d

  Step 4: Coordinates are nearly INDEPENDENT in high d
          → can quantize each one separately!
          → just a 1D problem now (scalar quantization)
```

**Why this is powerful**: The rotation destroys any adversarial structure in the input. No matter what vector you feed in, after rotation it *always* looks the same statistically. Data-oblivious = works online, no calibration needed.

---

## TurboQuant_MSE: The Scalar Quantizer

```
  For each coordinate yⱼ of the rotated vector:

  ── 2-bit example (4 levels) ──

  Beta distribution with optimal Lloyd-Max centroids:

       │        ╱╲
       │      ╱    ╲
       │    ╱   ·    ╲          · = centroid positions
       │  ╱  ·    ·    ╲          (precomputed once via k-means)
       │╱  ·        ·    ╲
  ─────┼──┬──┬────┬──┬────┼────
      -1  c₁ c₂   c₃ c₄  1
       │←→│←──→│←──→│←──→│
       bin0 bin1 bin2 bin3

  Each coordinate → nearest centroid index (b bits)
  Dequantize → look up centroid value, rotate back with Π⊤

  ── Algorithm ──
  Q_mse(x):
    1. y = Π · x                    (random rotate)
    2. for each coord j:
         idx[j] = argmin |yⱼ - cₖ|  (find nearest centroid)
    3. return idx                    (b·d bits total)

  Q_mse⁻¹(idx):
    1. ỹⱼ = c[idx[j]]              (look up centroids)
    2. x̃ = Π⊤ · ỹ                  (rotate back)
    3. return x̃
```

---

## The Bias Problem: Why MSE-Optimal ≠ Inner-Product Optimal

```
  At 1-bit, MSE-optimal centroids are {±√(2/πd)}

  Dequantized inner product estimate:
    <y, Q⁻¹(Q(x))> = (2/π) · <y, x>
                        ^^^^
                        multiplicative bias!

  Visualized:

  True inner product:    ─────────●──────────── 0.85
  MSE estimate:          ────●───────────────── 0.54  (biased low!)

  Bias shrinks at higher bit-widths but never fully vanishes.
  For nearest-neighbor search, unbiased estimates are critical.
```

---

## TurboQuant_prod: Two-Stage Fix for Unbiased Inner Products

```
  ┌─────────────────────────────────────────────────────────┐
  │  STAGE 1: MSE quantize at (b-1) bits                   │
  │                                                         │
  │    x ──→ Q_mse(x) ──→ Q_mse⁻¹ ──→ x̃_mse              │
  │                                                         │
  │    residual r = x - x̃_mse    (small ‖r‖ thanks to MSE) │
  │                                                         │
  ├─────────────────────────────────────────────────────────┤
  │  STAGE 2: QJL 1-bit quantize the residual              │
  │                                                         │
  │    r ──→ sign(S · r) ──→ qjl    (1 bit per coord)      │
  │                                                         │
  │    Dequant: x̃_qjl = (√(π/2)/d) · γ · S⊤ · qjl        │
  │             where γ = ‖r‖₂                              │
  │                                                         │
  ├─────────────────────────────────────────────────────────┤
  │  COMBINE:                                               │
  │                                                         │
  │    x̃ = x̃_mse + x̃_qjl                                  │
  │                                                         │
  │    Total bits: (b-1)·d + 1·d = b·d  ✓                  │
  │    Unbiased:   E[<y, x̃>] = <y, x>  ✓                  │
  └─────────────────────────────────────────────────────────┘

  Why it works:
  - Stage 1 makes the residual small (low MSE = low ‖r‖)
  - Stage 2 (QJL) is provably unbiased for inner products
  - Small residual → small variance in the QJL estimate
  - Net result: unbiased + low distortion
```

---

## Distortion Rates at a Glance

```
  MSE Distortion (‖x‖ = 1):

  Bits │ TurboQuant   │ Lower Bound  │ Gap
  ─────┼──────────────┼──────────────┼──────
   1   │  0.360       │  0.250       │ 1.44x
   2   │  0.117       │  0.063       │ 1.87x
   3   │  0.030       │  0.016       │ 1.90x
   4   │  0.009       │  0.004       │ 2.30x
   b   │  ~(3√π/2)/4ᵇ │  1/4ᵇ        │ ≤2.7x

  ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─

  Inner Product Distortion (per dimension):

  Bits │ TurboQuant   │ Lower Bound  │ Note
  ─────┼──────────────┼──────────────┼──────────────
   1   │  1.57/d      │  1/4d        │
   2   │  0.56/d      │  1/16d       │
   3   │  0.18/d      │  1/64d       │
   4   │  0.047/d     │  1/256d      │

  Key insight: distortion drops EXPONENTIALLY with bits.
  Going from 2-bit to 4-bit is a ~12x improvement.
```

---

## How It Compares in Practice

### KV Cache: Needle-in-a-Haystack Recall

```
  Method          │ Compression │ Score
  ────────────────┼─────────────┼───────
  Full Precision  │    1x       │ 0.997
  TurboQuant      │   >4x       │ 0.997  ← identical!
  PolarQuant      │    4x       │ 0.995
  KIVI            │    4x       │ 0.981
  PyramidKV       │    4x       │ 0.895
  SnapKV          │    4x       │ 0.858
```

### LongBench Average (Llama-3.1-8B)

```
  Full Cache (16-bit)     ████████████████████  50.06
  TurboQuant (3.5-bit)    ████████████████████  50.06  ← matches full!
  TurboQuant (2.5-bit)    ███████████████████░  49.44
  PolarQuant (3.9-bit)    ███████████████████░  49.78
  KIVI (3-bit)            ██████████████████░░  48.50
```

### Nearest Neighbor Search: Indexing Time (seconds)

```
  Method      │  d=200  │  d=1536  │  d=3072
  ────────────┼─────────┼──────────┼─────────
  PQ          │  37.0   │  239.8   │  494.4
  RabitQ      │  597.3  │  2267.6  │  3957.2
  TurboQuant  │  0.0007 │  0.0013  │  0.0021   ← essentially zero
```

---

## The Pipeline End-to-End

```
  ┌─────────────────────── SETUP (once) ────────────────────────┐
  │                                                              │
  │  1. Pick bit-width b (e.g. 3.5)                             │
  │  2. Generate random rotation Π (QR decomp of random matrix) │
  │  3. Look up precomputed Lloyd-Max centroids for b bits      │
  │  4. Generate random projection S for QJL (if using prod)    │
  │                                                              │
  └──────────────────────────────────────────────────────────────┘
                              │
                              v
  ┌─────────────── ONLINE QUANTIZATION (per vector) ────────────┐
  │                                                              │
  │  x ──→ Π·x ──→ nearest centroid per coord ──→ b-bit indices │
  │                                                              │
  │  Optional Stage 2 (for inner product):                       │
  │    residual ──→ sign(S·r) ──→ 1-bit signs + scalar ‖r‖     │
  │                                                              │
  │  Complexity: O(d²) for rotation, O(d·2ᵇ) for quantization  │
  │  (rotation can use fast Hadamard → O(d log d))              │
  │                                                              │
  └──────────────────────────────────────────────────────────────┘
                              │
                              v
  ┌─────────────── DEQUANTIZATION (on demand) ──────────────────┐
  │                                                              │
  │  indices ──→ centroid lookup ──→ Π⊤·ỹ ──→ x̃                │
  │  (+ QJL reconstruction if using prod variant)                │
  │                                                              │
  └──────────────────────────────────────────────────────────────┘
```

---

## Key Takeaways

1. **Random rotation is the secret sauce** — turns any worst-case vector into a well-behaved Beta distribution per coordinate, enabling simple scalar quantization per dimension.

2. **Near-optimal by construction** — within 2.7x of the information-theoretic lower bound (Shannon), and as close as 1.45x at 1-bit.

3. **Two-stage design solves bias** — MSE-optimal quantizers are biased for inner products. Appending a 1-bit QJL on the residual gives unbiased estimates with minimal overhead.

4. **Online / data-oblivious** — no calibration data, no codebook training, no preprocessing. Just rotate and quantize. This is critical for KV cache where vectors arrive one at a time during inference.

5. **GPU-friendly** — the entire pipeline is matrix multiplies + table lookups. Fully vectorizable, unlike PQ (needs k-means) or RabitQ (needs binary search).

6. **Practical sweet spot: 3.5 bits** — matches full-precision quality on LongBench while compressing KV cache >4.5x. Even 2.5 bits shows marginal degradation.
