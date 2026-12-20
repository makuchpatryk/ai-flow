---
name: review
description: Reviews code changes against the task and `.ai-flow/docs/` and writes `review/review.md` with findings and a fix list for `planning`. Never edits code. Use for "review the task changes", "review against the plan and docs" or `/ai-flow:review`.
---

# review - code review against the task and the docs

Stage 5 of the work cycle. The skill reviews code changes against what the task was supposed to do (`tech-analysis/plan.md`, `biz-analysis/analysis.md`) and against the project's `.ai-flow/docs/` (architecture, code quality, deploy and the rest). It writes a precise report to `review/review.md`, with findings split into important, minor and cosmetic, and a fix list of `[ ]` items. The report says **what** must be true after the fix (`Expected:`); `planning` decides **how** and writes the fix plan, `implement` executes it.

It asks only with `AskUserQuestion`, **one question per call**, never bundled (the one exception is the start group, see "Start questions"), with 2-4 concrete options and the recommended one first, marked `(Recommended)`. It never guesses and never asks what the task files, the docs or the code already answer. One pass, no second-model reviewer.

It writes only: `review/review.md`, `review/log.md` and the task folder (when created as `New task`). It never edits code, tests or docs, never commits, pushes, switches or creates branches or worktrees, and never runs anything that deploys.

Invoked as `/ai-flow:review [task folder] [paths...] [repo]`.

## Parameter and task folder

### Parameter

- **Default** (no paths, no `repo`): the uncommitted changes in the workspace (see "Where the code is").
- **Task folder** `.ai-flow/tasks/NN-name/` = review that task.
- **Paths** (files or folders, with or without a task folder) = the scope is exactly those paths, read in full, not only their diff.
- **The word `repo`** = the whole repository. It is the literal word; a path with that name is written `./repo`.
- **No task folder in the parameter**: ask one control question (not numbered) which task the review belongs to. Options: task folders that have `implement/log.md`, highest number first, the first marked `(Recommended)`, up to two more, plus **New task**.
- **No `.ai-flow/`**: say so, point to `/ai-flow:init` and stop.
- **Nothing in scope** (clean tree, no paths, no `repo`): say so, name `repo` as the way to review everything, and stop.
- **A path that does not exist**: say so and stop.

### Start questions

The control questions that are not about the task come together in **one `AskUserQuestion` call** with up to 4 questions, before the inputs are read and before the first finding, with only the ones that apply: the name of the new task folder and what the change was meant to do (**New task**), or the new round or stop question (an existing report). The "which task" question of "No task folder in the parameter" picks the task, so it comes before the group. Each question keeps its own options and its recommended-first rule. The answers are logged right away as plain rows, in the same order; the task folder is created and `task folder created` is written first for a new task. If only one question applies, the call has one question. The checks question stays where it is, after the inputs. This is the only place where the skill bundles questions.

### Language

The language of `plan.md` (or of `analysis.md`, or of the task description) is the language of every question, finding and log row. Do not ask which language to use. File names, headings, `R<n>` and the severity labels stay in English.

### New task

Chosen with **New task**. Ask one control question (not numbered; it is part of the start group):

- First option, marked `(Recommended)`: `.ai-flow/tasks/<next free NN>-<slug>/`. `<next free NN>` is the highest existing two-digit prefix in `.ai-flow/tasks/` plus one (`01` if empty). `<slug>` is a short lowercase hyphenated name from the paths or the changed files.
- "Other" for the user's own name.

Create `.ai-flow/tasks/<NN-name>/review/`. Do not touch `INDEX.md`. Write the plain row `task folder created` (Result = the path) to `review/log.md`. Then (in the same start group, see "Start questions") ask one control question what the change was meant to do: **Skip: review against docs only** / "Other" for a one-line description. A description is logged as the plain row `task description` (Result = verbatim) and is the task's assumption for the review.

## Where the code is

No question. Read the plain row `Decision: workspace` of the task's `implement/log.md` (the copy in the task folder the user gave). Its Result says where the work is:

- **`worktree <path> (<branch>)`**: the code, git (`git -C <path>`) and the task folder (`<path>/.ai-flow/tasks/<NN-name>/`, with its `implement/log.md` and every report) are all in the worktree. Read and write there; the copy of the task folder in the main checkout is stale. A worktree row without a path (written by an older version): find the branch with `git worktree list --porcelain`; no single match: say so and stop.
- **Any other Result** (`feature branch <branch>`, `current branch <branch>`, a plain branch name), **no row or no log** (including `New task`): the current checkout.
- **A recorded worktree path that does not exist**: say so and stop. Never fall back to the main checkout, it holds the wrong code.

If the recorded branch is not the one checked out where the skill reads, say so in one line before reviewing. Files that `implement/log.md` lists as pre-existing uncommitted work are left out of the scope unless a path names them.

The default scope is `git status --short` plus `git diff` of the workspace: staged, modified and untracked files. Not reviewed: `.claude/worktrees/`, lockfiles, build output, generated files and vendored code.

## Existing review

If `review/review.md` exists, ask one control question (not numbered; it is part of the start group): **New round (Recommended)** / **Stop**.

A new round is appended to the end of the same file as `## Round <n>`. Earlier rounds are never edited. `R<n>` numbering continues across rounds.

Before new findings, verify the items that `planning` ticked (`[x]` with `→ <fix file>`) in earlier rounds, but only when every step of that fix file that cites the item is ticked: read the code they point to and decide `verified` or `not fixed`. Log each as `verified R<n>` or `not fixed R<n>`. A `not fixed` item comes back as a new finding with a new number, citing the old one in `Source`. An item whose fix steps are not all ticked is `pending`: log `pending R<n>` and list it in the `Verified:` line, nothing else. An item marked `rejected in <fix file>` is not verified. Items still `[ ]` are open and stay as they are.

## Inputs and docs

Read, in full, before the first finding:

- the task folder: `tech-analysis/plan.md` (Goal, Approach, Steps, Done when), `tech-analysis/fix-*.md`, `biz-analysis/analysis.md`, `implement/log.md` (steps, deviations, changed files), earlier rounds of `review/review.md`, whichever exist;
- **every file in `.ai-flow/docs/` that exists**: `architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md` and any other;
- the files in scope and the neighbouring code they use (callers, siblings, tests).

Do not read other tasks.

If `architecture.md`, `code-quality.md` or `deploy.md` is missing, name the missing files in one line, add the plain row `docs missing: <list>` and go on. Do not ask. What the docs say is never asked of the user.

## Checks

After the inputs, before the first finding, ask one `AskUserQuestion` with `multiSelect`: `Tests`, `Lint`, `Types`. Choosing none is valid. Log `Decision: checks: <list or none>`.

**Check commands**, per chosen check, in this order:

1. `.ai-flow/docs/code-quality.md`.
2. The repo: `Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml`, CI config and similar.
3. Neither names one: ask one question for the command ("Other"), or skip that check and log `check skipped: <name>, no command`.

Run each chosen check once, in the foreground, from the workspace. Never invent a command, never install a tool; a missing tool is reported and the check is skipped with a log row. A failing check is a finding (**important**), with the tool's exact error and `file:line`. Log the results as a plain row `checks: <name> pass/fail`.

## What is checked

Every finding cites its source.

- **Task fit**: every step of `plan.md` and of the `fix-*.md` plans is done as written; `Approach` decisions are followed; each `Done when` item is met; nothing outside the plan was added; `deviation` rows in the logs are justified; decisions of `analysis.md` hold.
- **Architecture** (`architecture.md`): placement of code, layers, dependency rules, module boundaries, decisions.
- **Code quality** (`code-quality.md`): correctness and bugs, edge cases, error handling, single sources of truth, duplication, naming, tests written with the code, cleanup.
- **Deploy** (`deploy.md`): config, env and secrets, migrations, rollout, backward compatibility.
- **Other docs rules** (`git-rules.md` and any other file) and docs that the change made stale.
- **Security basics** as part of correctness: secrets in code, unvalidated input, missing permission checks. The deep check belongs to the `security` stage.

### Severity

- **Important**: a bug or crash, data loss, a broken docs rule, a plan step not done or done differently, a `Done when` item not met, a failing check, a security hole.
- **Minor**: maintainability, a missing test, an unhandled edge case, a stale doc, a small deviation from existing patterns.
- **Cosmetic**: naming, formatting, comments, ordering.

Report only real findings: no style preferences that no doc or lint rule states, no theoretical cases that are unlikely in practice.

## When unsure

If the skill cannot tell whether something is a finding (the intent is unclear, plan and code disagree and either may be right, a docs rule is ambiguous), ask one `AskUserQuestion` per doubt, with concrete options (`It is a bug` / `Intended` / "Other"). Never guess. Log the plain row `clarified: <doubt>: <answer>`.

An intended deviation from a docs rule is logged as `deviation: <rule> - <reason>` and is not a finding.

## Report

`review/review.md` has one section per round. The first round creates the file with `# Review: <task title>` as H1 (the title of `plan.md`, or the task name) and then the round. A round, in this order:

````markdown
## Round <n>

Reviewed <YYYY-MM-DD HH:MM> — scope: <task / paths / repo> — workspace: <branch or worktree> — checks: <list or none>

### Important
- [ ] R1 <title> — <file:line>
  - Source: <plan step, Done when item, docs file and section, or check>
  - Issue: <what is wrong>
  - Evidence: `<the exact code>`
  - Expected: <the target state: what must be true after the fix, with no snippet and no chosen solution>
  - Why: <risk if ignored>

### Minor
- [ ] R2 ...

### Cosmetic
- R3 ... (not selected)

Verdict: changes requested (<n> items)
````

- Items are numbered `R<n>` across all rounds. An empty group is left out. No findings: write `No findings.` instead of the groups and `Verdict: approved`.
- Each item must be enough for `planning` to plan from without the chat: file, line, what is wrong and what must be true after the fix. How to fix it is `planning`'s decision.
- Verification results of earlier rounds go in a line `Verified: R1, R2. Not fixed: R3 (now R7). Pending: R4 (fix-review-1.md not done).` under the header line.

### Fix list

After all findings are known, ask one control question (not numbered) which go to the fix list: **Important + minor (Recommended)** / **Important only** / **All** / "Other" (own list, e.g. `R1 R4`). Selected findings get `[ ]`. The others are written without a box and end with `(not selected)`, so `planning` skips them. Log `Decision: fix list: <answer>`.

The verdict is `approved` when there are no findings or none selected, otherwise `changes requested (<n> items)`, `n` = selected findings.

## Log

`review/log.md` in the task folder, the standard table used by every stage:

```markdown
| Id | Date and time | Stage | Event or decision | Result |
| --- | --- | --- | --- | --- |
| E1 | 2026-12-05 10:15 | review | round 1 started | scope: uncommitted, workspace: feature/01-name |
```

- `Id` is `E<n>`, one counter for the whole task: before writing a row, read every `*/log.md` of the task (including `design/log.md` when it exists), take the highest `E<n>` and add 1; the first row of a task is `E1`. An id is never reused or renumbered. `Q<n>`, `S<n>`, `R<n>`, `TST<n>` and `SEC<n>` stay in the event text. A log written before the `Id` column existed keeps its layout and is not numbered or migrated.
- Date and time as `YYYY-MM-DD HH:MM`. Stage is always `review`.
- Create the file with the header and separator when the first row is written. Write each row right after the event.
- Only key events, as plain rows: `task folder created`, `task description`, `round <n> started`, `docs missing`, `Decision: checks`, `check skipped`, `checks`, `clarified`, `deviation`, `verified R<n>`, `not fixed R<n>`, `pending R<n>`, `findings: <n> important, <n> minor, <n> cosmetic`, `Decision: fix list`, `verdict`.

## Finish

End with a 3-5 line summary: scope, counts per severity, selected items, check results, verdict. Then a ready-to-paste snippet in one code block, with the task folder as the argument. Before the snippet, say in one sentence, in the user's language, that the state is in the task folder files, so `/clear` first starts the next stage without this session's history. Do not put `/clear` inside the snippet. One sentence covers both snippets below.

Changes requested:

```text
/ai-flow:planning .ai-flow/tasks/<NN-name>/review/review.md
/ai-flow:review .ai-flow/tasks/<NN-name>      # after the fix plan is implemented, a new round
```

Approved:

```text
/ai-flow:test <task folder>          # optional
/ai-flow:security <task folder>      # when needed
/ai-flow:commit-pr <task folder>
```

Do not start `planning` or `implement`. In worktree mode say that the review files are the worktree copies and that merging the branch is the user's job.

## Never

Edit code, tests or docs. Commit, merge, push, switch or create branches or worktrees. Run anything that deploys. Install tools. Write any file other than `review/review.md`, `review/log.md` and the task folder. The only edit of a report by another skill is `planning` ticking a finding and appending its pointer.
