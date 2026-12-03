# 06 — Skill `implementation` (steps from plan, tests, review or security, with rollback log)

Source: docs/IDEA.md (stage "4. Implementacja", section "Zasada pytań", section "Dokumentacja projektu"), docs/workflow/files.md, docs/workflow/skills.md, docs/workflow/cycle.md, skills/planning/SKILL.md (pattern: parameter, log, numbering, rollback, `plan.md` skeleton the skill ticks), skills/commit-pr/SKILL.md (reads `git-rules.md`, who commits), specs/05-planning-skill.md, assets/skills/lean-implement/SKILL.md (reference: workspace, checks, resume, Headroom baseline and report)

## Goal
Add a plugin skill `skills/implementation/SKILL.md`, stage 4 of the work cycle. It turns a list of checkbox steps into code, one step at a time: from the technical plan, a test plan, review comments, a security report, or a plain description. It asks where to work, which checks to run and how often to stop, logs every step with a rollback point, and ends with a Headroom savings report and snippets for the next stages. It never commits, merges or pushes.

## Behavior
- Invoked as `/ai-workflow:implementation <path to a file with checkboxes, task folder path or description>`.
- **Parameter.**
  - Path to a markdown file with `[ ]` items inside `.ai-flow/tasks/NN-name/` (`tech-analysis/plan.md`, `tests/tests.md`, `review/review.md`, `security/security.md`, or any other file with checkbox items) = implement the unticked items of that file. Items are numbered or bulleted `[ ]` lines; the file is the source.
  - Path to a task folder = the skill lists the files above that exist and have unticked items and asks one control question which one (`tech-analysis/plan.md` first, marked `(Recommended)`, unless a later-stage file with unticked items exists: then that one first, because it is the return loop; "Other" for a path).
  - Plain description = ad hoc work. The skill creates the task folder the way `planning` does (one control question: next free `NN` + slug, "Other" for own name), writes the description as a row `task description` in `implementation/log.md` and splits it into steps (see "Steps from a description"). If the user gave no folder and the repo has no `.ai-flow/`, say so and point to `/ai-workflow:init`.
  - No parameter: list task folders that have a source file with unticked items (highest number first, `(Recommended)` on the first) and ask which one; nothing to list: ask what to build and treat the answer as a description.
  - A source file with no unticked items: say so and stop.
- **Language.** The language of the source file (or description). No language question. File names and `S<n>` stay in English.
- **Steps from a description.** The skill proposes 2-8 atomic steps (files and what goes in them), shows them and asks one control question: `Use these steps` / `Change` (Other). The accepted list is written to the log as plain rows `step list` (one per step); ticks for these steps live in the log only (no source file exists). Never starts before the list is confirmed.
- **Reads.** The source file; the rest of the task folder (`biz-analysis/analysis.md`, `tech-analysis/plan.md`) as context; every file in `.ai-flow/docs/` that exists (`architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md`, any other), read in full before the first edit; the code the steps touch. Missing docs: say which, continue, never ask what the docs would answer.
- **Docs are binding.** Each change goes where `architecture.md` says it belongs and follows `code-quality.md` (style, tests, single sources of truth) and `deploy.md` (config, migrations, rollout: what Claude may run and what is a user action). If a step contradicts a docs rule, the skill stops and asks (`S<n> blocked: <rule>`); a deviation the user keeps is logged as `deviation`. After the work, a docs section the change made stale is updated and listed in the summary.
- **Start questions**, in this order, one `AskUserQuestion` each, before any edit:
  1. **Workspace.** `Feature branch` / `Worktree` / `Current branch <real name>`. Branch name and worktree path come from `.ai-flow/docs/git-rules.md`; if the file is missing, default `feature/<NN-name>` and `.claude/worktrees/<NN-name>`, with a log row `git-rules missing, defaults used` and a pointer to `/ai-workflow:docs git-rules`. New branch and worktree are created from the current `HEAD`. In worktree mode the skill works only inside the worktree and copies the task folder files it needs (source file and `implementation/log.md`) there. Not a git repo: say so, work in place, no snapshots (see rollback), suggest `git init`. Pre-existing uncommitted files in the working tree are noted before the first edit and never touched, never reverted by rollback and left out of the changed-files list.
  2. **Stops.** `Only when something comes up (Recommended)` / `After every step`.
  3. **Checks** (multi select, none valid): `Tests`, `Lint`, `Types`. Then, if any is chosen, one more question: `After every step, scoped to the step (Recommended)` / `Only once at the end`.
  - **Check commands.** From `.ai-flow/docs/code-quality.md`; if it names none, from the repo (`Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml` and similar); if none found, one question for the command ("Other") or skip that check with a log row `check skipped: <name>, no command`. Never invents or installs a tool.
  - Answers are logged as rows `Decision: workspace: ...`, `Decision: stops: ...`, `Decision: checks: ...`.
- **Headroom baseline.** Right after the start answers: load `mcp__headroom__headroom_stats` through `ToolSearch` (`select:mcp__headroom__headroom_stats`), call it and keep requests, lifetime tokens saved, compression savings and cache savings. If the tool is missing or errors, note `headroom: unavailable` and go on; never block on it. Fresh baseline on every run (resume included): the report covers this run only.
- **Step loop.** The source file is the truth: do exactly what a step says, full content, no stubs, only files the step names (plus docs the change makes stale, listed in the summary). For each step `S<n>` (next free number across the whole log):
  1. Row `S<n> started` in the log.
  2. Snapshot before editing: `git stash create` (changes neither tree nor branch) and keep the SHA; nothing to snapshot when the tree is clean (record `HEAD`).
  3. Implement; match existing style; write the tests the step names together with the code.
  4. Run the selected checks when the mode is "after every step", scoped to the step. A failing check in code this step wrote: fix it. Do not tick a step whose selected checks fail; stop and report if it cannot be fixed.
  5. Tick the item in its source file (`[ ]` -> `[x]`; for a description, in the log) and write the row `S<n> done`: step text, files created and changed, snapshot SHA, check results, deviation or follow-up.
  6. Short summary, 1-2 lines. In `After every step` mode ask one question: `Continue with step N+1 (Recommended)` / `Stop here` / "Other" for a question, a change or `cofnij do S<m>`. In `Only when something comes up` mode go straight to the next step.
  - **Stop and ask** (both modes) when: a step is unclear, the source file and the repo or docs disagree, a decision is needed that the source does not settle (options in `AskUserQuestion`, one per call), a check fails and cannot be fixed, or the step needs something outside its listed files. The row is `S<n> blocked: <why>`; resume after the answer. Never guess on public contracts, data, permissions, new dependencies or anything that changes who can do what.
  - A step that is a production action (hosted deploy, secrets, live migration) is never run: it goes to the final list of user actions.
- **Log and rollback.** `implementation/log.md` (standard log table, Stage = `implementation`). Step rows are `S<n>`; start answers and other events are plain rows. Each row is written right after the event. The log is cumulative across sessions and rounds (a review round continues the numbering).
  - **Rollback.** In "Other" of the continue question or any time the user says `cofnij do S<n>` / `zmień S<n>`: the skill lists the steps after `S<n>` with their files, asks one confirmation question, then restores the tracked files of those steps from the snapshot taken before `S<n+1>` (`git restore --source=<sha> -- <files>`), deletes files they created, unticks their items in the source file and marks their rows `superseded by rollback to S<n>`. Steps are redone under the next free number. Files outside those steps, pre-existing uncommitted work and the log itself are never touched. No snapshot (not a git repo, or the snapshot object is gone): the skill says so, lists the files and leaves the revert to the user.
  - **Resume.** A log with `S<n> started` and no `done` = a session stopped mid-step: read the files the log names and finish from what is there, never rewrite from scratch. The last ticked steps are verified (named files exist and contain the change); a ticked step not in the tree is unticked and redone. The workspace comes from the log (`Decision: workspace`); stops and checks are asked again with the earlier answer as `(Recommended)`; the baseline is taken again. Tell the user in 2-3 lines where it continues.
- **Finish.** After the last step (or when stopped): run the checks that are set for "once at the end" and, if the user chose checks, a final full run; then print:
  - **Summary**: 3-5 lines, steps done / left, workspace and branch, files changed (excluding pre-existing), docs edited, check results, user actions (production actions skipped), `Done when` items of the source met or not.
  - **Headroom**: diff of the stats against the baseline: API requests, tokens saved, compression savings, cache savings and their sum as the estimated money saved, in dollars as the tool reports them. Numbers only as printed by the tool, never estimated; tool or baseline missing = `Headroom: unavailable (<reason>)`. Report only: never calls `headroom_compress` or `headroom_retrieve`. The block is also written as a plain row `headroom` in the log.
  - **Next steps** as ready-to-run snippets, with the task folder as the argument: `/ai-workflow:review <task folder>`, `/ai-workflow:test <task folder>` (optional), `/ai-workflow:security <task folder>` (when needed), `/ai-workflow:commit-pr <task folder>`. Steps left: print only the resume snippet `/ai-workflow:implementation <source file>`. Skills not built yet are marked `planned`.
- **Never** commits, merges, pushes, switches or removes branches or worktrees, or runs anything that deploys. Commits are left to `commit-pr`.
- **Writes** only: code and tests the steps name, the ticks in the source file, `implementation/log.md`, docs the change makes stale, the task folder (when created for a description). Nothing else.

## Steps
1. [x] Create `skills/implementation/SKILL.md` with frontmatter (`name: implementation`, description with triggers: "implement", "implementation", "implementacja", "start coding", `/ai-workflow:implementation`) and an intro: executes checkbox steps, one question per call, never commits, writes only listed files.
2. [x] Add "Parameter and task folder": the five parameter cases, empty-source case, language rule, steps-from-a-description flow with the confirmed `step list` rows, creation of the task folder for a description.
3. [x] Add "Inputs and docs": what is read (source file, task folder context, all of `.ai-flow/docs/` incl. architecture, code-quality, deploy, git-rules), missing-docs rule, docs-are-binding rule (stop on contradiction, `deviation` row, stale docs updated).
4. [x] Add "Start questions": workspace (with `git-rules.md` source and defaults, worktree and non-git rules, pre-existing files), stops, checks and when to run them, check-command lookup order, the three `Decision:` rows.
5. [x] Add "Headroom baseline": tool loading through `ToolSearch`, numbers kept, unavailable rule, fresh baseline each run.
6. [x] Add "Step loop": `S<n>` numbering, started row, `git stash create` snapshot, implement and tests, scoped checks, tick, done row content, summary and the continue question per stops mode, stop-and-ask list with `blocked` row, production-action rule.
7. [x] Add "Log and rollback": log table layout, cumulative numbering, `cofnij do S<n>` / `zmień S<n>` procedure with confirmation, restore from snapshot, untick, `superseded by rollback to S<n>`, no-snapshot case, resume rules.
8. [x] Add "Finish": the end-of-run checks, summary content, Headroom block (tokens, requests, money, the `headroom` log row), next-step snippets, resume snippet when steps are left, never-list, writes-only list.
9. [x] Update docs: `docs/workflow/skills.md` (`implementation` state `exists`; Reads source file with checkboxes, task folder, `.ai-flow/docs/`, code; Writes code, ticks in the source file, `implementation/log.md`; fix the diagram edges so return loops tick files of review/tests/security), `docs/IDEA.md` stage 4 (inputs, three start questions, step summaries, `S<n>` log with rollback, Headroom report, snippets; skills line), `README.md` (skills table row `implementation` as `exists`, planned-row, status line), `docs/workflow/cycle.md` legend, `docs/workflow/files.md` comment on `implementation/log.md` if it needs the rollback note.
10. [x] Read `skills/implementation/SKILL.md` once for ambiguity: every written file is named, every question is listed, each rule appears once, the plan skeleton ticks (`N. [ ]`) match `planning`, the snippets match the skill names in `docs/workflow/skills.md`.

## Done when
- `skills/implementation/SKILL.md` exists with valid frontmatter and all sections from steps 2-8.
- The skill reads all of `.ai-flow/docs/` before the first edit and stops on a step that contradicts a docs rule.
- A run on `tech-analysis/plan.md` asks workspace, stops and checks (and when to run them) before the first edit, and writes only code named by the steps, ticks in `plan.md` and `implementation/log.md`.
- Every step has `S<n> started` and `S<n> done` rows with files and snapshot SHA; after `cofnij do S3` the later rows read `superseded by rollback to S3`, their files are restored and their items unticked, pre-existing uncommitted files are untouched.
- The same skill accepts `tests.md`, `review.md`, `security.md`, a task folder and a plain description.
- In `After every step` mode there is a summary and a continue question after each step; in the other mode it stops only on the listed reasons.
- The end shows the summary, the Headroom block (or `unavailable`) and the next-step snippets; no commit, merge or push happened.
- `docs/workflow/skills.md`, `docs/IDEA.md`, `README.md` (and `cycle.md`, `files.md` if needed) match the skill. No other file changed.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-03 | spec | Decision: skill is the plugin skill `skills/implementation/SKILL.md` (`/ai-workflow:implementation`), spec number 06 | from user's request "skill implement" and the stage-4 tree in docs/IDEA.md; not asked |
| 2026-12-03 | spec | Decision: inputs: plan, tests, review, security or a plain description; start questions on workspace, checks, stop mode; step-by-step with summary and continue question; log in `implementation/log.md`; end with next-step snippets and Headroom report | stated by user in the request |
| 2026-12-03 | spec | Decision: rollback: log with `S<n>` rows and file lists, skill restores on `cofnij do S<n>` after confirmation, no commits | user chose "Log + lista plików, cofa skill"; snapshot via `git stash create` chosen by planning, not asked |
| 2026-12-03 | spec | Decision: input = any markdown file with `[ ]` items, ticks in that file; description ticks in the log | user chose "Dowolny plik z checkboxami" |
| 2026-12-03 | spec | Decision: checks (tests, lint, types) and when to run them (each step scoped / once at the end) asked at start | user chose "Pytaj na starcie" |
| 2026-12-03 | spec | Decision: check commands: `code-quality.md`, then the repo, then one question or skip with a log row | user chose "docs, potem repo, potem pytanie" |
| 2026-12-03 | spec | Decision: branch name and worktree path from `git-rules.md`; missing file = defaults `feature/<NN-name>`, `.claude/worktrees/<NN-name>` with a log row | user chose "git-rules.md, brak = domyślne" |
| 2026-12-03 | spec | Decision: resume: workspace from the log, stops and checks asked again, fresh Headroom baseline | user chose "Workspace z logu, reszta od nowa" |
| 2026-12-03 | spec | Decision: Headroom report: block with requests, tokens and money from `headroom_stats` diff, as in `lean-implement`, `unavailable` when missing | default from assets/skills/lean-implement; user asked for tokens and potential money; not asked |
| 2026-12-03 | spec | Decision: skill reads all of `.ai-flow/docs/` (architecture, code-quality, deploy, git-rules, others) before editing and treats them as binding | user: "skill ma czytac docs ... code quality architecture deploy etc"; read as the project's `.ai-flow/docs/`, not this repo's `docs/workflow` |
| 2026-12-03 | spec | Decision: step ids `S<n>` cumulative across rounds; log Stage = `implementation`; skill never commits (`commit-pr` does) | default by planning; not asked |
| 2026-12-03 | spec | GitHub issue created | issue: #15 https://github.com/makuchpatryk/ai-flow/issues/15 |
| 2026-12-03 | implementation | Decision: workspace: feature branch | `feature/06-implementation-skill` from `main` HEAD |
| 2026-12-03 | implementation | Decision: stops: only when something comes up | |
| 2026-12-03 | implementation | Step 1 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 2 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 3 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 4 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 5 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 6 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 7 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 8 done | skills/implementation/SKILL.md |
| 2026-12-03 | implementation | Step 9 done | docs/workflow/skills.md, docs/IDEA.md, README.md, docs/workflow/cycle.md, docs/workflow/files.md |
| 2026-12-03 | implementation | Step 10 done: read for ambiguity; fixed worktree log copy and pre-existing exemption, all files named, questions listed, snippets match skills.md | skills/implementation/SKILL.md |
