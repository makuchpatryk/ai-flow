---
name: init
description: Create the `.ai-flow/` skeleton in a project - `docs/`, `tasks/`, `internal-state/` and `INDEX.md` - and add one pointer to `INDEX.md` in the project's `CLAUDE.md`. Use when the user says "init", "initialize ai-flow", "create .ai-flow", "start framework in project", or runs `/ai-flow:init`.
---

# init - `.ai-flow/` skeleton

Creates the skeleton of the framework in the user's project: the `.ai-flow/` folder with `docs/`, `tasks/`, `internal-state/` and `INDEX.md`, and one pointer to `INDEX.md` in `CLAUDE.md`. The skill creates the skeleton only. It does not write the project documents (`/ai-flow:docs-init` does that), no code, no commits.

Invoked as `/ai-flow:init`, with an optional language argument, e.g. `/ai-flow:init polish`. Meant to be run once per project.

## Guard

Before anything else, check whether `.ai-flow/INDEX.md` exists in the project root.

- It exists: say the project is already initialized, write nothing and stop. Do not ask an overwrite or merge question.
- It does not exist: go on with the language.

## Language

The language of the descriptive text is English by default. Do not ask which language to use.

Use another language only when the user asks for it: an argument (`/ai-flow:init polish`) or a request in the same message ("init in Polish"). The language the user writes in is not such a request.

No interview at all: the skill asks no question. It does not scan the project's code and does not ask what it could know.

## Folders

Create two folders in the project root, each with an empty `.gitkeep` so git tracks it:

- `.ai-flow/docs/.gitkeep`
- `.ai-flow/tasks/.gitkeep`

`docs/` is filled later by `/ai-flow:docs-init`. `tasks/` stays empty: no README, no task list.

Create one more folder, for the machine state of the framework (locks and similar), git-ignored by its own `.gitignore` so it never reaches a commit:

- `.ai-flow/internal-state/.gitignore` with the lines `*` and `!.gitignore`

The subfolders of `internal-state/` (for example `locks/`) are not created here: git tracks no empty folder, and the stage skills create them when they write state. `INDEX.md` does not link to `internal-state/`: it is not documentation.

## INDEX.md

Write `.ai-flow/INDEX.md` from the fixed skeleton below. Headings, file names and link targets stay as written; the descriptive sentences and role lines are written in the language from the language section (the text below is the English wording).

````markdown
# AI Flow

This folder holds the AI Flow data of the project: its documents and its tasks. Read this index before work; it links to everything below `.ai-flow/`.

## Docs

`docs/` holds the project documents. `/ai-flow:docs-init` creates them; a missing file means it was not created yet.

- [docs/architecture.md](docs/architecture.md) - layers, stack, dependency rules
- [docs/code-quality.md](docs/code-quality.md) - principles, style, tests, review checklist
- [docs/deploy.md](docs/deploy.md) - environments, release steps, secret names, rollback
- [docs/git-rules.md](docs/git-rules.md) - commits, pull requests, worktrees and branches

## Tasks

`tasks/` holds all tasks of the project, one numbered folder per task. See [tasks/](tasks/).
````

Rules for the skeleton:

- No exists/missing markers next to the doc links. Markers would go stale as soon as `docs-init` writes a file.
- No status markers and no description of task files: each stage skill defines its own task files, and the index only links to `tasks/`.
- Add nothing else: no extra sections, no list of tasks, no skills list.

## CLAUDE.md

Add the pointer to `CLAUDE.md` in the project root.

- `CLAUDE.md` does not exist: create it with only the section below.
- `CLAUDE.md` exists: append the section at the end. Never touch, reorder or reformat existing content.
- `CLAUDE.md` already links `.ai-flow/INDEX.md`: add nothing.

The section, with the descriptive text in that language (English wording shown):

````markdown
## AI Flow

- [.ai-flow/INDEX.md](.ai-flow/INDEX.md) - read it before work
````

`CLAUDE.md` links only to `INDEX.md`. `INDEX.md` links to everything below `.ai-flow/`. Do not add links to the docs or to `tasks/` in `CLAUDE.md`.

## Writing rules

The skill writes only these files:

- `.ai-flow/docs/.gitkeep`
- `.ai-flow/tasks/.gitkeep`
- `.ai-flow/internal-state/.gitignore`
- `.ai-flow/INDEX.md`
- `CLAUDE.md`

No code, no commits, no pushes, no other files.

**If a file cannot be written** (for example a Bash `mkdir` or `touch` fails with `Read-only file system`), try that file once with the Write tool, which creates the missing folders. If that fails too, stop writing, say which file failed and why in the closing summary, and ask the user (`AskUserQuestion`) how to go on. Never report the skeleton as created while a file is missing.

## Closing summary

After writing, print a 3-5 line summary in that language: what was created, what was appended to `CLAUDE.md` (or that it was created, or that the link was already there), the language used, and the next move: `/ai-flow:docs-init`.
