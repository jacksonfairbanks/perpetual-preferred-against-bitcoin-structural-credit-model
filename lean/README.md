# Lean 4: the closed-form mathematics, machine-checked

This folder states the closed-form mathematics of the paper in Lean 4 and proves it against Mathlib. The Lean kernel checks every proof each time the build runs.

## What is proved

Taking the closed-form price, eq. (3.7), and Distance-to-Coverage-Breach, eq. (3.9), as definitions:

- The price meets both boundary conditions of (B.7) and solves the perpetual ODE (B.2).
- The four boundary cases of Section 3.5 hold, (B.12) to (B.15).
- Every non-zero sign in Table 6 holds, under the conditions listed in the table below. The zero cells hold by construction: the price, the running yield and the yield spread take no horizon, and DCB takes no discount rate and no recovery parameter.
- The barrier-convention mapping of Section 4.5 holds.
- Propositions 1 to 3 and the volatility corollary of Section 5 hold.

Table 6 marks the yield spread's response to the discount rate as verified numerically. It is proved here: for every pair of discount rates `0 < r₁ < r₂` and every reserve above the barrier, with `C > 0`, `σ > 0`, `V_B > 0` and `α ≤ 1`, provided recovery is below the perpetuity value at the higher rate, `(1 − α)·V_B < C/r₂`. At zero recovery, the paper's base case, that last condition always holds, and a second theorem states the result without it.

Three notes on how the statements are written:

- Each Table 6 sign is stated as a strict inequality between two values of the input, not as a derivative. A `+` reads "a higher input gives a strictly higher output".
- The ODE (B.2) is stated on the two closed-form derivatives of the price. `hasDerivAt_price` and `hasDerivAt_priceDeriv` prove that those closed forms are the derivatives.
- The volatility corollary is stated as "the tranche price falls as volatility rises". The derivative formula and the remark on its magnitude that follow it in the paper are not stated.

## What is not proved

- The derivation of the closed form from the stochastic model: the first-passage transform of Appendix A.2 and the no-arbitrage step of Appendix B.1.
- The first-passage distribution (A.12). It appears here as a quoted formula only.
- The ordering of breach times along a path, eq. (5.3). What is proved is the ordering of the tranche barriers that produces it.
- The numeric cells of Tables 1 to 5 and Table C.1. `verify_tables.py` reproduces those.

## What Lean cannot check

Whether the model's assumptions describe any reserve or any instrument. Lean checks that the conclusions follow from the definitions. Section 6.3 of the paper sets out the limitations.

## Statements

Symbols are the paper's. `V` is the reserve `V_0`, `V_B` the coverage barrier, `C` the annual dividend payments, `R = (1 − α)·V_B` the recovery, `β = 2r/σ²` the discount exponent, `q = (V_B/V)^β` the breach factor, `P` the price and `y` the running yield. In Section 5, `c_i` is tranche `i`'s dividend, `D_i` its cumulative dividend load, `K_i = κ·D_i` its barrier, `q_i` its breach factor, `q_n` the whole-stack breach factor and `C` the sum of the `c_i`. The Lean files index tranches from zero, so tranche `0` there is the paper's tranche 1.

Each row is one theorem. A row with no conditions holds for all real inputs.

### `StructuralCreditModel/Basic.lean`: breach factor, Appendix B, curve bounds

| Theorem | Paper | Reads as | Conditions |
|---|---|---|---|
| `beta_pos` | eq. (3.5) | The discount exponent `β` is positive. | `r > 0`, `σ > 0` |
| `breachFactor_pos` | eq. (3.6) | The breach factor is positive. | `V_B > 0`, `V > 0` |
| `breachFactor_lt_one` | eq. (3.6) | Above the barrier the breach factor is below one. | `r > 0`, `σ > 0`, `V_B > 0`, `V > V_B` |
| `breachFactor_at_barrier` | §3.5 | At the barrier the breach factor is one. | `V_B ≠ 0` |
| `breachFactor_eq_coverage_rpow_neg` | §3.3 | `(V_B/V)^β = (V/V_B)^(−β)`: the breach factor written in coverage. | `V_B > 0`, `V > 0` |
| `price_zero_recovery` | eq. (3.8) | At `α = 1` the price is `(C/r)·[1 − (V_B/V)^β]`. | none |
| `price_at_barrier` | (B.13), (B.7) | At `V = V_B` the price is `R`. | `V_B ≠ 0` |
| `price_tendsto_perpetuity` | (B.12), (B.7) | As `V → ∞` the price tends to `C/r`. | `r > 0`, `σ > 0` |
| `hasDerivAt_price` | Appendix B | The first derivative of the price in the reserve is `(C/r − R)·β·q/V`. | `V_B > 0`, `V > 0` |
| `hasDerivAt_priceDeriv` | Appendix B | The second derivative is `−(C/r − R)·β·(β + 1)·q/V²`. | `V_B > 0`, `V > 0` |
| `price_solves_ode` | (B.2) | `½σ²V²F″ + rVF′ − rF + C = 0`, with `F` the price and `F′`, `F″` the two closed forms above. | `r ≠ 0`, `σ ≠ 0`, `V ≠ 0` |
| `price_lt_perpetuity` | §3.5 | The price is below `C/r` at every finite reserve. | `V_B > 0`, `V > 0`, `R < C/r` |
| `recovery_lt_price` | §3.5 | Above the barrier the price is above `R`. | `r > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `R < C/r` |
| `price_pos` | §3.5 | Above the barrier the price is positive. | `C > 0`, `r > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α ≤ 1` |
| `priceDeriv2_neg` | §3.5 | The second derivative is negative: the price is concave in the reserve. | `r > 0`, `σ > 0`, `V_B > 0`, `V > 0`, `R < C/r` |

### `StructuralCreditModel/ComparativeStatics.lean`: Table 6 and Section 4.5

| Theorem | Paper | Reads as | Conditions |
|---|---|---|---|
| `price_strictMono_coverage` | Table 6, price, BCY: `+` | If `V₁ < V₂` then `P(V₁) < P(V₂)`. | `r > 0`, `σ > 0`, `V_B > 0`, `V₁ > 0`, `R < C/r` |
| `price_strictAnti_sigma` | Table 6, price, σ: `−` | If `σ₁ < σ₂` then `P(σ₂) < P(σ₁)`. | `r > 0`, `V_B > 0`, `V > V_B`, `σ₁ > 0`, `R < C/r` |
| `price_strictAnti_rate` | Table 6, price, r: `−`. §4.3 | If `r₁ < r₂` then `P(r₂) < P(r₁)`. | `C > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α ≤ 1`, `r₁ > 0` |
| `price_strictAnti_alpha` | Table 6, price, α: `−` | If `α₁ < α₂` then `P(α₂) < P(α₁)`. | `V_B > 0`, `V > 0` |
| `runningYield_strictAnti_coverage` | Table 6, running yield, BCY: `−` | If `V₁ < V₂` then `y(V₂) < y(V₁)`. | `C > 0`, `r > 0`, `σ > 0`, `V_B > 0`, `V₁ > V_B`, `α ≤ 1`, `R < C/r` |
| `runningYield_strictMono_sigma` | Table 6, running yield, σ: `+` | If `σ₁ < σ₂` then `y(σ₁) < y(σ₂)`. | `C > 0`, `r > 0`, `V_B > 0`, `V > V_B`, `σ₁ > 0`, `α ≤ 1`, `R < C/r` |
| `runningYield_strictMono_rate` | Table 6, running yield, r: `+` | If `r₁ < r₂` then `y(r₁) < y(r₂)`. | `C > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α ≤ 1`, `r₁ > 0` |
| `runningYield_strictMono_alpha` | Table 6, running yield, α: `+` | If `α₁ < α₂` then `y(α₁) < y(α₂)`. | `C > 0`, `r > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α₂ ≤ 1` |
| `yieldSpread_strictAnti_coverage` | Table 6, yield spread, BCY: `−` | If `V₁ < V₂` then the spread at `V₂` is below the spread at `V₁`. | `C > 0`, `r > 0`, `σ > 0`, `V_B > 0`, `V₁ > V_B`, `α ≤ 1`, `R < C/r` |
| `yieldSpread_strictMono_sigma` | Table 6, yield spread, σ: `+` | If `σ₁ < σ₂` then the spread at `σ₁` is below the spread at `σ₂`. | `C > 0`, `r > 0`, `V_B > 0`, `V > V_B`, `σ₁ > 0`, `α ≤ 1`, `R < C/r` |
| `yieldSpread_strictAnti_rate` | Table 6, yield spread, r: `−`, the starred cell | If `r₁ < r₂` then the spread at `r₂` is below the spread at `r₁`. | `C > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α ≤ 1`, `r₁ > 0`, `(1 − α)·V_B < C/r₂` |
| `yieldSpread_strictAnti_rate_zero_recovery` | Table 6, the starred cell, at `α = 1` | The same at zero recovery, with no recovery condition. | `C > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `r₁ > 0` |
| `yieldSpread_strictMono_alpha` | Table 6, yield spread, α: `+` | If `α₁ < α₂` then the spread at `α₁` is below the spread at `α₂`. | `C > 0`, `r > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α₂ ≤ 1` |
| `dcb_strictMono_coverage` | Table 6, DCB, BCY: `+` | If `BCY₁ < BCY₂` then DCB at `BCY₁` is below DCB at `BCY₂`. | `σ > 0`, `T > 0`, `BCY₁ > 0` |
| `dcb_strictAnti_sigma` | Table 6, DCB, σ: `−` | If `σ₁ < σ₂` then DCB at `σ₂` is below DCB at `σ₁`. | `T > 0`, `BCY > 1`, `σ₁ > 0` |
| `dcb_strictAnti_horizon` | Table 6, DCB, T: `−` | If `T₁ < T₂` then DCB at `T₂` is below DCB at `T₁`. | `σ > 0`, `BCY > 1`, `T₁ > 0` |
| `price_barrier_convention` | §4.5 | At `α = 1`, the price with barrier `κ·C` at reserve `V` equals the price with barrier `C` at reserve `V/κ`. | none |

### `StructuralCreditModel/Subordination.lean`: Section 5

| Theorem | Paper | Reads as | Conditions |
|---|---|---|---|
| `tranchePrice_eq_price` | §5, eq. (5.4) | Tranche `i`'s price is eq. (3.7) at `α = 1`, with dividend `c_i` and barrier `K_i`. | none |
| `trancheBreachFactor_last` | §5.3 | The most junior tranche's breach factor is the whole-stack factor `q_n`. | none |
| `breach_nested` | eq. (5.3) | If tranche `j` is junior to tranche `i`, or the same tranche, a reserve at or below `K_i` is at or below `K_j`. | `κ ≥ 0`, every `c_k ≥ 0` |
| `prop1_senior_exceeds_pro_rata` | Proposition 1 | A tranche with a tranche junior to it has `P_i > (c_i/C)·P_comp`. | `r > 0`, `σ > 0`, `κ > 0`, `V > 0`, every `c_k > 0`, some tranche junior to `i` |
| `prop1_senior_most` | Proposition 1 | As printed: in a stack of at least two tranches, `P_1 > (c_1/C)·P_comp`. | `r > 0`, `σ > 0`, `κ > 0`, `V > 0`, every `c_k > 0`, `n ≥ 2` |
| `prop1_equality_without_junior` | Proposition 1 | A tranche that carries the whole-stack load has `P_i = (c_i/C)·P_comp`. With one tranche the two sides of Proposition 1 are equal. | `C ≠ 0`, `D_i = C` |
| `prop2_seniority_value` | Proposition 2, eq. (5.5) | `Σ P_i − P_comp = (1/r)·Σ c_i·(q_n − q_i)`. | none |
| `prop2_seniority_value_nonneg` | Proposition 2 | `Σ P_i − P_comp ≥ 0`. | `r > 0`, `σ > 0`, `κ > 0`, `V > 0`, every `c_k > 0` |
| `prop2_seniority_value_pos` | Proposition 2 | `Σ P_i − P_comp > 0` for a stack of at least two tranches. | `r > 0`, `σ > 0`, `κ > 0`, `V > 0`, every `c_k > 0`, `n ≥ 2` |
| `prop3_convention_invariance` | Proposition 3 | `q_i/q_j = (D_i/D_j)^β`. The right side contains no `κ`. | `κ > 0`, `V > 0`, every `c_k > 0` |
| `corollary_tranche_short_volatility` | Corollary (volatility) | If `σ₁ < σ₂` then `P_i(σ₂) < P_i(σ₁)`. | `r > 0`, `c_i > 0`, `K_i > 0`, `V > K_i`, `σ₁ > 0` |

### `StructuralCreditModel/Supporting.lean`: supporting statements

| Theorem | Paper | Reads as | Conditions |
|---|---|---|---|
| `indicial_roots` | (B.4), (B.5) | `σ²a² + (2r − σ²)a − 2r = 0` exactly when `a = 1` or `a = −β`. | `σ ≠ 0` |
| `laplace_exponent_roots` | (A.7), (A.8) | `½σ²λ² + (r − σ²/2)λ − r = 0` exactly when `λ = 1` or `λ = −β`. | `σ ≠ 0` |
| `closed_form_from_general_solution` | (B.6) to (B.11) | If `C/r + A₁·V + A₂·V^(−β)` tends to `C/r` as `V → ∞` and equals `R` at `V_B`, it equals the closed-form price at every `V > 0`. | `r > 0`, `σ > 0`, `V_B > 0` |
| `price_tendsto_perpetuity_of_sigma_zero` | (B.14) | As `σ → 0` from above, the price tends to `C/r`. | `r > 0`, `V_B > 0`, `V > V_B` |
| `price_tendsto_recovery_of_sigma_top` | (B.15) | As `σ → ∞` the price tends to `R`. | `V_B > 0`, `V > 0` |
| `price_strictAnti_coverage_of_perpetuity_lt_recovery` | Table 6, price, BCY | If `R > C/r` the price falls as the reserve rises. The condition `R < C/r` on the price's coverage sign cannot be dropped. | `r > 0`, `σ > 0`, `V_B > 0`, `V₁ > 0`, `R > C/r` |
| `recovery_lt_perpetuity_one_year` | eq. (3.3), eq. (3.4) | At the one-year convention, `V_B = C`, recovery is below the perpetuity value: `R < C/r`. | `C > 0`, `α ≥ 0`, `0 < r < 1` |
| `yieldSpread_pos` | §3.5 | Above the barrier the yield spread is positive. | `C > 0`, `r > 0`, `σ > 0`, `V_B > 0`, `V > V_B`, `α ≤ 1`, `R < C/r` |
| `price_scale` | §4, opening | Multiplying `C`, `V_B` and `V` by `m` multiplies the price by `m`. | `m ≠ 0` |
| `runningYield_scale` | §4, opening | The same scaling leaves the running yield unchanged. | `m ≠ 0` |
| `dcb_at_barrier` | Table 4, first row | DCB is zero at `BCY = 1`. | none |
| `dcb_scale_sigma` | §4.2 | DCB at `σ₂` is DCB at `σ₁` times `σ₁/σ₂`. | `σ₁ ≠ 0` |
| `dcb_scale_horizon` | §4.4 | DCB at horizon `T` is DCB at `T = 1` divided by `√T`. | none |
| `firstPassageFormula_driftless` | (A.12) to (A.14) | With `v = 0`, the quoted formula (A.12) equals `2Φ(−DCB)`, for any function `Φ`. | none |
| `base_case_beta` | §3.5 | `β = 0.352` at `r = 0.044`, `σ = 0.5`. | none |
| `base_case_perpetuity` | §3.5 | `227.265 ≤ 10/0.044 < 227.275`, so `c/r` prints as 227.27. | none |
| `beta_sigma_sweep` | §4.2 | `β = 0.55` at `σ = 0.4`, and `0.2435 ≤ β < 0.2445` at `σ = 0.6`. | none |
| `beta_rate_sweep` | §4.3 | `β = 0.24`, `0.48` and `0.64` at `r = 0.03`, `0.06` and `0.08`. | none |
| `perpetuity_rate_sweep` | §4.3 | `333.325 ≤ 10/0.03 < 333.335`, `166.665 ≤ 10/0.06 < 166.675` and `10/0.08 = 125`. | none |
| `variance_drag_base` | §3.6 | `0.5²/2 = 0.125`. | none |
| `sigma_threshold_base` | §B.4, after (B.15) | `0.2965² ≤ 2 × 0.044 < 0.2975²`: the arithmetic behind "σ > 29.7%". The claim about eventual breach attached to it in the paper is not stated. | none |

### Helper lemmas and guards

The files also hold 23 helper lemmas, each marked "Helper" in its comment. They are intermediate steps and state nothing about the paper beyond the rows above. The Lean kernel checks them like every other proof.

`StructuralCreditModel/Checks.lean` holds two guards:

- A theorem whose conditions can never hold says nothing. Each theorem of Sections 3 to 5 that carries conditions is applied once at the paper's base case, so its conditions are shown to be satisfiable there.
- For each of the 64 theorems in the tables above, the build prints the logical assumptions the proof rests on and fails if the list changes. Only Lean's three standard ones appear: `propext`, `Classical.choice` and `Quot.sound`.

## Check it yourself

```
cd lean
lake exe cache get
lake build --wfail
```

Pinned to Lean 4.36.0 and Mathlib v4.36.0. The first command downloads Mathlib's prebuilt files, several gigabytes. The check fails on any warning, on any placeholder proof, and on any assumption beyond Lean's three standard ones in a listed theorem.

## Provenance

The proofs were drafted with AI assistance. Their correctness does not rest on that: the Lean kernel checks every proof in CI.
