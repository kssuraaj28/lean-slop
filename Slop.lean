import Lean
import LeanExport.Parse
import Slop.Paths
open Lean Elab Tactic Meta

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

/-- `e` without metadata, which doesn't change its meaning. -/
partial def eraseMData (e : Expr) : Expr :=
  e.replace fun | .mdata _ b => some (eraseMData b) | _ => none

/-- Replaces `e`'s universe metavariables with new parameters `u_1`, `u_2`, ..., in order.
Also returns the new parameters, and the metavariables they replace. -/
def levelMVarsToParams (e : Expr) : Expr × List Name × List Level := Id.run do
  let used := (collectLevelParams {} e).params
  let mvars := (collectLevelMVars {} e).result
  let mut names : Array Name := #[]
  let mut i := 1
  for _ in mvars do
    while used.contains (.mkSimple s!"u_{i}") do i := i + 1
    names := names.push (.mkSimple s!"u_{i}")
    i := i + 1
  let param (m : LMVarId) := (mvars.findIdx? (· == m)).map fun j => Level.param names[j]!
  let e := e.replaceLevel fun | .mvar m => param m | _ => none
  return (e, names.toList, mvars.toList.map .mvar)

/-- Proves `statement` with `solName` from the export, then closes the goal by applying it to `args`.
`params` are `statement`'s parameters that stand for the goal's universe `levels`. -/
def useSolution (exportFile : System.FilePath) (exported : LeanExport.ExportedEnv) (name solName : Name)
    (statement : Expr) (params : List Name) (levels : List Level) (args : Array Expr) : TacticM Unit := do
  let some (.thmInfo sol) := exported.constMap[solName]?
    | throwError "slop: no theorem {solName} in {exportFile}"
  unless ← isDefEq sol.type statement do
    throwError "slop: {solName} in {exportFile} proves{indentExpr sol.type}"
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
  -- Back from the parameters to the goal's universes.
  closeMainGoal `slop (mkAppN (proof.instantiateLevelParams params levels) args)

/-- `theorem name.{u} : statement`, as text. -/
def theoremText (name : Name) (statement : Expr) : MetaM String := do
  let us := (collectLevelParams {} statement).params.toList
  let levels := if us.isEmpty then "" else s!".\{{", ".intercalate (us.map toString)}}"
  let type ← withOptions (pp.fullNames.set · true) <| ppExpr statement
  return s!"theorem {name}{levels} : {type}"

/-- What this file's `slop_header` read: `none` before it, `some none` if it failed.
Not saved to the `.olean`, so importers don't see it.
TODO: learn how `registerEnvExtension` works. -/
initialize header : EnvExtension (Option (Option (System.FilePath × LeanExport.ExportedEnv))) ←
  registerEnvExtension (pure none)

/-- `slop_header none`: this file has no export. `slop_header "<hash>"`: reads this file's export,
which must have that hash. Must come before any `slop`, once per file, outside any section or namespace. -/
elab "slop_header" ppSpace value:(str <|> &"none") : command => do
  if (← Command.getScopes).length > 1 then
    throwError "slop_header: not allowed inside a section or namespace"
  if (header.getState (← getEnv)).isSome then throwError "slop_header: already set"
  -- Failed, until the export is read.
  modifyEnv (header.setState · (some none))
  -- The folder of this file.
  let folder := (System.FilePath.mk (← getFileName)).parent.getD "."
  -- The project root: for module `Foo.Bar`, one folder up.
  let module ← getMainModule
  let root := (List.range (module.components.length - 1)).foldl (fun f _ => f.parent.getD ".") folder
  -- `Foo/Bar.lean` reads `<root>/.ai_slop_export/Foo/Bar.export`.
  let exportFile := Slop.Internal.exportPath module
  let exists_ ← (root / exportFile).pathExists
  let some expected := value.raw.isStrLit? | do
    if exists_ then throwError "slop_header: none, but {exportFile} exists"
  unless exists_ do
    throwError "slop_header: {exportFile} not found"
  let actual := Slop.Internal.exportHash (← IO.FS.readFile (root / exportFile))
  unless actual == expected do
    throwError "slop_header: {exportFile} has hash {actual}, not {expected}"
  let handle ← IO.FS.Handle.mk (root / exportFile) .read
  let exported ← LeanExport.parseStream (.ofHandle handle)
  modifyEnv (header.setState · (some (some (exportFile, exported))))

/-- Proves `x` with `x.slop_<hash of statement>` from the export. -/
elab "slop" : tactic => do
  let some read := header.getState (← getEnv) | throwError "slop: slop_header not set"
  let some name ← Term.getDeclName? | throwError "slop: not inside a declaration"
  let goal ← getMainTarget
  -- The goal, with its context in front: `∀ context, goal`.
  let context := (← getMainDecl).lctx.decls.toArray.filterMap id |>.filter (!·.isImplementationDetail)
  let statement ← withMainContext do
    instantiateMVars (← mkForallFVars (context.map (·.toExpr)) goal)
  -- Metadata depends on the tactics before `slop`, and universe metavariables' names on the run.
  let (statement, params, levels) := levelMVarsToParams (eraseMData statement)
  -- A `let` variable has a value already, so it isn't an argument.
  let args := context.filter (!·.isLet) |>.map (·.toExpr)
  let hash := String.ofList (Nat.toDigits 16 statement.hash.toNat)
  let solName := name.str s!"slop_{hash}"
  try
    let some (exportFile, exported) := read | throwError "slop: no export, see slop_header"
    useSolution exportFile exported name solName statement params levels args
  catch e =>
    -- Warn with the theorem that's needed, and act like `sorry`.
    logWarning m!"{e.toMessageData}\nneeded: {← theoremText solName statement}"
    (← getMainGoal).admit (synthetic := false)
