# Close gate, second model and comparison

Shared by `biz-analysis` and `planning`. Read it when every mandatory area of the interview is closed. The skill's column of this table fills the parameters.

| Parameter | `biz-analysis` | `planning` |
| --- | --- | --- |
| Gate option | **Write the analysis** | **Write the plan** |
| Model options, recommended first | **haiku (Recommended)**, **sonnet**, **opus**, **Skip** | **sonnet (Recommended)**, **opus**, **haiku**, **Skip** (fix plan: see `references/fix-plan.md`) |
| Output file | `biz-analysis/analysis.md` | `tech-analysis/plan.md` (fix plan: the fix file) |
| Task input | the task description | the task description, or the content of `analysis.md` |
| Scan summary | the confirmed app summary | the confirmed repo summary and the list of files the scan read (`files:` of [the scan cache](scan-cache.md), or the files the scan read when there is no cache) |
| Extra input | none | the accepted conflicts, every `conflict accepted: <point>` row, as given input that the second model must not reopen; the paths of the files in `.ai-flow/docs/` that exist, and of `design/` if it exists |
| Instructions | write a full analysis in that format from this material only; add a list of critical remarks (what makes no sense, a better alternative, edge cases the Q&A missed); business content only, no technical content; use only the material given | read the docs and the files of the scan list; explore the repo yourself only for what the list does not cover; write a full independent plan in that format from this material; add a list of critical remarks (what makes no sense, a better approach, edge cases and risks the Q&A missed, docs rules the plan would break); do not write or change any file |
| Must not receive | any other file | the other task folders |
| Extra comparison rules | none | **Accepted conflicts** (`conflict accepted` rows) are settled: a critical remark that only repeats one is dropped without a question. **Checkable facts**: a difference that is a verifiable fact about the repo or the docs (a file that exists or not, what a docs rule says) is checked by the skill in the files first; if that settles it, take the correct side without asking and log nothing extra. |

## Close gate

When every mandatory area is closed, ask one control question (not numbered): **<gate option> (Recommended)** / **Keep asking**. Rollback via "Other" still works. Nothing is drafted or written before the user confirms. On "Keep asking", go back to the interview.

## Model choice

After the gate, ask one control question (not numbered) for the model of the second draft, with the model options of the table. Log it as a plain row `second model run` with the chosen model. **Skip** means no second draft and no comparison: log the plain row `second model run: skipped`, write the final text from the main draft only and go to the skill's "Output". The depth does not change this question or its recommended option.

## Two drafts, in parallel

Run both in the same step, without either seeing the other's output. After **Skip**, only the main agent writes its draft.

**Second model.** Spawn a fresh agent with the Agent tool: `subagent_type: "general-purpose"` (never a fork) and `model` set to the chosen model. Give it, verbatim in the prompt:

- the task input,
- the scan summary (omit the line if the scan was skipped),
- the active Q&A, every `Q<n>` row that is not superseded, as question and answer,
- the extra input,
- the depth (`deep` or `light`): the draft is written at that depth,
- the target format: the exact skeleton of the output file from the skill's "Output",
- the instructions of the table, plus: do not talk to the user and do not ask questions.

It must not receive superseded rows, the skill's own draft or what the table lists under "Must not receive".

**Main agent.** Writes its own draft in the same format from the same material.

Wait for both. A rollback after this point discards both drafts (see [rollback](rollback.md)).

## Comparison

Compare the skill's draft with the second model's draft and its critical remarks. Skipped after **Skip**.

- **Identical points** (same decision, step, edge case, risk or test, same wording of the problem) are merged without asking.
- The extra comparison rules of the table apply before any question.
- **Every other difference** (a decision, step, edge case, risk or test present in one draft and missing or different in the other, and every critical remark not already covered by the Q&A) gets one numbered `Q<n>` question, continuing the numbering. Show both versions side by side in the question text. Options: **the skill's version**, **the second model's version**, and "Other" for the user's own wording. Recommended first, marked `(Recommended)`, only when one version is clearly closer to the user's earlier answers.
- Ask the difference questions one per call, never bundled. Rollback and clarification work as in the interview.
- Nothing the user did not choose or answer goes into the final text. A remark the user dismisses ("Other": ignore) is logged and left out.
- If there are no differences, say so in one line and go to the skill's "Output".

The version choices are logged like interview questions (`Q<n>: <difference>` -> chosen version).
