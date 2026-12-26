/-- How an AI should supply `slop` proofs, in markdown. -/
def instructions : String := r#"# Instructions for the AI

TODO
"#

/-- `print_ai_instructions`: prints how an AI should supply `slop` proofs. -/
def main : IO Unit := IO.print instructions
