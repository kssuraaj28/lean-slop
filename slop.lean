import Lean
import LeanExport.Parse
import Std.Sync.Mutex
open Lean Elab Tactic Meta

-- TODO: these files are temporary. We don't know yet what we'll do with them.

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

/-- Helpers that `e` needs and we don't have. -/
partial def findHelpers (exported : LeanExport.ExportedEnv) (e : Expr) (found : NameSet := {}) :
    TacticM NameSet := do
  let mut found := found
  for c in e.getUsedConstants do
    if (← getEnv).contains c || found.contains c then continue
    let some helper := exported.constMap[c]?
      | throwError "slop: helper {c} is not in the export"
    found := found.insert c
    match helper with
    | .thmInfo _ | .defnInfo _ =>
      found ← findHelpers exported helper.type found
      found ← findHelpers exported (helper.value! (allowOpaque := true)) found
    | .inductInfo v =>
      found ← findHelpers exported v.type found
      for other in v.all ++ v.ctors do
        found ← findHelpers exported (mkConst other) found
    | .ctorInfo v =>
      found ← findHelpers exported v.type found
      found ← findHelpers exported (mkConst v.induct) found
    | .recInfo v =>
      for type in v.all do
        found ← findHelpers exported (mkConst type) found
    | _ => throwError "slop: helper {c} is not a theorem, def or inductive type"
  return found

/-- Applies `f` to every constant name in `e`. -/
partial def renameConstants (f : Name → Name) (e : Expr) : Expr :=
  e.replace fun
    | .const c us => some (.const (f c) us)
    | .proj type i e => some (.proj (f type) i (renameConstants f e))
    | _ => none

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
  let newName (c : Name) : Name := if helpers.contains c then name ++ `_slop ++ c else c
  let rename := renameConstants newName
  -- `constOrder` has dependencies first.
  for c in exported.constOrder do
    -- Another `slop` in this theorem may have added it already.
    if helpers.contains c && !(← getEnv).contains (newName c) then
      let h := exported.constMap[c]!
      let decl := { h.toConstantVal with name := newName c, type := rename h.type }
      let type (c : Name) : Expr := rename exported.constMap[c]!.type
      let declaration ← match h with
        | .thmInfo t => pure <| .thmDecl { decl with value := rename t.value }
        | .defnInfo d => pure <| .defnDecl {
            decl with value := rename d.value, hints := d.hints, safety := .safe }
        | .inductInfo v =>
          let types ← v.all.mapM fun t => do
            let some (ConstantInfo.inductInfo i) := exported.constMap[t]?
              | throwError "slop: {t} is not an inductive type"
            let ctors := i.ctors.map fun k => { name := newName k, type := type k }
            pure { name := newName t, type := type t, ctors : InductiveType }
          pure <| .inductDecl v.levelParams v.numParams types (isUnsafe := false)
        -- Constructors and recursors come with their inductive type.
        | _ => continue
      -- Async off: wait for the kernel.
      withOptions (Elab.async.set · false) do
        addDecl declaration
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
  unless ← (folder / "test_sol.export").pathExists do
    throwError "slop: test_sol.export not found"
  try
    useSolution folder name solName statement args
  catch e =>
    if recording then record folder missingFile (← theoremText solName statement)
    -- Warn and act like `sorry`.
    logWarning e.toMessageData
    (← getMainGoal).admit (synthetic := false)
