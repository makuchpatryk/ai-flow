---
name: review
description: Reviews code changes against the task and `.ai-flow/docs/` and writes `review/review.md` with findings and a fix list for `planning`. Never edits code. Use for "review the task changes", "review against the plan and docs" or `/ai-flow:review`.
---

# review - code review against the task and the docs

Stage 5 of the work cycle. The skill reviews code changes against what the task was supposed to do (`tech-analysis/plan.md`, `biz-analysis/analysis.md`) and against the project's `.ai-flow/docs/` (architecture, code quality, deploy and the rest). It writes a precise report to `review/review.md`, with findings split into high, medium and nice to have, and a fix list of `[ ]` items. The report says **what** must be true after the fix (`Expected:`); `planning` decides **how** and writes the fix plan, `implement` executes it.

It asks only with `AskUserQuestion`, **one question per call**, never bundled (the one exception is the start group, see "Start questions"), with 2-4 concrete options and the recommended one first, marked `(Recommended)`. It never guesses and never asks what the task files, the docs or the code already answer. One pass, no second-model reviewer.

It writes only: `review/review.md`, `review/log.md` and the task folder (when created as `New task`). It never edits code, tests or docs, never commits, pushes, switches or creates branches or worktrees, and never runs anything that deploys.

Invoked as `/ai-flow:review [task folder] [paths...] [repo]`.

## Parameter and task folder

### Parameter

- **Default** (no paths, no `repo`): the changes in the workspace since the base of the task, or the uncommitted ones when there is no base (see "Where the code is").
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

Chosen with **New task**. Follow [the shared task folder rule](../_shared/task-folder.md) in the start group: stage folder `review/`, slug from the paths or the changed files, no second slug option. Then (in the same start group, see "Start questions") ask one control question what the change was meant to do: **Skip: review against docs only** / "Other" for a one-line description. A description is logged as the plain row `task description` (Result = verbatim) and is the task's assumption for the review.

## Where the code is

Follow [the shared workspace rule](../_shared/workspace.md): the `Decision: workspace` row of `implement/log.md` says where the code and the task folder are; the default scope is what changed since the `base: <sha>` row of that log, or the uncommitted changes there when there is no base. Not reviewed: `.claude/worktrees/`, lockfiles, build output, generated files and vendored code.

## Existing review

Follow [the shared audit rounds](../_shared/audit-rounds.md) for `review/review.md` and `R<n>`: the new round or stop question (part of the start group), `## Round <n>`, and the verification of items that `planning` ticked.

## Inputs and docs

Read, in full, before the first finding:

- the task folder: `tech-analysis/plan.md` (Goal, Approach, Steps, Done when), `tech-analysis/fix-*.md`, `biz-analysis/analysis.md`, `implement/log.md` (steps, deviations, changed files), earlier rounds of `review/review.md`, whichever exist;
- **every file in `.ai-flow/docs/` that exists**: `architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md` and any other;
- the files in scope and the neighbouring code they use (callers, siblings, tests).

Do not read other tasks.

If `architecture.md`, `code-quality.md` or `deploy.md` is missing, name the missing files in one line, add the plain row `docs missing: <list>` and go on. Do not ask. What the docs say is never asked of the user.

## Checks

After the inputs, before the first finding, ask one `AskUserQuestion` with `multiSelect`: `Tests`, `Lint`, `Types`. Choosing none is valid. Log `Decision: checks: <list or none>`.

Follow [the shared checks rule](../_shared/checks.md): the commands are resolved first, then each chosen check runs in a background subagent while the review goes on, and the answers are collected before the first finding. Never invent a command, never install a tool; a missing tool is reported and the check is skipped with the log row `check skipped: <name>, no command`. A failing check is a finding (**High**), with the tool's exact error and `file:line`. Log the results as a plain row `checks: <name> pass/fail/error`.

## What is checked

Every finding cites its source.

- **Task fit**: every step of `plan.md` and of the `fix-*.md` plans is done as written; `Approach` decisions are followed; each `Done when` item is met; nothing outside the plan was added; `deviation` rows in the logs are justified; decisions of `analysis.md` hold.
- **Architecture** (`architecture.md`): placement of code, layers, dependency rules, module boundaries, decisions.
- **Code quality** (`code-quality.md`): correctness and bugs, edge cases, error handling, single sources of truth, duplication, naming, tests written with the code, cleanup.
- **Deploy** (`deploy.md`): config, env and secrets, migrations, rollout, backward compatibility.
- **Other docs rules** (`git-rules.md` and any other file) and docs that the change made stale.
- **Security basics** as part of correctness: secrets in code, unvalidated input, missing permission checks. The deep check belongs to the `security` stage.

### Severity

- **High**: a bug or crash, data loss, a broken docs rule, a plan step not done or done differently, a `Done when` item not met, a failing check, a security hole.
- **Medium**: maintainability, a missing test, an unhandled edge case, a stale doc, a small deviation from existing patterns.
- **Nice to have**: naming, formatting, comments, ordering.

A `review.md` written with old labels is read with old labels: `Important` as High, `Minor` as Medium, `Cosmetic` as Nice to have. Nothing is rewritten; new rounds use the new names.

Report only real findings: no style preferences that no doc or lint rule states, no theoretical cases that are unlikely in practice.

## When unsure

Follow [the shared rule](../_shared/audit-rounds.md#when-unsure). A doubt here is also plan and code that disagree when either may be right, or an ambiguous docs rule. An intended deviation from a docs rule is not a finding.

## Report

`review/review.md` has one section per round. The first round creates the file with `# Review: <task title>` as H1 (the title of `plan.md`, or the task name) and then the round. A round, in this order:

````markdown
## Round <n>

Reviewed <YYYY-MM-DD HH:MM> — scope: <task / paths / repo> — workspace: <branch or worktree> — checks: <list or none>

### High
- [ ] R1 <title> — <file:line>
  - Source: <plan step, Done when item, docs file and section, or check>
  - Issue: <what is wrong>
  - Evidence: `<the exact code>`
  - Expected: <the target state: what must be true after the fix, with no snippet and no chosen solution>
  - Why: <risk if ignored>

### Medium
- [ ] R2 ...

### Nice to have
- R3 ... (not selected)

Verdict: changes requested (<n> items)
````

- Items are numbered `R<n>` across all rounds. An empty group is left out. No findings: write `No findings.` instead of the groups and `Verdict: approved`.
- Each item must be enough for `planning` to plan from without the chat: file, line, what is wrong and what must be true after the fix. How to fix it is `planning`'s decision.
- Verification results of earlier rounds go in a line `Verified: R1, R2. Not fixed: R3 (now R7). Pending: R4 (fix-review-1.md not done).` under the header line.

### Fix list

After all findings are known, ask the fix-list question and set the verdict as in [the shared audit rounds](../_shared/audit-rounds.md#fix-list).

## Log

`review/log.md` in the task folder, the table and rules of [the shared log](../_shared/log.md). Stage is always `review`.

```markdown
| 2026-12-05 10:15 | review | round 1 started | scope: since base, workspace: feature/01-name |
```

- Only key events, as plain rows: `task folder created`, `task description`, `round <n> started`, `docs missing`, `Decision: checks`, `check skipped`, `checks`, `clarified`, `deviation`, `verified R<n>`, `not fixed R<n>`, `pending R<n>`, `findings: <n> high, <n> medium, <n> nice to have`, `Decision: fix list`, `verdict`.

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

Edit code, tests or docs. Commit, merge, push, switch or create branches or worktrees. Run anything that deploys. Install tools. Write any file other than `review/review.md`, `review/log.md` and the task folder. Other skills edit the report only as [the shared audit rounds](../_shared/audit-rounds.md#reports-of-other-skills) say.
