---
name: init
description: Create the `.ai-flow/` skeleton in a project - `docs/`, `features/` and `INDEX.md` - and add one pointer to `INDEX.md` in the project's `CLAUDE.md`. Use when the user says "init", "initialize ai-flow", "create .ai-flow", "start framework in project", or runs `/ai-workflow:init`.
---

# init - `.ai-flow/` skeleton

Creates the skeleton of the framework in the user's project: the `.ai-flow/` folder with `docs/`, `features/` and `INDEX.md`, and one pointer to `INDEX.md` in `CLAUDE.md`. The skill creates the skeleton only. It does not write the project documents (`/ai-workflow:docs` does that), no code, no commits.

Invoked as `/ai-workflow:init`, no arguments. Meant to be run once per project.

## Guard

Before anything else, check whether `.ai-flow/INDEX.md` exists in the project root.

- It exists: say the project is already initialized, write nothing and stop. Do not ask an overwrite or merge question.
- It does not exist: go on with the language question.

## Language

The only question of a run is the language of the descriptive text. Ask it with one `AskUserQuestion`: 2-4 options, the language the user writes in first and marked `(Recommended)`, English among them if it is not first, and "Other" allowed for any language not listed.

The answer applies to the descriptive text of `.ai-flow/INDEX.md` and of the `CLAUDE.md` section. File names, folder names and section headings stay in English.

No other interview. The skill does not scan the project's code and does not ask what it could know.

## Folders

Create two folders in the project root, each with an empty `.gitkeep` so git tracks it:

- `.ai-flow/docs/.gitkeep`
- `.ai-flow/features/.gitkeep`

`docs/` is filled later by `/ai-workflow:docs`. `features/` stays empty: no README, no task list.

## INDEX.md

Write `.ai-flow/INDEX.md` from the fixed skeleton below. Headings, file names and link targets stay as written; the descriptive sentences and role lines are written in the language chosen in the language question (the text below is the English wording).

````markdown
# AI Flow

This folder holds the AI Flow data of the project: its documents and its tasks. Read this index before work; it links to everything below `.ai-flow/`.

## Docs

`docs/` holds the project documents. `/ai-workflow:docs` creates them; a missing file means it was not created yet.

- [docs/architecture.md](docs/architecture.md) - layers, stack, dependency rules
- [docs/code-quality.md](docs/code-quality.md) - principles, style, tests, review checklist
- [docs/deploy.md](docs/deploy.md) - environments, release steps, secret names, rollback
- [docs/git-rules.md](docs/git-rules.md) - commits, pull requests, worktrees and branches

## Features

`features/` holds all tasks of the project, written out in order. See [features/](features/).
````

Rules for the skeleton:

- No exists/missing markers next to the doc links. Markers would go stale as soon as `docs` writes a file.
- No status markers and no task format. The file format and naming of a task are not defined yet; do not describe them.
- Add nothing else: no extra sections, no list of tasks, no skills list.

## CLAUDE.md

Add the pointer to `CLAUDE.md` in the project root.

- `CLAUDE.md` does not exist: create it with only the section below.
- `CLAUDE.md` exists: append the section at the end. Never touch, reorder or reformat existing content.
- `CLAUDE.md` already links `.ai-flow/INDEX.md`: add nothing.

The section, with the descriptive text in the chosen language (English wording shown):

````markdown
## AI Flow

- [.ai-flow/INDEX.md](.ai-flow/INDEX.md) - read it before work
````

`CLAUDE.md` links only to `INDEX.md`. `INDEX.md` links to everything below `.ai-flow/`. Do not add links to the docs or to `features/` in `CLAUDE.md`.

## Writing rules

The skill writes only these files:

- `.ai-flow/docs/.gitkeep`
- `.ai-flow/features/.gitkeep`
- `.ai-flow/INDEX.md`
- `CLAUDE.md`

No code, no commits, no pushes, no other files.

## Closing summary

After writing, print a 3-5 line summary in the chosen language: what was created, what was appended to `CLAUDE.md` (or that it was created, or that the link was already there), the language used, and the next move: `/ai-workflow:docs`.
