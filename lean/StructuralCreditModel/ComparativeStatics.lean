/-
SPDX-License-Identifier: MIT
Copyright (c) 2026 Jackson Fairbanks

Part of the Lean 4 statements, with proofs, of the closed-form mathematics in:
Fairbanks (2026), "Perpetual Preferred Equity Against Bitcoin: A Closed-Form
Structural Credit Model."

This file: Table 6 cell by cell, and the barrier-convention mapping of §4.5.
-/
import StructuralCreditModel.Basic

noncomputable section

namespace StructuralCredit

variable {C r σ α VB V V₁ V₂ r₁ r₂ σ₁ σ₂ α₁ α₂ T T₁ T₂ b b₁ b₂ : ℝ}

/-! ### Helpers: how the discount exponent and the breach factor move -/

/-- Helper: the breach factor falls as the reserve rises. -/
theorem breachFactor_strictAnti_coverage (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB)
    (hV₁ : 0 < V₁) (h : V₁ < V₂) : breachFactor r σ VB V₂ < breachFactor r σ VB V₁ :=
  Real.rpow_lt_rpow (div_pos hVB (hV₁.trans h)).le (div_lt_div_of_pos_left hVB hV₁ h)
    (beta_pos hr hσ)

/-- Helper: the discount exponent falls as volatility rises. -/
theorem beta_strictAnti_sigma (hr : 0 < r) (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) :
    beta r σ₂ < beta r σ₁ := by
  have h2 : σ₁ ^ 2 < σ₂ ^ 2 := by
    nlinarith [mul_pos (sub_pos.mpr h) (add_pos hσ₁ (hσ₁.trans h))]
  unfold beta
  exact div_lt_div_of_pos_left (mul_pos two_pos hr) (pow_pos hσ₁ 2) h2

/-- Helper: above the barrier the breach factor rises with volatility. -/
theorem breachFactor_strictMono_sigma (hr : 0 < r) (hVB : 0 < VB) (hV : VB < V)
    (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) : breachFactor r σ₁ VB V < breachFactor r σ₂ VB V :=
  Real.rpow_lt_rpow_of_exponent_gt (div_pos hVB (hVB.trans hV))
    ((div_lt_one (hVB.trans hV)).mpr hV) (beta_strictAnti_sigma hr hσ₁ h)

/-- Helper: the discount exponent rises with the discount rate. -/
theorem beta_strictMono_rate (hσ : 0 < σ) (h : r₁ < r₂) : beta r₁ σ < beta r₂ σ := by
  unfold beta
  exact div_lt_div_of_pos_right (by linarith) (pow_pos hσ 2)

/-- Helper: above the barrier the breach factor falls as the discount rate rises. -/
theorem breachFactor_strictAnti_rate (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (h : r₁ < r₂) : breachFactor r₂ σ VB V < breachFactor r₁ σ VB V :=
  Real.rpow_lt_rpow_of_exponent_gt (div_pos hVB (hVB.trans hV))
    ((div_lt_one (hVB.trans hV)).mpr hV) (beta_strictMono_rate hσ h)

/-- Helper: the breach factor as an exponential in the discount rate. -/
theorem breachFactor_eq_exp (hVB : 0 < VB) (hV : 0 < V) :
    breachFactor r σ VB V = Real.exp (Real.log (VB / V) * (2 / σ ^ 2) * r) := by
  unfold breachFactor beta
  rw [Real.rpow_def_of_pos (div_pos hVB hV)]
  congr 1
  ring

/-- Helper: above the barrier the exponential rate of the breach factor is negative. -/
theorem log_coverage_mul_neg (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V) :
    Real.log (VB / V) * (2 / σ ^ 2) < 0 :=
  mul_neg_of_neg_of_pos
    (Real.log_neg (div_pos hVB (hVB.trans hV)) ((div_lt_one (hVB.trans hV)).mpr hV))
    (div_pos two_pos (pow_pos hσ 2))

/-! ### Helpers: the chord inequality for the exponential

`e^x − 1 > x`, the inequality the paper cites in §4.3, used twice. -/

/-- Helper: a chord of the exponential lies above the curve. -/
theorem exp_chord {s y : ℝ} (hs0 : 0 < s) (hs1 : s < 1) (hy : y ≠ 0) :
    Real.exp (s * y) < 1 - s + s * Real.exp y := by
  have hu : -(s * y) ≠ 0 := neg_ne_zero.mpr (mul_ne_zero hs0.ne' hy)
  have hw : y - s * y ≠ 0 := by
    have e : y - s * y = (1 - s) * y := by ring
    rw [e]
    exact mul_ne_zero (sub_pos.mpr hs1).ne' hy
  have h1 := Real.add_one_lt_exp hu
  have h2 := Real.add_one_lt_exp hw
  have hE : 0 < Real.exp (s * y) := Real.exp_pos _
  have e1 : Real.exp (-(s * y)) * Real.exp (s * y) = 1 := by
    rw [← Real.exp_add, neg_add_cancel, Real.exp_zero]
  have e2 : Real.exp (y - s * y) * Real.exp (s * y) = Real.exp y := by
    rw [← Real.exp_add, sub_add_cancel]
  have h1' : (-(s * y) + 1) * Real.exp (s * y) < 1 := by
    have h := mul_lt_mul_of_pos_right h1 hE
    rw [e1] at h
    exact h
  have h2' : (y - s * y + 1) * Real.exp (s * y) < Real.exp y := by
    have h := mul_lt_mul_of_pos_right h2 hE
    rw [e2] at h
    exact h
  nlinarith [mul_lt_mul_of_pos_left h1' (sub_pos.mpr hs1), mul_lt_mul_of_pos_left h2' hs0]

/-- Helper: the chord inequality between two rates. -/
theorem exp_rate_chord {t : ℝ} (ht : t ≠ 0) (hr₁ : 0 < r₁) (h : r₁ < r₂) :
    r₂ * Real.exp (t * r₁) < r₂ - r₁ + r₁ * Real.exp (t * r₂) := by
  have hr₂ : 0 < r₂ := hr₁.trans h
  have hc := exp_chord (s := r₁ / r₂) (y := t * r₂) (div_pos hr₁ hr₂)
    ((div_lt_one hr₂).mpr h) (mul_ne_zero ht hr₂.ne')
  have e : r₁ / r₂ * (t * r₂) = t * r₁ := by
    have e' : r₁ / r₂ * (t * r₂) = t * r₁ * (r₂ / r₂) := by ring
    rw [e', div_self hr₂.ne', mul_one]
  rw [e] at hc
  have hm := mul_lt_mul_of_pos_left hc hr₂
  have e2 : r₂ * (1 - r₁ / r₂ + r₁ / r₂ * Real.exp (t * r₂))
      = r₂ - r₁ * (r₂ / r₂) + r₁ * Real.exp (t * r₂) * (r₂ / r₂) := by ring
  rw [e2, div_self hr₂.ne', mul_one, mul_one] at hm
  exact hm

/-- Helper: the chord inequality between two rates, in product form. -/
theorem exp_rate_chord_mul {t : ℝ} (ht : t ≠ 0) (hr₁ : 0 < r₁) (h : r₁ < r₂) :
    r₂ * Real.exp (t * r₂) * (1 - Real.exp (t * r₁))
      < r₁ * Real.exp (t * r₁) * (1 - Real.exp (t * r₂)) := by
  have hc := exp_rate_chord (t := -t) (neg_ne_zero.mpr ht) hr₁ h
  have e₁ : Real.exp (-t * r₁) * Real.exp (t * r₁) = 1 := by
    rw [← Real.exp_add, neg_mul, neg_add_cancel, Real.exp_zero]
  have e₂ : Real.exp (-t * r₂) * Real.exp (t * r₂) = 1 := by
    rw [← Real.exp_add, neg_mul, neg_add_cancel, Real.exp_zero]
  have hm := mul_lt_mul_of_pos_right hc
    (mul_pos (Real.exp_pos (t * r₁)) (Real.exp_pos (t * r₂)))
  have l : r₂ * Real.exp (-t * r₁) * (Real.exp (t * r₁) * Real.exp (t * r₂))
      = r₂ * Real.exp (t * r₂) * (Real.exp (-t * r₁) * Real.exp (t * r₁)) := by ring
  have rr : (r₂ - r₁ + r₁ * Real.exp (-t * r₂)) * (Real.exp (t * r₁) * Real.exp (t * r₂))
      = (r₂ - r₁) * (Real.exp (t * r₁) * Real.exp (t * r₂))
        + r₁ * Real.exp (t * r₁) * (Real.exp (-t * r₂) * Real.exp (t * r₂)) := by ring
  rw [l, rr, e₁, e₂] at hm
  linarith

/-! ### Helpers: the rate comparisons in abstract form -/

/-- Helper: the price comparison between two rates, given the chord inequality. -/
theorem price_rate_aux {q₁ q₂ R : ℝ} (hC : 0 < C) (hr₁ : 0 < r₁) (h : r₁ < r₂)
    (hR : 0 ≤ R) (hq : q₂ ≤ q₁) (hch : r₂ * q₁ < r₂ - r₁ + r₁ * q₂) :
    C / r₂ * (1 - q₂) + R * q₂ < C / r₁ * (1 - q₁) + R * q₁ := by
  have hr₂ : 0 < r₂ := hr₁.trans h
  have hA : (1 - q₂) / r₂ < (1 - q₁) / r₁ := by
    rw [div_lt_div_iff₀ hr₂ hr₁]
    linarith
  have h1 : C * ((1 - q₂) / r₂) < C * ((1 - q₁) / r₁) := mul_lt_mul_of_pos_left hA hC
  have h2 : R * q₂ ≤ R * q₁ := mul_le_mul_of_nonneg_left hq hR
  have e₁ : C / r₁ * (1 - q₁) = C * ((1 - q₁) / r₁) := by ring
  have e₂ : C / r₂ * (1 - q₂) = C * ((1 - q₂) / r₂) := by ring
  rw [e₁, e₂]
  linarith

/-- Helper: the yield spread in closed form, with `q` the breach factor. -/
theorem spread_closed_form {q R : ℝ} (hr : 0 < r) (hD : 0 < C * (1 - q) + R * r * q) :
    C / (C / r * (1 - q) + R * q) - r
      = r * q * (C - R * r) / (C * (1 - q) + R * r * q) := by
  have hP : C / r * (1 - q) + R * q = (C * (1 - q) + R * r * q) / r := by
    rw [eq_div_iff hr.ne']
    have e : (C / r * (1 - q) + R * q) * r = C / r * r * (1 - q) + R * r * q := by ring
    rw [e, div_mul_cancel₀ C hr.ne']
  rw [hP, div_div_eq_mul_div, eq_div_iff hD.ne', sub_mul, div_mul_cancel₀ _ hD.ne']
  ring

/-- Helper: the yield-spread comparison between two rates, given the chord inequality. -/
theorem spread_rate_aux {q₁ q₂ R : ℝ} (hC : 0 < C) (hr₁ : 0 < r₁) (h : r₁ < r₂)
    (hR : 0 ≤ R) (hRC : R * r₂ < C) (hq₁ : 0 < q₁) (hq₁' : q₁ < 1) (hq₂ : 0 < q₂)
    (hq₂' : q₂ < 1) (hch : r₂ * q₂ * (1 - q₁) < r₁ * q₁ * (1 - q₂)) :
    C / (C / r₂ * (1 - q₂) + R * q₂) - r₂ < C / (C / r₁ * (1 - q₁) + R * q₁) - r₁ := by
  have hr₂ : 0 < r₂ := hr₁.trans h
  have hD₁ : 0 < C * (1 - q₁) + R * r₁ * q₁ := by
    have h1 := mul_pos hC (sub_pos.mpr hq₁')
    have h2 := mul_nonneg (mul_nonneg hR hr₁.le) hq₁.le
    linarith
  have hD₂ : 0 < C * (1 - q₂) + R * r₂ * q₂ := by
    have h1 := mul_pos hC (sub_pos.mpr hq₂')
    have h2 := mul_nonneg (mul_nonneg hR hr₂.le) hq₂.le
    linarith
  rw [spread_closed_form hr₁ hD₁, spread_closed_form hr₂ hD₂, div_lt_div_iff₀ hD₂ hD₁]
  have ha : 0 < C - R * r₂ := sub_pos.mpr hRC
  have hab : C - R * r₂ ≤ C - R * r₁ := by
    have h1 := mul_nonneg hR (sub_pos.mpr h).le
    linarith
  have hX : C * (r₂ * q₂ * (1 - q₁)) < C * (r₁ * q₁ * (1 - q₂)) :=
    mul_lt_mul_of_pos_left hch hC
  have hY : 0 < C * (r₁ * q₁ * (1 - q₂)) + R * r₁ * r₂ * q₁ * q₂ := by
    have h1 := mul_pos hC (mul_pos (mul_pos hr₁ hq₁) (sub_pos.mpr hq₂'))
    have h2 := mul_nonneg (mul_nonneg (mul_nonneg (mul_nonneg hR hr₁.le) hr₂.le) hq₁.le)
      hq₂.le
    linarith
  have s1 : (C - R * r₂) * (C * (r₂ * q₂ * (1 - q₁)) + R * r₁ * r₂ * q₁ * q₂)
      < (C - R * r₂) * (C * (r₁ * q₁ * (1 - q₂)) + R * r₁ * r₂ * q₁ * q₂) :=
    mul_lt_mul_of_pos_left (by linarith) ha
  have s2 : (C - R * r₂) * (C * (r₁ * q₁ * (1 - q₂)) + R * r₁ * r₂ * q₁ * q₂)
      ≤ (C - R * r₁) * (C * (r₁ * q₁ * (1 - q₂)) + R * r₁ * r₂ * q₁ * q₂) :=
    mul_le_mul_of_nonneg_right hab hY.le
  linarith

/-! ### Table 6, row 1: price.  Signs: BCY +, σ −, r −, α −. -/

/-- Table 6, price, ∂/∂BCY: +. Needs recovery below the perpetuity value. -/
theorem price_strictMono_coverage (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB)
    (hR : recovery α VB < C / r) (hV₁ : 0 < V₁) (h : V₁ < V₂) :
    price C r σ α VB V₁ < price C r σ α VB V₂ := by
  have hq := breachFactor_strictAnti_coverage hr hσ hVB hV₁ h
  unfold price
  nlinarith [mul_pos (sub_pos.mpr hR) (sub_pos.mpr hq)]

/-- Table 6, price, ∂/∂σ: −. Above the barrier. -/
theorem price_strictAnti_sigma (hr : 0 < r) (hVB : 0 < VB) (hV : VB < V)
    (hR : recovery α VB < C / r) (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) :
    price C r σ₂ α VB V < price C r σ₁ α VB V := by
  have hq := breachFactor_strictMono_sigma hr hVB hV hσ₁ h
  unfold price
  nlinarith [mul_pos (sub_pos.mpr hR) (sub_pos.mpr hq)]

/-- Table 6, price, ∂/∂r: −. §4.3: "The price falls as r rises, at every BCY > 1." -/
theorem price_strictAnti_rate (hC : 0 < C) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) (hr₁ : 0 < r₁) (h : r₁ < r₂) :
    price C r₂ σ α VB V < price C r₁ σ α VB V := by
  have hV0 : 0 < V := hVB.trans hV
  have hch := exp_rate_chord (log_coverage_mul_neg hσ hVB hV).ne hr₁ h
  rw [← breachFactor_eq_exp hVB hV0, ← breachFactor_eq_exp hVB hV0] at hch
  unfold price
  exact price_rate_aux hC hr₁ h (mul_nonneg (sub_nonneg.mpr hα) hVB.le)
    (breachFactor_strictAnti_rate hσ hVB hV h).le hch

/-- Table 6, price, ∂/∂α: −. -/
theorem price_strictAnti_alpha (hVB : 0 < VB) (hV : 0 < V) (h : α₁ < α₂) :
    price C r σ α₂ VB V < price C r σ α₁ VB V := by
  have hq : 0 < breachFactor r σ VB V := breachFactor_pos hVB hV
  unfold price recovery
  nlinarith [mul_pos (mul_pos (sub_pos.mpr h) hVB) hq]

/-! ### Table 6, row 2: running yield.  Signs: BCY −, σ +, r +, α +. -/

theorem runningYield_strictAnti_coverage (hC : 0 < C) (hr : 0 < r) (hσ : 0 < σ)
    (hVB : 0 < VB) (hα : α ≤ 1) (hR : recovery α VB < C / r) (hV₁ : VB < V₁) (h : V₁ < V₂) :
    runningYield C r σ α VB V₂ < runningYield C r σ α VB V₁ := by
  unfold runningYield
  exact div_lt_div_of_pos_left hC (price_pos hC hr hσ hVB hV₁ hα)
    (price_strictMono_coverage hr hσ hVB hR (hVB.trans hV₁) h)

theorem runningYield_strictMono_sigma (hC : 0 < C) (hr : 0 < r) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) (hR : recovery α VB < C / r) (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) :
    runningYield C r σ₁ α VB V < runningYield C r σ₂ α VB V := by
  unfold runningYield
  exact div_lt_div_of_pos_left hC (price_pos hC hr (hσ₁.trans h) hVB hV hα)
    (price_strictAnti_sigma hr hVB hV hR hσ₁ h)

theorem runningYield_strictMono_rate (hC : 0 < C) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) (hr₁ : 0 < r₁) (h : r₁ < r₂) :
    runningYield C r₁ σ α VB V < runningYield C r₂ σ α VB V := by
  unfold runningYield
  exact div_lt_div_of_pos_left hC (price_pos hC (hr₁.trans h) hσ hVB hV hα)
    (price_strictAnti_rate hC hσ hVB hV hα hr₁ h)

theorem runningYield_strictMono_alpha (hC : 0 < C) (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB)
    (hV : VB < V) (hα₂ : α₂ ≤ 1) (h : α₁ < α₂) :
    runningYield C r σ α₁ VB V < runningYield C r σ α₂ VB V := by
  unfold runningYield
  exact div_lt_div_of_pos_left hC (price_pos hC hr hσ hVB hV hα₂)
    (price_strictAnti_alpha hVB (hVB.trans hV) h)

/-! ### Table 6, row 3: yield spread.  Signs: BCY −, σ +, r − (starred), α +. -/

theorem yieldSpread_strictAnti_coverage (hC : 0 < C) (hr : 0 < r) (hσ : 0 < σ)
    (hVB : 0 < VB) (hα : α ≤ 1) (hR : recovery α VB < C / r) (hV₁ : VB < V₁) (h : V₁ < V₂) :
    yieldSpread C r σ α VB V₂ < yieldSpread C r σ α VB V₁ := by
  unfold yieldSpread
  exact sub_lt_sub_right (runningYield_strictAnti_coverage hC hr hσ hVB hα hR hV₁ h) r

theorem yieldSpread_strictMono_sigma (hC : 0 < C) (hr : 0 < r) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) (hR : recovery α VB < C / r) (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) :
    yieldSpread C r σ₁ α VB V < yieldSpread C r σ₂ α VB V := by
  unfold yieldSpread
  exact sub_lt_sub_right (runningYield_strictMono_sigma hC hr hVB hV hα hR hσ₁ h) r

/-- Table 6, starred cell: yield spread, ∂/∂r: −. The paper reports this cell as verified
    numerically on a grid. Proved here for every `0 < r₁ < r₂` and every reserve above the
    barrier, provided recovery is below the perpetuity value at the higher rate. -/
theorem yieldSpread_strictAnti_rate (hC : 0 < C) (hσ : 0 < σ) (hVB : 0 < VB) (hV : VB < V)
    (hα : α ≤ 1) (hR : recovery α VB < C / r₂) (hr₁ : 0 < r₁) (h : r₁ < r₂) :
    yieldSpread C r₂ σ α VB V < yieldSpread C r₁ σ α VB V := by
  have hV0 : 0 < V := hVB.trans hV
  have hr₂ : 0 < r₂ := hr₁.trans h
  have hch := exp_rate_chord_mul (log_coverage_mul_neg hσ hVB hV).ne hr₁ h
  rw [← breachFactor_eq_exp hVB hV0, ← breachFactor_eq_exp hVB hV0] at hch
  unfold yieldSpread runningYield price
  exact spread_rate_aux hC hr₁ h (mul_nonneg (sub_nonneg.mpr hα) hVB.le)
    ((lt_div_iff₀ hr₂).mp hR) (breachFactor_pos hVB hV0) (breachFactor_lt_one hr₁ hσ hVB hV)
    (breachFactor_pos hVB hV0) (breachFactor_lt_one hr₂ hσ hVB hV) hch

/-- The starred cell at the paper's base case, zero recovery: no recovery condition needed. -/
theorem yieldSpread_strictAnti_rate_zero_recovery (hC : 0 < C) (hσ : 0 < σ) (hVB : 0 < VB)
    (hV : VB < V) (hr₁ : 0 < r₁) (h : r₁ < r₂) :
    yieldSpread C r₂ σ 1 VB V < yieldSpread C r₁ σ 1 VB V := by
  have hR : recovery 1 VB < C / r₂ := by
    unfold recovery
    rw [sub_self, zero_mul]
    exact div_pos hC (hr₁.trans h)
  exact yieldSpread_strictAnti_rate hC hσ hVB hV le_rfl hR hr₁ h

theorem yieldSpread_strictMono_alpha (hC : 0 < C) (hr : 0 < r) (hσ : 0 < σ) (hVB : 0 < VB)
    (hV : VB < V) (hα₂ : α₂ ≤ 1) (h : α₁ < α₂) :
    yieldSpread C r σ α₁ VB V < yieldSpread C r σ α₂ VB V := by
  unfold yieldSpread
  exact sub_lt_sub_right (runningYield_strictMono_alpha hC hr hσ hVB hV hα₂ h) r

/-! ### Table 6, row 4: DCB.  Signs: BCY +, σ −, T −. -/

theorem dcb_strictMono_coverage (hσ : 0 < σ) (hT : 0 < T) (hb₁ : 0 < b₁) (h : b₁ < b₂) :
    dcb b₁ σ T < dcb b₂ σ T := by
  unfold dcb
  exact div_lt_div_of_pos_right (Real.log_lt_log hb₁ h)
    (mul_pos hσ (Real.sqrt_pos.mpr hT))

/-- Strict only above the barrier, `1 < b`. At `b = 1` DCB is zero for every σ. -/
theorem dcb_strictAnti_sigma (hT : 0 < T) (hb : 1 < b) (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) :
    dcb b σ₂ T < dcb b σ₁ T := by
  have hs : 0 < Real.sqrt T := Real.sqrt_pos.mpr hT
  unfold dcb
  exact div_lt_div_of_pos_left (Real.log_pos hb) (mul_pos hσ₁ hs)
    (mul_lt_mul_of_pos_right h hs)

/-- Strict only above the barrier, `1 < b`. -/
theorem dcb_strictAnti_horizon (hσ : 0 < σ) (hb : 1 < b) (hT₁ : 0 < T₁) (h : T₁ < T₂) :
    dcb b σ T₂ < dcb b σ T₁ := by
  unfold dcb
  exact div_lt_div_of_pos_left (Real.log_pos hb) (mul_pos hσ (Real.sqrt_pos.mpr hT₁))
    (mul_lt_mul_of_pos_left (Real.sqrt_lt_sqrt hT₁.le h) hσ)

/-! ### §4.5: the barrier convention -/

/-- §4.5: at zero recovery, the price at convention κ is the base-convention price
    read at coverage divided by κ. -/
theorem price_barrier_convention (C r σ κ V : ℝ) :
    price C r σ 1 (κ * C) V = price C r σ 1 C (V / κ) := by
  have e : C / (V / κ) = κ * C / V := by
    rw [div_div_eq_mul_div, mul_comm]
  unfold price recovery breachFactor
  rw [e]
  ring

end StructuralCredit
