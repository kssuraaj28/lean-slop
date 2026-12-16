import Lean
import LeanExport.Parse
import Std.Sync.Mutex
open Lean Elab Tactic Meta

/-- Lists the name of every proof needed. -/
def allNamesFile := ".slop.all_names"

/-- Lists the theorems whose proofs are missing or broken. -/
def missingFile := ".slop.missing"

/-- Have the files been cleared in this run?
TODO: `addImportedFn` might be another way to do this. -/
initialize initialized : Std.Mutex Bool ← Std.Mutex.new false

/-- Adds `line` to `file` in `folder`. -/
def record (folder : System.FilePath) (file line : String) : IO Unit :=
  initialized.atomically do
    unless ← get do
      -- Clearing
      IO.FS.writeFile (folder / allNamesFile) ""
      IO.FS.writeFile (folder / missingFile) ""
      set true
    let handle ← IO.FS.Handle.mk (folder / file) .append
    handle.putStrLn line

/-- `theorem name.{u} : statement`, as text. -/
def theoremText (name : Name) (statement : Expr) : MetaM String := do
  let us := (collectLevelParams {} statement).params.toList
  let levels := if us.isEmpty then "" else s!".\{{", ".intercalate (us.map toString)}}"
  let type ← withOptions (pp.fullNames.set · true) <| ppExpr statement
  return s!"theorem {name}{levels} : {type}"

/-- Helper theorems and `def`s that `e` needs and we don't have. -/
partial def findHelpers (exported : LeanExport.ExportedEnv) (e : Expr) (found : NameSet := {}) :
    TacticM NameSet := do
  let mut found := found
  for c in e.getUsedConstants do
    if (← getEnv).contains c || found.contains c then continue
    let some helper := exported.constMap[c]?
      | throwError "slop: helper {c} is not in the export"
    unless helper matches .thmInfo _ | .defnInfo _ do
      throwError "slop: helper {c} is not a theorem or def"
    found ← findHelpers exported helper.type (found.insert c)
    found ← findHelpers exported (helper.value! (allowOpaque := true)) found
  return found

/-- Proves `statement` with `solName` from the export, then closes the goal by applying it to `args`. -/
def useSolution (folder : System.FilePath) (name solName : Name) (statement : Expr)
    (args : Array Expr) : TacticM Unit := do
  let handle ← IO.FS.Handle.mk (folder / "test_sol.export") .read
  let exported ← LeanExport.parseStream (.ofHandle handle)
  let some (.thmInfo sol) := exported.constMap[solName]?
    | throwError "slop: no theorem {solName} in test_sol.export"
  unless ← isDefEq sol.type statement do
    throwError "slop: {solName} in test_sol.export proves{indentExpr sol.type}"
  let helpers ← findHelpers exported sol.value
  -- New names must start with `name`. The underscore makes them internal.
  let newName (c : Name) : Name := name ++ `_slop ++ c
  let rename (e : Expr) : Expr := e.replace fun
    | .const c us => if helpers.contains c then some (.const (newName c) us) else none
    | _ => none
  -- `constOrder` has dependencies first.
  for c in exported.constOrder do
    -- Another `slop` in this theorem may have added it already.
    if helpers.contains c && !(← getEnv).contains (newName c) then
      let h := exported.constMap[c]!
      let decl := { h.toConstantVal with name := newName c, type := rename h.type }
      let value := rename (h.value! (allowOpaque := true))
      -- Async off: wait for the kernel.
      withOptions (Elab.async.set · false) do
        addDecl <| match h with
          | .defnInfo d => .defnDecl { decl with value, hints := d.hints, safety := .safe }
          | _ => .thmDecl { decl with value }
  let proof := rename sol.value
  let proofType ← ofExceptKernelException <| Kernel.check (← getEnv) {} proof
  unless ← isDefEq proofType statement do
    throwError "slop: the proof of {solName} is wrong, it proves{indentExpr proofType}"
  closeMainGoal `slop (mkAppN proof args)

/-- Proves `x` with `x.slop_<hash of statement>` from the export. -/
elab "slop" : tactic => do
  let some name ← Term.getDeclName? | throwError "slop: not inside a declaration"
  let goal ← getMainTarget
  -- The goal, with its context in front: `∀ context, goal`.
  let context := (← getMainDecl).lctx.decls.toArray.filterMap id |>.filter (!·.isImplementationDetail)
  let statement ← withMainContext do
    instantiateMVars (← mkForallFVars (context.map (·.toExpr)) goal)
  -- A `let` variable has a value already, so it isn't an argument.
  let args := context.filter (!·.isLet) |>.map (·.toExpr)
  let hash := String.ofList (Nat.toDigits 16 statement.hash.toNat)
  let solName := name.str s!"slop_{hash}"
  -- The folder of the file using `slop`.
  let folder := (System.FilePath.mk (← getFileName)).parent.getD "."
  -- Not in the editor.
  let recording := !Elab.inServer.get (← getOptions)
  if recording then record folder allNamesFile solName.toString
  try
    useSolution folder name solName statement args
  catch e =>
    if recording then record folder missingFile (← theoremText solName statement)
    -- Warn and act like `sorry`.
    logWarning e.toMessageData
    (← getMainGoal).admit (synthetic := false)
