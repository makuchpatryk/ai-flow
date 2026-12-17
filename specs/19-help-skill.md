# 19 — `help` helper skill: what each skill does, how to use it, the flow and where files go

Source: docs/IDEA.md (sections "Skille pomocnicze", "Instalacja i komendy"), docs/workflow/cycle.md, docs/workflow/files.md, docs/workflow/skills.md, README.md (table "Skills"), skills/checks/SKILL.md and skills/docs-check/SKILL.md (helper-skill layout), specs/17-docs-check-skill.md (layout only, not edited)

## Goal
Add a helper skill `help` so the user can see from one command what every skill does, how to call it, what the work flow is and where the files land. No argument prints everything; an argument prints only that part. The skill only prints.

## Behavior
- **Helper skill, not a stage.** `/ai-flow:help [skill | flow | files]`. Not numbered, no task folder, no `log.md`, **writes no file at all**, asks no question, changes nothing, runs nothing. Works without `.ai-flow/` in the project (it describes the framework, not the project state).
- **Content is read at run time** (user decision), never copied into `help`, so a new skill shows up without editing `help`:
  - skill list and order: the folders `../*/SKILL.md` next to the skill itself; stage order and optional stages from `../../docs/workflow/cycle.md`;
  - the one-line summary and the command of each skill: the "Skills" table in `../../README.md`;
  - reads and writes of each skill: the table in `../../docs/workflow/skills.md`;
  - the file tree: `../../docs/workflow/files.md`;
  - the card of one skill: its own `SKILL.md` (intro, "Invoked as" line, "Parameter" section, the questions it asks, the files it writes).
  A source file that is missing is named in one line and that part is skipped; nothing is invented from memory.
- **No argument = everything**, in this order: (1) the flow as a text list of stages (number, name, skill, `optional` where marked) with the fix loop (review, test and security send findings to `planning`, `planning` writes a fix plan, `implement` executes it); (2) the skills table: command, one-line summary, kind (`stage N` or `helper`); (3) where files go: the `.ai-flow/` tree with the stage folders and which skill writes what; (4) one closing line: `/ai-flow:help <skill | flow | files>` for details.
- **Argument** (one value, optional):
  - a skill name (`planning`, `commit-pr`, with or without the `ai-flow:` prefix or a leading `/`) = the card of that skill: what it does, command and arguments, when to run it (stage or helper, what comes before and after), what it asks first, what it reads, which files it writes with full paths (`.ai-flow/tasks/NN-<task>/<stage>/...`), and the next move;
  - `flow` = only part (1); `files` = only part (3);
  - anything else = one line `unknown: <arg>` and the list of valid values (all skill names, `flow`, `files`); nothing else is printed.
- **Language.** The output is in the user's language; commands, paths and skill names stay as they are.
- **Docs.** `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/cycle.md` and `README.md` describe the skill and its argument.

## Steps
1. [x] Create `skills/help/SKILL.md`: frontmatter (`name: help`; a `description` with triggers "help", "pomoc", "what does this skill do", "jak używać ai-flow", "flow", `/ai-flow:help`; helper, not a stage; prints only, writes no file, asks nothing); intro; "Parameter" (`[skill | flow | files]`, prefix and slash tolerated, unknown value = `unknown: <arg>` plus the valid list); "Sources" (the run-time sources above with relative paths, missing source = one line and skip, never invented); "Overview" (no argument: the four parts in order and their format); "Skill card" (the fields above, built from that skill's `SKILL.md`); "Flow" and "Files" (single-topic output); "Boundaries" (no question, no file, no code change, no run; language of the user).
2. [x] `docs/IDEA.md`: in "Skille pomocnicze" add a `help` bullet (`/ai-flow:help [skill | flow | files]`: bez argumentu wypisuje flow, listę skilli i gdzie lądują pliki; argument zawęża wynik do jednego skilla, samego flow albo samych plików; treść czyta z SKILL.md, README i `docs/workflow/` w czasie działania; nic nie zapisuje i o nic nie pyta); in "Instalacja i komendy" add `help` to the "Stan dziś" list and to the `skills/` tree.
3. [x] `docs/workflow/skills.md`: add a `help` row to the table (state `exists (helper, not a stage)`; reads: `skills/*/SKILL.md`, `README.md`, `docs/workflow/cycle.md`, `skills.md`, `files.md`; writes: nothing, the result is printed only); add a short paragraph after the `docs-check` one.
4. [x] `README.md`: add a `help` row to the skills table (`/ai-flow:help [skill | flow | files]`), add `help` to the "Status" skills list and to the `skills/` row of "Repo layout".
5. [x] `docs/workflow/cycle.md`, line "Plugin skills that exist for now": add `help` next to `checks` and `docs-check` (helpers, outside the stages).
6. [x] Read all edited files once: `grep -rn -i "ai-flow:help" skills docs README.md` shows the same command form `[skill | flow | files]` everywhere and the same `unknown: <arg>` line; `git diff --stat` shows only the files above plus this spec (all other skills and specs 01-18 unchanged).

## Done when
- `/ai-flow:help` with no argument prints the flow with the fix loop, the skills table (command, summary, stage or helper) and the `.ai-flow/` file tree with who writes what, then the hint line.
- `/ai-flow:help planning` (or any skill name) prints that skill's card with command, arguments, when to run it, what it asks, what it reads, full output paths and the next move.
- `/ai-flow:help flow` prints only the flow; `/ai-flow:help files` prints only the file tree; an unknown argument prints `unknown: <arg>` and the valid values.
- A skill added later appears in the overview and works as an argument without editing `help`.
- The skill asks nothing, writes no file and changes no code; it works in a project without `.ai-flow/`.
- `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/cycle.md` and `README.md` describe the skill. Other skills and specs 01-18 are unchanged.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-17 | spec | Issue: #47 https://github.com/makuchpatryk/ai-flow/issues/47 | PR closes it: `Closes #47` |
| 2026-12-17 | spec | Decision: mechanism | helper skill `help`, `/ai-flow:help` (user chose; not a `commands/` file, not README only) |
| 2026-12-17 | spec | Decision: content source | read at run time from SKILL.md, README, `docs/workflow/` (user chose) |
| 2026-12-17 | spec | Decision: no argument prints everything; an argument narrows to that thing | user said it |
| 2026-12-17 | spec | Decision: arguments | skill name, `flow`, `files` (user chose); unknown = message with valid list |
| 2026-12-17 | spec | Decision: print only, no file, no question, user's language, works without `.ai-flow/` | defaults chosen by planning; not asked |
| 2026-12-17 | implementation | Decision: workspace: feature branch | `feature/19-help-skill` from `main` HEAD |
| 2026-12-17 | implementation | Decision: stops: only when something comes up | |
| 2026-12-17 | implementation | Step 1 done | skills/help/SKILL.md |
| 2026-12-17 | implementation | Steps 2-5 done | docs/IDEA.md, docs/workflow/skills.md, README.md, docs/workflow/cycle.md |
| 2026-12-17 | implementation | Step 6 done: greps consistent, only listed files plus spec changed | |
