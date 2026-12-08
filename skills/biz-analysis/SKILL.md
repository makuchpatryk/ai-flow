---
name: biz-analysis
description: Business analysis of a new task by interview - learns how the app works, asks business questions one at a time with a numbered log and rollback, checks the result with a second model and writes `analysis.md`. Use when the user says "biz analysis", "business analysis", "analiza biznesowa", "start new task", or runs `/ai-flow:biz-analysis`.
---

# biz-analysis - business analysis by interview

First stage of every new task. The skill works on the business problem only: what hurts, for whom, what is in and out of scope, edge cases, trade-offs, risks. It never discusses stack, architecture or code. It asks one question at a time, logs every question and answer with a number so the user can roll back, has a second model write an independent analysis, compares the two with the user and saves one short `analysis.md` that the `planning` skill reads later.

The skill writes only the task folder under `.ai-flow/tasks/`, `biz-analysis/log.md` and `biz-analysis/analysis.md`. No code, no other files, no commits.

Invoked as `/ai-flow:biz-analysis <description or task folder path>`.

## Parameter and task folder

### Parameter

- **Description text** = a new task.
- **Path to an existing `.ai-flow/tasks/NN-name` folder** = resume that task (see "Existing log").
- **No parameter**: ask one `AskUserQuestion` about what the task is about, then treat the answer as the description. Offer 2-4 options only if the conversation gives concrete candidates; otherwise the user answers in "Other".

### Language

The language of the description (or of the answer to the no-parameter question) is the language of every question, of `log.md` and of `analysis.md`. Do not ask which language to use. Section headings, file names and `Q<n>` stay in English.

### New task folder

For a new task, ask one `AskUserQuestion` (a control question, not numbered):

- First option, marked `(Recommended)`: `.ai-flow/tasks/<next free NN>-<slug>/`. `<next free NN>` is the highest existing two-digit prefix in `.ai-flow/tasks/` plus one (`01` if the folder is empty or missing). `<slug>` is a short lowercase hyphenated name taken from the description.
- Other options: a different slug, if the description allows an obvious second name.
- "Other" is always available for the user's own name.

Then create `.ai-flow/tasks/<NN-name>/biz-analysis/` (and `.ai-flow/tasks/` if missing). Do not touch `INDEX.md`. Write the first two plain rows to `biz-analysis/log.md`: `task folder created` (Result = the path) and `task description` (Result = the description, verbatim). The log is the only place the description is kept, so a resume can read it.

## Existing log

Right after the task folder is known (a path given as the parameter, or a name the user chose for a new task), check whether `biz-analysis/log.md` exists in it. If it does not, go on silently.

If it exists, ask one control question (not numbered):

- **Resume (Recommended)**: read the log, take the active Q&A (every `Q<n>` row that is not `superseded`), continue numbering from the highest `Q` number used so far plus one. Do not ask again anything already answered. Add a log row `resumed`.
- **Restart**: mark every existing `Q<n>` row `superseded by restart` in its Result column, keep the old rows, and start a new session in the same log with numbering continuing after the highest used number. Add a log row `restarted`.
- **Abort**: write nothing and stop.

A path parameter whose folder has no `biz-analysis/log.md` is not an error: treat it as a new run in that folder, skip the folder question, create `biz-analysis/`, ask the no-parameter question (what the task is about) and write the two first rows as for a new task.

On resume, read the description from the `task description` row. If that row is missing, ask the no-parameter question and write the row.

## App scan

The first thing after the task folder and the existing-log check, before any question about the task. The skill learns how the application works from the business side, so its questions fit the app and do not ask what the project already shows.

### What it reads

`README`, `CLAUDE.md`, `.ai-flow/docs/`, `specs/`, `docs/` and the code. The code is read only to infer features and flows, never to describe technology. It may use an `Explore` agent for the code. It does not read the analyses of other tasks under `.ai-flow/tasks/`.

### Summary

Write a short summary in business language, about 5-10 lines:

- what the application does and who uses it,
- the main flows and business rules,
- how it is structured today, in business terms (areas, modules, what each is for),
- where the described task fits, or what it adds.

No stack, libraries or code detail.

### Confirmation

Show the summary and ask one control question (not numbered): **Confirm (Recommended)** / **Correct**. On "Correct" (or a correction typed in "Other"), fix the summary, show it again and ask again. Repeat until the user confirms.

### Rules

- **Greenfield.** If there is nothing to describe (no README, docs, specs or code about an app), skip the scan, add the log row `no app to scan` and go to the interview.
- **Resume.** The scan runs again on resume, so the picture matches the repo today.
- **Not a deliverable.** The summary is not saved to a file and `analysis.md` gets no extra section. What matters for the task goes into `## Problem` ("how it works today") and into the questions asked.
- **Log.** One plain row after confirmation: `app scan done, summary confirmed`. No summary text, no `Q` number, outside rollback.
- **Second model.** The confirmed summary is passed to the second model (see "Close gate and second model"). Keep it in the conversation until then.

## Interview

### Interview rules

- Ask only with `AskUserQuestion`, **one question per call**, never bundled.
- 2-4 concrete options per question. The recommended option goes first and its label ends with `(Recommended)`.
- Never guess. If an answer is missing or vague, ask a follow-up.
- Never ask what the user already said, what the parameter already answers, or what the app scan already established.
- Business only: no questions about stack, architecture, code or implementation.

### Mandatory areas

Each area is closed before the plan is written. Go through them in this order, deepening each until nothing in it is vague:

1. **Problem and who has it**, including how it is handled today.
2. **Scope and out of scope.**
3. **Edge cases.**
4. **Trade-offs.**
5. **Risks and assumptions.**

An area with nothing to say is written down as `n/a` (one log row), never skipped. There is no mandatory goal or success-criteria area and no fixed "alternatives" area.

### Challenge

Only when the skill sees a real problem (the task makes no sense, a simpler or better way exists, answers contradict each other), ask a pointed question: state the concern, give the concrete alternative as an option and always include a `keep as is` option. There is no fixed challenge step.

### Clarification

The user may write a question or `explain` in "Other". Answer in chat, then ask the same question again under the same Q number. Add a short `Clarification: <what was asked>` note to the Result column of that Q's log row. A clarification never gets a new number.

## Log and numbering

### Log file

`biz-analysis/log.md`, the standard table used by every stage:

```markdown
| Id | Date and time | Stage | Event or decision | Result |
| --- | --- | --- | --- | --- |
| E1 | 2026-12-03 10:15 | biz-analysis | Q1: <question> | <answer> |
| E2 | 2026-12-03 10:16 | biz-analysis | app scan done, summary confirmed | |
```

- `Id` is `E<n>`, one counter for the whole task: before writing a row, read every `*/log.md` of the task (including `design/log.md` when it exists), take the highest `E<n>` and add 1; the first row of a task is `E1`. An id is never reused or renumbered. `Q<n>`, `S<n>`, `R<n>`, `TST<n>` and `SEC<n>` stay in the event text. A log written before the `Id` column existed keeps its layout and is not numbered or migrated.
- Date and time as `YYYY-MM-DD HH:MM`. Stage is always `biz-analysis`.
- A numbered row: Event = `Q<n>: <question>`, Result = the user's answer (the option label, or the user's own text). A clarification adds `Clarification: <what was asked>` to Result.
- Create the file with the header and separator when the first row is written.
- Write each row **right after the answer is given**, so an interrupted run can resume.

### Which questions get a number

- **Numbered `Q1`, `Q2`, ... in the order asked:** the business interview questions (every question in "Interview", challenge questions included) and the version choices after the second-model comparison.
- **Plain rows without `Q`, outside rollback:** control questions and events: task folder, resume/restart/abort, app scan confirmation, subagent model, "write the plan?", `task folder created`, `task description`, `no app to scan`, `resumed`, `restarted`, `second model run`, `plan saved`.
- A re-asked question after a rollback or a clarification follows the numbering rules in "Rollback" and "Clarification".

## Rollback

The user can go back at any question by writing in "Other", for example `cofnij do Q5` or `zmień Q5`. Both mean the same single mode: no separate "keep Q5" variant and no dependency analysis.

When the user rolls back to `Q<n>`:

1. Mark `Q<n>` and every later numbered row in the Result column with `superseded by rollback to Q<n>`. Keep the rows in the log; do not delete or rewrite them.
2. Superseded rows no longer count as answers or assumptions. Use only the active rows from then on.
3. Ask the question of `Q<n>` again under the **next free number** (if the highest used was `Q9`, the re-asked question is `Q10`). Interview then goes on with new numbers.
4. If the drafts of the second model or `analysis.md` already exist, they are invalid. Discard the drafts; leave an existing `analysis.md` on disk until the final version replaces it. Redo the drafts after the interview closes again (see "Close gate and second model").

Plain control rows (task folder, app scan, model choice, `plan saved`) are outside rollback and stay as they are.

Recognise a rollback only when the wording is clearly one (`cofnij`, `zmień`, `wróć do`, `back to` plus a `Q` number). If the wording is unclear, ask one control question about what the user meant (roll back to which Q, or answer the current question with this text).

## Close gate and second model

### Close gate

When every mandatory area is closed, ask one control question (not numbered): **Write the plan (Recommended)** / **Keep asking**. Rollback via "Other" still works. Nothing is drafted or written before the user confirms. On "Keep asking", go back to the interview.

### Model choice

After the gate, ask one control question (not numbered) for the model of the second opinion: **haiku (Recommended)**, **sonnet**, **opus**. Log it as a plain row `second model run` with the chosen model.

### Two drafts, in parallel

Run both in the same step, without either seeing the other's output.

**Second model.** Spawn a fresh agent with the Agent tool: `subagent_type: "general-purpose"` (never a fork) and `model` set to the chosen model. Give it, verbatim in the prompt:

- the task description,
- the confirmed app summary (omit the line if the scan was skipped),
- the active Q&A, every `Q<n>` row that is not superseded, as question and answer,
- the target format: the exact `analysis.md` skeleton from "Output",
- the instructions: write a full analysis in that format from this material only; add a list of critical remarks (what makes no sense, a better alternative, edge cases the Q&A missed); business content only, no technical content; do not talk to the user and do not ask questions; use only the material given.

It must not receive superseded rows, the skill's own draft or any other file.

**Main agent.** Writes its own draft in the same format from the same material.

Wait for both. A rollback after this point discards both drafts (see "Rollback").

## Comparison

Compare the skill's draft with the second model's draft and its critical remarks.

- **Identical points** (same decision, same edge case behavior, same wording of the problem) are merged without asking.
- **Every difference** (a decision, an edge case or a risk present in one draft and missing or different in the other, and every critical remark that is not already covered by the Q&A) gets one numbered `Q<n>` question, continuing the numbering. Show both versions side by side in the question text. Options: **the skill's version**, **the second model's version**, and "Other" for the user's own wording. Recommended first, marked `(Recommended)`, only when one version is clearly closer to the user's earlier answers.
- Ask the difference questions one per call, never bundled. Rollback and clarification work as in the interview.
- Nothing the user did not choose or answer goes into the final text. A remark the user dismisses ("Other": ignore) is logged and left out.
- If there are no differences, say so in one line and go to "Output".

The version choices are logged like interview questions (`Q<n>: <difference>` → chosen version).

## Output

Write `biz-analysis/analysis.md` from the final merged version. It is short and concrete, three sections only, in this order and with these headings:

````markdown
# Analysis: <task name>

## Problem
What hurts, for whom, and how it works and is handled today. A few sentences.

## Decisions
- **[scope]** <decision> - <reason>. Rejected: <alternative, if any>. (Q<n>)
- **[out of scope]** <decision> - <reason>. (Q<n>)
- **[trade-off]** <what was chosen over what> - <reason>. (Q<n>)
- **[assumption]** <assumption> (Q<n>)
- **[risk]** <risk> - <what is agreed about it>. (Q<n>)

## Edge cases
- <situation> -> <agreed behavior> (Q<n>)
````

Rules:

- Tags are exactly `scope`, `out of scope`, `trade-off`, `assumption`, `risk`. Every item names its source `(Q<n>)`, an active `Q` from the log; never a superseded one.
- No open questions: the interview closes them. No technical content: no stack, libraries, files or code.
- An area answered `n/a` produces no item.
- If `analysis.md` already exists, overwrite it only after the final version is ready, never earlier.
- After writing, add the log row `plan saved` with the path.

### Closing

End with a 3-5 line summary (the task folder, how many decisions and edge cases, which differences from the second model were taken) and a ready-to-paste snippet in a code block:

```text
/ai-flow:planning .ai-flow/tasks/<NN-name>/biz-analysis/analysis.md
```

Do not start planning or implementing.

### Writes

The skill writes only the task folder under `.ai-flow/tasks/`, `biz-analysis/log.md` and `biz-analysis/analysis.md`. No code, no other files, no commits, no pushes.
