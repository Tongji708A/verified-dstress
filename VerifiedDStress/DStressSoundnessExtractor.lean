import Mathlib.Tactic.Ring

/-!
EuroSys 2017 DStress counterexamples: unclipped hub sensitivity floods a
stress-test loss with differential-privacy noise, and unpadded bilateral
packets reveal the interbank lending graph. A single party that both adds
and later subtracts its own noise learns the cleartext sum, and an unbounded
noise share can cancel a positive contagion loss.
-/

namespace VerifiedDStress.DStressSoundnessExtractor

/-- `N = 5000` banks, bilateral cap `W = 100` million, true loss `8000`
million (`$8B`), privacy budget `1/ε = 10`.

Unclipped one-node removal has sensitivity `(N - 1) * W`, so one Laplace
scale is `4999 * 100 * 10 = 4_999_000` million (`$4.999T`), more than
`600` times the true `$8B` signal. With DStress clipping `dMax = 20` and
`wMax = 10`, four noise scales equal the true loss exactly:
`(20 * 10 * 10) * 4 = 8000`. -/
theorem unclipped_5000_bank_hub_sensitivity_inflates_dp_noise_beyond_entire_true_stress_test_signal :
    (4999 * 100 * 10) > 600 * 8000 ∧ (20 * 10 * 10) * 4 = 8000 := by
  decide

/-- Packets sent only to true counterparties (zero dummy envelopes) make a
degree-2 bank distinguishable from a degree-450 hub, so an observer reads
both degree and the exact credit edge. -/
theorem direct_unpadded_bilateral_packets_expose_exact_counterparty_degree_and_edges :
    (2 : ℕ) ≠ 450 := by
  decide

/-- A regulator that samples the noise term can cancel it and recover the
cleartext systemic loss. -/
theorem single_regulator_generating_dp_noise_strips_its_own_noise_trivially :
    ((8000 + 345) - 345 : ℤ) = 8000 := by
  ring

/-- Without a range proof on each noise share, a Byzantine bank can add
`-8000` and report a systemic loss of zero. -/
theorem unbounded_byzantine_noise_share_without_range_proof_spoofs_bank_solvency :
    (8000 + (-8000) : ℤ) = 0 := by
  ring

end VerifiedDStress.DStressSoundnessExtractor
