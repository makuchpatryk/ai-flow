---
name: help
description: Helper skill, not a stage - prints what the ai-flow skills do, how to call them, the work flow (stages, optional ones, the fix loop) and where the files land under `.ai-flow/`. No argument prints everything; `/ai-flow:help <skill>` prints the card of one skill, `/ai-flow:help flow` only the flow, `/ai-flow:help files` only the file tree. Reads its content at run time from the skills, `README.md` and `docs/workflow/`, so a new skill appears without editing it. Asks nothing, writes no file, changes no code. Use when the user says "help", "pomoc", "what does this skill do", "co robi ten skill", "jak używać ai-flow", "pokaż flow", "gdzie lądują pliki", or runs `/ai-flow:help`.
---

# help - what the skills do, how to use them, the flow and where files go

Helper skill, usable at any time, outside the numbered stages. It prints a reference of the framework: the skills, the work flow and the file layout. Output is printed only. Nothing else happens.

Invoked as `/ai-flow:help [skill | flow | files]`. The argument is one optional value, see "Parameter".

It **asks no question, writes no file and changes no code**: no report, no log, no task folder. It never commits and runs nothing. It works in a project without `.ai-flow/`, because it describes the framework, not the state of the project. The output is in the user's language; commands, paths and skill names stay as they are.

## Parameter

One optional value. A leading `/` and the `ai-flow:` prefix are ignored (`/ai-flow:planning`, `ai-flow:planning` and `planning` are the same value). Case does not matter.

- **No argument** = the overview, see "Overview".
- **A skill name** = the card of that skill, see "Skill card". Valid names are the folders found under "Sources".
- **`flow`** = only the flow, part 1 of the overview.
- **`files`** = only the file tree, part 3 of the overview.
- **Anything else** = print exactly one line `unknown: <arg>`, then the valid values (every skill name, `flow`, `files`). Print nothing else.

## Sources

Everything is read at run time, never copied from memory. Paths are relative to this skill's folder (`skills/help/`):

| Need | Source |
| --- | --- |
| skill list | the folders `../*/SKILL.md`, this skill included |
| stage order, optional stages, the fix loop | `../../docs/workflow/cycle.md` |
| command and one-line summary of each skill | the "Skills" table in `../../README.md` |
| what each skill reads and writes | the table in `../../docs/workflow/skills.md` |
| the file tree | `../../docs/workflow/files.md` |
| the card of one skill | that skill's own `../<skill>/SKILL.md` |

A skill folder with no row in the README table: use the `description` from its frontmatter as the summary and `/ai-flow:<name>` as the command. A source file that is missing: say so in one line (`missing: <path>`), skip only that part and keep the rest. Never fill a gap with guesses.

## Overview

No argument. Print four parts, in this order, as short text (no long prose):

1. **Flow.** The stages in order, each as `N. <name> - /ai-flow:<skill>`, with `(optional)` where `cycle.md` marks the stage as optional. Then the fix loop in two or three lines: review, test and security send their findings to `planning`; `planning` writes a fix plan (`fix-<sources>-<n>.md`); `implement` executes it. Say that every new task starts with business analysis.
2. **Skills.** A table: command, one-line summary, kind (`stage N` or `helper`). Stages first in flow order (`init` and `docs-init` as setup), helpers after. Summaries are shortened from the README table to one line each.
3. **Where files go.** The `.ai-flow/` tree from `files.md` (`docs/`, `internal-state/`, `tasks/NN-<task>/` with its stage folders), each line with the skill that writes it. Say that a stage folder appears when the stage starts and holds the main file and a `log.md`. Note that helpers write no file.
4. **Hint.** One closing line: `/ai-flow:help <skill | flow | files>` for details.

## Skill card

Built from that skill's own `SKILL.md` plus its row in `skills.md` and the README table. Print these fields, in this order, each one or two lines:

- **What it does**: the intro of the skill.
- **Command**: the `Invoked as` line, with every argument and what it means (from its "Parameter" section).
- **Kind and when to run**: stage N or helper; what comes before it and after it in the flow, or "any time" for helpers. For a helper with a restriction (for example `checkers` while `implement` runs), say it.
- **What it asks**: the start questions and the kind of questions it asks, as the skill states them; "nothing" when it asks none.
- **Reads**: from the `skills.md` row.
- **Writes**: the files with full paths, `.ai-flow/tasks/NN-<task>/<stage>/<file>` for stage files; "nothing (printed only)" for helpers that write no file.
- **Next move**: the command that normally follows, from the flow (`cycle.md`), or `none` when the skill has no fixed follower.

A field the skill does not state: print `not stated` for it, never guess.

## Flow and files

- `flow` prints part 1 of the overview and nothing else.
- `files` prints part 3 of the overview and nothing else.

## Boundaries

- Reads only the sources above and the skill being described. Never reads the user's code or `.ai-flow/tasks/`.
- Asks no question, writes no file, creates no folder, edits no code or docs, runs nothing, commits nothing.
- Does not run or recommend a stage on its own; the closing hint line is the only suggestion, and for a card the `Next move` field.
