/-
SPDX-License-Identifier: MIT
Copyright (c) 2026 Jackson Fairbanks

Part of the Lean 4 statements, with proofs, of the closed-form mathematics in:
Fairbanks (2026), "Perpetual Preferred Equity Against Bitcoin: A Closed-Form
Structural Credit Model."

This file: §5, subordination. Tranches are indexed by `Fin n`, most senior first, so
tranche `0` is the paper's tranche 1.
-/
import StructuralCreditModel.ComparativeStatics

noncomputable section

namespace StructuralCredit

variable {r σ κ V σ₁ σ₂ : ℝ}

section Subordination

variable {n : ℕ}

/-- **Eq. (5.1).** Cumulative dividend load of tranche `i`: its own dividend plus every
    dividend senior to it. -/
def cumLoad (c : Fin n → ℝ) (i : Fin n) : ℝ := ∑ j ∈ Finset.Iic i, c j

/-- **Eq. (5.2).** Tranche barrier `K_i = κ·D_i`. -/
def trancheBarrier (κ : ℝ) (c : Fin n → ℝ) (i : Fin n) : ℝ := κ * cumLoad c i

/-- **Eq. (5.4).** Tranche breach factor `q_i = (K_i/V₀)^β`. -/
def trancheBreachFactor (r σ κ : ℝ) (c : Fin n → ℝ) (V : ℝ) (i : Fin n) : ℝ :=
  breachFactor r σ (trancheBarrier κ c i) V

/-- **Eq. (5.4).** Tranche price `P_i = (c_i/r)(1 − q_i)`. -/
def tranchePrice (r σ κ : ℝ) (c : Fin n → ℝ) (V : ℝ) (i : Fin n) : ℝ :=
  c i / r * (1 - trancheBreachFactor r σ κ c V i)

/-- Breach factor at the whole-stack barrier `κ·C`. This is the paper's `q_n`. -/
def stackBreachFactor (r σ κ : ℝ) (c : Fin n → ℝ) (V : ℝ) : ℝ :=
  breachFactor r σ (κ * ∑ j, c j) V

/-- **§5.3.** Composite value `P_comp = (C/r)(1 − q_n)`. -/
def compositePrice (r σ κ : ℝ) (c : Fin n → ℝ) (V : ℝ) : ℝ :=
  (∑ j, c j) / r * (1 - stackBreachFactor r σ κ c V)

/-! ### Helpers: cumulative loads and breach factors across the stack -/

/-- Helper: the cumulative load does not fall with juniority. -/
theorem cumLoad_mono (c : Fin n → ℝ) (hc : ∀ k, 0 ≤ c k) {i j : Fin n} (hij : i ≤ j) :
    cumLoad c i ≤ cumLoad c j := by
  unfold cumLoad
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.Iic_subset_Iic.mpr hij)
    fun k _ _ => hc k

/-- Helper: every cumulative load is positive when every dividend is. -/
theorem cumLoad_pos (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) (i : Fin n) : 0 < cumLoad c i := by
  unfold cumLoad
  exact Finset.sum_pos (fun k _ => hc k) Finset.nonempty_Iic

/-- Helper: no cumulative load exceeds the whole-stack load. -/
theorem cumLoad_le_total (c : Fin n → ℝ) (hc : ∀ k, 0 ≤ c k) (i : Fin n) :
    cumLoad c i ≤ ∑ k, c k := by
  unfold cumLoad
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _) fun k _ _ => hc k

/-- Helper: a tranche with a tranche junior to it carries less than the whole-stack load. -/
theorem cumLoad_lt_total (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) {i j : Fin n} (hij : i < j) :
    cumLoad c i < ∑ k, c k := by
  unfold cumLoad
  exact Finset.sum_lt_sum_of_subset (Finset.subset_univ _) (Finset.mem_univ j)
    (fun hmem => absurd (Finset.mem_Iic.mp hmem) (not_le.mpr hij)) (hc j)
    fun k _ _ => (hc k).le

/-- Helper: the most junior tranche carries the whole-stack load. -/
theorem cumLoad_last (c : Fin (n + 1) → ℝ) : cumLoad c (Fin.last n) = ∑ k, c k := by
  unfold cumLoad
  congr 1
  ext k
  simp [Fin.le_last]

/-- Helper: no tranche's breach factor exceeds the whole-stack factor. -/
theorem trancheBreachFactor_le_stack (hr : 0 < r) (hσ : 0 < σ) (hκ : 0 < κ) (hV : 0 < V)
    (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) (i : Fin n) :
    trancheBreachFactor r σ κ c V i ≤ stackBreachFactor r σ κ c V := by
  unfold trancheBreachFactor stackBreachFactor breachFactor trancheBarrier
  exact Real.rpow_le_rpow (div_nonneg (mul_nonneg hκ.le (cumLoad_pos c hc i).le) hV.le)
    (div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left (cumLoad_le_total c (fun k => (hc k).le) i) hκ.le) hV.le)
    (beta_pos hr hσ).le

/-- Helper: a tranche with a tranche junior to it has a breach factor below the
    whole-stack factor. -/
theorem trancheBreachFactor_lt_stack (hr : 0 < r) (hσ : 0 < σ) (hκ : 0 < κ) (hV : 0 < V)
    (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) {i j : Fin n} (hij : i < j) :
    trancheBreachFactor r σ κ c V i < stackBreachFactor r σ κ c V := by
  unfold trancheBreachFactor stackBreachFactor breachFactor trancheBarrier
  exact Real.rpow_lt_rpow (div_nonneg (mul_nonneg hκ.le (cumLoad_pos c hc i).le) hV.le)
    (div_lt_div_of_pos_right (mul_lt_mul_of_pos_left (cumLoad_lt_total c hc hij) hκ) hV)
    (beta_pos hr hσ)

/-- Helper: a pro-rata share of the composite, with the whole-stack load cancelled. -/
theorem pro_rata_cancel {a S q : ℝ} (hS : S ≠ 0) :
    a / S * (S / r * (1 - q)) = a / r * (1 - q) := by
  have e : a / S * (S / r * (1 - q)) = a / r * (1 - q) * (S / S) := by ring
  rw [e, div_self hS, mul_one]

/-! ### The stack on the one curve -/

/-- §5: each tranche is priced by eq. (3.7) at zero recovery, at its own barrier. -/
theorem tranchePrice_eq_price (c : Fin n → ℝ) (i : Fin n) :
    tranchePrice r σ κ c V i = price (c i) r σ 1 (trancheBarrier κ c i) V := by
  unfold tranchePrice trancheBreachFactor
  rw [price_zero_recovery]

/-- The most junior tranche's breach factor is the whole-stack factor `q_n`. -/
theorem trancheBreachFactor_last (c : Fin (n + 1) → ℝ) :
    trancheBreachFactor r σ κ c V (Fin.last n) = stackBreachFactor r σ κ c V := by
  unfold trancheBreachFactor stackBreachFactor trancheBarrier
  rw [cumLoad_last]

/-- Eq. (5.3), in level form: whenever the reserve is at or below a tranche's barrier, it is
    at or below the barrier of every tranche junior to it. -/
theorem breach_nested (hκ : 0 ≤ κ) (c : Fin n → ℝ) (hc : ∀ k, 0 ≤ c k) {i j : Fin n}
    (hij : i ≤ j) {v : ℝ} (hv : v ≤ trancheBarrier κ c i) : v ≤ trancheBarrier κ c j :=
  hv.trans (mul_le_mul_of_nonneg_left (cumLoad_mono c hc hij) hκ)

/-! ### Three propositions and the corollary -/

/-- **Proposition 1.** A tranche with at least one tranche junior to it is worth more than
    its pro-rata share of the composite. -/
theorem prop1_senior_exceeds_pro_rata (hr : 0 < r) (hσ : 0 < σ) (hκ : 0 < κ) (hV : 0 < V)
    (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) {i j : Fin n} (hij : i < j) :
    c i / (∑ k, c k) * compositePrice r σ κ c V < tranchePrice r σ κ c V i := by
  have hS : 0 < ∑ k, c k := (cumLoad_pos c hc i).trans (cumLoad_lt_total c hc hij)
  have hq := trancheBreachFactor_lt_stack hr hσ hκ hV c hc hij
  unfold compositePrice tranchePrice
  rw [pro_rata_cancel hS.ne']
  exact mul_lt_mul_of_pos_left (sub_lt_sub_left hq 1) (div_pos (hc i) hr)

/-- Proposition 1 as printed: the senior-most tranche of a stack of at least two. -/
theorem prop1_senior_most (hr : 0 < r) (hσ : 0 < σ) (hκ : 0 < κ) (hV : 0 < V)
    (c : Fin (n + 2) → ℝ) (hc : ∀ k, 0 < c k) :
    c 0 / (∑ k, c k) * compositePrice r σ κ c V < tranchePrice r σ κ c V 0 :=
  prop1_senior_exceeds_pro_rata hr hσ hκ hV c hc Fin.zero_lt_one

/-- Why Proposition 1 needs a tranche below: a tranche with nothing junior to it, in
    particular the only tranche of a one-tranche stack, gets exactly its pro-rata share. -/
theorem prop1_equality_without_junior (c : Fin n → ℝ) (hC : (∑ k, c k) ≠ 0) (i : Fin n)
    (hlast : cumLoad c i = ∑ k, c k) :
    c i / (∑ k, c k) * compositePrice r σ κ c V = tranchePrice r σ κ c V i := by
  unfold compositePrice tranchePrice trancheBreachFactor stackBreachFactor trancheBarrier
  rw [hlast]
  exact pro_rata_cancel hC

/-- **Proposition 2, eq. (5.5).** Seniority value in closed form. -/
theorem prop2_seniority_value (c : Fin n → ℝ) :
    ∑ k, tranchePrice r σ κ c V k - compositePrice r σ κ c V
      = 1 / r * ∑ k, c k * (stackBreachFactor r σ κ c V - trancheBreachFactor r σ κ c V k) := by
  unfold compositePrice tranchePrice
  rw [Finset.mul_sum, Finset.sum_div, Finset.sum_mul, ← Finset.sum_sub_distrib]
  refine Finset.sum_congr rfl fun k _ => ?_
  ring

/-- Proposition 2: the seniority value is non-negative. -/
theorem prop2_seniority_value_nonneg (hr : 0 < r) (hσ : 0 < σ) (hκ : 0 < κ) (hV : 0 < V)
    (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) :
    0 ≤ ∑ k, tranchePrice r σ κ c V k - compositePrice r σ κ c V := by
  rw [prop2_seniority_value]
  exact mul_nonneg (one_div_pos.mpr hr).le (Finset.sum_nonneg fun k _ =>
    mul_nonneg (hc k).le (sub_nonneg.mpr (trancheBreachFactor_le_stack hr hσ hκ hV c hc k)))

/-- Proposition 2: strictly positive for a stack of at least two tranches. -/
theorem prop2_seniority_value_pos (hr : 0 < r) (hσ : 0 < σ) (hκ : 0 < κ) (hV : 0 < V)
    (c : Fin n → ℝ) (hc : ∀ k, 0 < c k) {i j : Fin n} (hij : i < j) :
    0 < ∑ k, tranchePrice r σ κ c V k - compositePrice r σ κ c V := by
  rw [prop2_seniority_value]
  refine mul_pos (one_div_pos.mpr hr) (Finset.sum_pos' (fun k _ =>
    mul_nonneg (hc k).le (sub_nonneg.mpr (trancheBreachFactor_le_stack hr hσ hκ hV c hc k)))
    ⟨i, Finset.mem_univ i, ?_⟩)
  exact mul_pos (hc i) (sub_pos.mpr (trancheBreachFactor_lt_stack hr hσ hκ hV c hc hij))

/-- **Proposition 3.** Cross-tranche breach-factor ratios do not depend on the barrier
    convention: the right side contains no `κ`. -/
theorem prop3_convention_invariance (hκ : 0 < κ) (hV : 0 < V) (c : Fin n → ℝ)
    (hc : ∀ k, 0 < c k) (i j : Fin n) (r σ : ℝ) :
    trancheBreachFactor r σ κ c V i / trancheBreachFactor r σ κ c V j
      = (cumLoad c i / cumLoad c j) ^ beta r σ := by
  unfold trancheBreachFactor breachFactor trancheBarrier
  rw [← Real.div_rpow (div_nonneg (mul_nonneg hκ.le (cumLoad_pos c hc i).le) hV.le)
    (div_nonneg (mul_nonneg hκ.le (cumLoad_pos c hc j).le) hV.le),
    div_div_div_cancel_right₀ hV.ne', mul_div_mul_left _ _ hκ.ne']

/-- **Corollary (volatility).** Every tranche above its barrier is short volatility. -/
theorem corollary_tranche_short_volatility (hr : 0 < r) (c : Fin n → ℝ) (i : Fin n)
    (hci : 0 < c i) (hK : 0 < trancheBarrier κ c i) (hcov : trancheBarrier κ c i < V)
    (hσ₁ : 0 < σ₁) (h : σ₁ < σ₂) :
    tranchePrice r σ₂ κ c V i < tranchePrice r σ₁ κ c V i := by
  have hR : recovery 1 (trancheBarrier κ c i) < c i / r := by
    unfold recovery
    rw [sub_self, zero_mul]
    exact div_pos hci hr
  rw [tranchePrice_eq_price, tranchePrice_eq_price]
  exact price_strictAnti_sigma hr hK hcov hR hσ₁ h

end Subordination

end StructuralCredit
