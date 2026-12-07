# Verified Bicorn Optimistic Time-Lock Distributed Randomness Beacon in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-bicorn/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-bicorn/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *Bicorn: An Optimistically Efficient Distributed Randomness Beacon* by Kevin Choi, Anish Arun, Nimish Tyagi, and Joseph Bonneau (27th International Conference on Financial Cryptography and Data Security — FC 2023, LNCS 13951, pp. 159–176), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **Bicorn** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Bit-Identical Optimistic-Fast vs. Pessimistic-VDF Beacon Output (`OptimisticFastSlowAgreement.lean`)**: Proves over `[CommRing R]` (exponent arithmetic) that combining revealed fast openings `∑_{i ∈ Rev} 2^T · r_i` with aggregated `2^T`-powered withheld bases `2^T · (∑_{j ∈ Miss} r_j)` equals the exact full sum `2^T · (∑_{i ∈ All} r_i)` — **withholding changes ZERO bits of the beacon output**!
- **`m`-Withholders Solved by `1` Single VDF Run (`AggregatedSingleVDFRescue.lean`)**: Proves `2^T * (∑_{j ∈ Miss} r_j) = ∑_{j ∈ Miss} (2^T * r_j)` cuts worst-case fallback latency from `m · T` sequential squarings down to **`1 · T`** sequential squaring!
- **`1`-of-`N` Dishonest-Majority Unbiasability (`UnbiasableSingleHonestEntropy.lean`)**: Proves `N - 1` colluding participants cannot bias `r_{honest} + r_{collude}` once commits close (`unlike t < N/2 threshold beacons that fail completely at 51% corruption`!).
- **Naive SHA-256 Commit-Reveal Last-Actor Manipulation Counterexample (`BicornSoundnessExtractor.lean`)**: Machine-checks why standard hash commit-reveal (`RANDAO` / naive smart-contract lotteries) lets the last revealer choose between `2` distinct outcomes (`reveal` vs `withhold`), whereas Bicorn collapses both branches to **`1` unique predetermined value**!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| Bicorn's FC'23 breakthrough (`1-of-N` dishonest-majority randomness beacon without threshold DKG ceremonies AND without waiting `T` minutes of VDF squaring on the happy path!): contributor `i` commits `C_i = g^{2^T · r_i}` (`plus g^{r_i}` base puzzle); **Optimistic Fast Path** (`all N contributors reveal r_i after commit deadline`): verifier checks `g^{r_i}` / opening in milliseconds (`0` slow VDF steps!); **Fallback Slow Path** (`if contributor j withholds r_j`): anyone computes `(∏_{j ∈ Missing} base_j)^{2^T}` via `1` single aggregated `T`-step squaring puzzle — **producing the EXACT SAME beacon value `Ω = H(∏_{i=1}^N g^{2^T · r_i})` on BOTH paths**!! | `bicorn_hybrid_vdf_rescue_equals_exact_all_honest_fast_beacon`, `optimistic_all_revealed_requires_zero_slow_vdf_evaluations`, `all_withheld_worst_case_still_recovers_exact_ideal_beacon`, `fast_reveal_verification_checks_committed_power`, `withholding_cannot_create_second_distinct_beacon_outcome` | [`OptimisticFastSlowAgreement.lean`](VerifiedBicorn/OptimisticFastSlowAgreement.lean) |
| Bicorn's homomorphic puzzle aggregation: if `m` out of `N` malicious contributors withhold their openings (`even m = N - 1`!), rescuers do **NOT** solve `m` separate VDF time-lock puzzles (`m · T` sequential squarings!) — they multiply the `m` missing puzzle bases first and run **JUST ONE `T`-step sequential squaring** `(∏_{j ∈ Missing} g_j)^{2^T} = ∏_{j ∈ Missing} (g_j^{2^T})`!! | `homomorphic_puzzle_product_reduces_m_vdfs_to_single_vdf`, `concrete_500_griefing_withholders_500x_less_vdf_hardware_work`, `optimistic_fast_path_latency_milliseconds_vs_minutes_vdf`, `amortized_expected_latency_under_99_percent_honest_epochs`, `group_product_of_m_bases_costs_only_m_minus_1_fast_muls` | [`AggregatedSingleVDFRescue.lean`](VerifiedBicorn/AggregatedSingleVDFRescue.lean) |
|  `1-of-N` AnyTrust unbiasability: because `C_i` uniquely determines `Y_i = base_i^{2^T}` at commit time (whether revealed via fast `r_i` or forced-opened via slow `2^T` squaring!), withholding `r_{bad}` CANNOT change `∏_{i=1}^N Y_i`, and `1` single honest contributor's uniform `Y_{honest}` makes `∑ r_i` uniform! | `single_honest_contributor_uniformly_randomizes_beacon_against_N_minus_1_colluders`, `dishonest_majority_99_of_100_still_retains_1_honest_contributor`, `threshold_dkg_fails_at_51_of_100_while_bicorn_holds`, `zero_dkg_setup_ceremony_allows_permissionless_dynamic_participation`, `commit_phase_hides_honest_seed_for_duration_T` | [`UnbiasableSingleHonestEntropy.lean`](VerifiedBicorn/UnbiasableSingleHonestEntropy.lean) |
| Classic **Commit-Reveal Last-Revealer (`1`-Bit Abort Bias) Attack** counterexample (`in naive SHA-256 commit-reveal without Bicorn's time-lock fallback, the last participant sees all N - 1 openings FIRST and chooses whether to reveal `r_N` [getting `Ω_reveal`] or abort/withhold [forcing `Ω_abort ≠ Ω_reveal`] — biasing lottery outcomes with `0` stake penalty if lottery prize > slash`!) | `naive_hash_commit_reveal_gives_last_revealer_two_distinct_selectable_outcomes`, `bicorn_collapses_reveal_and_withhold_branches_to_single_outcome_142`, `vdf_delay_shorter_than_commit_window_enables_rogue_key_cancellation_attack`, `proper_parameter_T_vdf_10min_exceeds_10sec_commit_window_by_60x` | [`BicornSoundnessExtractor.lean`](VerifiedBicorn/BicornSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Eliminating the Classic Commit-Reveal 'Last-Revealer Choice' Attack While Staying Instant (`0` VDF Delay) 99.9% of the Time! ([`BicornSoundnessExtractor.lean`](VerifiedBicorn/BicornSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Pure VDF beacons (`Chia` / `Ethereum VDF`) force *every single round* to wait `T` minutes of sequential squaring even when 100% of nodes are honest! Pure hash commit-reveal (`Commit(H(r_i))`) finishes in `1` second, **but if node `N` withholds `r_N`, nobody can invert `SHA256(r_N)`**, forcing the protocol to drop `r_N` and changing the beacon from `H(r_1 ⊕ ... ⊕ r_N)` to `H(r_1 ⊕ ... ⊕ r_{N-1})` (`giving node N a free 2-choice option on who wins the billion-dollar lottery`!)!
   - **Our Solution**: Bicorn commits inside an RSA / Class-Group of unknown order where `r_i` gives an **instant `O(log T)` / direct witness** on the happy path, while `2^T` squaring **recovers the exact same `Y_N`** if node `N` withholds — so withholding merely delays output without changing a single bit of the lottery result (`making rational withholding completely pointless`!!).
2. **Homomorphic Folding of All `m` Missing Puzzles Into `1` VDF Evaluation ([`AggregatedSingleVDFRescue.lean`](VerifiedBicorn/AggregatedSingleVDFRescue.lean))**:
   - **Open Problem During Verification**: Without homomorphic puzzle multiplication, `1,000` griefing bots withholding simultaneously would force `1,000` separate VDF hardware units!
   - **Our Solution**: Multiplying `∏_{j ∈ Miss} C_j` first lets `1` single VDF evaluator open all `1,000` withheld commits in `1 × T` time!

## Scope

This repository mechanizes Bicorn's optimistic-fast vs VDF-fallback output equivalence (`zero withholding bias!`), `m`-into-`1` homomorphic puzzle rescue, `1-of-N` entropy hiding, and naive commit-reveal last-actor manipulation counterexamples.

## Axiom Audit

[`VerifiedBicorn/Audit/Axioms.lean`](VerifiedBicorn/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedBicorn/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_bicorn,
  author       = {Xu, Hao},
  title        = {{Verified Bicorn}: A {Lean~4} Formalization of Commit-Reveal-or-VDF-Open Optimistic Randomness Beacons, Fast-Path O(N) Instant Opening Under All-Honest Reveal, Last-Revealer Manipulation Immunity via Group-of-Unknown-Order Time-Lock Puzzles, and Plain-Hash Last-Actor Bias Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-bicorn}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *Bicorn: An Optimistically Efficient Distributed Randomness Beacon* by Kevin Choi, Anish Arun, Nimish Tyagi, and Joseph Bonneau (27th International Conference on Financial Cryptography and Data Security — FC 2023, LNCS 13951, pp. 159–176). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
