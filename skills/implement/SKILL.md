---
name: implement
description: Implements the `[ ]` steps of a plan (`plan.md`, `fix-*.md`), a task folder or a description, one step at a time, with a log and rollback points. Blocks checks until done, never commits. Manual only: `/ai-flow:implement`.
disable-model-invocation: true
---

# implement - steps to code, with a rollback log

Stage 4 of the work cycle. The skill turns a list of `[ ]` steps into code, one step at a time. The list comes from a plan written by `planning`: `tech-analysis/plan.md` or a fix plan `tech-analysis/fix-*.md`. A plain description is done as one step. The skill never plans: findings of `review`, `test` and `security` reach it only through a fix plan. The skill follows the project's `.ai-flow/docs/`, asks where to work and how often to stop, never runs a check (a lock file and a plugin hook block them until the run is done; `/ai-flow:checkers` runs them afterwards), ticks each step in its source, writes a numbered row per step to `implement/log.md` so the user can roll back to any step, and ends with a summary, an optional Headroom report (asked last, at the end) with tokens and cost without and with Headroom, cache included, and the total saved and snippets for the next stages.

It asks only with `AskUserQuestion`, **one question per call**, never bundled (the one exception is the start group, see "Start questions"), with 2-4 concrete options and the recommended one first, marked `(Recommended)`. It never guesses and never asks what the source file, the docs or the repo already answer.

It writes only: the code and tests the steps name, the ticks in the source file, `implement/log.md`, docs that the change makes stale, and the task folder (when created for a description). It never commits, merges, pushes or removes branches or worktrees, creates or switches to one only as the workspace answer says, and never runs anything that deploys. Commits belong to `commit-pr`.

Invoked as `/ai-flow:implement <path to a file with checkboxes, task folder path or description>`. It takes no `--checks`: checks run only after the run, see "Checks are blocked until implement is done".

## Parameter and task folder

### Parameter

- **Path to a plan** inside `.ai-flow/tasks/NN-name/tech-analysis/` (`plan.md` or `fix-<sources>-<n>.md`) = implement the unticked steps of that file. It is the **source**. Steps are numbered `[ ]` lines.
- **Path to a report** (`review/review.md`, `tests/tests.md`, `security/security.md`) or to any other file = refuse: say that findings are planned first and print `/ai-flow:planning <that path>`, then stop. This skill does not decide how to fix.
- **Path to a task folder** = list the plan files that exist and have unticked steps, and ask one control question (not numbered; it is part of the start group) which one to implement. The newest `fix-*.md` (highest `<n>`) with unticked steps goes first and is marked `(Recommended)`, then `plan.md`. "Other" for a path. If no plan has unticked steps but a report has open `[ ]` findings, say so and print `/ai-flow:planning <task folder>`, then stop.
- **Plain description** = one step, see "Description is one step".
- **No parameter**: list task folders that have a plan with unticked steps, highest number first, the first marked `(Recommended)`, up to three more, "Other" for a path or a description. If none qualifies, ask one `AskUserQuestion` what to build and treat the answer as a description.
- **`--checks <list>`** = not accepted here. Remove it from the parameter before the source is resolved, say in one line that checks run after the run with `/ai-flow:checkers`, and go on.
- **A plan with no unticked steps**: say so and stop.
- **A path that does not exist**: say so and stop. Never fall back to a guess.

### Language

The language of the source file (or of the description) is the language of every question, summary and log row. Do not ask which language to use. File names and `S<n>` stay in English.

### New task folder

Only for a description. If the repo has no `.ai-flow/`, say so and point to `/ai-flow:init`, then stop. Otherwise ask one control question (not numbered; it is part of the start group):

- First option, marked `(Recommended)`: `.ai-flow/tasks/<next free NN>-<slug>/`. `<next free NN>` is the highest existing two-digit prefix in `.ai-flow/tasks/` plus one (`01` if empty). `<slug>` is a short lowercase hyphenated name from the description.
- Other options: a different slug, if the description allows an obvious second name.
- "Other" is always available for the user's own name.

Create `.ai-flow/tasks/<NN-name>/implement/`. Do not touch `INDEX.md`. The first plain row of `implement/log.md` is `task folder created` (Result = the path), then `task description` (Result = the description, verbatim). The log is the only place the description is kept, so a resume can read it.

### Description is one step

The description is not turned into a list of steps. It is done as one step: after the plain row `task description`, `S1 started: <description>`, and it is ticked in the log only (there is no source file). If the description clearly needs several steps or has open decisions, ask one control question first: **Plan it first (Recommended)** (print `/ai-flow:planning <description>` and stop) / **Do it as one step**.

## Inputs and docs

### Inputs

Read, before the first edit:

- the source plan (or the description),
- the rest of the task folder as context: `biz-analysis/analysis.md`, `tech-analysis/plan.md` and, for a fix plan, the reports named in its `Source:` line, when they exist,
- **every file in `.ai-flow/docs/` that exists**, in full: `architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md` and any other,
- the code the steps touch.

Do not read the plans or analyses of other tasks.

### Missing docs

If `architecture.md`, `code-quality.md` or `deploy.md` is missing, name the missing files in one line, add the plain row `docs missing: <list>` and go on. Do not ask. What the docs say is never asked of the user.

### Docs are binding

- Each change goes where `architecture.md` says it belongs and follows `code-quality.md` (style, tests, single sources of truth) and `deploy.md` (config, migrations, rollout: what Claude may run and what is a user action).
- A step that contradicts a docs rule: stop and ask (see "Stop and ask"), log `S<n> blocked: <rule>`. A deviation the user keeps is logged as a plain row `deviation: <rule> - <reason>` and named in the summary.
- A docs section that the change makes stale is updated in the same run and listed in the final summary.

## Start questions

Before any edit, the control questions that are not about the task come together in **one `AskUserQuestion` call** with up to 4 questions, in this order, with only the ones that apply:

1. **Which plan** (a task folder as the parameter, see "Parameter").
2. **New task folder** (a description, see "New task folder").
3. **Workspace.**
4. **Stops.**

More than 4 go into the next such call. This is the only place where the skill bundles questions. Each question keeps its own options and its recommended-first rule. The answers are logged right away as plain rows, in the same order. The pick-a-task questions of "No parameter" come before the group, and the question about a description that needs a plan (see "Description is one step") comes after it, because both depend on an earlier answer.

### Workspace

Options: **Feature branch (Recommended)**, **Worktree**, **Current branch `<real name>`**. Log `Decision: workspace: <answer>` with the Result `feature branch <branch>`, `worktree <absolute path> (<branch>)` or `current branch <branch>`. The path is what every later skill uses to find the worktree.

- **Names.** Branch name and worktree path come from `.ai-flow/docs/git-rules.md`. If the file is missing, use `feature/<NN-name>` and `.claude/worktrees/<NN-name>` (`<NN-name>` = the task folder name), add the plain row `git-rules missing, defaults used` and point to `/ai-flow:docs-init git-rules`.
- **Feature branch.** Create it from the current `HEAD` and switch to it. If it already exists, ask whether to use it (control question).
- **Worktree.** Create it from the current `HEAD` on the branch above (`git worktree add -b <branch> <path> HEAD`), or reuse an existing one on that branch. Work only inside it: every path and command starts there. The `Decision: workspace` row, with the path, is written to the main checkout log **before** the copy, so every other skill finds the worktree from the task folder it is given. Then copy the **whole** task folder (`.ai-flow/tasks/<NN-name>/`: every stage folder, every `log.md`, `fix-*.md`, `design/`) and the **missing** files of `.ai-flow/docs/` into the same relative paths of the worktree. Never copy `.ai-flow/internal-state/`: the lock stays in the main checkout, where the hook reads it. From here the worktree is the workspace for the code and for the task folder: the source file, `implement/log.md` and every later row live in the worktree copies, and the copies in the main checkout stay stale until the branch is merged. When the worktree is reused, files that already exist in it win and are not overwritten; copy only the missing ones and say in one line which copy is used.
- **Current branch.** Do not create, switch or reset anything. If it is `main` or the default branch, say so in one line.
- **Pre-existing work.** Before the first edit run `git status --short` and keep that list. The source file and the log are exempt. The listed files are not yours: do not edit them, never revert them in a rollback and leave them out of the changed-files list, unless a step names them (then say so).
- **Not a git repository.** Say so, work in place, no snapshots (see "Log and rollback"), suggest `git init`.
- **Resume.** If the log already has `Decision: workspace`, the question is left out of the group. Continue in that workspace and say so. In a worktree, the workspace row is read from the main checkout copy of the log; whether the run is a resume, and every later row, come from the worktree copy. A recorded worktree path that does not exist: say so and stop, never continue in the main checkout.

### Stops

Options: **Only when something comes up (Recommended)** / **After every step**. Log `Decision: stops: <answer>`. Asked on every run; on resume the earlier answer is marked `(Recommended)`.

### Checks are blocked until implement is done

The skill never runs a test, lint, type check, build or any other check command, at any point of the run, not even at the end. Writing the tests that a step names is part of the step; running them is not. There is no question about checks, at the start or at the end. Checks run after the run, with `/ai-flow:checkers` (see "Finish").

A plugin hook (`hooks/block-checks.sh`) enforces it. It blocks check commands and the `checkers` skill, in the main thread and in subagents, for as long as a lock file of this session exists. The lock means "implement is not done yet".

**Lock file.** `.ai-flow/internal-state/locks/implement-${CLAUDE_SESSION_ID}.lock` under `${CLAUDE_PROJECT_DIR}` (the directory the session started in, also in worktree mode, never the worktree). Plain text, one `key: value` per line, then one `command:` line per check command (single-line commands). Write it with the Write tool. Content:

```text
session_id: ${CLAUDE_SESSION_ID}
task: <task folder path, or description>
workspace: <branch checkout or worktree path>
started: <ISO time>
command: <check command>
command: <another check command>
```

- **Written** after the start questions and the Headroom baseline, before the first edit, and again on every resume. **Refreshed** (rewritten with the same content, which updates its modification time) after every `S<n> done` row. The hook ignores a lock that was not updated for 2 hours, so an abandoned run unblocks checks by itself. Create `.ai-flow/internal-state/` and `.ai-flow/internal-state/locks/` when missing. If `.ai-flow/internal-state/.gitignore` is missing, create it with the lines `*` and `!.gitignore`, so the folder never reaches a commit. Log the plain row `lock: locks/implement-<session_id>.lock`.
- **If the lock cannot be written** (a folder cannot be created, or the write fails, for example with `Read-only file system` on a Bash `mkdir`), try once with the Write tool, which creates the missing folders. If that fails too, do not edit anything: log `lock: failed: <reason>` and ask the user (`AskUserQuestion`) whether to stop or to go on with checks unblocked. Never go on silently.
- **`command:` lines** = the check commands (tests, lint, types) found only by reading `.ai-flow/docs/code-quality.md`, then the repo (`Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml`, CI config and similar). Never run one to find out, never invent one; none found = no `command:` line. The hook also blocks a built-in list of popular runners, so an empty list is not a gap.
- **Released** (the file is deleted) as the very first thing in "Finish", also when the run stopped, and when the user stops the run mid-step. Log the plain row `lock released`. A crash leaves the file, but another session has another `session_id`, so it blocks nothing there, and in the same session it expires 2 hours after its last update.
- **A request for checks during the run** (free text, "Other" of any question): do not run it, say in one line that checks run after the run with `/ai-flow:checkers`, and go on. If the hook blocks a command, do not look for another way to run the check.

## Headroom baseline

Right after the start questions, before the first edit:

1. Load the tool with `ToolSearch`, query `select:mcp__headroom__headroom_stats`, and call `mcp__headroom__headroom_stats`.
2. Keep every number the tool prints in your notes: API requests, compressed and uncompressed requests, tokens removed, average compression, cost without Headroom, cost with Headroom, compression savings, cache savings and cache-read tokens. A field the tool does not print is `n/a`.
3. If the tool is missing or errors, note `headroom: unavailable (<reason>)` and go on. Never block the work on it.

A fresh baseline is taken on every run, resume included: the report covers this run only.

Then write the lock file (see "Checks are blocked until implement is done") and start the step loop.

## Step loop

The source file is the truth. Do exactly what a step says, with full content and no stubs, and touch only the files the step names (plus docs the change makes stale). Write the tests the step names together with the code. Match the existing code style. Steps already `[x]` are done; start at the first `[ ]`.

For each step, numbered `S<n>` with the next free number across the whole log:

1. **Started.** Write the row `S<n> started: <step text>` before touching anything, so a stopped run leaves a trace.
2. **Snapshot.** Run `git stash create` before the first edit. It changes neither the tree nor the branch and returns a commit SHA; keep it. If the tree is clean it returns nothing: use `git rev-parse HEAD` instead. Not a git repo: no snapshot.
3. **Implement** the step, following "Docs are binding".
4. **Tick and log.** Tick the item in its source file (`[ ]` -> `[x]`; for a description, in the log). Write the row `S<n> done: <step text>` with Result = files created and changed, snapshot SHA, and any deviation or follow-up. Tick and row come before the next step, never batched.
5. **Summary.** 1-2 lines: what was done and the files.
   - **After every step** mode: ask one question: **Continue with step N+1 (Recommended)** / **Stop here**. "Other" takes a question, a change or `cofnij do S<m>`. A question is answered in chat and the same question is asked again. When there are no steps left, skip the question.
   - **Only when something comes up** mode: go straight to the next step.

If the user stops the run mid-step, leave the item unticked, write `S<n> stopped: done <...>, left <...>` and release the lock (see "Finish").

### Stop and ask

In both modes, stop and ask when:

- a step is unclear or the source and the repo or docs disagree,
- a decision is needed that the source does not settle (options in `AskUserQuestion`, one decision per call),
- the step needs something outside its listed files.

Write `S<n> blocked: <why>` and resume after the answer, with the answer in the Result of that row. Never guess on public contracts, data and schemas, permissions, new dependencies, or anything that changes who can do what.

### Production actions

A step that is a production action (hosted deploy, secrets, migration on a live database) is not run. Log `S<n> skipped: user action` and put it in the user actions of the final summary. Leave its item unticked.

## Log and rollback

### Log file

`implement/log.md` in the task folder, the standard table used by every stage:

```markdown
| Id | Date and time | Stage | Event or decision | Result |
| --- | --- | --- | --- | --- |
| E1 | 2026-12-03 10:15 | implement | Decision: workspace: feature branch | feature/01-name |
| E2 | 2026-12-03 10:20 | implement | S1 started: <step text> | |
| E3 | 2026-12-03 10:24 | implement | S1 done: <step text> | files: a.py, tests/test_a.py; snapshot: 3f9c1ab |
```

- `Id` is `E<n>`, one counter for the whole task: before writing a row, read every `*/log.md` of the task (including `design/log.md` when it exists), take the highest `E<n>` and add 1; the first row of a task is `E1`. An id is never reused or renumbered. `Q<n>`, `S<n>`, `R<n>`, `TST<n>` and `SEC<n>` stay in the event text. A log written before the `Id` column existed keeps its layout and is not numbered or migrated.
- Date and time as `YYYY-MM-DD HH:MM`. Stage is always `implement`.
- Create the file with the header and separator when the first row is written. Write each row right after the event, so an interrupted run can resume.
- The log is cumulative across sessions and rounds. A later plan (for example a fix plan) continues the numbering after the highest `S<n>` used.
- **Numbered `S<n>` rows:** `started`, `done`, `blocked`, `stopped`, `skipped`.
- **Plain rows, outside rollback:** the task folder and parameter choices, the answers of the start group (in the order asked), `task description`, `Decision: ...`, `docs missing`, `git-rules missing, defaults used`, `deviation`, `lock`, `lock released`, `resumed`, `headroom`, `finished`.
- In worktree mode the log lives in the worktree copy of the task folder; only the rows written before the copy (up to `Decision: workspace`) are also in the main checkout copy.

### Rollback

The user goes back to a step by writing `cofnij do S<n>` or `zmień S<n>` (also `wróć do`, `back to` plus `S<n>`) in "Other" of any question, or at any time. If the wording is unclear, ask one control question what was meant. Both phrases mean one mode, with no dependency analysis.

1. List the steps after `S<n>` with their files and ask one confirmation question: **Roll back (Recommended)** / **Cancel**.
2. Restore the tracked files of those steps from the snapshot recorded in the row of step `S<n+1>`: `git restore --source=<sha> -- <files>`. Delete the files those steps created. Files outside those steps, pre-existing uncommitted work and the log are never touched.
3. Untick their items in the source file (or in the log for a description).
4. Mark each of their rows with `superseded by rollback to S<n>` in the Result column. Keep the rows; do not delete or rewrite them. Add the plain row `rolled back to S<n>`.
5. Redo the work from there under the next free `S` numbers.

No snapshot (not a git repo, or the object is gone): say so, list the files and leave the revert to the user. Do not guess.

### Resume

A log that already exists means resume; add the plain row `resumed`.

- **Workspace** comes from `Decision: workspace` (see "Workspace", Resume). Stops are asked again (see "Start questions"). The Headroom baseline is taken again, then the lock is written again.
- **Mid-step stop.** An `S<n> started` row with no `done` for it: read the files the log names (and `git status`), finish the step from what is already there. Never rewrite it from scratch.
- **Verify.** For the last one or two ticked steps confirm that the named files exist and contain the change. A ticked step that is not in the tree is unticked and redone.
- Rows marked `superseded` are ignored.
- Tell the user in 2-3 lines where the run continues, for example "Resuming `plan.md`: steps S1-S4 done, continuing at S5".

## Finish

After the last step, or when the run stopped:

1. **Release the lock.** Delete `.ai-flow/internal-state/locks/implement-${CLAUDE_SESSION_ID}.lock` (also when the run stopped) and log the plain row `lock released`. From now on checks are not blocked. This skill runs none.
2. **Summary**, 3-5 lines:
   - steps done and left, workspace and branch (and the worktree path),
   - files changed, without the pre-existing ones,
   - docs edited because the change made them stale,
   - checks: `not run in implement, use /ai-flow:checkers`,
   - user actions (production actions skipped, new secrets and the like),
   - which `Done when` items of the source are met and which are not.
3. **Headroom.** Only when the baseline was taken (see "Headroom baseline"); without it ask nothing and print `Headroom: unavailable (<reason>)`. Otherwise ask one `AskUserQuestion`: **Show Headroom savings (Recommended)** / **Skip**, and log the plain row `Decision: headroom: <answer>`. On **Skip** call nothing and print no report. On **Show** call `mcp__headroom__headroom_stats` again and print the difference to the baseline, this run only, in this layout:

   ```text
   Headroom (this run)
                          Without Headroom   With Headroom   Saved
     Tokens (estimated)   ~<n>               ~<n>            ~<n>
     Cost (estimated)     $<n>               $<n>            $<n>

     Saved in total: ~<n> tokens, $<n>
       compression  <n> tokens removed (avg <p>%), $<c>
       cache        <n> cache-read tokens, $<k>
     Requests: <n> (<n> compressed, <n> not compressed)
   ```

   Every number is the difference between the end call and the baseline: this run only.

   - **Tokens (estimated).** `Without` = `removed / (avg / 100)`, the tokens that would have been sent; `Saved` = tokens removed by compression + cache-read tokens; `With` = `Without − Saved`. Rounded, with the formula named in one line under the block. When `Tokens removed`, `Avg compression` or the cache-read tokens are missing, the whole `Tokens` row is `n/a`.
   - **Cost (estimated).** `With` = the tool's `With Headroom`; `Saved` = compression savings + cache savings; `Without` = `With + Saved`. Do not print the tool's own `Without Headroom`: it leaves the cache effect out, so it is not what the run would have cost. A missing field makes the whole `Cost` row `n/a`.
   - **Saved in total** is one line with both kinds of saving together, in tokens and in dollars (`n/a` where the row is `n/a`). The two lines under it split it into compression and cache.
   - A field that is `n/a` in the baseline or in the end call is printed as `n/a`. A negative difference is printed as it is. These sums and the token formula are the only numbers the skill derives.
   - If the second call fails: `Headroom: unavailable (<reason>)`. This is a report only: never call `headroom_compress` or `headroom_retrieve` for it. Add the plain row `headroom` to the log with the same numbers on one line.
4. **Log.** Add the plain row `finished` with steps done and left.
5. **Next steps**, as ready-to-paste snippets in one code block, with the task folder as the argument. Before the snippet, say in one sentence, in the user's language, that the state is in the task folder files, so `/clear` first starts the next stage without this session's history. Do not put `/clear` inside the snippet. The resume snippet below gets no such sentence.

   After `plan.md` or a description:

   ```text
   /ai-flow:checkers <task folder>
   /ai-flow:review <task folder>
   /ai-flow:test <task folder>          # optional
   /ai-flow:security <task folder>      # when needed
   /ai-flow:commit-pr <task folder>
   ```

   After a fix plan `fix-*.md`: `/ai-flow:checkers <task folder>`, then a new round of the audit skills named in its `Source:` line (`review`, `test`, `security`), then `commit-pr`.

   If steps are left or the run stopped, print only the resume snippet `/ai-flow:implement <source file>`. In worktree mode say that the ticked files and the whole task folder are the worktree copies, that the copy in the main checkout is stale, and that merging the branch is the user's job.
