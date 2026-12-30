import Lean
open Lean System

/-! Internal to lean-slop. Not for clients.
Lean can't enforce this without its module system. -/

namespace Slop.Internal

/-- Where module `Foo.Bar`'s export is, relative to the project root: `.ai_slop_export/Foo/Bar.export`. -/
def exportPath (module : Name) : FilePath :=
  modToFilePath ".ai_slop_export" module "export"

/-- The hash of an export's contents, as `slop_header` records it. -/
def exportHash (contents : String) : String :=
  String.ofList (Nat.toDigits 16 (hash contents).toNat)

end Slop.Internal
