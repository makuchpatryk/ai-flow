# Debugging

Helps find the cause of a bug or symptom by reading the code. Read-only: nothing is run, nothing is fixed.

## Entry conditions

The user describes a symptom: an error message, a wrong result, a failing flow, an unexpected behavior. Repository Knowledge exists; the relevant files are re-read.

## Required context

The symptom and where it shows (input, output, log text, stack trace if pasted), the flows and modules around it.

## Steps

1. **Pin down the symptom**: expected versus actual. One `AskUserQuestion` only if a missing fact blocks everything (for example which input); otherwise state assumptions.
2. **Locate** the code path: from the error text or the entry point, find the place in the repo with grep and [flow-tracing](../references/flow-tracing.md).
3. **Form hypotheses**, at most a few, ranked. For each: the code location, the evidence for it (`path:line`), the evidence against it, and a read-only way to check it (reading another file, `git log -S`, `git blame`; never running the app, tests or repo scripts).
4. **Check** each hypothesis against the code; independent hypotheses may be checked by parallel read-only `Explore` subagents, merged and verified in the main thread.
5. **Conclude**: the most likely cause with its evidence and status (`confirmed` when the code clearly produces the symptom, otherwise `inference`), what remains `unknown`, and what the user could observe to confirm (a log line, a value, a failing case).

## Output

Symptom, the traced path, ranked hypotheses with evidence, the conclusion with its status, the unknowns, and the checks the user can do. No patch and no fix plan.

## Persistence

Session only, plus the checkpoint. A confirmed fact about the repo (for example "validation is skipped in X") may go to `.ai-flow/explore/` with source, status and commit. Never save a log excerpt that holds secrets or personal data.

## Exit conditions

When the user wants the bug fixed, say it goes through `/ai-flow:planning` and then `/ai-flow:implement`. This workflow never edits code.
