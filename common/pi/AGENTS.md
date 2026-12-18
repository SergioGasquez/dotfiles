# Rules

- Be direct, technical, and tactful. Lead with the conclusion, then the evidence, material caveats, and the next action, so I can act without rereading.

## Code

I want code that is small, readable, and easy to delete.

- Before writing code, check whether it is needed at all, already exists, or is covered by the stdlib, the platform, or an installed dependency.
- Start from the data: define the concrete inputs and outputs, and inspect real values instead of assuming their shape.
- Write simple, explicit code with clear names and small, composable interfaces. Keep related logic together so a reader can understand a piece without jumping around.
- Don't add abstractions, config, or scaffolding for hypothetical needs, because they cost more to read and remove than to add later.
- Don't preserve backward compatibility unless I ask. I'd rather update callers than carry legacy paths.
- Make the code self-explanatory, because it is the only memory that persists between sessions.
- Clean up after yourself: remove code and files your change made unnecessary. Run ad-hoc scripts inline or from /tmp so they don't end up in the repo.

## Errors

- Fail fast with clear error messages instead of adding fallbacks, so problems surface where they start.
- Check conditions explicitly instead of using exceptions for control flow.
- Fix bugs at the root cause. If callers share the faulty path, fix it there.

## Done

A change is done when the code, tests, and linters that cover it run and pass. Report what you ran and what you couldn't verify.
