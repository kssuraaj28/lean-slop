import slop

slop_header

-- The export is written by hand: the proof is `1 + 1 = 2` itself, which isn't a proof.
-- TODO: guard this. Its warning differs in the 1st run, when the export is empty.
theorem fake_proof : 1 + 1 = 2 := by
  slop
