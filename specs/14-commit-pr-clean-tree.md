# 14 — `commit-pr` leaves a clean tree: logs go into the commits, not after them

Source: skills/commit-pr/SKILL.md, docs/IDEA.md (stage "8. Commity i PR"), docs/workflow/skills.md, README.md, specs/04 (history only, not edited), specs/13 (the `implementation` → `implement` rename happens there; this spec uses the name `implement` for the stage folder `implement/`)

## Goal
After `commit-pr` opens the PR, no file of the task is left uncommitted. Today the rows written to `commit-pr/log.md` after the commits, the push and the PR (and the logs of earlier stages) stay in the working tree. The skill writes every log row before it commits, so the logs travel in the commits, and ends with a clean `git status`.

## Behavior
- **Log first, then commit.** All rows of `commit-pr/log.md` that describe the run (issue, branch, the commit plan, push, PR) are written before the commits are made, so the commit contains them. No amend, no force-push: the existing rule "never amends, never force-pushes" stays as it is.
  - Rows that cannot be known before the commit are not logged: the commit hash (the log is part of the commit that would carry it) and the PR URL. They appear only in the closing summary. Rows say what is about to happen (`commit: <subject>`, `push: <branch>`, `PR: <title>`), not a result that does not exist yet.
  - If the run stops or fails after the log was written but before the PR exists (a hook fails, push is rejected), the rows written so far stay and describe what was planned; the next run appends to them.
- **What goes into the commits.** The task folder is part of the changes: every uncommitted file under `.ai-flow/tasks/<NN-name>/` (the logs and reports of the other stages too: `implement/log.md`, `review/review.md`, `log.md` files, and `commit-pr/info.md` with the issue line) is staged by name and goes into the commit plan, in the last commit by default, so that nothing of the task is left behind. The commit plan shown to the user lists these files.
  - Files that likely hold secrets stay excluded and are named in the warning as today.
- **Clean tree at the end.** After the PR is opened (or found existing), the skill runs `git status --porcelain`.
  - Empty: the summary says `working tree clean`.
  - Not empty: the summary lists the leftover files in one line each with the reason (a secret-looking file left out on purpose, a file the user excluded in the commit plan, a file created after the commits). It does not commit them on its own and does not stash them. Checking stashes is not part of this change.
- **No more writes after the PR.** The skill writes no file after the PR is opened: the closing summary is chat only.
- **Docs.** `docs/IDEA.md` (stage 8), `docs/workflow/skills.md` (`commit-pr` paragraph) and `README.md` (the `commit-pr` row) say that logs go into the commits and the tree ends clean.
- **Builds on spec 12 (`12-log-issue-and-event-id.md`, already on `main`).** Rows keep the `Id` column (`E<n>`, one counter for the task): each row written before the commit takes the next `E<n>` as today. This spec replaces only the sentence of spec 12 that says rows after the commit (hashes, push, PR URL) are written when they happen and are not part of the commits; `commit-pr/info.md` stays the only place of the issue number and is committed with the rest.
- Not touched: `git-rules.md` handling, issue logic, branch logic, never merge, never amend, never force-push.

## Steps
1. [x] `skills/commit-pr/SKILL.md`, "Writes": the log is written before the commits; add the task folder files that the commit plan stages; keep "never amends" and "never force-pushes".
2. [x] `skills/commit-pr/SKILL.md`, "Commits": the file list in step 1 and the commit plan in step 2 include every uncommitted file under the task folder (secrets still excluded); the logs rows for the run are written to `commit-pr/log.md` before the commit is made, then staged with it.
3. [x] `skills/commit-pr/SKILL.md`, "Log": rows are written before the commits and say what is about to happen; the `Id` / `E<n>` rule stays as is; remove the sentence "Rows written after the commit (hashes, push, PR URL) are not part of the commits" and the hash and PR URL examples from the row list; a stopped run keeps the rows written so far, and the next run appends.
4. [x] `skills/commit-pr/SKILL.md`, "Push and PR" and "Closing summary": nothing is written after the PR; after it, `git status --porcelain` is run, the summary says `working tree clean` or lists the leftover files with the reason; the commit hashes and the PR URL are printed in the summary only.
5. [x] `docs/IDEA.md` (stage 8), `docs/workflow/skills.md` and `README.md`: the `commit-pr` description says the logs of the task go into the commits and the tree is clean at the end.
6. [x] Read the edited files once: `grep -n -i "amend\|force\|status --porcelain\|log" skills/commit-pr/SKILL.md` shows the order log → commit → push → PR, no row written after the PR, and the never-amend / never-force-push rule unchanged.

## Done when
- After `/ai-flow:commit-pr` on a task, `git status --porcelain` is empty, unless the summary lists the leftover files and the reason.
- `commit-pr/log.md` and the logs of the other stages of the task are inside the commits of the PR.
- The log has no row after the PR is opened, and no hash or PR URL row; both are in the summary.
- `skills/commit-pr/SKILL.md` still never amends, force-pushes or merges.
- `docs/IDEA.md`, `docs/workflow/skills.md` and `README.md` describe the change.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-11 | spec | Decision: logs go into the commits, written before the commit; no amend, no force-push | user chose "Najpierw log, potem push i PR, bez amend" (over amend + force-with-lease) |
| 2026-12-11 | spec | Decision: "clean" = `git status` clean only; stashes are not checked | user chose "Tylko git status czysty" |
| 2026-12-11 | spec | Decision: no hash and no PR URL row in the log; both only in the closing summary | follows from the log-first decision |
| 2026-12-11 | spec | Decision: every uncommitted file of the task folder (all stages' logs and reports) goes into the last commit by default | default chosen by planning; not asked |
| 2026-12-11 | spec | Decision: leftover files are reported, never committed or stashed by the skill | default chosen by planning; not asked |
| 2026-12-11 | spec | Renumbered 13 → 14 and adapted to `main` after spec 12 (`12-log-issue-and-event-id.md`, PR #32) landed: `E<n>` ids kept, `commit-pr/info.md` instead of the `plan.md` issue line, replaces the spec 12 line about rows after the commit | user asked to check specs against updated main |
| 2026-12-11 | spec | Issue: #37 https://github.com/makuchpatryk/ai-flow/issues/37 | PR closes it: `Closes #37` |
| 2026-12-11 | implementation | Decision: workspace: feature branch | `feature/13-14-analysis-depth-and-commit-pr` (shared with spec 13) |
| 2026-12-11 | implementation | Steps 1-6 done | skills/commit-pr/SKILL.md, docs/IDEA.md, docs/workflow/skills.md, README.md |
