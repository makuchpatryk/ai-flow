# Open test

A practical task that checks whether the user can work in this repo. The user answers on their own before seeing any solution.

## Entry conditions

The user asks for an open test or accepts it in the stage menu. Repository Knowledge exists and the relevant files are fresh (re-read them first).

## Required context

The topic or area, depth reached, `progress.yaml`, the repo's conventions (from [testing-analysis](../references/testing-analysis.md) and the code the task touches), the working language.

## Task types

- design a new feature: where and how to add it, which files change;
- name the files needed for a described change;
- trace a request or event through the code;
- find a bug in a described symptom (or in a small piece of real code);
- point out architectural problems in an area;
- propose an implementation that follows the conventions of the repo.

Each task is built from real code. Before asking, write down privately the reference solution with `path:line` evidence, so grading is grounded.

## Steps

1. Pick one task type and area (prefer weak areas). State the task as plain text, with the context needed and no hints that give the solution away.
2. **Wait.** The user answers in their own words. No solution, no hints unless asked; a hint is a smaller nudge, never the answer.
3. **Grade** against the reference on five criteria, each `good`, `partial` or `missing` with a one-line reason: understanding of the architecture; accuracy of the files named; understanding of the flow; fit with the repo's conventions; handling of edge cases.
4. **Feedback**: what was right, what was missed, why, with source references.
5. **Example solution** after grading: the files, the order of changes, a short sketch in the repo's style. It is explanation only; no file is edited. A request to really implement it points to `/ai-flow:planning`.
6. Offer next steps via `AskUserQuestion`: `Another task`, `Back to learning`, `Stop`.

## Output

Task text, then (after the answer) the grade table, feedback and example solution.

## Persistence

The active test lives in `session-checkpoint.yaml` under `open_test`, separate from navigation. After grading, update `progress.yaml`: result per criterion, the topic, weak areas. Nothing goes into Repository Knowledge.

## Exit conditions

The user stops or returns to learning. Clear `open_test` in the checkpoint.
