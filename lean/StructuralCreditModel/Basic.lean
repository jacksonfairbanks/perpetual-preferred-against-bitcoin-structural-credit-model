/-
SPDX-License-Identifier: MIT
Copyright (c) 2026 Jackson Fairbanks

Part of the Lean 4 statements, with proofs, of the closed-form mathematics in:
Fairbanks (2026), "Perpetual Preferred Equity Against Bitcoin: A Closed-Form
Structural Credit Model."

This file: the definitions of paper §3, the breach factor, Appendix B, and the curve
bounds of §3.5.
-/
import Mathlib

noncomputable section

namespace StructuralCredit

open Filter Topology

/-- **Eq. (3.5).** Discount exponent `β = 2r/σ²`. -/
def beta (r σ : ℝ) : ℝ := 2 * r / σ ^ 2

/-- **Eq. (3.6), left side.** Breach factor `(V_B/V₀)^β`. -/
def breachFactor (r σ VB V : ℝ) : ℝ := (VB / V) ^ beta r σ

/-- **Eq. (3.4).** Recovery at breach, `R = (1 − α)·V_B`. -/
def recovery (α VB : ℝ) : ℝ := (1 - α) * VB

/-- **Eq. (3.7).** Closed-form price. -/
def price (C r σ α VB V : ℝ) : ℝ :=
  C / r * (1 - breachFactor r σ VB V) + recovery α VB * breachFactor r σ VB V

/-- **§3.5.** Running yield `C / P₀`. -/
def runningYield (C r σ α VB V : ℝ) : ℝ := C / price C r σ α VB V

/-- **§3.5.** Yield spread: running yield minus `r`. -/
def yieldSpread (C r σ α VB V : ℝ) : ℝ := runningYield C r σ α VB V - r

/-- **Eq. (3.9).** Distance-to-Coverage-Breach, `ln(BCY₀)/(σ√T)`. -/
def dcb (b σ T : ℝ) : ℝ := Real.log b / (σ * Real.sqrt T)

/-- Closed form of the first derivative of the price in the reserve. -/
def priceDeriv (C r σ α VB V : ℝ) : ℝ :=
  (C / r - recovery α VB) * beta r σ * breachFactor r σ VB V / V

/-- Closed form of the second derivative of the price in the reserve. -/
def priceDeriv2 (C r σ α VB V : ℝ) : ℝ :=
  -((C / r - recovery α VB) * beta r σ * (beta r σ + 1) * breachFactor r σ VB V / V ^ 2)

variable {C r σ α VB V : ℝ}

/-! ### Breach factor -/

theorem beta_pos (hr : 0 < r) (hσ : 0 < σ) : 0 < beta r σ :=
  div_pos (mul_pos two_pos hr) (pow_pos hσ 2)

theorem breachFactor_pos (hVB : 0 < VB) (hV : 0 < V) : 0 < breachFactor r σ VB V :=
  Real.rpow_pos_of_pos (div_pos hVB hV) _

theorem breachFactor_lt_one (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V) :
    breachFactor r σ VB V < 1 :=
  Real.rpow_lt_one (div_pos hVB (hVB.trans hV)).le ((div_lt_one (hVB.trans hV)).mpr hV)
    (beta_pos hr hσ)

/-- §3.5: at the barrier the breach factor is one. -/
theorem breachFactor_at_barrier (hVB : VB ≠ 0) : breachFactor r σ VB VB = 1 := by
  unfold breachFactor
  rw [div_self hVB, Real.one_rpow]

/-- §3.3: `(V_B/V₀)^β = BCY^(−β)`, with coverage written `V / VB`. -/
theorem breachFactor_eq_coverage_rpow_neg (hVB : 0 < VB) (hV : 0 < V) :
    breachFactor r σ VB V = (V / VB) ^ (-(beta r σ)) := by
  unfold breachFactor
  rw [Real.rpow_neg (div_pos hV hVB).le, ← Real.inv_rpow (div_pos hV hVB).le, inv_div]

/-- Helper: for a positive reserve the breach factor is a constant times a power of the
    reserve. -/
theorem breachFactor_eq_mul_rpow_neg (hVB : 0 < VB) {x : ℝ} (hx : 0 < x) :
    breachFactor r σ VB x = VB ^ beta r σ * x ^ (-(beta r σ)) := by
  unfold breachFactor
  rw [Real.div_rpow hVB.le hx.le, Real.rpow_neg hx.le, div_eq_mul_inv]

/-! ### Appendix B -/

/-- Eq. (3.8): the zero-recovery base case. -/
theorem price_zero_recovery (C r σ VB V : ℝ) :
    price C r σ 1 VB V = C / r * (1 - breachFactor r σ VB V) := by
  unfold price recovery
  ring

/-- (B.13), second condition of (B.7): `F(V_B) = R`. -/
theorem price_at_barrier (hVB : VB ≠ 0) : price C r σ α VB VB = recovery α VB := by
  unfold price
  rw [breachFactor_at_barrier hVB]
  ring

/-- (B.12), first condition of (B.7): `F(V) → C/r` as `V → ∞`. -/
theorem price_tendsto_perpetuity (hr : 0 < r) (hσ : 0 < σ) :
    Tendsto (price C r σ α VB) atTop (𝓝 (C / r)) := by
  have hβ : 0 < beta r σ := beta_pos hr hσ
  have h1 : Tendsto (fun x : ℝ => VB / x) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop tendsto_id
  have h2 : Tendsto (fun x : ℝ => breachFactor r σ VB x) atTop (𝓝 0) := by
    have h := h1.rpow_const (p := beta r σ) (Or.inr hβ.le)
    rw [Real.zero_rpow hβ.ne'] at h
    exact h
  have h3 : Tendsto (fun x : ℝ => C / r * (1 - breachFactor r σ VB x)
      + recovery α VB * breachFactor r σ VB x) atTop
      (𝓝 (C / r * (1 - 0) + recovery α VB * 0)) :=
    ((h2.const_sub 1).const_mul (C / r)).add (h2.const_mul (recovery α VB))
  have e : C / r * (1 - 0) + recovery α VB * 0 = C / r := by ring
  rw [e] at h3
  exact h3

/-- Helper: derivative of the breach factor in the reserve. -/
theorem hasDerivAt_breachFactor (hVB : 0 < VB) (hV : 0 < V) :
    HasDerivAt (breachFactor r σ VB) (-(beta r σ * breachFactor r σ VB V / V)) V := by
  have h1 : HasDerivAt (fun x : ℝ => VB ^ beta r σ * x ^ (-(beta r σ)))
      (VB ^ beta r σ * (-(beta r σ) * V ^ (-(beta r σ) - 1))) V :=
    (Real.hasDerivAt_rpow_const (Or.inl hV.ne')).const_mul _
  have h2 : breachFactor r σ VB =ᶠ[𝓝 V] fun x : ℝ => VB ^ beta r σ * x ^ (-(beta r σ)) := by
    filter_upwards [Ioi_mem_nhds hV] with x hx
    exact breachFactor_eq_mul_rpow_neg hVB hx
  have h3 := h1.congr_of_eventuallyEq h2
  convert h3 using 1
  rw [breachFactor_eq_mul_rpow_neg hVB hV, Real.rpow_sub_one hV.ne']
  ring

theorem hasDerivAt_price (hVB : 0 < VB) (hV : 0 < V) :
    HasDerivAt (price C r σ α VB) (priceDeriv C r σ α VB V) V := by
  have h := ((hasDerivAt_breachFactor (r := r) (σ := σ) hVB hV).const_mul
    (C / r - recovery α VB)).const_sub (C / r)
  have h2 : price C r σ α VB
      = fun x => C / r - (C / r - recovery α VB) * breachFactor r σ VB x := by
    funext x
    unfold price
    ring
  rw [h2]
  convert h using 1
  unfold priceDeriv
  ring

theorem hasDerivAt_priceDeriv (hVB : 0 < VB) (hV : 0 < V) :
    HasDerivAt (priceDeriv C r σ α VB) (priceDeriv2 C r σ α VB V) V := by
  have h := ((hasDerivAt_breachFactor (r := r) (σ := σ) hVB hV).fun_div (hasDerivAt_id' V)
    hV.ne').const_mul ((C / r - recovery α VB) * beta r σ)
  have h2 : priceDeriv C r σ α VB
      = fun x => (C / r - recovery α VB) * beta r σ * (breachFactor r σ VB x / x) := by
    funext x
    unfold priceDeriv
    ring
  rw [h2]
  convert h using 1
  have e : beta r σ * breachFactor r σ VB V / V * V = beta r σ * breachFactor r σ VB V :=
    div_mul_cancel₀ _ hV.ne'
  unfold priceDeriv2
  rw [neg_mul, e]
  ring

/-- (B.2): `½σ²V²F″ + rVF′ − rF + C = 0`. -/
theorem price_solves_ode (hr : r ≠ 0) (hσ : σ ≠ 0) (hV : V ≠ 0) :
    1 / 2 * σ ^ 2 * V ^ 2 * priceDeriv2 C r σ α VB V + r * V * priceDeriv C r σ α VB V
      - r * price C r σ α VB V + C = 0 := by
  unfold priceDeriv2 priceDeriv price beta
  generalize breachFactor r σ VB V = q
  generalize recovery α VB = R
  field_simp
  ring

/-! ### Curve bounds -/

/-- §3.5: the price stays below the perpetuity value at every finite coverage. -/
theorem price_lt_perpetuity (hVB : 0 < VB) (hV : 0 < V) (hR : recovery α VB < C / r) :
    price C r σ α VB V < C / r := by
  have hq : 0 < breachFactor r σ VB V := breachFactor_pos hVB hV
  unfold price
  nlinarith [mul_pos (sub_pos.mpr hR) hq]

/-- §3.5: above the barrier the price stays above recovery. -/
theorem recovery_lt_price (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (hR : recovery α VB < C / r) : recovery α VB < price C r σ α VB V := by
  have hq : breachFactor r σ VB V < 1 := breachFactor_lt_one hr hσ hVB hV
  unfold price
  nlinarith [mul_pos (sub_pos.mpr hR) (sub_pos.mpr hq)]

theorem price_pos (hC : 0 < C) (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) : 0 < price C r σ α VB V := by
  have hq0 : 0 < breachFactor r σ VB V := breachFactor_pos hVB (hVB.trans hV)
  have hq1 : breachFactor r σ VB V < 1 := breachFactor_lt_one hr hσ hVB hV
  have h1 : 0 < C / r * (1 - breachFactor r σ VB V) :=
    mul_pos (div_pos hC hr) (sub_pos.mpr hq1)
  have h2 : 0 ≤ recovery α VB * breachFactor r σ VB V :=
    mul_nonneg (mul_nonneg (sub_nonneg.mpr hα) hVB.le) hq0.le
  unfold price
  linarith

/-- §3.5: the price is concave in the reserve. -/
theorem priceDeriv2_neg (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB) (hV : 0 < V)
    (hR : recovery α VB < C / r) : priceDeriv2 C r σ α VB V < 0 := by
  have hβ : 0 < beta r σ := beta_pos hr hσ
  have hq : 0 < breachFactor r σ VB V := breachFactor_pos hVB hV
  unfold priceDeriv2
  exact neg_neg_of_pos (div_pos (mul_pos (mul_pos (mul_pos (sub_pos.mpr hR) hβ)
    (add_pos hβ one_pos)) hq) (pow_pos hV 2))

end StructuralCredit
