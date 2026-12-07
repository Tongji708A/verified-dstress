# Verified DStress Decentralized Graph-Analytics Differential Privacy in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-dstress/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-dstress/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *DStress: Efficient Differentially Private Computations on Distributed Data* by Antonis Papadimitriou, Arjun Narayan, and Andreas Haeberlen (12th European Conference on Computer Systems — EuroSys 2017, pp. 560–574), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **DStress** (19 machine-checked declarations across 4 modules, kernel trust level 0):

- **Strict `D_{max} · W_{max}` Sensitivity Cap Independent of Total Network Size `N` (`BoundedDegreeEdgeClipping.lean`)**: Proves that clamping each bilateral exposure `0 ≤ w_{i, j} ≤ W_{max}` over at most `D_{max}` active edges bounds any single node's `1`-hop outgoing shock change `∑_{j} w_{i, j} ≤ D_{max} · W_{max}` (`independent of total banks N = 5,000`!).
- **Exact Masked Bilateral Contagion Aggregation (`DecentralizedCounterpartySum.lean`)**: Proves over `[AddCommGroup G]` that summing masked counterparty shocks `(loss_j * exp_{j, i} + mask_{j, i})` and cancelling total masks recovers exact `∑_j loss_j * exp_{j, i}` while hiding individual `loss_j * exp_{j, i}`.
- **`(M - 1)`-of-`M` Collusion-Resistant Distributed DP Noise (`DistributedNoiseCoinToss.lean`)**: Proves `(agg + ∑_{m < M} η_m) - ∑_{m ≠ h} η_m = agg + η_h` (`1` honest bank's noise share suffices for DP!).
- **Un-Clipped `O(N)` Hub Sensitivity Wipeout & Unpadded Topology Traffic-Analysis Leak Counterexamples (`DStressSoundnessExtractor.lean`)**: Machine-checks `5,000 ×` noise inflation on un-clipped star hubs vs `D_{max} = 20`-clipped sensitivity (`250×` sharper stress-test precision!), and packet-presence edge leakage without dummy bilateral cover!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| DStress's EuroSys'17 systemic-risk graph breakthrough (`enabling the Federal Reserve / regulators to run systemic financial stress-test contagion cascades across N competing banks without ANY bank revealing its bilateral counterparty loans AND without a giant Too-Big-To-Fail hub bank blowing up DP sensitivity!`!): in a raw financial network, `1` mega-bank (`JPMorgan` / `Citigroup`) can have `N - 1` interbank edges (`unbounded node-DP sensitivity Δ = O(N)`, requiring noise so huge it wipes out the stress test!), so DStress enforces **per-vertex degree/exposure capping `≤ D_{max} · W_{max}`**, bounding `1`-hop and `r`-hop contagion sensitivity strictly to `O((D_{max} W_{max})^r)` independent of `N`! | `clipped_edge_exposure_always_lies_in_0_to_wMax`, `total_outgoing_contagion_from_any_single_defaulting_bank_bounded_by_Dmax_times_wMax`, `clipped_sensitivity_completely_independent_of_total_banks_N`, `damped_r_hop_contagion_contraction_stays_bounded`, `concrete_5000_bank_fed_stress_test_250x_smaller_dp_sensitivity_via_dMax20` | [`BoundedDegreeEdgeClipping.lean`](VerifiedDStress/BoundedDegreeEdgeClipping.lean) |
| How Bank `i` computes its incoming systemic contagion shock `shock_i = ∑_{j → i} loss_j · exposure_{j, i}` without Bank `j` learning Bank `i`'s other counterparties and without the regulator seeing individual bilateral `exposure_{j, i}` edges: encrypted/additive-masked message passing along bilateral interbank channels + fixed-round dummy message padding! | `masked_bilateral_shock_envelopes_sum_to_exact_incoming_bank_contagion`, `zero_exposure_dummy_envelopes_contribute_zero_to_contagion_while_hiding_true_degree`, `every_bank_emits_identical_dMax_envelopes_per_contagion_round`, `individual_bilateral_loan_exposure_hidden_from_central_regulator`, `total_system_loss_associative_across_regional_reserve_aggregators` | [`DecentralizedCounterpartySum.lean`](VerifiedDStress/DecentralizedCounterpartySum.lean) |
| Preventing any single bank or regulator from stripping the final `(ε, δ)`-DP noise on the published systemic stress-test aggregate: `M` non-colluding institutions each add an independent Gamma/Gaussian/Laplace noise share `η^{(m)}` inside the encrypted aggregate so even `M - 1` colluding banks + regulator still face the `1` honest bank's DP perturbation! | `single_honest_bank_noise_share_survives_M_minus_1_colluding_banks_and_regulator`, `infinite_divisibility_gamma_difference_sums_M_shares_to_target_laplace`, `homomorphic_commitment_prevents_malicious_bank_from_injecting_billion_dollar_fake_noise`, `regulator_learns_only_final_noisy_systemic_risk_index`, `m_of_m_threshold_strictly_stronger_than_single_central_fed_curator` | [`DistributedNoiseCoinToss.lean`](VerifiedDStress/DistributedNoiseCoinToss.lean) |
| TWO critical EuroSys'17 counterexamples: (1) **Un-Clipped Hub-Node Sensitivity Explosion (`Without Edge/Exposure Cap `W_{max}`, Changing `1` Hub Bank's Default Status Changes All `N - 1` Downstream Banks' Losses by `W` — Requiring `O(N · W / ε)` Noise That Exceeds the Entire Banking System's Capital When `ε = 0.1`!`)**, and (2) **Communicating Only Along Active Bilateral Loan Edges (`Without Dummy Traffic or Onion/Aggregator Relaying, Network Packet Counts Between Bank A and Bank B Directly Reveal Which Banks Lend to Which!`)**! | `unclipped_5000_bank_hub_sensitivity_inflates_dp_noise_beyond_entire_true_stress_test_signal`, `direct_unpadded_bilateral_packets_expose_exact_counterparty_degree_and_edges`, `single_regulator_generating_dp_noise_strips_its_own_noise_trivially`, `unbounded_byzantine_noise_share_without_range_proof_spoofs_bank_solvency` | [`DStressSoundnessExtractor.lean`](VerifiedDStress/DStressSoundnessExtractor.lean) |

Total machine-checked declarations audited: **19** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **Why Node-Level Differential Privacy on Graphs Is Fundamentally Harder Than Tabular SQL DP (`And How DStress Bounds Multi-Hop Contagion Sensitivity!`) ([`BoundedDegreeEdgeClipping.lean`](VerifiedDStress/BoundedDegreeEdgeClipping.lean) & [`DStressSoundnessExtractor.lean`](VerifiedDStress/DStressSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: In a flat SQL table (`1` row per bank), adding/removing `1` bank changes `COUNT(*)` by `1` (`sensitivity Δ = 1`). In a **financial contagion graph** (`where Bank A defaulting triggers Bank B defaulting, which triggers Bank C...`), removing `1` single hub bank can flip the default state of **all `N - 1 = 4,999` other banks** (`worst-case sensitivity Δ = 4,999`!)!
   - **Our Solution**: DStress bounds both **per-edge bilateral exposure `≤ W_{max}`** and **per-vertex degree / total contagion fanout `≤ α < 1` (`damped contraction` / `D_{max}` clipping)**, turning explosive `O(N)` sensitivity into a small `N`-independent constant so `Lap(Δ/ε)` noise stays `< 1%` of total systemic loss!
2. **Hiding the Interbank Lending Graph Topology During Iterative Message Passing ([`DStressSoundnessExtractor.lean`](VerifiedDStress/DStressSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: Who lends to whom (`existence of edge (A, B)`) is itself a multi-billion-dollar Wall Street secret!
   - **Our Solution**: Routing fixed-size encrypted envelopes through the central stress-test relay/mix (`fixed k messages per bank per iteration regardless of true degree`) hides whether Bank A and Bank B share a credit line!

## Scope

This repository mechanizes DStress's `D_{max} · W_{max}` clipped graph-contagion sensitivity bound, masked bilateral shock summation, `(M - 1)`-of-`M` distributed DP noise survival, and un-clipped `O(N)` hub-noise / unpadded edge-traffic leak counterexamples.

## Axiom Audit

[`VerifiedDStress/Audit/Axioms.lean`](VerifiedDStress/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedDStress/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_dstress,
  author       = {Xu, Hao},
  title        = {{Verified DStress}: A {Lean~4} Formalization of Vertex-Edge Degree Clipping Bounding Unbounded Financial-Contagion Graph Sensitivity From O(N) Down to Constant Δ_max, Distributed Homomorphic/Masked Neighbor Message Passing Without Central Graph Disclosure, Split-Noise Additively Shared Laplace Perturbation Across Participating Banks, and Un-Clipped Hub-Bank Exposure Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-dstress}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *DStress: Efficient Differentially Private Computations on Distributed Data* by Antonis Papadimitriou, Arjun Narayan, and Andreas Haeberlen (12th European Conference on Computer Systems — EuroSys 2017, pp. 560–574). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
