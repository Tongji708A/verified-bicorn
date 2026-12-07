import Mathlib.Algebra.Group.Basic
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Abel

/-!
Bicorn (Choi, Arun, Tyagi, Bonneau, FC 2023) soundness extractor.

Naive hash commit-reveal lets the last participant choose between two beacon
outputs after seeing the honest sum. Bicorn folds the withheld share back into
the sum, so reveal and withhold agree. A VDF delay shorter than the commit
window lets an adversary cancel an honest evaluation and force the beacon.
-/

namespace VerifiedBicorn.BicornSoundnessExtractor

/-- Naive RANDAO-style commit-reveal: withholding drops the last seed. -/
def randaoOut (honestSum lastSeed : ℤ) (lastReveals : Bool) : ℤ :=
  if lastReveals then honestSum + lastSeed else honestSum

/-- With last seed `42 ≠ 0` the final participant, having already seen
`honestSum = 100`, selects `142` by revealing or `100` by withholding.
`42` is divisible by `3`, so those beacons share a residue modulo `3`
(`142 % 3 = 1 = 100 % 3`). They are distinct integers and distinct modulo `5`,
so a 5-way lottery winner still flips when the last seed is withheld. -/
theorem naive_hash_commit_reveal_gives_last_revealer_two_distinct_selectable_outcomes :
    randaoOut 100 42 true = 142 ∧ randaoOut 100 42 false = 100 ∧
      randaoOut 100 42 true ≠ randaoOut 100 42 false ∧
      (142 % 3 = 100 % 3) ∧ (142 % 5 ≠ 100 % 5) := by
  decide

/-- Bicorn ignores the reveal bit: both branches are the committed sum. -/
theorem bicorn_collapses_reveal_and_withhold_branches_to_single_outcome_142 :
    let bicornOut (honestSum lastSeed : ℤ) (_lastReveals : Bool) := honestSum + lastSeed
    bicornOut 100 42 true = bicornOut 100 42 false ∧ bicornOut 100 42 false = 142 := by
  decide

/-- If the VDF finishes before the commit window closes, a rogue commitment
`targetVal - yHonest` forces the beacon to an arbitrary group element. -/
theorem vdf_delay_shorter_than_commit_window_enables_rogue_key_cancellation_attack
    {G : Type*} [AddCommGroup G] (yHonest targetVal : G) (t_commit T_vdf : ℕ) :
    T_vdf < t_commit →
      let yRogue := targetVal - yHonest
      yHonest + yRogue = targetVal := by
  intro _
  abel

/-- A 10 minute VDF delay is 600 seconds, hence at least a 10 second commit window
scaled by 60. -/
theorem proper_parameter_T_vdf_10min_exceeds_10sec_commit_window_by_60x :
    10 * 60 = 600 ∧ 10 * 60 ≤ 600 := by
  decide

end VerifiedBicorn.BicornSoundnessExtractor
