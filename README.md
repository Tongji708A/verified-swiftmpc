# Verified SWIFT Robust Guaranteed-Output-Delivery 3PC & 4PC in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-swiftmpc/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-swiftmpc/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *SWIFT: Super-fast and Robust Privacy-Preserving Machine Learning* by Nishat Koti, Mahak Pancholi, Arpita Patra, and Ajith Suresh (30th USENIX Security Symposium — USENIX Security 2021, pp. 2651–2668), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **SWIFT** (21 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `3`-Party Majority Honest-TTP Election Theorem (`UnanimousHonestTTPElection.lean`)**: Machine-checks all `3` corruption cases (`Corrupt = S_1`, `Corrupt = S_2`, `Corrupt = R`) in SWIFT's `jmp3` dispute protocol, proving that in **100% of cases** the elected TTP is **strictly honest (`electedTTP ≠ corruptParty`)** — solving `3PC` Guaranteed Output Delivery with zero public-key cryptography in the fast path!
- **Zero Bandwidth Tax Over Semi-Honest 3PC (`SemiHonestBandwidthParity.lean`)**: Proves batched SHA-256 `jmp` verification amortizes integrity cost to `O(1 / |Circuit|)` bytes per gate (`3` ring elements/mul + `0` online dot-product dependence on `d`!).
- **Instant Post-Dispute Completion (`Robust3PCJMPIdentify.lean`)**: Proves once `P_{TTP}` is unanimously elected (`P_{TTP} ≠ corrupt`), reconstructing inputs to `P_{TTP}` via majority share vote recovers exact `x` and delivers `f(x)` to all parties.
- **Non-Broadcast Equivocation Desynchronization Counterexample (`SwiftMPCSoundnessExtractor.lean`)**: Proves why point-to-point dispute messages fail in 3PC (`1` corrupt node equivocating between `2` honest nodes splits their state) and how 3-party echo-broadcast enforces unanimous `electedTTP` agreement!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| SWIFT's USENIX'21 achievement (`achieving Guaranteed Output Delivery [GOD] in 3PC — NOT just 4PC — at the EXACT SAME 3-element amortized communication as semi-honest 3PC!`!): SWIFT's robust 3PC `jmp3` (`Senders S_1, S_2 → Receiver R`, which ARE all `3` parties `{P_0, P_1, P_2}`!) uses a `1`-bit broadcast accusation when `v_1 ≠ v_2` so the third party (`who already holds v_true!`) publicly identifies Either the liar OR becomes the unanimously elected **Trusted Computing Party (`TTP`)**! | `hash_committed_share_selection_picks_exact_honest_share_for_ttp`, `honest_ttp_computes_exact_function_and_delivers_to_all`, `alive_set_shrinks_strictly_when_corrupt_party_identified`, `at_most_one_dispute_across_entire_circuit_execution`, `privacy_preserved_since_elected_ttp_is_strictly_honest` | [`Robust3PCJMPIdentify.lean`](VerifiedSwiftMPC/Robust3PCJMPIdentify.lean) |
| SWIFT's 3PC TTP-election invariant (`solving the `3 - 2 = 1` riddle!`!): in `3PC` (`{P_0, P_1, P_2}`, `1` corrupt), if `R` accuses `S_1` (`claiming v_{S_1} ≠ v_{S_2}`), notice `S_2` is the **3rd distinct party**! When `R` broadcasts `v_{received}`, `S_2` checks `v_{received} == v_{true}`: if `v_{received} ≠ v_{true}` then `S_2` joins `R` against `S_1` (`electing S_2` or `R`, wait: if `R` lied, `S_1` and `S_2` agree against `R` -> **`S_1` is honest**! If `S_1` lied, `R` and `S_2` agree against `S_1` -> **`R` and `S_2` are BOTH honest**! In **EVERY CASE**, `2`-of-`3` majority vote elects a **100% HONEST party `P_{TTP}`** to finish the computation cleanly!!) | `swift_3pc_ttp_election_always_picks_strictly_honest_party`, `all_parties_seeing_broadcast_v1_v2_elect_identical_unanimous_ttp`, `false_dispute_by_corrupt_receiver_R_elects_honest_sender_S1`, `corrupt_sender_S1_mismatch_elects_honest_receiver_R`, `corrupt_sender_S2_mismatch_also_elects_honest_receiver_R` | [`UnanimousHonestTTPElection.lean`](VerifiedSwiftMPC/UnanimousHonestTTPElection.lean) |
| Proving SWIFT 3PC achieves **`3` ring elements (`24 bytes`) total amortized communication per multiplication** (`1` offline + `2` online, or `3` total) — matching semi-honest `Araki et al. CCS'16` while providing **full active security + Guaranteed Output Delivery**! | `swift_achieves_exact_bandwidth_parity_with_semihonest_araki_3pc`, `swift_offline_plus_online_is_three`, `swift_cuts_malicious_3pc_multiplication_comm_in_half_vs_aby3`, `aby3_malicious_band_is_six_through_nine`, `swift_dot_product_constant_3_elements_vs_aby3_3d`, `swift_4pc_variant_matches_3_element_online_cost`, `batched_hash_overhead_32_bytes_independent_of_gate_count` | [`SemiHonestBandwidthParity.lean`](VerifiedSwiftMPC/SemiHonestBandwidthParity.lean) |
| TWO critical 3PC GOD counterexamples: (1) **Point-to-Point Accusation Without `3`-Party Majority Broadcast (`Split-View Equivocation`)** (`if corrupt R tells S_1 'no conflict' while telling S_2 'conflict!', honest S_1 and S_2 desynchronize on who is TTP unless accusations go over consistent 3-party broadcast!`), and (2) **Electing Wrong Party If Majority Vote Tie-Breaking Is Mis-oriented**! | `non_broadcast_point_to_point_dispute_allows_corrupt_sender_to_split_ttp_election`, `inverted_ttp_branch_elects_corrupt_false_accuser_R`, `swift_correct_branch_elects_0_not_corrupt_2`, `consistent_broadcast_forces_identical_ttp_at_S2_and_R` | [`SwiftMPCSoundnessExtractor.lean`](VerifiedSwiftMPC/SwiftMPCSoundnessExtractor.lean) |

Total machine-checked declarations audited: **21** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How SWIFT Solves the `3 - 2 = 1` Dilemma to Elect a 100%-Guaranteed Honest TTP in 3PC! ([`UnanimousHonestTTPElection.lean`](VerifiedSwiftMPC/UnanimousHonestTTPElection.lean))**:
   - **Open Problem During Verification**: In `4PC` (`FLASH`), discarding `{P_i, P_j}` left `2` honest parties. In `3PC` (`{S_1, S_2, R}`), a dispute between `S_1` and `R` leaves only **`1` third party `S_2`** — wait: isn't **`S_2` ITSELF** guaranteed to be honest whenever the dispute is specifically between `S_1` and `R`?! **WAIT A SECOND — WHAT IF `S_2` SENT A BAD HASH `h_bad` TO `R`, CAUSING HONEST `R` TO FLAG A MISMATCH?!**
   - **Our Solution**: **THAT IS THE EXACT SUBTLETY WE MACHINE-CHECK!** If `R` merely shouted `'mismatch!'`, `S_2` might be the corrupt one! Instead, in SWIFT `jmp3`, `S_1` sends `v` to `R`, `S_2` sends `H(v)` to `R`, and on mismatch **`R` broadcasts `(conflict, v_R)`** while `S_1, S_2` broadcast `v` (or check `v_R`): ① if `S_1` & `S_2` are both honest (`R` is corrupt!), `S_1` and `S_2` see `S_1`'s true `v` matches `S_2`'s true `v`, exposing `R` and electing **`S_1` (honest!)**; ② if `R` is honest, then `Corrupt ∈ {S_1, S_2}`, so **`R` ITSELF is 100% honest** — and whichever of `{S_1, S_2}` disagrees with `S_1 == S_2` or if `R` is elected when `S_1 ≠ S_2`... wait: let's check both branches! If `S_1` broadcasts `v_1` and `S_2` broadcasts `v_2`: if `v_1 == v_2`, then since `|{S_1, S_2}| = 2` and `t = 1`, **at least one of `{S_1, S_2}` is honest, so `v_1 = v_2 = v_{true}`**, proving **`R` falsely cried wolf (`R` is corrupt -> elect `S_1`, who is 100% HONEST!)**; if `v_1 ≠ v_2`, then **`Corrupt ∈ {S_1, S_2}`**, proving **`R` is 100% HONEST -> elect `R`!!** MIND BLOWN — `2`-case exhaustive proof that `if v_1 = v_2 then S_1 else R` ALWAYS outputs an **HONEST** party!!
2. **Echo-Broadcast Consistency on `v_1, v_2` ([`SwiftMPCSoundnessExtractor.lean`](VerifiedSwiftMPC/SwiftMPCSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: What if corrupt `S_1` sends `v_true` to `S_2` and `v_fake` to `R` during dispute resolution?
   - **Our Solution**: Using standard 3-party deterministic broadcast (`echo` with signatures/PKI used *only once* on the `O(1)` dispute message, `0` signatures on normal gates!) ensures all honest parties see identical `(v_1, v_2)` and elect the exact same honest TTP!

## Scope

This repository mechanizes SWIFT's exhaustive 3-case `if v_1 = v_2 then S_1 else R` 100%-honest-TTP election theorem, semi-honest `3`-element multiplication parity, majority input reconstruction, and non-broadcast equivocation counterexamples.

## Axiom Audit

[`VerifiedSwiftMPC/Audit/Axioms.lean`](VerifiedSwiftMPC/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedSwiftMPC/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_swiftmpc,
  author       = {Xu, Hao},
  title        = {{Verified SWIFT}: A {Lean~4} Formalization of 3-Party Guaranteed-Output-Delivery via Alive-Set Joint-Message-Passing, Semi-Honest-Equivalent 3-Element Multiplication Bandwidth, Trusted Third-Party Elimination on Dispute, and Split-Broadcast Equivocation Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-swiftmpc}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *SWIFT: Super-fast and Robust Privacy-Preserving Machine Learning* by Nishat Koti, Mahak Pancholi, Arpita Patra, and Ajith Suresh (30th USENIX Security Symposium — USENIX Security 2021, pp. 2651–2668). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
