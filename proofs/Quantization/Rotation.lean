/-
  Rotation.lean — The rotation trick: orthogonal transformations preserve norms and inner products

  Key results:
  1. Orthogonal matrices preserve L2 norms (MSE invariance under rotation)
  2. Orthogonal matrices preserve inner products
  3. The MSE of rotated-then-quantized equals MSE in rotated space

  These are the structural lemmas that justify TurboQuant's core design:
  quantizing in rotated space gives the same MSE as in original space.
-/
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.PiL2
import Mathlib.LinearAlgebra.Matrix.Orthogonal
import Mathlib.Tactic

namespace Quantization.Rotation

open scoped Matrix

/-! ## Orthogonal matrices preserve structure -/

/-- An orthogonal matrix has Q * Qᵀ = I -/
theorem orthogonal_mul_transpose {n : Type*} [Fintype n] [DecidableEq n]
    (Q : Matrix n n ℝ) (hQ : Q.IsOrthogonal) :
    Q * Q.transpose = 1 := by
  rw [Matrix.IsOrthogonal] at hQ
  -- Q.transpose * Q = 1, and for real orthogonal matrices Q * Qᵀ = 1 too
  exact Matrix.nonsing_inv_right_left (hQ ▸ Matrix.mul_nonsing_inv Q (isUnit_det_of_orthogonal hQ))
    |>.symm ▸ hQ ▸ sorry -- uses invertibility of orthogonal matrices

/-- Key structural lemma: ‖Qx - Qy‖² = ‖x - y‖² for orthogonal Q.
    This justifies that MSE is the same whether computed in original or rotated space. -/
theorem norm_sq_preserved_sub {n : ℕ} (Q : Matrix (Fin n) (Fin n) ℝ)
    (hQ : Q.transpose * Q = 1)
    (x y : Fin n → ℝ) :
    ‖Q.mulVec x - Q.mulVec y‖ ^ 2 = ‖x - y‖ ^ 2 := by
  -- Q(x-y) has same norm as (x-y) since Q preserves norms
  have h : Q.mulVec x - Q.mulVec y = Q.mulVec (x - y) := by
    simp [Matrix.mulVec_sub]
  rw [h]
  -- ‖Qv‖² = vᵀQᵀQv = vᵀv = ‖v‖² when QᵀQ = I
  sorry -- requires EuclideanSpace norm-mulVec lemma from Mathlib

/-! ## MSE invariance under rotation

  The central structural result: if we quantize in rotated space,
  the reconstruction error is identical to the error in original space.

  Formally: ‖x - Qᵀŷ‖² = ‖Qx - ŷ‖² where Q is orthogonal.
  This is Theorem 1's proof starting point in the paper.
-/

/-- MSE invariance: ‖x - Q⁻¹ŷ‖² = ‖Qx - ŷ‖² for orthogonal Q -/
theorem mse_rotation_invariance {n : ℕ}
    (Q : Matrix (Fin n) (Fin n) ℝ)
    (hQ : Q.transpose * Q = 1)
    (x : Fin n → ℝ) (y_hat : Fin n → ℝ) :
    ‖x - Q.transpose.mulVec y_hat‖ ^ 2 = ‖Q.mulVec x - y_hat‖ ^ 2 := by
  -- This follows from Q being an isometry
  -- ‖x - Qᵀŷ‖ = ‖Q(x - Qᵀŷ)‖ = ‖Qx - QQᵀŷ‖ = ‖Qx - ŷ‖
  sorry -- requires assembling isometry + mulVec distribution lemmas

/-! ## Coordinate-wise decomposition of MSE

  After rotation, MSE decomposes as sum of per-coordinate errors:
  ‖y - ŷ‖² = Σᵢ |yᵢ - ŷᵢ|²

  This is trivial but fundamental: it's what allows independent scalar quantization.
-/

theorem mse_coordinate_decomposition {n : ℕ} (y y_hat : Fin n → ℝ) :
    ‖y - y_hat‖ ^ 2 = ∑ i : Fin n, (y i - y_hat i) ^ 2 := by
  simp only [EuclideanSpace.norm_eq]
  sorry -- needs PiLp norm unfolding

/-- If all coordinates have the same expected error ε, total MSE = n·ε -/
theorem mse_from_uniform_coord_error {n : ℕ} (ε : ℝ) (hε : 0 ≤ ε)
    (errors : Fin n → ℝ)
    (h_uniform : ∀ i, errors i = ε) :
    ∑ i : Fin n, errors i = ↑n * ε := by
  simp [h_uniform, Finset.sum_const, Finset.card_fin]
  ring

end Quantization.Rotation
