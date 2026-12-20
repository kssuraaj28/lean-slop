import slop

-- No export for this file, on purpose.

section
slop_header
end

-- Still set after the section.
/-- error: slop_header: already set -/
#guard_msgs in
slop_header

-- Still set after the section: the error is about the export, not the header.
/-- error: slop: .ai_slop_export/test_section.export not found -/
#guard_msgs in
theorem after_section : True := by
  slop
