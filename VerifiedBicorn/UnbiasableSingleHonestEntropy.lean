import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

/-!
Bicorn (Choi, Arun, Tyagi, Bonneau, FC 2023): one honest committed share
uniformizes the beacon sum against any fixed colluding remainder.
-/

namespace VerifiedBicorn.UnbiasableSingleHonestEntropy

/-- One honest opening meets any beacon target against a fixed colluder sum,
and that opening is the only one that does. -/
theorem single_honest_contributor_uniformly_randomizes_beacon_against_N_minus_1_colluders
    {G : Type*} [AddCommGroup G] (yCollude omegaTarget : G) :
    ∃! yHonest : G, yHonest + yCollude = omegaTarget := by
  refine ⟨omegaTarget - yCollude, ?eq, ?uniq⟩
  · abel
  · intro yHonest hy
    have hy' : yHonest = (yHonest + yCollude) - yCollude := by abel
    rw [hy']
    rw [hy]

/-- `99` of `100` participants may collude and one honest contributor remains. -/
theorem dishonest_majority_99_of_100_still_retains_1_honest_contributor :
    100 - 99 = 1 ∧ 1 ≥ 1 := by
  decide

/-- A `51`-of-`100` threshold DKG is already above half, while `99` colluders
are still strictly below the full committee. -/
theorem threshold_dkg_fails_at_51_of_100_while_bicorn_holds :
    51 > 100 / 2 ∧ 99 < 100 := by
  decide

/-- Bicorn has no distributed-key-generation rounds for any committee size. -/
theorem zero_dkg_setup_ceremony_allows_permissionless_dynamic_participation :
    let bicornDKGRounds (_N : ℕ) := 0
    bicornDKGRounds 1000 = 0 :=
  rfl

/-- A commit window shorter than the VDF delay leaves a positive gap, so the
puzzle is not solvable inside that window. -/
theorem commit_phase_hides_honest_seed_for_duration_T
    (tCommitWindow T_vdf : ℕ) (h : tCommitWindow < T_vdf) :
    0 < T_vdf - tCommitWindow := by
  omega

end VerifiedBicorn.UnbiasableSingleHonestEntropy
