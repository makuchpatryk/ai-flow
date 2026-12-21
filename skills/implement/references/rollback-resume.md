# Rollback and resume

Read when the user asks to roll back to a step, or when the run resumes an existing `implement/log.md`; not read otherwise. Log rules are in [SKILL.md](../SKILL.md) "Log and rollback".

## Rollback

The user goes back to a step by writing `cofnij do S<n>` or `zmień S<n>` (also `wróć do`, `back to` plus `S<n>`) in "Other" of any question, or at any time. If the wording is unclear, ask one control question what was meant. Both phrases mean one mode, with no dependency analysis.

1. List the steps after `S<n>` with their files and ask one confirmation question: **Roll back (Recommended)** / **Cancel**.
2. Restore the tracked files of those steps from the snapshot recorded in the row of step `S<n+1>`: `git restore --source=<sha> -- <files>`. Delete the files those steps created. Files outside those steps, pre-existing uncommitted work and the log are never touched.
3. Untick their items in the source file (or in the log for a description).
4. Mark each of their rows with `superseded by rollback to S<n>` in the Result column. Keep the rows; do not delete or rewrite them. Add the plain row `rolled back to S<n>`.
5. Redo the work from there under the next free `S` numbers.

No snapshot (not a git repo, or the object is gone): say so, list the files and leave the revert to the user. Do not guess.

## Resume

A log that already exists means resume; add the plain row `resumed`.

- **Workspace** comes from `Decision: workspace` (see "Workspace", Resume, in SKILL.md). Stops are asked again (see "Start questions" in SKILL.md). The Headroom baseline is taken again (only when the tool is on the list, see "Headroom" in SKILL.md), then the lock is written again.
- **Mid-step stop.** An `S<n> started` row with no `done` for it: read the files the log names (and `git status`), finish the step from what is already there. Never rewrite it from scratch.
- **Verify.** For the last one or two ticked steps confirm that the named files exist and contain the change. A ticked step that is not in the tree is unticked and redone.
- Rows marked `superseded` are ignored.
- Tell the user in 2-3 lines where the run continues, for example "Resuming `plan.md`: steps S1-S4 done, continuing at S5".
