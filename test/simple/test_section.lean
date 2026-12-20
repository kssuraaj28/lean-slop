import slop

-- No export for this file, on purpose.

section
/-- error: slop_header: not allowed inside a section or namespace -/
#guard_msgs in
slop_header
end

namespace N
/-- error: slop_header: not allowed inside a section or namespace -/
#guard_msgs in
slop_header
end N

-- Neither of them counted.
/-- error: slop: slop_header not set -/
#guard_msgs in
theorem without_header : True := by
  slop
