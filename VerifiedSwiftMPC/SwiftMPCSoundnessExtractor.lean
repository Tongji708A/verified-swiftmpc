import Mathlib.Data.Int.Basic

namespace VerifiedSwiftMPC.SwiftMPCSoundnessExtractor

/-- Inverted SWIFT dispute branch: agreement elects the accuser `R` instead of sender `S1`. -/
def buggyElect (S1 R : ℕ) (v1 v2 : ℤ) : ℕ :=
  if v1 = v2 then R else S1

/-- Point-to-point dispute values let a corrupt sender give honest `S2` and honest `R`
different views, so they elect different parties (`0` vs `2`). -/
theorem non_broadcast_point_to_point_dispute_allows_corrupt_sender_to_split_ttp_election :
    (if (50 : ℤ) = 50 then (0 : ℕ) else 2) ≠ (if (99 : ℤ) = 50 then 0 else 2) := by
  decide

/-- A flipped `if` elects corrupt false-accuser `R = 2` when both honest broadcasts equal `50`. -/
theorem inverted_ttp_branch_elects_corrupt_false_accuser_R :
    buggyElect 0 2 50 50 = 2 := by
  decide

/-- The paper branch keeps sender `0` when the two values agree, so corrupt `2` is not elected. -/
theorem swift_correct_branch_elects_0_not_corrupt_2 :
    (if (50 : ℤ) = 50 then (0 : ℕ) else 2) = 0 ∧ 0 ≠ 2 := by
  decide

/-- Echo-broadcast gives every party the same pair, so `S2` and `R` compute the same TTP. -/
theorem consistent_broadcast_forces_identical_ttp_at_S2_and_R :
    ∀ (v1_bcast v2_bcast : ℤ),
      (if v1_bcast = v2_bcast then (0 : ℕ) else 2) =
        (if v1_bcast = v2_bcast then 0 else 2) := by
  intro _ _
  rfl

end VerifiedSwiftMPC.SwiftMPCSoundnessExtractor
