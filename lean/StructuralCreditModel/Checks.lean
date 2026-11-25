/-
SPDX-License-Identifier: MIT
Copyright (c) 2026 Jackson Fairbanks

Part of the Lean 4 statements, with proofs, of the closed-form mathematics in:
Fairbanks (2026), "Perpetual Preferred Equity Against Bitcoin: A Closed-Form
Structural Credit Model."

This file: two guards on the statements in the other files.

1. Non-vacuity. A theorem whose conditions can never hold says nothing. Each theorem of
   paper §3 to §5 that carries conditions is applied here once, at the paper's base case:
   `C = 10`, `r = 0.044`, `σ = 0.5`, `α = 1`, `V_B = 10`, `V = 50`. Comparisons use
   `V = 100`, `r = 0.06`, `σ = 0.6`, `α = 0.5`, `BCY = 5` and `10`, `T = 5` and `10` as the
   second point. §5 uses a two-tranche stack with dividends 6 and 4 at `κ = 1`.
2. Assumptions pinned. For each theorem the build prints the logical assumptions its proof
   rests on and fails if the list changes. Only the three standard ones of Lean appear:
   `propext`, `Classical.choice` and `Quot.sound`.
-/
import StructuralCreditModel.Subordination
import StructuralCreditModel.Supporting

noncomputable section

namespace StructuralCredit

open Filter Topology

/-! ### Non-vacuity: base-case facts used below -/

/-- Zero recovery is below the perpetuity value at the base-case rate. -/
private theorem base_recovery : recovery 1 10 < (10 : ℝ) / 0.044 := by
  unfold recovery
  norm_num

/-- Zero recovery is below the perpetuity value at the comparison rate. -/
private theorem base_recovery_high_rate : recovery 1 10 < (10 : ℝ) / 0.06 := by
  unfold recovery
  norm_num

/-- The two-tranche stack: a senior dividend of 6 and a junior dividend of 4. -/
private def exampleStack : Fin 2 → ℝ := ![6, 4]

private theorem exampleStack_pos : ∀ k, 0 < exampleStack k := by
  intro k
  fin_cases k <;> simp [exampleStack]

private theorem exampleStack_sum : ∑ k, exampleStack k = 10 := by
  norm_num [exampleStack, Fin.sum_univ_two]

private theorem exampleStack_barrier_pos : 0 < trancheBarrier 1 exampleStack 0 :=
  mul_pos one_pos (cumLoad_pos exampleStack exampleStack_pos 0)

private theorem exampleStack_barrier_lt : trancheBarrier 1 exampleStack 0 < 50 := by
  have h := cumLoad_le_total exampleStack (fun k => (exampleStack_pos k).le) 0
  rw [exampleStack_sum] at h
  unfold trancheBarrier
  linarith

/-! ### Non-vacuity: breach factor, Appendix B, curve bounds -/

example : 0 < beta 0.044 0.5 := beta_pos (by norm_num) (by norm_num)

example : 0 < breachFactor 0.044 0.5 10 50 := breachFactor_pos (by norm_num) (by norm_num)

example : breachFactor 0.044 0.5 10 50 < 1 :=
  breachFactor_lt_one (by norm_num) (by norm_num) (by norm_num) (by norm_num)

example : breachFactor 0.044 0.5 10 10 = 1 := breachFactor_at_barrier (by norm_num)

example : breachFactor 0.044 0.5 10 50 = (50 / 10 : ℝ) ^ (-(beta 0.044 0.5)) :=
  breachFactor_eq_coverage_rpow_neg (by norm_num) (by norm_num)

example : price 10 0.044 0.5 1 10 10 = recovery 1 10 := price_at_barrier (by norm_num)

example : Tendsto (price 10 0.044 0.5 1 10) atTop (𝓝 (10 / 0.044)) :=
  price_tendsto_perpetuity (by norm_num) (by norm_num)

example : HasDerivAt (price 10 0.044 0.5 1 10) (priceDeriv 10 0.044 0.5 1 10 50) 50 :=
  hasDerivAt_price (by norm_num) (by norm_num)

example : HasDerivAt (priceDeriv 10 0.044 0.5 1 10) (priceDeriv2 10 0.044 0.5 1 10 50) 50 :=
  hasDerivAt_priceDeriv (by norm_num) (by norm_num)

example : 1 / 2 * (0.5 : ℝ) ^ 2 * 50 ^ 2 * priceDeriv2 10 0.044 0.5 1 10 50
    + 0.044 * 50 * priceDeriv 10 0.044 0.5 1 10 50 - 0.044 * price 10 0.044 0.5 1 10 50
    + 10 = 0 :=
  price_solves_ode (by norm_num) (by norm_num) (by norm_num)

example : price 10 0.044 0.5 1 10 50 < 10 / 0.044 :=
  price_lt_perpetuity (by norm_num) (by norm_num) base_recovery

example : recovery 1 10 < price 10 0.044 0.5 1 10 50 :=
  recovery_lt_price (by norm_num) (by norm_num) (by norm_num) (by norm_num) base_recovery

example : 0 < price 10 0.044 0.5 1 10 50 :=
  price_pos (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) le_rfl

example : priceDeriv2 10 0.044 0.5 1 10 50 < 0 :=
  priceDeriv2_neg (by norm_num) (by norm_num) (by norm_num) (by norm_num) base_recovery

/-! ### Non-vacuity: Table 6 -/

example : price 10 0.044 0.5 1 10 50 < price 10 0.044 0.5 1 10 100 :=
  price_strictMono_coverage (by norm_num) (by norm_num) (by norm_num) base_recovery
    (by norm_num) (by norm_num)

example : price 10 0.044 0.6 1 10 50 < price 10 0.044 0.5 1 10 50 :=
  price_strictAnti_sigma (by norm_num) (by norm_num) (by norm_num) base_recovery
    (by norm_num) (by norm_num)

example : price 10 0.06 0.5 1 10 50 < price 10 0.044 0.5 1 10 50 :=
  price_strictAnti_rate (by norm_num) (by norm_num) (by norm_num) (by norm_num) le_rfl
    (by norm_num) (by norm_num)

example : price 10 0.044 0.5 1 10 50 < price 10 0.044 0.5 0.5 10 50 :=
  price_strictAnti_alpha (by norm_num) (by norm_num) (by norm_num)

example : runningYield 10 0.044 0.5 1 10 100 < runningYield 10 0.044 0.5 1 10 50 :=
  runningYield_strictAnti_coverage (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    le_rfl base_recovery (by norm_num) (by norm_num)

example : runningYield 10 0.044 0.5 1 10 50 < runningYield 10 0.044 0.6 1 10 50 :=
  runningYield_strictMono_sigma (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    le_rfl base_recovery (by norm_num) (by norm_num)

example : runningYield 10 0.044 0.5 1 10 50 < runningYield 10 0.06 0.5 1 10 50 :=
  runningYield_strictMono_rate (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    le_rfl (by norm_num) (by norm_num)

example : runningYield 10 0.044 0.5 0.5 10 50 < runningYield 10 0.044 0.5 1 10 50 :=
  runningYield_strictMono_alpha (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) le_rfl (by norm_num)

example : yieldSpread 10 0.044 0.5 1 10 100 < yieldSpread 10 0.044 0.5 1 10 50 :=
  yieldSpread_strictAnti_coverage (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    le_rfl base_recovery (by norm_num) (by norm_num)

example : yieldSpread 10 0.044 0.5 1 10 50 < yieldSpread 10 0.044 0.6 1 10 50 :=
  yieldSpread_strictMono_sigma (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    le_rfl base_recovery (by norm_num) (by norm_num)

example : yieldSpread 10 0.06 0.5 1 10 50 < yieldSpread 10 0.044 0.5 1 10 50 :=
  yieldSpread_strictAnti_rate (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    le_rfl base_recovery_high_rate (by norm_num) (by norm_num)

example : yieldSpread 10 0.06 0.5 1 10 50 < yieldSpread 10 0.044 0.5 1 10 50 :=
  yieldSpread_strictAnti_rate_zero_recovery (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num) (by norm_num)

example : yieldSpread 10 0.044 0.5 0.5 10 50 < yieldSpread 10 0.044 0.5 1 10 50 :=
  yieldSpread_strictMono_alpha (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num) le_rfl (by norm_num)

example : dcb 5 0.5 5 < dcb 10 0.5 5 :=
  dcb_strictMono_coverage (by norm_num) (by norm_num) (by norm_num) (by norm_num)

example : dcb 5 0.6 5 < dcb 5 0.5 5 :=
  dcb_strictAnti_sigma (by norm_num) (by norm_num) (by norm_num) (by norm_num)

example : dcb 5 0.5 10 < dcb 5 0.5 5 :=
  dcb_strictAnti_horizon (by norm_num) (by norm_num) (by norm_num) (by norm_num)

/-! ### Non-vacuity: §5 -/

example : trancheBarrier 1 exampleStack 0 ≤ trancheBarrier 1 exampleStack 1 :=
  breach_nested zero_le_one exampleStack (fun k => (exampleStack_pos k).le)
    (Fin.zero_le 1) le_rfl

example : exampleStack 0 / (∑ k, exampleStack k) * compositePrice 0.044 0.5 1 exampleStack 50
    < tranchePrice 0.044 0.5 1 exampleStack 50 0 :=
  prop1_senior_exceeds_pro_rata (by norm_num) (by norm_num) one_pos (by norm_num)
    exampleStack exampleStack_pos (j := 1) Fin.zero_lt_one

example : exampleStack 0 / (∑ k, exampleStack k) * compositePrice 0.044 0.5 1 exampleStack 50
    < tranchePrice 0.044 0.5 1 exampleStack 50 0 :=
  prop1_senior_most (n := 0) (by norm_num) (by norm_num) one_pos (by norm_num)
    exampleStack exampleStack_pos

example : exampleStack (Fin.last 1) / (∑ k, exampleStack k)
    * compositePrice 0.044 0.5 1 exampleStack 50
    = tranchePrice 0.044 0.5 1 exampleStack 50 (Fin.last 1) :=
  prop1_equality_without_junior exampleStack (by rw [exampleStack_sum]; norm_num)
    (Fin.last 1) (cumLoad_last exampleStack)

example : 0 ≤ ∑ k, tranchePrice 0.044 0.5 1 exampleStack 50 k
    - compositePrice 0.044 0.5 1 exampleStack 50 :=
  prop2_seniority_value_nonneg (by norm_num) (by norm_num) one_pos (by norm_num)
    exampleStack exampleStack_pos

example : 0 < ∑ k, tranchePrice 0.044 0.5 1 exampleStack 50 k
    - compositePrice 0.044 0.5 1 exampleStack 50 :=
  prop2_seniority_value_pos (by norm_num) (by norm_num) one_pos (by norm_num)
    exampleStack exampleStack_pos (i := 0) (j := 1) Fin.zero_lt_one

example : trancheBreachFactor 0.044 0.5 1 exampleStack 50 0
    / trancheBreachFactor 0.044 0.5 1 exampleStack 50 1
    = (cumLoad exampleStack 0 / cumLoad exampleStack 1) ^ beta 0.044 0.5 :=
  prop3_convention_invariance one_pos (by norm_num) exampleStack exampleStack_pos 0 1
    0.044 0.5

example : tranchePrice 0.044 0.6 1 exampleStack 50 0
    < tranchePrice 0.044 0.5 1 exampleStack 50 0 :=
  corollary_tranche_short_volatility (by norm_num) exampleStack 0 (exampleStack_pos 0)
    exampleStack_barrier_pos exampleStack_barrier_lt (by norm_num) (by norm_num)

/-! ### Assumptions pinned -/

/-- info: 'StructuralCredit.beta_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms beta_pos

/-- info: 'StructuralCredit.breachFactor_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms breachFactor_pos

/-- info: 'StructuralCredit.breachFactor_lt_one' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms breachFactor_lt_one

/-- info: 'StructuralCredit.breachFactor_at_barrier' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms breachFactor_at_barrier

/-- info: 'StructuralCredit.breachFactor_eq_coverage_rpow_neg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms breachFactor_eq_coverage_rpow_neg

/-- info: 'StructuralCredit.price_zero_recovery' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_zero_recovery

/-- info: 'StructuralCredit.price_at_barrier' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_at_barrier

/-- info: 'StructuralCredit.price_tendsto_perpetuity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_tendsto_perpetuity

/-- info: 'StructuralCredit.hasDerivAt_price' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms hasDerivAt_price

/-- info: 'StructuralCredit.hasDerivAt_priceDeriv' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms hasDerivAt_priceDeriv

/-- info: 'StructuralCredit.price_solves_ode' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_solves_ode

/-- info: 'StructuralCredit.price_lt_perpetuity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_lt_perpetuity

/-- info: 'StructuralCredit.recovery_lt_price' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms recovery_lt_price

/-- info: 'StructuralCredit.price_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_pos

/-- info: 'StructuralCredit.priceDeriv2_neg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms priceDeriv2_neg

/-- info: 'StructuralCredit.price_strictMono_coverage' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_strictMono_coverage

/-- info: 'StructuralCredit.price_strictAnti_sigma' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_strictAnti_sigma

/-- info: 'StructuralCredit.price_strictAnti_rate' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_strictAnti_rate

/-- info: 'StructuralCredit.price_strictAnti_alpha' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_strictAnti_alpha

/-- info: 'StructuralCredit.runningYield_strictAnti_coverage' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms runningYield_strictAnti_coverage

/-- info: 'StructuralCredit.runningYield_strictMono_sigma' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms runningYield_strictMono_sigma

/-- info: 'StructuralCredit.runningYield_strictMono_rate' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms runningYield_strictMono_rate

/-- info: 'StructuralCredit.runningYield_strictMono_alpha' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms runningYield_strictMono_alpha

/-- info: 'StructuralCredit.yieldSpread_strictAnti_coverage' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms yieldSpread_strictAnti_coverage

/-- info: 'StructuralCredit.yieldSpread_strictMono_sigma' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms yieldSpread_strictMono_sigma

/-- info: 'StructuralCredit.yieldSpread_strictAnti_rate' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms yieldSpread_strictAnti_rate

/-- info: 'StructuralCredit.yieldSpread_strictAnti_rate_zero_recovery' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms yieldSpread_strictAnti_rate_zero_recovery

/-- info: 'StructuralCredit.yieldSpread_strictMono_alpha' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms yieldSpread_strictMono_alpha

/-- info: 'StructuralCredit.dcb_strictMono_coverage' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms dcb_strictMono_coverage

/-- info: 'StructuralCredit.dcb_strictAnti_sigma' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms dcb_strictAnti_sigma

/-- info: 'StructuralCredit.dcb_strictAnti_horizon' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms dcb_strictAnti_horizon

/-- info: 'StructuralCredit.price_barrier_convention' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_barrier_convention

/-- info: 'StructuralCredit.tranchePrice_eq_price' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms tranchePrice_eq_price

/-- info: 'StructuralCredit.trancheBreachFactor_last' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms trancheBreachFactor_last

/-- info: 'StructuralCredit.breach_nested' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms breach_nested

/-- info: 'StructuralCredit.prop1_senior_exceeds_pro_rata' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop1_senior_exceeds_pro_rata

/-- info: 'StructuralCredit.prop1_senior_most' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop1_senior_most

/-- info: 'StructuralCredit.prop1_equality_without_junior' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop1_equality_without_junior

/-- info: 'StructuralCredit.prop2_seniority_value' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop2_seniority_value

/-- info: 'StructuralCredit.prop2_seniority_value_nonneg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop2_seniority_value_nonneg

/-- info: 'StructuralCredit.prop2_seniority_value_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop2_seniority_value_pos

/-- info: 'StructuralCredit.prop3_convention_invariance' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms prop3_convention_invariance

/-- info: 'StructuralCredit.corollary_tranche_short_volatility' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms corollary_tranche_short_volatility

/-- info: 'StructuralCredit.indicial_roots' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms indicial_roots

/-- info: 'StructuralCredit.laplace_exponent_roots' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms laplace_exponent_roots

/-- info: 'StructuralCredit.closed_form_from_general_solution' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms closed_form_from_general_solution

/-- info: 'StructuralCredit.price_tendsto_perpetuity_of_sigma_zero' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_tendsto_perpetuity_of_sigma_zero

/-- info: 'StructuralCredit.price_tendsto_recovery_of_sigma_top' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_tendsto_recovery_of_sigma_top

/--
info: 'StructuralCredit.price_strictAnti_coverage_of_perpetuity_lt_recovery' depends on axioms: [propext,
 Classical.choice,
 Quot.sound]
-/
#guard_msgs in
#print axioms price_strictAnti_coverage_of_perpetuity_lt_recovery

/-- info: 'StructuralCredit.recovery_lt_perpetuity_one_year' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms recovery_lt_perpetuity_one_year

/-- info: 'StructuralCredit.yieldSpread_pos' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms yieldSpread_pos

/-- info: 'StructuralCredit.price_scale' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms price_scale

/-- info: 'StructuralCredit.runningYield_scale' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms runningYield_scale

/-- info: 'StructuralCredit.dcb_at_barrier' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms dcb_at_barrier

/-- info: 'StructuralCredit.dcb_scale_sigma' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms dcb_scale_sigma

/-- info: 'StructuralCredit.dcb_scale_horizon' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms dcb_scale_horizon

/-- info: 'StructuralCredit.firstPassageFormula_driftless' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms firstPassageFormula_driftless

/-- info: 'StructuralCredit.base_case_beta' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms base_case_beta

/-- info: 'StructuralCredit.base_case_perpetuity' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms base_case_perpetuity

/-- info: 'StructuralCredit.beta_sigma_sweep' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms beta_sigma_sweep

/-- info: 'StructuralCredit.beta_rate_sweep' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms beta_rate_sweep

/-- info: 'StructuralCredit.perpetuity_rate_sweep' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms perpetuity_rate_sweep

/-- info: 'StructuralCredit.variance_drag_base' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms variance_drag_base

/-- info: 'StructuralCredit.sigma_threshold_base' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms sigma_threshold_base

end StructuralCredit
