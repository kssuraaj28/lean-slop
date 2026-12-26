# lean-slop

Write Lean proofs `by slop`, like this:

```lean
theorem double_eq (n : Nat) : double n = 2 * n := by
  slop
```
The idea is to let your AI agent fill in those proofs, which will be used by
the `slop` tactic.

## Big picture
- `lake exe print_ai_instructions` will print instructions for your AI agent,
  telling it how to write its proofs in a separate project and export them to
  json files in `<project_root>/.ai_slop_export/`.
- `slop` parses those json proof exports. It never interacts with AI.

## Usage
1. Tell your AI agent to run `lake exe print_ai_instructions`.
2. Create a file like this:

```lean
import slop

slop_header none -- Header required to use slop

theorem double_eq (n : Nat) : double n = 2 * n := by
  slop
```

3. Tell your agent to prove the theorem. Afterwards, your file will look like this:
```lean
import slop

slop_header "?????" --Replaced by the hash of the json proof file

theorem double_eq (n : Nat) : double n = 2 * n := by
  slop --Proofs imported from .ai_slop_export/
```

## What to audit
- A well-behaved AI agent should not touch any of the files in your project
  except for modifications to `slop_header`s. `git diff` on your own files to
  ensure that only `slop_header` lines have changed.
- Run `lake build` yourself: no `slop` warnings means every proof was accepted
  by the kernel.
- For more security, you can try to sandbox the agent appropriately.


## Files
- `slop.lean`: Contains the slop tactic.
- `ai_tools`: Contains useful tools for AI agents (getting instructions, exporting json, etc.)
- `test`: Project tests


## TODOs and limitations
- Project tests need [uv](https://docs.astral.sh/uv/) and python. Ideally, we
  would keep everything in lean.
- No sandboxing like `lean comparator` does. However, as the final AI proofs
  are not arbitrary lean code, proofs by `slop` are fairly trustworthy.
- The AI could just supply `sorry` as the proof. This can be caught easily
  during audit.

## Tests
`test/simple/ai_sim.sh` and `test/mathlib/ai_sim.sh` simulate an AI going
through the whole flow. The Mathlib test downloads about 8 GB the first time.
