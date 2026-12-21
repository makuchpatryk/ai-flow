---
name: ai-flow-planning
description: Plan a piece of work on the ai-flow framework repo itself. Takes a task or an existing spec in `specs/`, interviews the user with AskUserQuestion, one question per call, until nothing is unclear, then writes or updates `specs/NN-<name>.md`. Triggers on "plan X", "ai-flow-planning", "spec out", or a `specs/` path. Never writes code.
---

Answer in the user's language.

## Rules

- Ask only with `AskUserQuestion`, **one question per call**, never bundled. Give 2-4 concrete options, recommended first, marked `(Recommended)`.
- Never guess. Never ask what `../../../docs/IDEA.md`, the specs or the repo already answer.
- Change nothing except the spec file (and, only if the user agrees in step 5, a GitHub issue).

## Workflow

1. **Read.** Read the argument (a task description or a `specs/` path), `../../../docs/IDEA.md`, the related specs in `specs/` and the sources they name.
2. **Interview.** Ask question after question until everything is clear. Keep going as long as any real doubt remains. Stop when you could do every step without guessing.
3. **Write.** Update the given spec, or create `specs/NN-<name>.md` with the next free number. Use the format below.
4. **Summarize.** Show a 3-5 line summary and apply any changes the user asks for.
5. **Offer a GitHub issue.** Always, as the last question: ask with `AskUserQuestion` whether to also create a GitHub issue from the plan. Options: `Yes, create issue (Recommended)`, `No`.
   - Yes: `gh issue create --title "<spec title>" --body-file <tmp file>`. Body = Goal, Behavior, Steps (as `- [ ]` checklist) and Done when from the spec, plus a line with the spec path. No Claude attribution. Write the body to the scratchpad, not the repo. Add the returned issue number and URL to the spec's Event log (`issue: #<n>`), so the PR can use `Closes #<n>`.
   - No: do nothing.
   - If `gh` is missing, unauthenticated or the directory is not a GitHub repo, say so and skip.
6. **Hand off.** End with: `**Next move** — /ai-flow-implementation specs/NN-<name>.md`. Do not start implementing.

## Format

````markdown
# NN — <Title>

Source: <files or IDEA.md sections this builds on>

## Goal
1-3 sentences.

## Behavior
- What the result does

## Steps
1. [ ] Atomic, specific step: files and what goes in them

## Done when
- Checkable outcome

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| YYYY-MM-DD | spec | Decision: <question>: <answer> | |
````
