import slop
import guards

slop_header

-- The export is written by hand: the proof is `1 + 1 = 2` itself, which isn't a proof.
/--
warning: slop: the proof of fake_proof.slop_54cb9ba8 is wrong, it proves
  Prop
---
warning: declaration uses `sorry`
-/
#guard_post in
/--
warning: slop: no theorem fake_proof.slop_54cb9ba8 in .ai_slop_export/test_fake_export.export
---
warning: declaration uses `sorry`
-/
#guard_pre in
theorem fake_proof : 1 + 1 = 2 := by
  slop
