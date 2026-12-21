---
name: planning
description: Technical analysis by interview: scans the repo, follows `.ai-flow/docs/`, asks questions (one at a time in Deep, bundled by area in Light) and writes `plan.md`; also turns open review, test and security findings into `fix-*.md`. Use for "plan the task", "technical analysis" or `/ai-flow:planning`.
---

# planning - technical analysis by interview

Stage 3 of the work cycle. The skill works on the technical side only: how the repo works today, what has to be added or changed, edge cases and problems, risks, tests. It never reopens the business decisions of `analysis.md`; when one is technically impossible or too costly, the user chooses between going back to `biz-analysis` and continuing with the analysis as is (the conflict is then planned as a risk). It follows the project's `.ai-flow/docs/` (architecture, code quality, deploy). It asks one question at a time in Deep and up to 4 independent questions of one area per call in Light (the control questions at the start come as one group), asks first whether the plan should be Deep or Light, logs every question and answer with a number so the user can roll back, optionally has a second model write an independent plan (the user can skip it), compares the two with the user and saves one compact `plan.md` that `implement` and `commit-pr` read later.

What it writes: see "Writes".

Invoked as `/ai-flow:planning <path to analysis.md, task folder path, description, or path(s) to review/test/security reports>`.

Two modes. **Plan** (default): `analysis.md` or a description in, `tech-analysis/plan.md` out. **Fix plan**: reports in, `tech-analysis/fix-<sources>-<n>.md` out (see "Fix plan from reports"). The audit skills `review`, `test` and `security` say **what** must be true after a fix; this skill is the only one that decides **how**, and `implement` only executes the result.

## Parameter and task folder

### Parameter

- **Path to `biz-analysis/analysis.md`** or **path to an existing `.ai-flow/tasks/NN-name` folder** = plan that task. From a folder the skill takes `biz-analysis/analysis.md`.
- **Path to a report** (`review/review.md`, `tests/tests.md`, `security/security.md`), or several paths = fix plan from those reports, see "Fix plan from reports".
- **A task folder with open findings** (a `[ ]` item in any report under it): ask one control question (not numbered) before anything else, as the first question of the start group: **Fix plan from open findings (Recommended)** / **Re-plan `plan.md`**. A folder without open findings goes on as above.
- **Plain description text** = a new task without business analysis. Create the task folder as below and plan from the description.
- **No parameter**: list the tasks that have `biz-analysis/analysis.md` or open findings (marked `fix plan`), highest number first, and ask one `AskUserQuestion`: the highest-numbered first and marked `(Recommended)`, up to three more, "Other" for a path or a description. If no task qualifies, ask one `AskUserQuestion` what the task is about and treat the answer as a description (options only if the conversation gives concrete candidates; otherwise the user answers in "Other").
- **A task folder with no `analysis.md`**: if `tech-analysis/log.md` in it has a `task description` row, plan from that description. Otherwise say the task has no business analysis, point to `/ai-flow:biz-analysis`, or ask for a description. Never guess.

### Language

[The shared language rule](../_shared/interview.md#language), with `analysis.md` (or the description) as the source and `plan.md` as the file.

### Start questions

[The shared start group](../_shared/interview.md#start-group), before the repo scan and before any interview question, in this order:

1. **Fix plan or re-plan** (a task folder with open findings, see "Parameter").
2. **Existing log** (resume / restart / abort), only when the folder has `tech-analysis/log.md` whose last session has no `plan saved` row (see "Existing log").
3. **Depth** (Deep / Light), see "Depth".
4. **New task folder**, only for a description.
5. **Docs check**, only when `architecture.md`, `code-quality.md` or `deploy.md` is missing (see "Docs check"; existence only is checked here).

The choice of reports to include (fix plan from a folder) depends on question 1, so it is asked right after the group. The no-parameter list question and the "what is the task about" question pick the task, so they are asked before it. For a new task the rows are written once the folder exists (see "New task folder").

### Depth

One control question (not numbered): **Deep (Recommended)** / **Light**. It is part of the start group and applies to both modes, plan and fix plan. Deep is the full interview described below. Light keeps the same files, sections and mandatory areas but is shorter:

- **Interview.** Each mandatory area is closed after 1-2 questions, without deepening until nothing is vague. An area with nothing to say is still `n/a`. Challenge questions, the conflict question, clarification, rollback, the close gate, the fix-or-reject question per finding and every control question work as in Deep. The repo scan is unchanged.
- **Output.** `plan.md` or `fix-*.md` keeps the same sections, headings and tags, but with coarser steps (a step may group related changes instead of listing file by file; every step is still concrete and checkable), only the relevant Approach, Edge cases and risks items, and a short Tests section. `Done when` stays checkable.
- **Second model.** Depth does not touch the second-model question. A second draft, when asked for, is written at the same depth (the depth is part of its prompt).

Log it as the plain row `depth: deep` or `depth: light` right after `task description` (or, for a task that has `analysis.md`, right after the first row of the session). On resume, the depth row of the last session applies without asking. A log with no `depth` row in the last session (an older run), a **Restart** and a new session after `plan saved` ask the question again: in the start group, or for a Restart as one control question right after the group.

### New task folder

Only for a description. Follow [the shared task folder rule](../_shared/task-folder.md) in the start group: stage folder `tech-analysis/`, slug from the description, a different slug as second option if the description allows an obvious second name. The first plain rows are `task folder created`, `task description` and `depth: <deep|light>`.

For a task that has `analysis.md`, `tech-analysis/` is created when the first row is written.

## Existing log

Right after the task folder is known, check whether `tech-analysis/log.md` exists in it. If it does not, go on silently.

If it exists and the last session in it has no `plan saved` row, ask one control question (not numbered), as part of the start group. If the last session ended with `plan saved` (a finished plan or fix plan), start a new session silently: continue the `Q` numbering after the highest number used and add the plain row `new session`. The question:

- **Resume (Recommended)**: read the log, take the active Q&A (every `Q<n>` row that is not `superseded`), continue numbering from the highest `Q` number used so far plus one. Do not ask again anything already answered. Add a log row `resumed`.
- **Restart**: mark every existing `Q<n>` row `superseded by restart` in its Result column, keep the old rows, and start a new session in the same log with numbering continuing after the highest used number. Add a log row `restarted`.
- **Abort**: write nothing and stop.

A path parameter whose folder has no `tech-analysis/log.md` is a new run in that folder: skip the folder question, create `tech-analysis/`. A run that stopped on a conflict with the analysis (see "Conflict with the business analysis") is resumed the same way; after the resume, ask the conflict question for the stopped point again, with both options, before the interview goes on. A conflict with a `conflict accepted` row is not asked again.

## Inputs and docs check

### Inputs

Read:

- `analysis.md` of the task (or the description),
- `design/` of the task, if it exists (mocks, as input only),
- every file in `.ai-flow/docs/` that exists.

Do not read the plans or analyses of other tasks.

### Docs check

If `architecture.md`, `code-quality.md` or `deploy.md` is missing in `.ai-flow/docs/`, name the missing files and ask one control question, once per run (not numbered; it is part of the start group):

- **Continue without them (Recommended)**: log the plain row `docs missing: <list>` and go on.
- **Stop**: write nothing more and point to `/ai-flow:docs-init <mode>` for the missing modes.

A project with no code and no docs is not blocked (see "Repo scan", greenfield). What the docs say is never asked of the user again. A plan that bends a docs rule must say so explicitly (see "Challenge" and "Output").

## Repo scan

After the task folder, the existing-log check and the docs check, before any question about the task. The skill learns how the repo works from the technical side, so its questions fit the code and do not ask what the repo already shows.

### What it reads

`README`, `CLAUDE.md`, `.ai-flow/docs/`, `docs/`, `specs/` and the code, focused on what the task touches: structure and modules, patterns to follow, entry points, data and contracts, tests, configuration. It may use an `Explore` agent for the code. It does not read other tasks under `.ai-flow/tasks/`.

### Summary

Write a short summary, about 5-10 lines:

- how the repo is built today (modules, layers, main patterns),
- what the task touches,
- what already exists that can be reused,
- which docs rules apply.

### Confirmation

Show the summary and ask one control question (not numbered): **Confirm (Recommended)** / **Correct**. On "Correct" (or a correction typed in "Other"), fix the summary, show it again and ask again. Repeat until the user confirms.

### Rules

- **Greenfield.** If there is no code to scan, skip the scan, add the log row `no repo to scan` and go to the interview.
- **Resume and cache.** After each confirmation the summary is stored with the `HEAD` SHA and the list of files read, and a resume reuses it when nothing changed (see [the shared scan cache](../_shared/scan-cache.md)).
- **Not a deliverable.** The summary is not saved to a file. What matters goes into `## Approach` and into the questions asked.
- **Log.** One plain row after confirmation: `repo scan done, summary confirmed`. No summary text, no `Q` number, outside rollback.
- **Second model.** The confirmed summary and the list of files the scan read are passed to the second model (see "Close gate and second model"). Keep both in the conversation until then.

## Interview

### Interview rules

[The shared question rules](../_shared/interview.md#questions), plus:

- Deep: one question per call. Light: up to 4 independent questions of the area being closed per call, each with its own `Q<n>` ([the Light bundle](../_shared/interview.md#light-bundle)).
- Never ask what `analysis.md`, the docs, the repo scan or the user's earlier answers already settle.
- Technical content only: do not reopen the business decisions of `analysis.md`.

### Mandatory areas

Each area is closed before the plan is written. Go through them in this order, deepening each until nothing in it is vague (in Light: after 1-2 questions, see "Depth"):

1. **Approach and fit**: how the task is solved in this repo and how it fits `architecture.md`, `code-quality.md` and existing patterns; alternatives considered; docs that the change makes stale (listed as docs to update).
2. **Changes**: modules and files to add or change, data, contracts, dependencies, configuration, migrations, deploy and rollout (per `deploy.md`).
3. **Edge cases and problems**: technical failure modes, concurrency, backward compatibility, performance, security, anything that can go wrong in this repo.
4. **Risks and trade-offs.**
5. **Tests**: which tests are written together with the code (unit, contract and similar) and where they live. Heavy checks (e2e, full builds, timing) are left to the `test` stage and only noted.

An area with nothing to say is written down as `n/a` (one log row), never skipped.

### Challenge

Only when the skill sees a real problem (a simpler or better technical way, answers that contradict each other, a conflict with a docs rule), ask a pointed question: state the concern, give the concrete alternative as an option and always include a `keep as is` option. A deviation from a docs rule that the user keeps is recorded in the plan as `deviation`.

### Conflict with the business analysis

If a decision in `analysis.md` turns out to be technically impossible or disproportionately costly, do not ask for a workaround. State which point of `analysis.md` is the problem and why, then ask one control question (not numbered):

- **Back to biz-analysis (Recommended)**: add the plain log row `stopped: conflict with analysis (<point>)`, write no plan and point to `/ai-flow:biz-analysis` with the task folder. A later run resumes from the log (see "Existing log").
- **Continue with the analysis as is**: add the plain log row `conflict accepted: <point>` and go on with the interview.

The decision is the user's: never choose for them. `analysis.md` is never edited, in either case. An accepted conflict goes into the plan so `implement` and `commit-pr` see it: a `[risk]` item in "Edge cases and risks" and, when it needs something from the user (a plan upgrade, a budget), a `User action:` line in "Done when" (see "Output"). Accepted conflicts are given input: the second model receives them and does not reopen them, and they are not a difference to resolve in the comparison. The conflict question is asked again only for a conflict that has no `conflict accepted` row.

### Clarification

The user may write a question or `explain` in "Other". Answer in chat, then ask the same question again under the same Q number. Add a short `Clarification: <what was asked>` note to the Result column of that Q's log row. A clarification never gets a new number.

## Log and numbering

### Log file

`tech-analysis/log.md`, the table and rules of [the shared log](../_shared/log.md). Stage is always `tech-analysis`.

```markdown
| 2026-12-03 10:15 | tech-analysis | Q1: <question> | <answer> |
| 2026-12-03 10:16 | tech-analysis | repo scan done, summary confirmed | |
```

- A numbered row: Event = `Q<n>: <question>`, Result = the user's answer (the option label, or the user's own text). A clarification adds `Clarification: <what was asked>` to Result.

### Which questions get a number

- **Numbered `Q1`, `Q2`, ... in the order asked:** the technical interview questions (every question in "Interview", challenge questions included), the fix-or-reject question per finding in a fix plan, and the version choices after the second-model comparison.
- **Plain rows without `Q`, outside rollback:** control questions and events: task folder, parameter choice, resume/restart/abort, depth, docs check, repo scan confirmation, second-model choice, "write the plan?", `task folder created`, `task description`, `depth: deep`, `depth: light`, `docs missing`, `no repo to scan`, `repo scan done, summary confirmed`, the conflict question, `stopped: conflict with analysis`, `conflict accepted`, `resumed`, `restarted`, `new session`, `second model run`, `second model run: skipped`, `fix plan started`, `report ticked`, `plan saved`. The answers of the start group are plain rows written in the order asked.
- A re-asked question after a rollback or a clarification follows the numbering rules in "Rollback" and "Clarification".

## Rollback

Follow [the shared rollback](../_shared/rollback.md); the output file is `plan.md`. A rollback reaches only `Q` rows of the current session (after the last `plan saved` or `new session` row).

## Close gate and second model

When every mandatory area is closed, read [the shared second model](../_shared/second-model.md) and follow it with the `planning` column: the close gate (**Write the plan**), the model of the second draft (**sonnet** recommended, **Skip** possible; a fix plan has its own recommendation), two drafts in parallel and the comparison of their differences with the user, where accepted conflicts and checkable facts are settled without a question.

## Fix plan from reports

Fix plan mode (the parameter is a report, or a task folder with open `[ ]` findings and **Fix plan** chosen): read [references/fix-plan.md](references/fix-plan.md) and follow it. It is not read in plan mode.

## Output

Write `tech-analysis/plan.md` (in a fix plan the fix file, see "Fix plan from reports") from the final merged version. It is compact and concrete, in this order and with these headings:

````markdown
# <task title>

## Goal
1-3 sentences: what the technical work achieves.

## Approach
- **[decision]** <decision> - <reason>. Rejected: <alternative, if any>. (Q<n>)
- **[fit]** <how it fits architecture.md, code-quality.md or an existing pattern> (Q<n>)
- **[deviation]** <docs rule bent> - <reason>. (Q<n>)
- **[trade-off]** <what was chosen over what> - <reason>. (Q<n>)
- **[docs to update]** <file and section the change makes stale> (Q<n>)

## Steps
1. [ ] Atomic, specific step: files and what goes in them
2. [ ] ...

## Edge cases and risks
- <situation> -> <handling> (Q<n>)
- **[risk]** <risk> - <mitigation>. (Q<n>)
- **[risk]** <conflict> - accepted by the user, <consequence>. (analysis.md: <point>)

## Tests
- <test> in <file or folder> - covers step <N> (Q<n>)
- For the `test` stage: <heavy check>

## Done when
- <checkable outcome>
- User action: <production action that is not a step for Claude, or what an accepted conflict needs from the user, if any>
````

Rules:

- The H1 is the task title. Nothing goes between the H1 and the first `##`. The GitHub issue number is not written here: `commit-pr` stores it only in `commit-pr/info.md`.
- Tags in Approach are exactly `decision`, `fit`, `deviation`, `trade-off`, `docs to update`. Every item names its source `(Q<n>)`, an active `Q` from the log (never a superseded one), or a point of `analysis.md`.
- Steps are numbered `N. [ ]`, atomic, ordered so dependencies come first. Tests are steps next to the code they test. All boxes stay unchecked: `implement` ticks them. Production actions (hosted deploys, secrets, migrations on a live database) are not steps: they go to `Done when` as user actions.
- No open questions and no timeline. An area answered `n/a` produces no item.
- In Light, steps are coarser and only relevant Approach and Edge cases and risks items are written; Tests is short (see "Depth").
- Every `conflict accepted` row of the log gives one accepted-conflict `[risk]` item (source: the point of `analysis.md`) and, when the conflict needs something from the user, one `User action:` line.
- If `plan.md` already exists, overwrite it only after the final version is ready, never earlier.
- After writing, add the log row `plan saved` with the path.

### Closing

End with a 3-5 line summary (the task folder, how many steps, edge cases and risks, the depth, which differences from the second model were taken or that it was skipped) and a ready-to-paste snippet in a code block. Before the snippet, say in one sentence, in the user's language, that the state is in the task folder files, so `/clear` first starts the next stage without this session's history. Do not put `/clear` inside the snippet.

```text
/ai-flow:implement .ai-flow/tasks/<NN-name>/tech-analysis/plan.md
```

Do not start implementing.

### Writes

The skill writes only the task folder under `.ai-flow/tasks/` (when it creates it for a description), `tech-analysis/log.md`, `tech-analysis/plan.md`, `tech-analysis/fix-*.md` and, in fix mode, the tick and pointer on planned findings in the included reports. No code, no other files (never `analysis.md`), no commits, no pushes, no GitHub issue (`commit-pr` creates it).
