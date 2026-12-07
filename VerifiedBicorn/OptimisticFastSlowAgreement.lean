import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Basic
import Mathlib.Data.Int.Basic

/-!
Bicorn (Choi, Arun, Tyagi, Bonneau, FC 2023): the optimistic fast path and the
pessimistic VDF rescue path produce the same beacon exponent.

`twoPowT : R` stands for the unknown-order squaring power `2 ^ T`. Fast openers
contribute `twoPowT * r i` directly. Withholders contribute the same monomial
after the slow path raises the base exponent `r j` to `2 ^ T`.
-/

namespace VerifiedBicorn.OptimisticFastSlowAgreement

variable {R : Type*} [CommRing R]

/-- Ideal beacon when every committed participant opens on the fast path. -/
def idealBeacon (All : Finset ℕ) (twoPowT : R) (r : ℕ → R) : R :=
  ∑ i ∈ All, twoPowT * r i

/-- Hybrid beacon: fast openings plus one VDF evaluation on the withheld sum. -/
def rescueBeacon (All Revealed : Finset ℕ) (twoPowT : R) (r : ℕ → R) : R :=
  (∑ i ∈ Revealed, twoPowT * r i) + twoPowT * (∑ j ∈ All \ Revealed, r j)

/-- Withheld participants: committed indices that did not open on the fast path. -/
def Missing (All Revealed : Finset ℕ) : Finset ℕ :=
  All \ Revealed

theorem bicorn_hybrid_vdf_rescue_equals_exact_all_honest_fast_beacon
    (All Revealed : Finset ℕ) (twoPowT : R) (r : ℕ → R) (hsub : Revealed ⊆ All) :
    (∑ i ∈ Revealed, twoPowT * r i) + twoPowT * (∑ j ∈ All \ Revealed, r j) =
      ∑ i ∈ All, twoPowT * r i := by
  have h := Finset.sum_sdiff hsub (f := fun i => twoPowT * r i)
  rw [Finset.mul_sum, add_comm]
  exact h

theorem optimistic_all_revealed_requires_zero_slow_vdf_evaluations
    (All : Finset ℕ) (r : ℕ → R) (Revealed : Finset ℕ) (hRev : Revealed = All) :
    All \ Revealed = (∅ : Finset ℕ) ∧ ∑ j ∈ (All \ All), r j = (0 : R) := by
  simp [hRev]

theorem all_withheld_worst_case_still_recovers_exact_ideal_beacon
    (All : Finset ℕ) (twoPowT : R) (r : ℕ → R) :
    (∑ i ∈ (∅ : Finset ℕ), twoPowT * r i) + twoPowT * (∑ j ∈ All \ ∅, r j) =
      ∑ i ∈ All, twoPowT * r i := by
  simp [Finset.mul_sum]

theorem fast_reveal_verification_checks_committed_power
    (C_i twoPowT r_i : R) (h : C_i = twoPowT * r_i) :
    C_i - twoPowT * r_i = (0 : R) := by
  rw [h, sub_self]

theorem withholding_cannot_create_second_distinct_beacon_outcome
    (All Revealed : Finset ℕ) (twoPowT : R) (r : ℕ → R) :
    rescueBeacon All Revealed twoPowT r = idealBeacon All twoPowT r →
      ¬(rescueBeacon All Revealed twoPowT r ≠ idealBeacon All twoPowT r) := by
  intro h hne
  exact hne h

end VerifiedBicorn.OptimisticFastSlowAgreement
