# Fix plan from reports

The mode for `review/review.md`, `tests/tests.md` and `security/security.md`. The reports say **what** must be true after a fix; this skill decides **how**. Read only in fix plan mode. Everything not named here works as for `plan.md` in [SKILL.md](../SKILL.md): docs check, repo scan with confirmation, interview with `Q<n>`, rollback, clarification, close gate, comparison, the `plan.md` skeleton. The business-analysis conflict rule applies unchanged.

## Which findings

- **Open findings** = every `[ ]` item in every round of the included reports. Never planned: `(not selected)` items, plain bullets (`Not verifiable`, `Accepted ...`, `Not covered`) and `[x]` items.
- **Included reports.** Report paths in the parameter are included as given. From a task folder, ask one `multiSelect` control question (not numbered) which reports to include: only the reports that have open findings, each listed with its count of open findings; the user may pick any subset.
- No open finding in the included reports: say so and stop.

## Inputs and workspace

- Workspace, no question: read the plain row `Decision: workspace` of the task's `implement/log.md`. `worktree <path> (<branch>)`: read the reports and write the fix file, the ticks and the log in the worktree copy of the task folder (`<path>/.ai-flow/tasks/<NN-name>/`); the copy in the main checkout is stale. A worktree row without a path (older version): find the branch with `git worktree list --porcelain`; no single match: say so and stop. Any other Result, no row or no log: the current directory. A recorded worktree path that does not exist: say so and stop, never fall back to the main checkout.
- Read the included reports in full, `tech-analysis/plan.md`, earlier `tech-analysis/fix-*.md`, `biz-analysis/analysis.md`, `implement/log.md`, `design/` and every file in `.ai-flow/docs/` that exists.
- Language: the language of the first included report. File names, headings, `Q<n>` and finding ids stay in English.
- Add the plain row `fix plan started: <fix file name>, sources: <report> <ids>`.

## Repo scan

Same as "Repo scan" in SKILL.md, narrowed to the files the findings name and their neighbours (callers, siblings, tests).

## Interview

- The findings are the input, not a topic to re-audit. Ask only how to fix, never whether the audit was right, except in the reject question below.
- Mandatory areas as in "Interview" of SKILL.md, for the whole set of findings. One fix that solves several findings is one decision. An area with nothing to say is `n/a`.
- A `TST` item: decide whether making the test pass needs a change in product code. If it does, ask one `Q<n>` before it goes into the plan.
- **Fix or reject.** When a finding looks wrong or not worth fixing (the code is right, the cost is out of proportion), ask one numbered question: **Fix it** / **Reject** with the reason as option text or in "Other". Never reject on your own. A rejected finding is recorded, not planned.

## Second model

The model question has the same **Skip** option as in [the shared second model](../../_shared/second-model.md) (no second draft, no comparison, `second model run: skipped`). Only the recommendation differs: `Skip (Recommended)` when the plan covers 3 findings or fewer, otherwise `sonnet (Recommended)`. Otherwise the drafts and the comparison work as for `plan.md`; the second model also gets the included reports and the target format below.

## Fix file

`tech-analysis/fix-<sources>-<n>.md`:

- `<sources>` = the skill names of the included reports, in the fixed order `review`, `test`, `security`, joined with `-` (`fix-review-1.md`, `fix-review-security-2.md`).
- `<n>` = the next free number across all `fix-*.md` of the task (one shared counter).
- The `plan.md` skeleton (Goal, Approach, Steps, Edge cases and risks, Tests, Done when), plus:
  - a line `Source: <report> <ids>, <report> <ids>` directly under the H1, nothing between them. The H1 is `Fix: <task title>`.
  - every step cites the findings it fixes: `3. [ ] <step> (R3, SEC1)`. Every planned finding is cited by at least one step.
  - a `## Rejected` section after `Done when`, only when something was rejected: `- R4 - <reason> (Q<n>)`.
- Steps fix only what the findings name. Tests that the fix needs are steps next to the code.

## Ticking the reports

After the fix file is saved, edit each included report, nothing else in it:

- a planned finding: `[ ]` -> `[x]` and ` -> <fix file name>` appended to its first line,
- a rejected finding: `[ ]` -> `[x]` and ` -> rejected in <fix file name>: <reason>` appended to its first line.

Add one plain row per report: `report ticked: <report> <ids>`. The audit skills verify `[x]` items in their next round once the fix steps are ticked.

## Closing

End as in "Closing" of SKILL.md, with the snippet `/ai-flow:implement .ai-flow/tasks/<NN-name>/tech-analysis/fix-<sources>-<n>.md`, and the audit skills of the sources for a new round after it.
