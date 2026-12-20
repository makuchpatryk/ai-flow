# 27 — Worktree mode: one workspace for code and task folder

Source: specs/00-audit.md (K2), `skills/implement/SKILL.md` ("Workspace", "Log file", "Next steps"), `skills/checkers/SKILL.md` ("Parameter"), `skills/commit-pr/SKILL.md` ("Task folder", "Preconditions", "Branch", "Closing summary"), `skills/{review,test,security}/SKILL.md` ("Where the code is"), `skills/{docs,planning}/SKILL.md` (workspace paragraphs), `hooks/block-checks.sh`, docs/workflow/files.md, docs/workflow/skills.md, README.md (skills table)

## Goal
Make the worktree option of `implement` work end to end. Today `checkers` tests the main checkout (wrong code), `commit-pr` commits from the main checkout (the changes are in the worktree), and `implement` copies only the source file and `implement/log.md` into the worktree, so later stages read an incomplete task folder.

## Behavior
- **One rule: after `implement` starts in a worktree, the worktree is the workspace for code *and* for the task folder.** Everything `implement`, `planning` (fix plans), `review`, `test`, `security`, `docs`, `checkers` and `commit-pr` read or write, task folder included, is in the worktree. The copy in the main checkout is stale until the branch is merged.
- **`Decision: workspace` records where.** The Result column is `feature branch <branch>`, `current branch <branch>` or `worktree <path> (<branch>)` (the path is absolute). The row is written before the folder is copied, so the main checkout copy of `implement/log.md` always has it, and every skill finds the worktree from the task folder path the user passes.
- **Full copy at start.** When `implement` creates a worktree it copies the **whole** task folder (`.ai-flow/tasks/<NN-name>/`, every stage folder, `log.md`, `fix-*.md`) and the **missing** files of `.ai-flow/docs/` into the same relative paths of the worktree. A reused worktree: files that already exist there win and are not overwritten; only missing files are copied, and the skill says so in one line. `internal-state/` (locks) is never copied: the lock stays in the main checkout, where `hooks/block-checks.sh` reads it (`CLAUDE_PROJECT_DIR`).
- **Resume in a worktree.** `implement` reads the workspace row from the main copy of the log, then uses the worktree copy of the log and of the source file (a resume is decided by the worktree log).
- **Shared resolution rule** (one paragraph, same wording in the skills that read a workspace): read the plain row `Decision: workspace` of the task's `implement/log.md`. `worktree <path> (<branch>)`: code, git (`git -C <path>`) and the task folder (`<path>/.ai-flow/tasks/<NN-name>/`) are in the worktree. Any other row or no row: the current checkout. A recorded worktree path that does not exist: say so and stop; never fall back to the main checkout, it holds the wrong code. A worktree row written before this spec (no path): look the branch up with `git worktree list --porcelain`; no single match: say so and stop.
- **`checkers`** takes an optional task folder: `/ai-flow:checkers [<task folder>] [--checks ...]`. With it, commands run in the workspace read from the log. Without it, the current checkout (as today). It prints one line `workspace: <path>` before the question, so the user sees where the checks run. The snippets of `implement` pass the task folder.
- **`commit-pr`** reads the workspace the same way. In a worktree it runs every git command with `git -C <path>`, reads and writes the task folder, `commit-pr/info.md` and `commit-pr/log.md` in the worktree, and checks the preconditions there. The branch is the worktree branch: the "where to commit" question is not asked (log row `branch: <name> (worktree)`); `main` is not an option because it is checked out elsewhere. The closing summary adds one line: the main checkout still has the old copy of the task folder; if it is untracked there, remove it before pulling the merged PR (the skill removes nothing).
- No change for feature-branch and current-branch runs.

## Steps
1. [x] `skills/implement/SKILL.md` ("Workspace", "Log file", "Resume", "Next steps"): Result formats of `Decision: workspace`; worktree creation copies the whole task folder and the missing `.ai-flow/docs/` files (never `internal-state/`); reused worktree keeps existing files and copies only missing ones; resume reads the workspace row in the main log and continues with the worktree copies; the snippets pass the task folder to `checkers`; the worktree note in the closing summary names the main copy as stale.
2. [x] `skills/review/SKILL.md`, `skills/test/SKILL.md`, `skills/security/SKILL.md` ("Where the code is"), `skills/docs/SKILL.md` (task folder scope), `skills/planning/SKILL.md` ("Inputs and workspace"): replace the workspace paragraph with the shared resolution rule (same wording), including the missing-path stop and the legacy-row lookup.
3. [x] `skills/checkers/SKILL.md` and `README.md` / `docs/workflow/skills.md` (checkers rows): optional `<task folder>` argument, workspace read from the log, `workspace: <path>` line, subagent prompts get the workspace as working directory; keep "writes no file".
4. [x] `skills/commit-pr/SKILL.md` ("Task folder", "Preconditions", "Branch", "Log", "Closing summary"): shared resolution rule, `git -C <path>`, worktree copies of the task folder, no branch question in a worktree, the stale main copy line.
5. [x] `docs/workflow/files.md`, `docs/workflow/skills.md` (`implement`, `commit-pr` paragraphs) and `docs/IDEA.md` (stage 4 and `checkers` lines): one short description of the rule above. IDEA.md only where a line says otherwise.
6. [x] `tests/lint-skills.sh`: check 5, `checkers` and `commit-pr` must mention `Decision: workspace`; message `skills/<name>/SKILL.md:1: no workspace resolution (Decision: workspace)`. Update the header comment.
7. [x] Check: `tests/run.sh` passes; removing `Decision: workspace` from `commit-pr` makes the lint fail (revert after). By hand in a scratch git repo (scratchpad): `git worktree add`, a task folder with `implement/log.md` carrying the new Result format, and read the resolution rule against it to confirm the paths come out right.
8. [x] Evals, once: `tests/evals.sh --case implement` (the case touches the `implement` text). Fails for a reason of the change: fix the prompt or grader in this spec and run again; fails for another reason: report and do not change the skill.
9. [x] `specs/00-audit.md`: K2 `spec 27 (#<n>)` in the status overview, the item, the recommended order; event row. Bump the plugin version only if the user asks.

## Edge cases and risks
- A user who edits `plan.md` in the main checkout after the worktree exists: the worktree copy wins; the main edit is ignored. Accepted; `implement` says which copy it uses.
- Pull after merge: if the task folder is untracked in main, `git pull` of the merged PR fails on the files the PR adds. The closing summary of `commit-pr` names it; the user removes the stale copy.
- Worktree deleted before an audit or `checkers` runs: stop with the path in the message.
- Two worktree rows (a task re-run in another worktree): the latest `Decision: workspace` row in the main log wins. The main log only has the first one (later rows go to the worktree log), so a second worktree is not supported; `implement` on resume continues in the recorded one.
- *Unverified:* the hook finds the lock in the main checkout while the session works in the worktree directory (`CLAUDE_PROJECT_DIR`). The hook test covers the project-dir case only.
- *Unverified:* subagents of `checkers` honor a working directory given in the prompt (`cd <path> && <command>`); the skill already says the command and directory are in the prompt.
- Docs copied into the worktree can drift from the main ones. Accepted by the user.

## Done when
- A worktree run: the worktree has the whole task folder and the docs files it lacked, `Decision: workspace` has the path, and `review`, `test`, `security`, `docs`, `planning`, `checkers` and `commit-pr` all resolve the same path from the main task folder.
- `checkers <task folder>` runs commands in the worktree and prints the workspace; `commit-pr` commits and pushes from the worktree branch without asking where.
- Feature-branch and current-branch runs behave as before.
- `tests/run.sh` passes and the new lint fails when `commit-pr` or `checkers` loses `Decision: workspace`.
- K2 points to this spec in `specs/00-audit.md`.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-20 | spec | Decision: source of truth: the worktree copy of the whole task folder after `implement` starts (not the main checkout) | |
| 2026-12-20 | spec | Decision: docs: copy the missing `.ai-flow/docs/` files into the worktree too | |
| 2026-12-20 | spec | Decision: `commit-pr` in a worktree: branch fixed, no "where to commit" question | |
| 2026-12-20 | spec | Decision: `checkers` takes an optional task folder and prints the workspace; no folder = current checkout | |
| 2026-12-20 | spec | Decision: shared resolution rule; missing worktree path stops, never falls back to main | |
| 2026-12-20 | spec | issue: #68 | https://github.com/makuchpatryk/ai-flow/issues/68 |
| 2026-12-20 | implementation | Decision: workspace: feature branch `feature/27-worktree-mode-fixes` from HEAD | |
| 2026-12-20 | implementation | Decision: stops: only something comes up | |
| 2026-12-20 | implementation | Step 1 done: Result formats, full copy, reuse, resume, snippets with task folder, stale-copy note | skills/implement/SKILL.md |
| 2026-12-20 | implementation | Step 2 done: shared resolution rule in review, test, security, docs, planning | skills/{review,test,security,docs,planning}/SKILL.md |
| 2026-12-20 | implementation | Step 3 done: checkers takes optional task folder, prints workspace line, subagents get `cd <workspace>` | skills/checkers/SKILL.md, README.md, docs/workflow/skills.md |
| 2026-12-20 | implementation | Step 4 done: commit-pr Workspace section, git -C, no branch question in a worktree, stale-copy line | skills/commit-pr/SKILL.md |
| 2026-12-20 | implementation | Step 5 done: docs for worktree runs | docs/workflow/files.md, docs/workflow/skills.md, docs/IDEA.md |
| 2026-12-20 | implementation | Step 6 done: lint check 5 | tests/lint-skills.sh |
| 2026-12-20 | implementation | Step 7 done: `tests/run.sh` passed; lint fails with `Decision: workspace` removed from commit-pr; scratch worktree: path and branch parsed from the Result, task folder copy found | |
| 2026-12-20 | implementation | Step 8 done: `tests/evals.sh --case implement` with 1.00, without 0.20, 6 runs | evals/results/2026-12-20T13-01-16-841Z |
| 2026-12-20 | implementation | Step 9 done: K2 points to spec 27 in the audit | specs/00-audit.md |
