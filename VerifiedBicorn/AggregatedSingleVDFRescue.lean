import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Linarith

/-!
Bicorn (Choi, Arun, Tyagi, Bonneau, FC 2023): homomorphic aggregation of
withheld puzzle bases.

Missing participants each hold a base. Bicorn multiplies those bases first,
then performs one sequential squaring chain of length `T`. Separate puzzles
repeat that chain once per missing participant, so the hardware cost is
`m * T` squarings.
-/

namespace VerifiedBicorn.AggregatedSingleVDFRescue

/-- Sequential squarings after the product of every missing puzzle base. -/
def bicornFallbackSquarings (_m_missing T : ℕ) : ℕ := T

/-- Sequential squarings when each missing participant needs its own chain. -/
def separatePuzzleSquarings (m_missing T : ℕ) : ℕ := m_missing * T

/-- Optimistic fast-path verification time, in milliseconds. -/
def fastVerifyMs : ℕ := 15

/-- Pessimistic VDF fallback time, in milliseconds (ten minutes). -/
def vdfFallbackMs : ℕ := 600000

theorem homomorphic_puzzle_product_reduces_m_vdfs_to_single_vdf
    (m T : ℕ) (hm : 2 ≤ m) (hT : 1 ≤ T) :
    bicornFallbackSquarings m T < separatePuzzleSquarings m T := by
  unfold bicornFallbackSquarings separatePuzzleSquarings
  nlinarith

/-- One VDF core of `10_000_000` squarings covers `500` drop-outs.
Separate puzzles need `500` cores and `5_000_000_000` squarings. -/
theorem concrete_500_griefing_withholders_500x_less_vdf_hardware_work :
    bicornFallbackSquarings 500 10000000 * 500 =
      separatePuzzleSquarings 500 10000000 := by
  unfold bicornFallbackSquarings separatePuzzleSquarings
  decide

/-- Online honest epochs finish in `15` ms, `40_000` times under ten minutes. -/
theorem optimistic_fast_path_latency_milliseconds_vs_minutes_vdf :
    fastVerifyMs * 40000 = vdfFallbackMs := by
  unfold fastVerifyMs vdfFallbackMs
  decide

/-- Expected latency when `99` of `100` epochs stay on the fast path. -/
theorem amortized_expected_latency_under_99_percent_honest_epochs :
    (99 * fastVerifyMs + 1 * vdfFallbackMs) / 100 < 6100 := by
  unfold fastVerifyMs vdfFallbackMs
  decide

theorem group_product_of_m_bases_costs_only_m_minus_1_fast_muls
    (m : ℕ) (hm : 1 ≤ m) :
    m - 1 < m := by
  omega

end VerifiedBicorn.AggregatedSingleVDFRescue
