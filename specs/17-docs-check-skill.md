# 17 — `docs-check` helper skill: check changes against `.ai-flow/docs`

Source: GitHub issue #42, docs/IDEA.md (section "Skille pomocnicze", section "Instalacja i komendy"), docs/workflow/skills.md, docs/workflow/cycle.md, README.md, skills/checks/SKILL.md (helper-skill layout), skills/review/SKILL.md (sections "Parameter", "Where the code is", "Inputs and docs"; layout only, not edited), specs/16 (history only, not edited)

## Goal
Add a helper skill `docs-check` that checks whether changed code matches the project's `.ai-flow/docs/` (architecture, code-quality, deploy, git-rules). It runs at any time, outside any stage. Default scope: the uncommitted changes; the user can pass another scope. It only reports.

## Behavior
- **Helper skill, not a stage.** `/ai-flow:docs-check [scope]`. Not numbered, no task folder, no `log.md`, **writes no file at all** (user decision: print only). Never edits code or docs, never commits, never runs anything that deploys.
- **Scope argument** (one value, optional). Resolved once, then shown in one line (type, workspace, file count) before the check starts; no confirmation question. Resolution order:
  1. a task folder `.ai-flow/tasks/NN-name/` = the **uncommitted changes in that task's workspace** (user decision), workspace from `Decision: workspace` in its `implement/log.md` (worktree: `git -C <path>`; feature or current branch: the current checkout; no log or row: the current directory);
  2. an existing path or glob = exactly those files, read in full (not only their diff);
  3. a git range (`main..HEAD`), a single commit (`HEAD~3` means that commit) or a branch name = the files and hunks of that range, plus its commits for the git-rules check; a branch = the commits `<default branch>..<branch>`;
  4. no argument = uncommitted: `git status --short` plus `git diff` (staged, modified, untracked).
  Not checked in any scope: `.ai-flow/`, `.claude/worktrees/`, lockfiles, build output, generated files, vendored code. A path that exists wins over a ref of the same name. Neither a path nor a ref: say so and stop. Nothing in scope (clean tree): say so and stop. No `.ai-flow/`: say so, point to `/ai-flow:init` and stop.
- **Docs.** Reads every file in `.ai-flow/docs/` that exists. Missing `architecture.md`, `code-quality.md`, `deploy.md` or `git-rules.md` is reported once, in one line, with `/ai-flow:docs <mode>` as the fix; the skill checks against the docs that exist and never falls back to default rules. `git-rules.md` is used only for commit scopes (range, commit, branch). If no doc exists at all: say so and stop.
- **What it checks.** Each changed file and hunk (with the neighbouring code it needs) against the rules of the docs: placement and layering (architecture), style, tests and single sources of truth (code-quality), config, migrations and rollout (deploy), and for commit scopes the commit message format and branch name (git-rules). Done by the main thread in one pass, no subagents (user decision). A rule the docs state is never asked of the user.
- **No questions after the scope.** A case where the rule is ambiguous or the code cannot show whether it breaks it goes in an `Unsure` list with the rule and a short why; nothing is asked and nothing is skipped silently (user decision).
- **Result (printed only).** The scope line, then mismatches grouped by doc, each: `file:line`, the doc and the rule it breaks (quoted or named by heading), a short why. Commit mismatches use `<hash>` instead of `file:line`. Then the `Unsure` list, then one line `docs-check: <n> mismatches, <n> unsure` (or `docs-check: no mismatches`), then the missing-docs line when any. A mismatch carries no fix snippet. Fixing goes through `/ai-flow:planning` then `/ai-flow:implement`, or the user says what to do.
- **Docs and README.** `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/cycle.md` and `README.md` describe the skill and its scope argument.

## Steps
1. [x] Create `skills/docs-check/SKILL.md`: frontmatter (`name: docs-check`; a `description` with triggers "docs-check", "check against docs", "sprawdź zgodność z docs", `/ai-flow:docs-check`; helper, not a stage; never edits code, writes no file); intro; "Parameter" (the four scope forms in the resolution order above, path-wins-over-ref, the not-checked list, stop cases); "Scope line" (shown once, no confirmation); "Docs" (read all existing, missing ones named once with `/ai-flow:docs <mode>`, no default rules, `git-rules.md` only for commit scopes, stop when none exist); "Checking" (areas per doc, main thread, hunks plus neighbouring code); "Unsure" (no questions, listed); "Result" (block format with `file:line` or `<hash>`, the summary line, missing-docs line); "Boundaries" (no fixing, no files, no commit; point to `planning` → `implement`).
2. [x] `docs/IDEA.md`: in "Skille pomocnicze" add a `docs-check` bullet (`/ai-flow:docs-check [zakres]`: domyślnie niezacommitowane zmiany, zakres to folder zadania, ścieżka lub glob, zakres commitów, commit albo branch; sprawdza zmiany z `.ai-flow/docs/`, wynik to lista niezgodności z `file:line` i złamaną regułą oraz lista `Unsure`; brak docs jest nazwany, nie zgadywany; nic nie zapisuje, nie naprawia i nie pyta po ustaleniu zakresu); in "Instalacja i komendy" add `docs-check` to the "Stan dziś" list and to the `skills/` tree.
3. [x] `docs/workflow/skills.md`: add a `docs-check` row to the table (state `exists (helper, not a stage)`; reads: the scope (uncommitted changes, task workspace, paths, commit range), `.ai-flow/docs/` (all files), `implement/log.md` for a task scope; writes: nothing, the result is printed only); add a paragraph after the `checks` one.
4. [x] `README.md`: add a `docs-check` row to the skills table (`/ai-flow:docs-check [task folder | path | range | commit | branch]`), add `docs-check` to the "Status" skills list and to the `skills/` row of "Repo layout".
5. [x] `docs/workflow/cycle.md`, line with "Plugin skills that exist for now": add `docs-check` next to `checks` (helper, outside the stages).
6. [x] Read all edited files once: `grep -rn -i "docs-check" skills docs README.md` shows the same name, the same scope forms and the same result lines (`docs-check: <n> mismatches, <n> unsure`, `docs-check: no mismatches`, `Unsure`); `git diff --stat` shows only the files above plus this spec (all other skills and specs 01-16 unchanged).

## Done when
- `/ai-flow:docs-check` with no argument checks the uncommitted changes (staged, modified, untracked) against `.ai-flow/docs/` and prints mismatches with `file:line`, the broken doc and rule, and a short why.
- A task folder, a path or glob, a range, a commit or a branch checks exactly that scope; the scope line is printed before the check; a clean tree, a bad argument or a missing `.ai-flow/` stops with a message.
- Missing docs are named once with `/ai-flow:docs <mode>`; no default rules are used; `git-rules.md` is applied only to commit scopes.
- Unclear cases appear in `Unsure`; no question is asked after the scope.
- Nothing in the repo is changed or written by the skill.
- `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/cycle.md` and `README.md` describe the skill. Other skills and specs 01-16 are unchanged.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-17 | spec | Issue: #42 https://github.com/makuchpatryk/ai-flow/issues/42 | PR closes it: `Closes #42` |
| 2026-12-17 | spec | Decision: skill name | `docs-check` (user chose) |
| 2026-12-17 | spec | Decision: report file | print only, no file (user chose; issue allowed an optional report in the task folder) |
| 2026-12-17 | spec | Decision: task-folder scope | uncommitted changes in the task's workspace (user chose) |
| 2026-12-17 | spec | Decision: execution | main thread, no subagents (user chose) |
| 2026-12-17 | spec | Decision: ambiguous rules | listed under `Unsure`, no questions (user chose) |
| 2026-12-17 | spec | Decision: scope line shown, no confirmation; path wins over ref; `.ai-flow/` and generated files excluded; `git-rules.md` only for commit scopes | defaults chosen by planning; not asked |
| 2026-12-17 | spec | Decision: no new GitHub issue; #42 already exists | default chosen by planning; not asked |
| 2026-12-17 | implementation | Decision: workspace: feature branch | `feature/17-docs-check-skill` from `main` HEAD |
| 2026-12-17 | implementation | Decision: stops: only when something comes up | |
| 2026-12-17 | implementation | Step 1 done | skills/docs-check/SKILL.md |
| 2026-12-17 | implementation | Steps 2-5 done | docs/IDEA.md, docs/workflow/skills.md, README.md, docs/workflow/cycle.md |
| 2026-12-17 | implementation | Step 6 done: greps consistent, only listed files plus spec changed | |
