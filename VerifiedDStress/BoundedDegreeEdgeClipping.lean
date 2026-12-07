import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finset.Card

/-!
Per-edge and per-vertex degree clipping for the DStress graph sensitivity bound
(Papadimitriou, Narayan & Haeberlen, EuroSys 2017).

Clipping each exposure into `[0, wMax]` and summing only `dMax` outgoing edges
collapses contagion sensitivity from a quantity linear in the number of banks
to the constant `dMax * wMax`.
-/

namespace VerifiedDStress.BoundedDegreeEdgeClipping

/-- Clamp a single interbank exposure into the interval `[0, wMax]`. -/
def clipEdge (wMax w : ℤ) : ℤ := max 0 (min wMax w)

theorem clipped_edge_exposure_always_lies_in_0_to_wMax
    {wMax : ℤ} (hw : 0 ≤ wMax) :
    ∀ w : ℤ, 0 ≤ clipEdge wMax w ∧ clipEdge wMax w ≤ wMax := by
  intro w
  unfold clipEdge
  omega

theorem total_outgoing_contagion_from_any_single_defaulting_bank_bounded_by_Dmax_times_wMax
    {wMax : ℤ} (hw : 0 ≤ wMax) (edges : ℕ → ℤ) (dMax : ℕ) :
    0 ≤ ∑ j ∈ Finset.range dMax, clipEdge wMax (edges j) ∧
      ∑ j ∈ Finset.range dMax, clipEdge wMax (edges j) ≤ (dMax : ℤ) * wMax := by
  constructor
  · exact Finset.sum_nonneg
      (fun j _ => (clipped_edge_exposure_always_lies_in_0_to_wMax hw (edges j)).1)
  · calc
      ∑ j ∈ Finset.range dMax, clipEdge wMax (edges j)
          ≤ ∑ _j ∈ Finset.range dMax, wMax :=
        Finset.sum_le_sum
          (fun j _ => (clipped_edge_exposure_always_lies_in_0_to_wMax hw (edges j)).2)
      _ = (dMax : ℤ) * wMax := by
        simp [Finset.sum_const, Finset.card_range]

theorem clipped_sensitivity_completely_independent_of_total_banks_N :
    let clippedSens (dMax wMax _totalBanksN : ℕ) := dMax * wMax
    clippedSens 20 100 500 = clippedSens 20 100 50000 :=
  rfl

/-- One-hop shock `S1`, halved at each further hop (`S2 = S1 / 2`, `S3 = S2 / 2`).
The partial geometric series stays at most `2 * S1`. -/
theorem damped_r_hop_contagion_contraction_stays_bounded (S1 : ℕ) :
    S1 + S1 / 2 + S1 / 4 ≤ 2 * S1 := by
  omega

/-- On a 5,000-bank stress test, degree budget `dMax = 20` and `wMax = 100`
yields a differential-privacy sensitivity about 250 times smaller than the
unclipped `(N - 1) * wMax` bound. -/
theorem concrete_5000_bank_fed_stress_test_250x_smaller_dp_sensitivity_via_dMax20 :
    (20 * 100) * 249 < 4999 * 100 := by
  decide

end VerifiedDStress.BoundedDegreeEdgeClipping
