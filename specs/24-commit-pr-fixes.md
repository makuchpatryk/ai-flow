# 24 — commit-pr: tasks without a plan, issue only after asking, failed hook stops

Source: specs/00-audit.md (K1, K5, K6), skills/commit-pr/SKILL.md (sections "Writes", "Task folder", "Issue", "Commits", "Log"), skills/implement/SKILL.md ("New task folder": the `task description` row), docs/IDEA.md (section "8. Commity i PR"), docs/workflow/skills.md (row `commit-pr`), evals/commit-pr-guard

## Goal
`commit-pr` works for a task that was made from a description (no `tech-analysis/plan.md`), never publishes an issue the user has not seen, and stops cleanly when a commit hook fails instead of contradicting its own "no code edits" rule.

## Behavior
- **K1: task without a plan.** A folder with no `tech-analysis/plan.md` is no longer a stop. The skill needs a task title and text only when it must search for or create an issue (step 2 or 3 of "Issue"); a valid number in `commit-pr/info.md` needs neither.
  - Source order: first heading of `tech-analysis/plan.md`; else the verbatim `task description` row of the task's logs (looked up in `biz-analysis/log.md`, `implement/log.md`, `review/log.md`, `test/log.md`, `security/log.md`, first found); else one `AskUserQuestion` for a one-line description ("Other" only, no preset option), logged as the plain row `task description` in `commit-pr/log.md`.
  - From a description: title = the description (first line, trimmed to 70 characters), body = the description verbatim. From `plan.md`: as today (goal, behavior, steps checklist).
  - The search `gh issue list --search "<task title>"` uses the same title.
- **K5: issue only after asking.** Before `gh issue create` the skill shows the title and the body and asks one `AskUserQuestion`: **Create issue (Recommended)** / **Edit** / **Skip issue**.
  - Edit: the user gives the change through "Other" text on the next question (or in reply); the skill applies it, shows title and body again and asks the same question.
  - Skip: no issue, no `commit-pr/info.md` issue line, the PR body has **no** `Closes` line. Log row `issue skipped`. If `git-rules.md` requires a linked issue, the skill asks for an existing issue number instead (verified with `gh issue view`), and stops if there is none.
  - Found issues (step 1 and 2) are unchanged: nothing is published, so no confirmation.
- **K6: failed hook stops the skill.** A hook that fails on `git commit` ends the run: the skill shows the hook output, makes no further commit and no push, and says: fix the code with `/ai-flow:implement`, then run `/ai-flow:commit-pr` again. Rows already written to `commit-pr/log.md` stay (as the Log section already says); commits made before the failing one stay too. Never `--no-verify`. "No code edits" stays true without exception.
- No other behavior changes: branch rules, commit plan, push, PR, log format and the closing summary stay as they are.

## Steps
1. [x] `skills/commit-pr/SKILL.md`, "Task folder": remove the line that stops on a missing `plan.md`; one line says a missing plan is fine (the title comes from "Issue").
2. [x] `skills/commit-pr/SKILL.md`, "Issue": add the task title and text source order and the description-derived title and body (K1); step 2 search and step 3 use it.
3. [x] `skills/commit-pr/SKILL.md`, "Issue" step 3: show title and body, ask Create / Edit / Skip; describe Edit and Skip (no `Closes` line, `git-rules.md` linked-issue case); keep the body-file, attribution and "do not call `planning`" rules (K5).
4. [x] `skills/commit-pr/SKILL.md`, "Push and PR" step 2: the `Closes #<n>` line is written only when an issue exists.
5. [x] `skills/commit-pr/SKILL.md`, "Commits" step 4: replace "fix the cause and make a new commit" with the stop described above (K6); "Writes" ("a GitHub issue, only if the task has none") adds "and only after the user confirmed it".
6. [x] `skills/commit-pr/SKILL.md`, "Log": add the plain rows `task description` (when asked) and `issue skipped` to the event list.
7. [x] `docs/IDEA.md`, section "8. Commity i PR" (points 3-4 and the failed-hook sentence) and `docs/workflow/skills.md` (row `commit-pr`: reads also the `task description` row): same behavior in the docs.
8. [x] `skills/implement/SKILL.md`, "Finish" snippets: no change expected (the snippet already points to `commit-pr`); check that no text says the task needs a plan for `commit-pr`.
9. [x] Check: `grep -n "no plan\|without a plan\|fix the cause" skills/commit-pr/SKILL.md docs` shows no leftover of the old rules; `tests/run.sh` passes (validate, lint-skills, hook).
10. [x] `evals/commit-pr-guard`: keep as is (fixture has a plan, guard graders unchanged); if a grader mentions the stop on a missing plan, change it. A new eval case for a task without a plan is out of scope (an eval run costs plan usage).

## Edge cases and risks
- The description row can hold a long or multi-line text: title is cut at 70 characters on the first line, the body keeps all of it.
- A task folder made by `biz-analysis` with no plan and no implement run has a `task description` row in `biz-analysis/log.md`: it is used the same way.
- Skip with a `git-rules.md` that requires a linked issue and no number from the user: the run stops before any commit. Accepted.
- *Unverified:* behavior of the skill after the change was not run in an eval; checked by reading and by `tests/run.sh` only.
- Several commits planned and the hook fails on the second one: the first stays committed locally, nothing is pushed. A rerun sees "local commits not on the remote" and continues.

## Done when
- `/ai-flow:commit-pr` on a task folder with `implement/log.md` holding a `task description` row and no `plan.md` goes on to the issue step instead of stopping.
- `gh issue create` is never reached without the title and body shown and "Create issue" chosen.
- Choosing "Skip issue" yields a PR body without a `Closes` line and a log row `issue skipped`.
- A failing commit hook ends the run with the hook output and the `/ai-flow:implement` pointer, without a second commit attempt, a push or a code edit.
- `grep -n "fix the cause" skills/commit-pr/SKILL.md` is empty; `tests/run.sh` passes.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Issue: #62 https://github.com/makuchpatryk/ai-flow/issues/62 | PR closes it: `Closes #62` |
| 2026-12-20 | spec | Decision: K5 "Skip issue" opens the PR without `Closes` | user chose "Open PR without Closes" |
| 2026-12-20 | spec | Decision: K6 failed hook stops, shows the error, points to `implement` | user chose "Stop, show error, send to implement" |
| 2026-12-20 | spec | Decision: K1 title and text from `plan.md`, else the `task description` row, else one question | default from the audit fix (00-audit K1); not asked |
| 2026-12-20 | spec | Decision: Edit in the issue preview goes through "Other" text and a repeated preview | default chosen by planning; not asked |
| 2026-12-20 | implementation | Decision: workspace: feature branch `feature/24-commit-pr-fixes` from `main` | |
| 2026-12-20 | implementation | Decision: stops: only when something comes up | |
| 2026-12-20 | implementation | Step 1 done | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 2 done | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 3 done | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 4 done | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 5 done | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 6 done | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 7 done | docs/IDEA.md, docs/workflow/skills.md |
| 2026-12-20 | implementation | Step 8 done | skills/implement/SKILL.md: no change needed |
| 2026-12-20 | implementation | Step 9 done | greps empty; tests/run.sh passes |
| 2026-12-20 | implementation | Step 10 done | no change needed: no grader mentions a missing plan |
