/-
SPDX-License-Identifier: MIT
Copyright (c) 2026 Jackson Fairbanks

Part of the Lean 4 statements, with proofs, of the closed-form mathematics in:
Fairbanks (2026), "Perpetual Preferred Equity Against Bitcoin: A Closed-Form
Structural Credit Model."

This file: supporting statements. The roots of Appendices A and B, the volatility limits
(B.14) and (B.15), scale invariance, the DCB scaling statements, the drift-free reduction
of eq. (A.12), and the printed constants.
-/
import StructuralCreditModel.ComparativeStatics

noncomputable section

namespace StructuralCredit

open Filter Topology

variable {C r σ α VB V V₁ V₂ σ₁ m : ℝ}

/-! ### Appendix A and Appendix B: roots and the general solution -/

/-- (B.4) to (B.5): the indicial equation has roots `1` and `−β`. -/
theorem indicial_roots (hσ : σ ≠ 0) (a : ℝ) :
    σ ^ 2 * a ^ 2 + (2 * r - σ ^ 2) * a - 2 * r = 0 ↔ a = 1 ∨ a = -(beta r σ) := by
  have hσ2 : σ ^ 2 ≠ 0 := pow_ne_zero 2 hσ
  have hfac : σ ^ 2 * a ^ 2 + (2 * r - σ ^ 2) * a - 2 * r
      = (a - 1) * (σ ^ 2 * a + 2 * r) := by ring
  have hroot : σ ^ 2 * a + 2 * r = 0 ↔ a = -(beta r σ) := by
    unfold beta
    rw [← neg_div, eq_div_iff hσ2]
    constructor <;> intro h <;> linarith
  rw [hfac, mul_eq_zero, sub_eq_zero, hroot]

/-- (A.7) to (A.8): the Laplace-exponent equation has the same two roots. -/
theorem laplace_exponent_roots (hσ : σ ≠ 0) (lam : ℝ) :
    1 / 2 * σ ^ 2 * lam ^ 2 + (r - σ ^ 2 / 2) * lam - r = 0
      ↔ lam = 1 ∨ lam = -(beta r σ) := by
  rw [← indicial_roots hσ lam]
  constructor <;> intro h <;> linarith

/-- (B.6) to (B.11): within the general-solution family `C/r + A₁·V + A₂·V^(−β)`, the two
    boundary conditions of (B.7) leave exactly the closed form. -/
theorem closed_form_from_general_solution (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB)
    (A₁ A₂ : ℝ)
    (hinf : Tendsto (fun V : ℝ => C / r + A₁ * V + A₂ * V ^ (-(beta r σ))) atTop (𝓝 (C / r)))
    (hbar : C / r + A₁ * VB + A₂ * VB ^ (-(beta r σ)) = recovery α VB) :
    ∀ V : ℝ, 0 < V → C / r + A₁ * V + A₂ * V ^ (-(beta r σ)) = price C r σ α VB V := by
  have hβ : 0 < beta r σ := beta_pos hr hσ
  have h1 : Tendsto (fun V : ℝ => A₂ * V ^ (-(beta r σ))) atTop (𝓝 (A₂ * 0)) :=
    (tendsto_rpow_neg_atTop hβ).const_mul A₂
  have h2 : Tendsto (fun V : ℝ => C / r + A₁ * V + A₂ * V ^ (-(beta r σ)) - C / r
      - A₂ * V ^ (-(beta r σ))) atTop (𝓝 (C / r - C / r - A₂ * 0)) :=
    (hinf.sub tendsto_const_nhds).sub h1
  have h3 : Tendsto (fun V : ℝ => A₁ * V) atTop (𝓝 0) := by
    have e : (fun V : ℝ => C / r + A₁ * V + A₂ * V ^ (-(beta r σ)) - C / r
        - A₂ * V ^ (-(beta r σ))) = fun V : ℝ => A₁ * V := by
      funext V
      ring
    have e0 : C / r - C / r - A₂ * 0 = 0 := by ring
    rw [e, e0] at h2
    exact h2
  have h4 : Tendsto (fun V : ℝ => A₁ * V / V) atTop (𝓝 0) := h3.div_atTop tendsto_id
  have h5 : Tendsto (fun _ : ℝ => A₁) atTop (𝓝 0) := by
    refine Tendsto.congr' ?_ h4
    filter_upwards [eventually_ne_atTop (0 : ℝ)] with V hV
    have e : A₁ * V / V = A₁ * (V / V) := by ring
    rw [e, div_self hV, mul_one]
  have hA₁ : A₁ = 0 := tendsto_nhds_unique tendsto_const_nhds h5
  subst hA₁
  intro V hV
  have hVBβ : VB ^ beta r σ ≠ 0 := (Real.rpow_pos_of_pos hVB _).ne'
  have hb : A₂ * (VB ^ beta r σ)⁻¹ = recovery α VB - C / r := by
    have h := hbar
    rw [Real.rpow_neg hVB.le] at h
    linarith
  have hA₂ : A₂ = (recovery α VB - C / r) * VB ^ beta r σ := by
    rw [← hb, inv_mul_cancel_right₀ hVBβ]
  unfold price
  rw [breachFactor_eq_mul_rpow_neg hVB hV, hA₂]
  ring

/-! ### The volatility limits of §3.5 -/

/-- (B.14): as `σ → 0⁺` the price tends to `C/r`, above the barrier. -/
theorem price_tendsto_perpetuity_of_sigma_zero (hr : 0 < r) (hVB : 0 < VB) (hV : VB < V) :
    Tendsto (fun σ : ℝ => price C r σ α VB V) (𝓝[>] 0) (𝓝 (C / r)) := by
  have hV0 : 0 < V := hVB.trans hV
  have h1 : Tendsto (fun σ : ℝ => σ ^ 2) (𝓝[>] 0) (𝓝[>] 0) := by
    refine tendsto_nhdsWithin_of_tendsto_nhds_of_eventually_within _ ?_ ?_
    · have h : Tendsto (fun σ : ℝ => σ ^ 2) (𝓝 0) (𝓝 (0 ^ 2)) :=
        (continuous_pow 2).tendsto 0
      rw [zero_pow two_ne_zero] at h
      exact h.mono_left nhdsWithin_le_nhds
    · filter_upwards [self_mem_nhdsWithin] with σ hσ
      have hσ' : 0 < σ := hσ
      show 0 < σ ^ 2
      exact pow_pos hσ' 2
  have h2 : Tendsto (fun σ : ℝ => (σ ^ 2)⁻¹) (𝓝[>] 0) atTop :=
    tendsto_inv_nhdsGT_zero.comp h1
  have h3 : Tendsto (fun σ : ℝ => beta r σ) (𝓝[>] 0) atTop := by
    have h := Tendsto.const_mul_atTop (mul_pos two_pos hr) h2
    refine h.congr fun σ => ?_
    unfold beta
    rw [div_eq_mul_inv]
  have h4 : Tendsto (fun σ : ℝ => breachFactor r σ VB V) (𝓝[>] 0) (𝓝 0) :=
    (tendsto_rpow_atTop_of_base_lt_one (VB / V) (by linarith [div_pos hVB hV0])
      ((div_lt_one hV0).mpr hV)).comp h3
  have h5 : Tendsto (fun σ : ℝ => C / r * (1 - breachFactor r σ VB V)
      + recovery α VB * breachFactor r σ VB V) (𝓝[>] 0)
      (𝓝 (C / r * (1 - 0) + recovery α VB * 0)) :=
    ((h4.const_sub 1).const_mul (C / r)).add (h4.const_mul (recovery α VB))
  have e : C / r * (1 - 0) + recovery α VB * 0 = C / r := by ring
  rw [e] at h5
  exact h5

/-- (B.15): as `σ → ∞` the price tends to recovery. -/
theorem price_tendsto_recovery_of_sigma_top (hVB : 0 < VB) (hV : 0 < V) :
    Tendsto (fun σ : ℝ => price C r σ α VB V) atTop (𝓝 (recovery α VB)) := by
  have h1 : Tendsto (fun σ : ℝ => beta r σ) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_pow_atTop two_ne_zero)
  have h2 : Tendsto (fun σ : ℝ => breachFactor r σ VB V) atTop (𝓝 1) := by
    have h := (tendsto_const_nhds (x := VB / V)).rpow h1 (Or.inl (div_pos hVB hV).ne')
    rw [Real.rpow_zero] at h
    exact h
  have h3 : Tendsto (fun σ : ℝ => C / r * (1 - breachFactor r σ VB V)
      + recovery α VB * breachFactor r σ VB V) atTop
      (𝓝 (C / r * (1 - 1) + recovery α VB * 1)) :=
    ((h2.const_sub 1).const_mul (C / r)).add (h2.const_mul (recovery α VB))
  have e : C / r * (1 - 1) + recovery α VB * 1 = recovery α VB := by ring
  rw [e] at h3
  exact h3

/-! ### The recovery condition -/

/-- Sharpness of the recovery condition: if recovery exceeds the perpetuity value, the
    price falls as coverage rises. -/
theorem price_strictAnti_coverage_of_perpetuity_lt_recovery (hr : 0 < r) (hσ : 0 < σ)
    (hVB : 0 < VB) (hR : C / r < recovery α VB) (hV₁ : 0 < V₁) (h : V₁ < V₂) :
    price C r σ α VB V₂ < price C r σ α VB V₁ := by
  have hq := breachFactor_strictAnti_coverage hr hσ hVB hV₁ h
  unfold price
  nlinarith [mul_pos (sub_pos.mpr hR) (sub_pos.mpr hq)]

/-- At the paper's one-year convention, `VB = C`, with `0 ≤ α`, the recovery condition
    holds at every rate below 100%. -/
theorem recovery_lt_perpetuity_one_year (hC : 0 < C) (hα : 0 ≤ α) (hr : 0 < r) (hr1 : r < 1) :
    recovery α C < C / r := by
  rw [lt_div_iff₀ hr]
  unfold recovery
  nlinarith [mul_nonneg (mul_nonneg hα hC.le) hr.le, mul_pos hC (sub_pos.mpr hr1)]

theorem yieldSpread_pos (hC : 0 < C) (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) (hR : recovery α VB < C / r) : 0 < yieldSpread C r σ α VB V := by
  have hP : 0 < price C r σ α VB V := price_pos hC hr hσ hVB hV hα
  have hlt : price C r σ α VB V < C / r := price_lt_perpetuity hVB (hVB.trans hV) hR
  have h1 : price C r σ α VB V * r < C := (lt_div_iff₀ hr).mp hlt
  unfold yieldSpread runningYield
  rw [sub_pos, lt_div_iff₀ hP]
  linarith

/-! ### Scale invariance -/

/-- §4, opening: prices scale with the dividend at fixed coverage. -/
theorem price_scale (hm : m ≠ 0) (C r σ α VB V : ℝ) :
    price (m * C) r σ α (m * VB) (m * V) = m * price C r σ α VB V := by
  unfold price recovery breachFactor
  rw [mul_div_mul_left _ _ hm]
  ring

/-- §4, opening: yields are unchanged by scale. -/
theorem runningYield_scale (hm : m ≠ 0) (C r σ α VB V : ℝ) :
    runningYield (m * C) r σ α (m * VB) (m * V) = runningYield C r σ α VB V := by
  unfold runningYield
  rw [price_scale hm, mul_div_mul_left _ _ hm]

/-! ### DCB scaling -/

/-- Table 4, first row: DCB is zero at the barrier. -/
theorem dcb_at_barrier (σ T : ℝ) : dcb 1 σ T = 0 := by
  unfold dcb
  rw [Real.log_one, zero_div]

/-- §4.2: at fixed coverage and horizon, DCB scales as `1/σ`. -/
theorem dcb_scale_sigma (hσ₁ : σ₁ ≠ 0) (b σ₂ T : ℝ) :
    dcb b σ₂ T = dcb b σ₁ T * (σ₁ / σ₂) := by
  unfold dcb
  have e : Real.log b / (σ₁ * Real.sqrt T) * (σ₁ / σ₂)
      = Real.log b / (σ₂ * Real.sqrt T) * (σ₁ / σ₁) := by ring
  rw [e, div_self hσ₁, mul_one]

/-- §4.4: DCB at horizon `T` is the one-year DCB divided by `√T`. -/
theorem dcb_scale_horizon (b σ T : ℝ) : dcb b σ T = dcb b σ 1 / Real.sqrt T := by
  unfold dcb
  rw [Real.sqrt_one, mul_one, div_div]

/-! ### The first-passage formula, quoted -/

/-- **Eq. (A.12), quoted, not derived.** `Φ` is an arbitrary function: the identity below
    is pure algebra and does not depend on what `Φ` is. -/
def firstPassageFormula (Φ : ℝ → ℝ) (X₀ v σ T : ℝ) : ℝ :=
  Φ ((-X₀ - v * T) / (σ * Real.sqrt T))
    + Real.exp (-(2 * v * X₀) / σ ^ 2) * Φ ((-X₀ + v * T) / (σ * Real.sqrt T))

/-- (A.13) to (A.14): with the drift suppressed, (A.12) collapses to `2Φ(−DCB)`. -/
theorem firstPassageFormula_driftless (Φ : ℝ → ℝ) (b σ T : ℝ) :
    firstPassageFormula Φ (Real.log b) 0 σ T = 2 * Φ (-(dcb b σ T)) := by
  have e1 : (-Real.log b - 0 * T) / (σ * Real.sqrt T)
      = -(Real.log b / (σ * Real.sqrt T)) := by ring
  have e2 : (-Real.log b + 0 * T) / (σ * Real.sqrt T)
      = -(Real.log b / (σ * Real.sqrt T)) := by ring
  have e3 : -(2 * 0 * Real.log b) / σ ^ 2 = 0 := by ring
  unfold firstPassageFormula dcb
  rw [e1, e2, e3, Real.exp_zero]
  ring

/-! ### Printed constants

Each rounded figure is stated as its rounding interval. -/

/-- §3.5: β = 0.352 at the base case. -/
theorem base_case_beta : beta 0.044 0.5 = 0.352 := by
  unfold beta
  norm_num

/-- §3.5: c/r prints as 227.27. -/
theorem base_case_perpetuity : (227.265 : ℝ) ≤ 10 / 0.044 ∧ (10 : ℝ) / 0.044 < 227.275 := by
  constructor <;> norm_num

/-- §4.2: β prints as 0.550 and 0.244 at σ = 40% and 60%. -/
theorem beta_sigma_sweep :
    beta 0.044 0.4 = 0.55 ∧ (0.2435 : ℝ) ≤ beta 0.044 0.6 ∧ beta 0.044 0.6 < 0.2445 := by
  unfold beta
  refine ⟨?_, ?_, ?_⟩ <;> norm_num

/-- §4.3: β is 0.240, 0.480 and 0.640 at r = 3%, 6% and 8%. -/
theorem beta_rate_sweep :
    beta 0.03 0.5 = 0.24 ∧ beta 0.06 0.5 = 0.48 ∧ beta 0.08 0.5 = 0.64 := by
  unfold beta
  refine ⟨?_, ?_, ?_⟩ <;> norm_num

/-- §4.3: c/r prints as 333.33, 166.67 and 125.00. -/
theorem perpetuity_rate_sweep :
    (333.325 : ℝ) ≤ 10 / 0.03 ∧ (10 : ℝ) / 0.03 < 333.335 ∧
    (166.665 : ℝ) ≤ 10 / 0.06 ∧ (10 : ℝ) / 0.06 < 166.675 ∧ (10 : ℝ) / 0.08 = 125 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> norm_num

/-- §3.6: the variance drag σ²/2 is 12.5% at σ = 50%. -/
theorem variance_drag_base : (0.5 : ℝ) ^ 2 / 2 = 0.125 := by
  norm_num

/-- §B.4, after (B.15): σ² = 2r falls at σ = 29.7% at the base-case rate. Only the
    arithmetic is stated here. The probabilistic claim attached to it in the paper is out
    of scope. -/
theorem sigma_threshold_base :
    (0.2965 : ℝ) ^ 2 ≤ 2 * 0.044 ∧ 2 * (0.044 : ℝ) < 0.2975 ^ 2 := by
  constructor <;> norm_num

end StructuralCredit
