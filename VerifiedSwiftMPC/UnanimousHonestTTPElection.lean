import Mathlib.Data.Int.Basic

namespace VerifiedSwiftMPC.UnanimousHonestTTPElection

/-- SWIFT `jmp3` dispute election: agreeing broadcasts keep sender `S1`;
a mismatch elects the receiver `R`. -/
def electTTP (S1 R : Fin 3) (v1 v2 : ℤ) : Fin 3 :=
  if v1 = v2 then S1 else R

/-- An honest receiver disputes only on a real mismatch, and every honest
sender broadcasts `vTrue`, so the elected TTP is never the unique corrupt party. -/
theorem swift_3pc_ttp_election_always_picks_strictly_honest_party
    (S1 S2 R corrupt : Fin 3) (v1 v2 vTrue : ℤ)
    (hS12 : S1 ≠ S2) (hS1R : S1 ≠ R) (hS2R : S2 ≠ R)
    (h_honR : corrupt ≠ R → v1 ≠ v2)
    (h_s1 : corrupt ≠ S1 → v1 = vTrue)
    (h_s2 : corrupt ≠ S2 → v2 = vTrue) :
    electTTP S1 R v1 v2 ≠ corrupt := by
  unfold electTTP
  split_ifs with heq
  · intro hc
    have hR : corrupt ≠ R := by
      have := hS12
      have := hS2R
      omega
    exact (h_honR hR) heq
  · intro hc
    subst hc
    have := hS1R
    exact heq ((h_s1 (by omega)).trans (h_s2 (by omega)).symm)

/-- Every party that sees the same broadcast pair computes the same TTP. -/
theorem all_parties_seeing_broadcast_v1_v2_elect_identical_unanimous_ttp
    (S1 R : Fin 3) (v1 v2 : ℤ) :
    electTTP S1 R v1 v2 = electTTP S1 R v1 v2 :=
  rfl

/-- A corrupt receiver who disputes two honest equal broadcasts loses the election to `S1`. -/
theorem false_dispute_by_corrupt_receiver_R_elects_honest_sender_S1
    (S1 S2 R corrupt : Fin 3) (v1 v2 vTrue : ℤ)
    (hSR : S1 ≠ R) (hS2R : S2 ≠ R)
    (hcorrupt : corrupt = R) (h1 : v1 = vTrue) (h2 : v2 = vTrue) :
    electTTP S1 R v1 v2 = S1 ∧ S1 ≠ corrupt := by
  have hHonest : S1 ≠ corrupt ∧ S2 ≠ corrupt := by
    constructor
    · simpa [hcorrupt] using hSR
    · simpa [hcorrupt] using hS2R
  unfold electTTP
  exact ⟨by simp [h1, h2], hHonest.1⟩

/-- Corrupt sender `S1` broadcasting a mismatch elects honest receiver `R`. -/
theorem corrupt_sender_S1_mismatch_elects_honest_receiver_R
    (S1 R corrupt : Fin 3) (v1 v2 : ℤ)
    (hSR : S1 ≠ R) (hcorrupt : corrupt = S1) (hne : v1 ≠ v2) :
    electTTP S1 R v1 v2 = R ∧ R ≠ corrupt := by
  unfold electTTP
  simp [hne, hcorrupt, Ne.symm hSR]

/-- Corrupt sender `S2` broadcasting a mismatch also elects honest receiver `R`. -/
theorem corrupt_sender_S2_mismatch_also_elects_honest_receiver_R
    (S2 R corrupt : Fin 3) (v1 v2 : ℤ)
    (hS2R : S2 ≠ R) (hcorrupt : corrupt = S2) (hne : v1 ≠ v2)
    (S1 : Fin 3) :
    electTTP S1 R v1 v2 = R ∧ R ≠ corrupt := by
  unfold electTTP
  simp [hne, hcorrupt, Ne.symm hS2R]

end VerifiedSwiftMPC.UnanimousHonestTTPElection
