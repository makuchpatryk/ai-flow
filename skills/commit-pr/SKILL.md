---
name: commit-pr
description: Last stage: follows `git-rules.md`, finds or creates the task's GitHub issue, commits, pushes and opens a PR with `Closes #<n>`. `--no-pr` (or no GitHub): commit and push only. Never merges. Manual only: `/ai-flow:commit-pr`.
disable-model-invocation: true
---

# commit-pr - commits and pull request

Stage 8 of the work cycle. Takes the changes of one task and turns them into commits and an open pull request that closes the task's GitHub issue. Every rule about commits, branches and PRs comes from the project's `.ai-flow/docs/git-rules.md`; the skill has no rules of its own beyond the ones below.

Invoked as `/ai-flow:commit-pr [<task folder path>] [--no-pr]`, both arguments are optional.

**No-PR mode** = no issue step, no `gh pr create`, no `Closes` line; everything else is unchanged (task folder, workspace, `git-rules.md`, branch question, commit plan, `commit-pr/log.md` inside the commits, never `--no-verify`). It is entered when `--no-pr` is given, or when a PR precondition fails (see "Preconditions"). Anything below about the issue or the PR applies only to the PR mode.

The skill never merges, never force-pushes, never amends or rewrites existing commits and never deletes branches.

## Writes

Only these, and only as described below:

- commits and a push of the current work branch,
- a GitHub issue (PR mode only), only if the task has none and only after the user confirmed its title and body,
- `commit-pr/info.md` in the task folder (PR mode only): the line `issue: #<n> <url>`, the only place the issue number is stored (never in `tech-analysis/plan.md` or in other logs),
- `commit-pr/log.md` in the task folder, written before the commits so that it travels in them (see "Log"),
- nothing else after the PR is opened: the skill writes no file once the PR exists.

The commits also carry the other uncommitted files of the task folder (see "Commits"). No code edits, no other files.

## Interview rules

[The shared question rules](../_shared/interview.md#questions); the sources are `git-rules.md`, the task folder and the repo. Also:

- Chat text and `log.md` are in the language the user writes in. Commit messages, the issue and the PR text follow `git-rules.md`; if it names no language, use English.

## Start questions

[The shared start group](../_shared/interview.md#start-group), before the preconditions and before any commit:

1. **Task folder**, when there is no argument (see "Task folder").
2. **Where to commit**, when `.ai-flow/docs/git-rules.md` requires asking and the workspace is not a worktree (see "Workspace" and "Branch"). With no task folder argument the workspace is not known yet, so this question is asked in a second call, right after the task folder is chosen. To know whether it is needed, read `git-rules.md` first, if it exists, only for that rule. A missing `git-rules.md` is still a precondition failure.

The issue questions (use a found issue or create one, which one of several) and the commit plan depend on earlier steps and stay single questions. The answers are logged once `commit-pr/log.md` exists (after the preconditions).

## Task folder

- Argument is a path to `.ai-flow/tasks/NN-name`: use it.
- No argument: list the folders in `.ai-flow/tasks/` and ask one `AskUserQuestion` (part of the start group): the highest-numbered folder first and marked `(Recommended)`, up to three more, "Other" for a path. If `.ai-flow/tasks/` is empty or missing, say so and stop.
- The folder may have no `tech-analysis/plan.md` (a task made from a description): that is fine. The task title and text then come from "Issue".

## Workspace

No question. Read the plain row `Decision: workspace` of the task's `implement/log.md` (the copy in the task folder the user gave or chose). Its Result says where the work is:

- **`worktree <path> (<branch>)`**: the changes, the git state and the task folder are in the worktree. Run **every** git command as `git -C <path>` (also `gh` commands that read the repo, from `<path>`), and read and write the task folder (`<path>/.ai-flow/tasks/<NN-name>/`, including `commit-pr/info.md` and `commit-pr/log.md`) there. The copy of the task folder in the main checkout is stale and is not read or written. A worktree row without a path (written by an older version): find the branch with `git worktree list --porcelain`; no single match: say so and stop.
- **Any other Result**, no row or no log: the current checkout, as before.
- **A recorded worktree path that does not exist**: say so and stop. Never commit from the main checkout instead, the changes are not there.

## Preconditions

Check in this order, in the workspace. Any failure: say what is wrong, write nothing, stop. Nothing is committed before all of them pass.

1. The directory is a git repository. If not, say so and stop.
2. PR mode only (skipped with `--no-pr`): the repo has a GitHub remote, and `gh` is installed and authenticated (`gh auth status`). If either fails, say what is missing and ask one `AskUserQuestion`: **Commit without a PR (Recommended)** / **Stop**. The first enters no-PR mode (reason: what is missing), the second stops with nothing written. Nothing is committed before the answer. With `--no-pr` there is no question.
3. `.ai-flow/docs/git-rules.md` exists. If it does not, propose `/ai-flow:docs-init git-rules` and stop. Do not fall back to default rules.
4. There is something to ship: uncommitted changes, or local commits not on the remote. If neither, say so and stop.

Then read `.ai-flow/docs/git-rules.md` in full. From here on it is the source of truth for commit format, branch naming, whether to ask where to commit, PR title and body, and whether attribution lines are allowed or forbidden. When it conflicts with this skill's wording on any of those points, `git-rules.md` wins, except for the "never merge" rule above.

## Issue

Skipped in no-PR mode: no issue lookup, no question, no `issue` rows. A saved `issue:` line in `commit-pr/info.md` is ignored (not verified, not removed, not shown).

The task's issue is resolved before any commit, so the PR can close it and `commit-pr/info.md` is committed with the rest.

1. Read `commit-pr/info.md` for a line `issue: #<n> <url>`. If found, verify it with `gh issue view <n>`. Verified and open: use it. Missing, closed or not found: treat the saved number as stale and go on to step 2. An old `issue:` line under the title of `tech-analysis/plan.md` is not read and not edited.
2. No usable number: get the task title (see "Task title and text" below), then search with `gh issue list --search "<task title>" --state open`. Exactly one clear match: ask one `AskUserQuestion`, use it (Recommended) or create a new one. Several or unclear matches: ask which one, with a "create a new issue" option. Never pick on your own.
3. No issue: build the issue text (see "Task title and text"), show the title and the body, then ask one `AskUserQuestion`: **Create issue (Recommended)** / **Edit** / **Skip issue**. Nothing is published before the user picks Create.
   - Create: `gh issue create --title "<task title>" --body-file <tmp file>`. Write the body file to the scratchpad or the system temp dir, not the repo. Follow `git-rules.md` for any rule about the issue text, including attribution. Do not call `planning`.
   - Edit: the user gives the change through "Other" text on the next question (or in reply). Apply it, show the title and the body again and ask the same question.
   - Skip: no issue is created and no `issue:` line is written to `commit-pr/info.md`. The PR body has no `Closes` line. Log the plain row `issue skipped`. If `git-rules.md` requires a linked issue, ask one `AskUserQuestion` for an existing issue number ("Other" text), verify it with `gh issue view <n>` and use it as in step 1; with no number, say so and stop before any commit.
4. Save the number (not when the issue was skipped): write `issue: #<n> <url>` to `commit-pr/info.md` (create `commit-pr/` and the file if needed; replace a stale `issue:` line). This is the only place the number is stored.

The outcome (found, chosen, created or skipped, with the number) is logged.

### Task title and text

Needed only for steps 2 and 3. Sources, in order:

1. `tech-analysis/plan.md`: the title is its first heading; the body is the goal, behavior and steps as a checklist.
2. No `plan.md`: the verbatim `task description` row of the task's logs, looked up in `biz-analysis/log.md`, `implement/log.md`, `review/log.md`, `test/log.md` and `security/log.md`, first found. The title is the first line of the description, trimmed to 70 characters; the body is the description verbatim.
3. No description row either: ask one `AskUserQuestion` for a one-line description ("Other" text only, no preset option), log it as the plain row `task description` in `commit-pr/log.md` and use it as in 2.

## Branch

Follow `git-rules.md`:

- **In a worktree** the branch is the worktree branch: do not ask, do not offer `main` (it is checked out elsewhere), log the plain row `branch: <name> (worktree)`.
- If it requires asking where to commit, ask one `AskUserQuestion` (part of the start group) before the first commit: the current branch, `main` (name the real default branch) and a new branch named by the pattern from `git-rules.md`, recommended option first.
- If it names a branch pattern and the user chose a new branch, create it from the current `HEAD`.
- If it does not require asking, use the current branch (of the workspace).
- A PR needs a work branch. If the chosen branch is the default branch, say that no PR can be opened from it, commit and push only if `git-rules.md` allows it, and stop before the PR. In no-PR mode a commit on the default branch follows `git-rules.md` the same way.

## Commits

1. Show `git status` and list the changed files. Every uncommitted file under the task folder `.ai-flow/tasks/<NN-name>/` counts as changed and goes into the commit plan: the logs and reports of the other stages too (`implement/log.md`, `review/review.md`, the `log.md` files) and `commit-pr/info.md`, so nothing of the task is left behind. Never stage files that likely hold secrets (`.env`, credentials, keys); if one is changed, warn and leave it out. Stage the rest by name, not with `git add -A`.
2. Propose the commit plan: one commit or several, split by concern, each with a message in the format from `git-rules.md` (subject length, mood, body rule, co-author rule). The task folder files go into the last commit by default. Ask one `AskUserQuestion`: commit as proposed (Recommended), or "Other" for the user's changes.
3. Write the log rows of the run to `commit-pr/log.md` (see "Log"), before the first commit, and stage the log with the last commit.
4. Commit. Never use `--no-verify`. If a hook fails, the run ends: show the hook output, make no further commit and no push, and tell the user to fix the code with `/ai-flow:implement` and then run `/ai-flow:commit-pr` again. The log rows written so far and the commits made before the failing one stay.

## Push and PR

In no-PR mode only step 1 runs, and only when the repo has a remote of any host (`git remote`; `origin` when there is one, else the first). It pushes with no question and no force. With no remote the skill only commits and says so.

1. Push the work branch with upstream (`git push -u origin <branch>`). No force.
2. Open the PR with `gh pr create --base <default branch>`.
   - Title per `git-rules.md`; if it names no PR title rule, use the subject of the single commit, or a short summary when there are several.
   - Body is the content only: what changed and why, short. No test plan boilerplate unless `git-rules.md` requires it.
   - The body has `Closes #<n>` on its own line, with the issue from the step above. When the issue was skipped, the body has no `Closes` line.
   - Attribution lines (a "Generated with Claude Code" footer or any credit line) follow `git-rules.md`; if it says nothing, add none.
3. If a PR for this branch already exists, say so, show its URL and do not open a second one. The push already updated it.

## Log

Create `commit-pr/` in the task folder when the stage starts (after the preconditions pass) and write `commit-pr/log.md` with the table and rules of [the shared log](../_shared/log.md). The rows are written before the commits, so the log is inside them.

Stage = `commit-pr`. One row per event, written right after it happens while it can still go into the commits: the start group answers, `task description` (only when it was asked), issue found or created (with number and URL) or `issue skipped`, branch chosen, and then, once the commit plan is confirmed and before the first commit, the rows of the plan: `commit: <subject>` per commit, `push: <branch>`, `PR: <title>, Closes #<n>`. In no-PR mode the first row is `mode: no PR (<reason>)` (reason: `--no-pr`, or what is missing), and there are no `issue` rows and no `PR:` row; `push: <branch>` only when a remote exists. These rows say what is about to happen. No row is written for the commit hashes or the PR URL (a log cannot name the commit that contains it, and nothing is written after the PR): they are only in the closing summary. If the run stops early (a hook fails, the push is rejected), the rows written so far stay and a later run appends to them. An existing `log.md` is appended to, never overwritten.

## Closing summary

First run `git status --porcelain` (in the workspace). Then print a 3-5 line summary: the issue (number, found or created, or skipped), the branch, the commits (count, hashes and subjects), the PR URL, the tree state and a reminder that the skill does not merge: the user does that. In no-PR mode the issue and PR parts become one line: no PR was opened, the user opens it by hand where needed (plus whether the branch was pushed).

- Empty `git status --porcelain`: the summary says `working tree clean`.
- Not empty: the summary lists the leftover files, one line each with the reason (a secret-looking file left out on purpose, a file the user excluded in the commit plan, a file created after the commits). The skill does not commit them, does not stash them and writes nothing more. Stashes are not checked.

In a worktree add one line: the main checkout still has the old copy of the task folder; if it is untracked there, the user removes it before pulling the merged PR (`git pull` stops on files the PR adds). The skill removes nothing.
