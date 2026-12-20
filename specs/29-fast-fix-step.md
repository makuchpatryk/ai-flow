# 29 — Fast path: one-step fix in an existing task

Source: specs/00-audit.md (W1, and "Open questions", W1), skills/implement/SKILL.md ("Parameter", "Description is one step", "Workspace", "Log and rollback", "Finish"), skills/checkers/SKILL.md ("Fixing"), skills/planning/SKILL.md (unchanged), docs/IDEA.md ("Jak z tym pracować", stage 4), docs/workflow/ (where they describe the fix loop).

## Goal
A small fix (a typo, a type error found by `checkers`) today goes through `planning` and a new `fix-*.md`, which is 10 or more questions for one line. Add a fast path: `implement <task folder> "<description>"` runs one step in an existing task, with no planning, no new folder and no plan file.

## Behavior
- **Entry.** `/ai-flow:implement <task folder> "<description>"` = one step added to that task. Plain `<task folder>` without text keeps its current meaning (list plans with unticked steps).
- **No planning, no new folder.** The description is not turned into a plan. "Description is one step" still applies: if the description clearly needs several steps, the existing question **Plan it first (Recommended)** / **Do it as one step** is asked.
- **Record.** Only rows in `implement/log.md`: plain row `fix step: <description>`, then `S<n> started` / `S<n> done` with the next free number. No `fix-*.md` and no other file.
- **Workspace.** Taken from the `Decision: workspace` row of the log, no question. If the log has none (the task never ran `implement`), the normal workspace question is asked.
- **Start questions.** Only the **Stops** question is asked (it is asked on every run).
- **Lock and checks.** As in every run: lock written, checks blocked, released in "Finish".
- **Audits.** Not run by this path. Finish suggests only `/ai-flow:checkers <task folder>`, then `/ai-flow:commit-pr <task folder>`. The user runs `review`, `test` or `security` only if wanted.
- **Checkers hint.** `checkers` names this path when it reports a failure. It still changes nothing and writes no file.
- **Unchanged.** Path to a plan, path to a report (refused, print `/ai-flow:planning`), no-parameter list, rollback, resume, planning skill itself.

## Steps
1. [x] `skills/implement/SKILL.md`, "Parameter": add the form `<task folder> "<description>"`: an existing task folder followed by a description. It is one step, source = none, no plan read. Keep the other parameter bullets as they are.
2. [x] `skills/implement/SKILL.md`, "New task folder" and "Start questions": state that this form creates no folder and skips "Which plan" and "New task folder". Keep "Stops" in the group.
3. [x] `skills/implement/SKILL.md`, "Workspace": for this form read `Decision: workspace` from the log and ask only when it is missing; when it is missing, ask the normal workspace question.
4. [x] `skills/implement/SKILL.md`, "Description is one step": apply the existing "Plan it first / Do it as one step" check to this form too.
5. [x] `skills/implement/SKILL.md`, "Log and rollback" (plain rows list): add `fix step`. "Finish" step 5: for this form, print only `/ai-flow:checkers <task folder>` and `/ai-flow:commit-pr <task folder>`, with the one-sentence `/clear` note as today.
6. [x] `skills/checkers/SKILL.md`, "Fixing" line (currently "fixing goes through planning, then implement"): add the one-line form `/ai-flow:implement <task folder> "<check and file:line>"` as the short path for a small fix. Keep "changes no code and writes no file".
7. [x] `docs/workflow/cycle.md`, `docs/workflow/skills.md`, `docs/IDEA.md` (stage 4 and "Jak z tym pracować"): where they describe the fix loop, add the one-step path beside the planning loop. Find them with `grep -rn "planning" docs/ README.md`.
8. [x] `specs/00-audit.md`: W1 status to `spec 29 (planned)`, and add an Event log row. Also set item 6 in "Recommended order" and the Status overview row for W5/W6 to `done (spec 28, #70, PR #71)` (PR #71 is merged, commit `aaf4474`).

## Done when
- `/ai-flow:implement <task folder> "<text>"` on a task with a `Decision: workspace` row asks only **Stops**, adds `fix step` plus `S<n>` rows to `implement/log.md`, creates no file in `tech-analysis/`, and continues the `S<n>` numbering.
- The same form on a task without a workspace row asks the normal workspace question.
- `/ai-flow:implement <task folder>` without text behaves as before.
- Finish of this form prints only `checkers` and `commit-pr` snippets.
- `checkers` names the short path and still writes nothing.
- Docs under `docs/` and `README.md` that describe the fix loop mention the short path; no other doc is changed.
- `specs/00-audit.md`: W1 shows `spec 29`, item 6 shows done.
- Repo lint (audit M6: description length, shared paragraphs) passes.

## Out of scope
- W2 (question bundling in `planning`), W8 (checks in four places), W12 (`base: <sha>` for audits). They stay open in the audit, own specs.
- A `checkers` button that starts `implement` by itself: `checkers` only prints the command.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Decision: entry: `implement <folder> "<description>"` | one-step fix into existing task (not a separate skill) |
| 2026-12-20 | spec | Decision: checks after fix: checkers only | review/test/security only when the user asks |
| 2026-12-20 | spec | Decision: workspace for fix: same as the log | ask only when the log has no `Decision: workspace` |
| 2026-12-20 | spec | Decision: record: only `S<n>` rows in `implement/log.md` | no `fix-*.md` |
| 2026-12-20 | spec | GitHub issue created | issue: #72 https://github.com/makuchpatryk/ai-flow/issues/72 |
| 2026-12-20 | implementation | Decision: workspace: feature branch | feature/29-fast-fix-step |
| 2026-12-20 | implementation | Decision: stops: only when something comes up | |
| 2026-12-20 | implementation | Steps 1-5 done | skills/implement/SKILL.md, new skills/implement/references/fix-step.md |
| 2026-12-20 | implementation | Deviation: the fix-step rules (steps 2-5) live in `references/fix-step.md`, SKILL.md keeps one pointer bullet and the `fix step` row name | SKILL.md hit the 22000-byte lint limit (22031 with inline text); the reference is read only on this path |
| 2026-12-20 | implementation | Step 6 done | skills/checkers/SKILL.md |
| 2026-12-20 | implementation | Step 7 done | docs/workflow/cycle.md, docs/workflow/skills.md, docs/IDEA.md, README.md |
| 2026-12-20 | implementation | Step 8 done | specs/00-audit.md |
| 2026-12-20 | implementation | `bash tests/run.sh`: validate, lint-skills, hook passed | |
