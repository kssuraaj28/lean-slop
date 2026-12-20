import Lean
open Lean Elab Command

/-- Which run this is: `pre` or `post`, from the environment variable `PRE_OR_POST_RUN`. -/
def preOrPostRun : IO String := return (← IO.getEnv "PRE_OR_POST_RUN").getD ""

/-- `#guard_msgs`, but only in the pre run. Otherwise just runs the command. -/
syntax (docComment)? "#guard_pre" " in" ppLine command : command
elab_rules : command
  | `($[$doc?]? #guard_pre in $cmd) => do
    if (← preOrPostRun) == "pre" then elabCommand (← `($[$doc?]? #guard_msgs in $cmd))
    else elabCommand cmd

/-- `#guard_msgs`, but only in the post run. Otherwise just runs the command. -/
syntax (docComment)? "#guard_post" " in" ppLine command : command
elab_rules : command
  | `($[$doc?]? #guard_post in $cmd) => do
    if (← preOrPostRun) == "post" then elabCommand (← `($[$doc?]? #guard_msgs in $cmd))
    else elabCommand cmd
