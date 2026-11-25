/-
SPDX-License-Identifier: MIT
Copyright (c) 2026 Jackson Fairbanks

Lean 4 statements, with proofs, of the closed-form mathematics in:
Fairbanks (2026), "Perpetual Preferred Equity Against Bitcoin: A Closed-Form
Structural Credit Model."

Scope: algebra and calculus of the closed form (paper §3 to §5, Appendix B, Table 6).
Not in these files: the derivation of the closed form from the stochastic model
(Appendix A.2, Appendix B.1). Eq. (A.12) is quoted, not derived.

The statements are split across five files:

  StructuralCreditModel/Basic.lean               definitions, breach factor, Appendix B,
                                                 curve bounds
  StructuralCreditModel/ComparativeStatics.lean  Table 6 and the barrier convention of §4.5
  StructuralCreditModel/Subordination.lean       §5: Propositions 1 to 3 and the corollary
  StructuralCreditModel/Supporting.lean          roots, volatility limits, scaling, constants
  StructuralCreditModel/Checks.lean              base-case examples and pinned assumptions
-/
import StructuralCreditModel.Basic
import StructuralCreditModel.ComparativeStatics
import StructuralCreditModel.Subordination
import StructuralCreditModel.Supporting
import StructuralCreditModel.Checks
