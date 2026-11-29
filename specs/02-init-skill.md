# 02 — Skill `init` (szkielet `.ai-flow`, INDEX.md, odnośnik w CLAUDE.md)

Source: docs/IDEA.md (sekcje "Dokumentacja projektu", "Instalacja i komendy"), skills/docs/SKILL.md (styl skilla, reguły języka i istniejących plików), specs/01-docs-skill.md

## Goal
Add a plugin skill `skills/init/SKILL.md` run once at the start of using the framework in a project. It creates the `.ai-flow/` folder with `docs/`, `tasks/` and `INDEX.md`, and adds one pointer to `INDEX.md` in the project's `CLAUDE.md`. It brings back the `init` skill that spec 01 dropped, with a narrower job: it creates the skeleton only, `docs` still writes the documents.

## Behavior
- Invoked as `/ai-workflow:init`, no arguments. Meant to be run once per project.
- Guard: if `.ai-flow/INDEX.md` already exists, say the project is already initialized, write nothing and stop. No overwrite/merge question.
- The only question of a run is the language of the descriptive text (one `AskUserQuestion`, 2-4 options, language the user writes in first and marked `(Recommended)`, English among them, "Other" allowed). File names, folder names and section headings stay in English. No other interview; the skill does not scan the project's code.
- Creates `.ai-flow/docs/` and `.ai-flow/tasks/`, each with an empty `.gitkeep`.
- Creates `.ai-flow/INDEX.md` from a fixed skeleton:
  - `# AI Flow` + one or two sentences: what `.ai-flow/` is.
  - `## Docs` - one sentence saying `docs/` holds the project documents and that `/ai-workflow:docs` creates them (a missing file means it was not created yet); then four links, each with a one-line role: `docs/architecture.md` (layers, stack, dependency rules), `docs/code-quality.md` (principles, style, tests, review checklist), `docs/deploy.md` (environments, release steps, secret names, rollback), `docs/git-rules.md` (commits, pull requests, worktrees and branches). No exists/missing markers.
  - `## Tasks` - one sentence: `tasks/` holds all tasks of the project, one numbered folder per task, and a link to `tasks/`. The file format and naming of a task are not defined yet and are not described.
- `CLAUDE.md` in the project root: if missing, create it; if present, append at the end, never touching existing content. The added section is `## AI Flow` with one bullet: a link to `.ai-flow/INDEX.md` and the rule "read it before work". If `CLAUDE.md` already links `.ai-flow/INDEX.md`, add nothing. `CLAUDE.md` links only to `INDEX.md`; `INDEX.md` links to everything below `.ai-flow/`.
- Writes only: `.ai-flow/docs/.gitkeep`, `.ai-flow/tasks/.gitkeep`, `.ai-flow/INDEX.md`, `CLAUDE.md`. No code, no commits, no other files.
- Ends with a 3-5 line summary: what was created or appended, the language used, and the next move `/ai-workflow:docs`.

## Steps
1. [x] Create `skills/init/SKILL.md` with frontmatter (`name: init`, description with triggers: "init", "initialize ai-flow", "create .ai-flow", "start framework in project", `/ai-workflow:init`) and the intro stating the skill creates the skeleton only and runs once.
2. [x] In the same file add the guard and the language question: `.ai-flow/INDEX.md` exists → stop with a message; otherwise one language question, answer applies to `INDEX.md` and the `CLAUDE.md` section.
3. [x] Add the folder creation step: `.ai-flow/docs/.gitkeep` and `.ai-flow/tasks/.gitkeep`.
4. [x] Add the `INDEX.md` skeleton: title, `## Docs` with the four links and roles, `## Tasks` with the one-sentence description and the link, as in Behavior. State there are no status markers and no task format yet.
5. [x] Add the `CLAUDE.md` step: create if missing, append `## AI Flow` with the link to `.ai-flow/INDEX.md` and "read it before work", skip if the link is already there, never edit existing content.
6. [x] Add the closing summary and the write-only-listed-files rule (no code, no commits, no other files).
7. [x] Update `docs/IDEA.md`: put `init/` back in the `skills/` tree, add `.ai-flow/INDEX.md` and `.ai-flow/tasks/` to the project tree, and make step 3 of the install list `/ai-workflow:init` followed by `/ai-workflow:docs`. Keep the note that `CLAUDE.md` holds only a pointer.
8. [x] Read `skills/init/SKILL.md` once for ambiguity: every file it writes is named, every question is listed, nothing is asked that the skill could know.

## Done when
- `skills/init/SKILL.md` exists with valid frontmatter, the guard, the single language question, the folder step, the `INDEX.md` skeleton and the `CLAUDE.md` step.
- Running it in an empty project would produce exactly: `.ai-flow/docs/.gitkeep`, `.ai-flow/tasks/.gitkeep`, `.ai-flow/INDEX.md`, and a `CLAUDE.md` whose only content is the `## AI Flow` pointer.
- Running it a second time changes nothing.
- `docs/IDEA.md` matches the new skill list and project tree. No other file in the repo changed by this spec's implementation.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-11-29 | spec | Decision: skill name: `init` | `/ai-workflow:init`; spec 01 had dropped `init`, this one brings it back with a narrower job |
| 2026-11-29 | spec | Decision: `features/` after init: empty folder with `.gitkeep` | no README, no task list |
| 2026-11-29 | spec | Decision: language and interview: one language question, no other interview | |
| 2026-11-29 | spec | Decision: task format in `features/`: not defined now | user: "ustalimy później"; INDEX.md says only that the folder holds all tasks in order |
| 2026-11-29 | spec | Decision: `CLAUDE.md` pointer: create file if missing, append section at the end | |
| 2026-11-29 | spec | Decision: pointer target: only `.ai-flow/INDEX.md`; INDEX links to the rest | user: "tylko na index.md a index na resztę pod folderów" |
| 2026-11-29 | spec | Decision: re-run: `init` runs once; existing `INDEX.md` = stop, no changes | user: "init się odpala tylko raz" |
| 2026-11-29 | spec | Decision: INDEX.md links to the four docs with a role each, no exists/missing markers; a missing file means "not created yet, skip it" | confirmed by user after the dead-link question; markers would go stale after `docs` |
| 2026-11-29 | spec | Decision: `docs/` created with `.gitkeep` like `features/` | default chosen by planning, not asked |
| 2026-11-29 | spec | Decision: IDEA.md update included as step 7 | default chosen by planning, not asked |
| 2026-11-29 | spec | GitHub issue created | issue: #3 https://github.com/makuchpatryk/ai-flow/issues/3 |
| 2026-11-29 | implementation | Decision: workspace: feature branch | `feature/02-init-skill` from `main` HEAD |
| 2026-11-29 | implementation | Step 1 done | skills/init/SKILL.md |
| 2026-11-29 | implementation | Step 2 done | skills/init/SKILL.md |
| 2026-11-29 | implementation | Step 3 done | skills/init/SKILL.md |
| 2026-11-29 | implementation | Step 4 done | skills/init/SKILL.md |
| 2026-11-29 | implementation | Step 5 done | skills/init/SKILL.md |
| 2026-11-29 | implementation | Step 6 done | skills/init/SKILL.md |
| 2026-11-29 | implementation | Step 7 done | docs/IDEA.md |
| 2026-11-29 | implementation | Step 8 done: read for ambiguity, every written file named, one question, nothing asked that is knowable | skills/init/SKILL.md |
| 2026-11-29 | implementation | Extra, asked by user outside the spec steps: `docs` skill proposes `init` first when `.ai-flow/INDEX.md` is missing (new "Init check" section) | skills/docs/SKILL.md |
| 2026-11-29 | rework | Decision: `features/` renamed `tasks/` (one numbered folder per task; stage folders and logs per docs/ARTIFACTS.md); `## Features` in INDEX.md now `## Tasks` | skills/init/SKILL.md, docs/IDEA.md |
