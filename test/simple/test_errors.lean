import slop

-- No export for this file, on purpose.

/-- error: slop: slop_header not set -/
#guard_msgs in
theorem before_header : True := by
  slop

slop_header

/-- error: slop_header: already set -/
#guard_msgs in
slop_header

/-- error: slop: .ai_slop_export/test_errors.export not found -/
#guard_msgs in
theorem no_export : True := by
  slop
