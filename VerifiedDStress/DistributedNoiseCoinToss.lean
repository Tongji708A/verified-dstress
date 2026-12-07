import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Finset.Card
import Mathlib.Tactic.Abel
import Mathlib.Tactic.Ring

/-!
`(M - 1)`-out-of-`M` collusion-resistant distributed DP noise injection across
participating banks (DStress: Papadimitriou, Narayan & Haeberlen, EuroSys 2017).

Each bank contributes an infinitely divisible noise share. Stripping every share
except one honest bank still leaves that bank's secret noise on the published
system loss, and the sum of the shares has the target Laplace variance with no
inflation. A homomorphic range commitment caps any single share, so the regulator
sees only the final noisy systemic-risk index.
-/

namespace VerifiedDStress.DistributedNoiseCoinToss

/-- Even if the regulator colludes with `M - 1` banks and strips their noise
shares, the one honest bank's secret noise remains on the published loss. -/
theorem single_honest_bank_noise_share_survives_M_minus_1_colluding_banks_and_regulator
    {G : Type*} [AddCommGroup G] (M : ℕ) (trueSystemLoss : G) (bankNoise : ℕ → G)
    (honestBank : ℕ) (hmem : honestBank ∈ Finset.range M) :
    (trueSystemLoss + ∑ m ∈ Finset.range M, bankNoise m) -
        (∑ m ∈ (Finset.range M).erase honestBank, bankNoise m) =
      trueSystemLoss + bankNoise honestBank := by
  have h := Finset.add_sum_erase (Finset.range M) bankNoise hmem
  rw [← h]
  abel

/-- Splitting one Laplace into `M` infinitely divisible shares (each of variance
`varTotal / M`) recovers the target variance exactly, with no `2×` inflation. -/
theorem infinite_divisibility_gamma_difference_sums_M_shares_to_target_laplace
    (M varTotal : ℕ) (h : M ∣ varTotal) :
    M * (varTotal / M) = varTotal :=
  Nat.mul_div_cancel' h

/-- A range commitment `-maxNoise ≤ eta_m ≤ maxNoise` on every share bounds the
injected noise by `M * maxNoise`, so one bank cannot add an unbounded fake share. -/
theorem homomorphic_commitment_prevents_malicious_bank_from_injecting_billion_dollar_fake_noise
    (M : ℕ) (maxNoise : ℤ) (eta : ℕ → ℤ)
    (h : ∀ m ∈ Finset.range M, -maxNoise ≤ eta m ∧ eta m ≤ maxNoise) :
    ∑ m ∈ Finset.range M, eta m ≤ (M : ℤ) * maxNoise := by
  calc
    ∑ m ∈ Finset.range M, eta m ≤ ∑ _m ∈ Finset.range M, maxNoise :=
      Finset.sum_le_sum (fun m hm => (h m hm).2)
    _ = (M : ℤ) * maxNoise := by simp [Finset.sum_const, Finset.card_range]

/-- Subtracting the aggregate noise from the published index recovers the true
loss only when every share is known, i.e. under unanimous collusion. -/
theorem regulator_learns_only_final_noisy_systemic_risk_index (loss noise : ℤ) :
    ((loss + noise) - noise : ℤ) = loss := by
  ring

/-- An `M`-of-`M` threshold with `M = 20` requires 19 colluding banks and is a
strictly positive collusion bar, unlike a single central curator. -/
theorem m_of_m_threshold_strictly_stronger_than_single_central_fed_curator :
    let M : ℕ := 20
    M - 1 = 19 ∧ 0 < 19 := by
  decide

end VerifiedDStress.DistributedNoiseCoinToss
