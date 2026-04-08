/-
  Constants.lean — Numerical verification of key constants from TurboQuant

  Verifies the arithmetic identities that underpin the distortion bounds:
  - The gap constant 3√π/2
  - Shannon lower bound values 1/4^b
  - TurboQuant upper bound values at specific bit-widths
  - The 1-bit bias factor 2/π
-/
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Data.Real.Basic
import Mathlib.Tactic

namespace Quantization.Constants

open Real

/-! ## Shannon Lower Bound: 1/4^b -/

/-- The Shannon lower bound on MSE distortion at bit-width b is 1/4^b = 4^(-b). -/
theorem shannon_lower_bound_formula (b : ℕ) (hb : 0 < b) :
    (1 : ℝ) / (4 : ℝ) ^ b = (4 : ℝ)⁻¹ ^ b := by
  rw [one_div, inv_pow]

/-- At 1-bit, Shannon LB = 1/4 = 0.25 -/
theorem shannon_lb_1bit : (1 : ℝ) / 4 ^ 1 = 1 / 4 := by norm_num

/-- At 2-bit, Shannon LB = 1/16 = 0.0625 -/
theorem shannon_lb_2bit : (1 : ℝ) / 4 ^ 2 = 1 / 16 := by norm_num

/-- At 3-bit, Shannon LB = 1/64 -/
theorem shannon_lb_3bit : (1 : ℝ) / 4 ^ 3 = 1 / 64 := by norm_num

/-- At 4-bit, Shannon LB = 1/256 -/
theorem shannon_lb_4bit : (1 : ℝ) / 4 ^ 4 = 1 / 256 := by norm_num

/-! ## Distortion drops exponentially -/

/-- Each additional bit reduces distortion by exactly 4x -/
theorem distortion_ratio_per_bit (b : ℕ) :
    (1 : ℝ) / 4 ^ (b + 1) = (1 / 4 ^ b) / 4 := by
  rw [pow_succ]
  ring

/-- Going from 2-bit to 4-bit reduces distortion by 16x -/
theorem two_to_four_bit_ratio :
    (1 : ℝ) / 4 ^ 2 / ((1 : ℝ) / 4 ^ 4) = 16 := by norm_num

/-! ## The gap factor 3√π/2 -/

/-- The TurboQuant gap constant squared: (3√π/2)² = 9π/4 -/
theorem gap_constant_squared :
    (3 * Real.sqrt π / 2) ^ 2 = 9 * π / 4 := by
  rw [div_pow, mul_pow, sq_sqrt (le_of_lt pi_pos)]
  ring

/-- The gap constant is positive -/
theorem gap_constant_pos : 0 < 3 * Real.sqrt π / 2 := by
  apply div_pos
  · apply mul_pos (by norm_num : (0:ℝ) < 3)
    exact Real.sqrt_pos.mpr pi_pos
  · norm_num

/-- Upper bound is always ≥ lower bound (gap ≥ 1) since 3√π/2 > 1 -/
theorem gap_ge_one : 1 ≤ 3 * Real.sqrt π / 2 := by
  rw [le_div_iff (by norm_num : (0:ℝ) < 2)]
  calc (1 : ℝ) * 2 = 2 := by ring
    _ ≤ 3 * 1 := by norm_num
    _ ≤ 3 * Real.sqrt π := by {
      apply mul_le_mul_of_nonneg_left _ (by norm_num : (0:ℝ) ≤ 3)
      rw [← Real.sqrt_one]
      exact Real.sqrt_le_sqrt (le_of_lt (by linarith [pi_gt_three]))
    }

/-! ## 1-bit MSE quantizer bias factor -/

/-- The bias factor at 1-bit is 2/π. We verify (2/π)² = 4/π². -/
theorem bias_factor_squared : (2 / π) ^ 2 = 4 / π ^ 2 := by ring

/-- The bias factor is strictly less than 1 (confirming bias exists) -/
theorem bias_factor_lt_one : 2 / π < 1 := by
  rw [div_lt_one pi_pos]
  linarith [pi_gt_three]

/-- The bias factor is positive -/
theorem bias_factor_pos : 0 < 2 / π :=
  div_pos (by norm_num : (0:ℝ) < 2) pi_pos

/-! ## TurboQuant MSE upper bound structure -/

/-- The TurboQuant MSE upper bound at bit-width b: (3√π/2) / 4^b -/
noncomputable def turbo_mse_ub (b : ℕ) : ℝ := 3 * Real.sqrt π / 2 / 4 ^ b

/-- The Shannon MSE lower bound at bit-width b: 1 / 4^b -/
noncomputable def shannon_mse_lb (b : ℕ) : ℝ := 1 / 4 ^ b

/-- The gap ratio at any bit-width is exactly 3√π/2 (for the asymptotic bound) -/
theorem gap_ratio (b : ℕ) (hb : 0 < b) :
    turbo_mse_ub b / shannon_mse_lb b = 3 * Real.sqrt π / 2 := by
  unfold turbo_mse_ub shannon_mse_lb
  have h4b : (0:ℝ) < 4 ^ b := pow_pos (by norm_num : (0:ℝ) < 4) b
  field_simp

/-- The upper bound is always at least the lower bound -/
theorem upper_ge_lower (b : ℕ) :
    shannon_mse_lb b ≤ turbo_mse_ub b := by
  unfold turbo_mse_ub shannon_mse_lb
  have h4b : (0:ℝ) < 4 ^ b := pow_pos (by norm_num : (0:ℝ) < 4) b
  rw [div_le_div_iff h4b h4b]
  calc 1 * (4:ℝ) ^ b = 4 ^ b := by ring
    _ ≤ 3 * Real.sqrt π / 2 * 4 ^ b := by {
      apply le_mul_of_one_le_left (le_of_lt h4b)
      exact gap_ge_one
    }

/-! ## Inner product distortion structure -/

/-- Inner product lower bound scales as 1/(d·4^b) -/
theorem inner_prod_lb_formula (d b : ℕ) (hd : 0 < d) (hb : 0 < b) :
    (1 : ℝ) / (↑d * 4 ^ b) = (1 / ↑d) * (1 / 4 ^ b) := by
  field_simp

/-- QJL variance bound factor: π/2 is the overhead of 1-bit sign quantization -/
theorem qjl_overhead_factor : π / 2 > 1 := by
  linarith [pi_gt_three]

end Quantization.Constants
