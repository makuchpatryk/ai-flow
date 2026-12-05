# 07 — Skill `review` (code review against the task and `.ai-flow/docs/`, fix list for implementation)

Source: docs/IDEA.md (stage "5. Review", section "Zasada pytań", section "Log zdarzeń", section "Dokumentacja projektu"), docs/workflow/files.md, docs/workflow/skills.md, docs/workflow/cycle.md, skills/implementation/SKILL.md (reads `review/review.md` as a checkbox source, `Decision: workspace` row, check-command lookup, task folder creation), skills/planning/SKILL.md (task folder creation, log table, `plan.md` layout), specs/06-implementation-skill.md, assets/skills/lean-review/SKILL.md (reference: scope, docs conformance, severity, evidence and fix per finding, checks question)

## Goal
Add a plugin skill `skills/review/SKILL.md`, stage 5 of the work cycle. It reviews the uncommitted changes (or the files and folders the user names) against the task's assumptions (`plan.md`, `analysis.md`) and the project's `.ai-flow/docs/` (architecture, code-quality, deploy and the rest), asks the user when unsure, and writes a precise report in `review/review.md` with findings split into important, minor and cosmetic. The findings the user picks become `[ ]` items that `implementation` fixes in the return loop. It never edits code.

## Behavior
- Invoked as `/ai-workflow:review [task folder] [paths...]`.
- **Parameter.**
  - Task folder `.ai-flow/tasks/NN-name/` = review that task. Scope: the uncommitted changes in its workspace (see "Where the code is").
  - Paths (files or folders, with or without a task folder) = scope is those paths, read in full, not only their diff.
  - No task folder in the parameter: one control question which task the review belongs to: task folders with `implementation/log.md`, highest number first, the first marked `(Recommended)`, up to two more, plus `New task`. `New task` creates the folder the way `planning` and `implementation` do (one control question: `.ai-flow/tasks/<next free NN>-<slug>/` `(Recommended)`, "Other" for own name; slug from the paths or the changed files), creates `review/`, does not touch `INDEX.md`, and writes the plain rows `task folder created` and `task description` (the user's one-line answer to one question what the change was meant to do, "Other"; option `Skip: review against docs only`).
  - No `.ai-flow/`: say so, point to `/ai-workflow:init` and stop.
  - Nothing in scope (clean tree, no paths): say so and stop.
- **Where the code is.** No question. The skill takes `Decision: workspace` from the task's `implementation/log.md`: worktree = read code and run git there (`git -C <path>`), branch = the current checkout. No log or no row: the current directory. If the recorded branch is not checked out where the skill reads, say so before reviewing. Files listed as pre-existing in `implementation/log.md` are left out of the scope.
- **Language.** The language of `plan.md` (or `analysis.md`, or the task description). No language question. File names, headings, `R<n>` and severity labels stay in English.
- **Existing review.** If `review/review.md` exists: one control question `New round (Recommended)` / `Stop`. A new round is appended to the end of the same file as `## Round <n>`; earlier rounds are never edited. The round first checks the items ticked by `implementation` in earlier rounds: each is `verified` or `not fixed`; a `not fixed` one comes back as a new finding.
- **Reads**, in full, before the first finding: the task folder (`tech-analysis/plan.md` with Goal, Approach, Steps, Done when; `biz-analysis/analysis.md`; `implementation/log.md` for steps, deviations and changed files; earlier rounds of `review.md`); every file in `.ai-flow/docs/` that exists (`architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md`, any other); the files in scope and the neighbouring code they use. Missing docs: name them, add the row `docs missing: <list>`, go on, never ask what the docs would answer. Other tasks are not read.
- **Checks question** at start, one `AskUserQuestion` (multi select, none valid): `Tests`, `Lint`, `Types`. Commands from `code-quality.md`, then the repo (`Makefile`, `package.json`, `composer.json`, `go.mod`, `pyproject.toml` and similar), then one question for the command ("Other") or skip with the row `check skipped: <name>, no command`. Never installs or invents a tool. Run once, in the foreground, from the workspace; a failure is a finding with the exact error and `file:line`. Answer logged as `Decision: checks: ...`.
- **What is checked**, each finding citing its source:
  - **Task fit**: every step of `plan.md` is done as written, `Approach` decisions are followed, `Done when` items are met, nothing outside the plan was added, `deviation` rows in the logs are justified, business decisions of `analysis.md` hold.
  - **Architecture** (`architecture.md`): placement, layers, dependency rules, module boundaries, decisions.
  - **Code quality** (`code-quality.md`): correctness and bugs, edge cases, error handling, single sources of truth, duplication, naming, tests written with the code, cleanup.
  - **Deploy** (`deploy.md`): config, env and secrets, migrations, rollout, backward compatibility.
  - **Other docs rules** (`git-rules.md` and others) and docs left stale by the change.
  - Security basics (secrets in code, unvalidated input, permissions) as part of correctness; the deep check is the `security` stage.
- **Severity.**
  - **Important**: a bug or crash, data loss, a broken docs rule, a plan step not done or done differently, a `Done when` item not met, a failing check, a security hole.
  - **Minor**: maintainability, a missing test, an unhandled edge case, a stale doc, a small deviation from patterns.
  - **Cosmetic**: naming, formatting, comments, ordering.
  Only real findings: no style preferences that no doc or lint rule states, no theoretical cases unlikely in practice.
- **When unsure.** If the skill cannot tell whether something is a finding (intent unclear, the plan and the code disagree and either may be right, a docs rule is ambiguous), it asks one `AskUserQuestion` per doubt with concrete options (`It is a bug` / `Intended` / "Other"), never guesses, and logs the plain row `clarified: <doubt>: <answer>`. An intended deviation from a docs rule is logged as `deviation` and is not a finding.
- **Finding format** in `review.md`, numbered `R<n>` across all rounds, grouped under `### Important`, `### Minor`, `### Cosmetic`:
  - first line: `- [ ] R<n> <title> — <file:line>` (box only if selected, see below),
  - then indented: `Source:` (plan step, `Done when` item, docs file and section, or check), `Issue:`, `Evidence:` (the exact code), `Fix:` (what to change, a snippet when short), `Why:` (risk if ignored).
  Each item must be enough for `implementation` to act on without the chat.
- **Fix list.** After all findings are known, one control question which go to the fix list: `Important only` / `Important + minor (Recommended)` / `All` / "Other" (e.g. `R1 R4`). Selected findings get `[ ]`; the others are written without a box and marked `(not selected)`, so `implementation` skips them. Logged as `Decision: fix list: ...`.
- **Verdict.** Each round starts with `Reviewed <YYYY-MM-DD HH:MM> — scope: <task / paths> — workspace: <branch or worktree> — checks: <list or none>` and ends with `Verdict: approved` (no findings, or none selected) or `Verdict: changes requested (<n> items)`. No findings: `No findings.` and no `R` lines.
- **Log.** `review/log.md`, the standard table (`Date and time | Stage | Event or decision | Result`), Stage = `review`, rows written right after each event. Only the key events: `task folder created`, `task description`, `round <n> started` (scope, workspace), `docs missing`, `Decision: checks`, `check skipped`, check results, `clarified`, `deviation`, `verified R<n>` / `not fixed R<n>`, `findings: <n> important, <n> minor, <n> cosmetic`, `Decision: fix list`, `verdict`. Created with header when the first row is written.
- **Ends** with a 3-5 line summary (scope, counts per severity, selected items, check results, verdict) and a snippet:
  - changes requested: `/ai-workflow:implementation .ai-flow/tasks/<NN-name>/review/review.md`, then `/ai-workflow:review <task folder>` again;
  - approved: `/ai-workflow:test <task folder>` (optional, planned), `/ai-workflow:security <task folder>` (when needed, planned), `/ai-workflow:commit-pr <task folder>`.
  It does not start `implementation`.
- **In worktree mode** `review/review.md` and `review/log.md` are written in the worktree copy of the task folder, next to the `implementation/log.md` that `implementation` keeps there.
- **Never** edits code, tests or docs, commits, pushes, switches or creates branches or worktrees, or runs anything that deploys. No second-model reviewer.
- **Writes** only: `review/review.md`, `review/log.md`, the task folder (when created as `New task`).

## Steps
1. [x] Create `skills/review/SKILL.md` with frontmatter (`name: review`, description with triggers: "review", "code review", "przejrzyj kod", "sprawdź zmiany", `/ai-workflow:review`) and an intro: stage 5, one question per call, reviews against the task and `.ai-flow/docs/`, never edits code, writes only the review folder.
2. [x] Add "Parameter and task folder": task folder, paths, task question with `New task`, new task folder creation and the `task description` question, no `.ai-flow/`, empty scope, language rule.
3. [x] Add "Where the code is": workspace from `Decision: workspace` in `implementation/log.md` without a question, fallback to the current directory, branch mismatch warning, pre-existing files left out, worktree write location.
4. [x] Add "Existing review": new round / stop question, `## Round <n>` appended, earlier rounds untouched, verification of ticked items (`verified` / `not fixed` -> new finding).
5. [x] Add "Inputs and docs": what is read in full (task folder files, all of `.ai-flow/docs/`, scope and neighbouring code), missing-docs rule, no other tasks.
6. [x] Add "Checks": the multi-select question, command lookup order, skip row, single foreground run, failure = finding, `Decision: checks` row.
7. [x] Add "What is checked" and "Severity": the six areas with their sources, the important / minor / cosmetic definitions, the real-findings-only rule.
8. [x] Add "When unsure": one question per doubt, options, `clarified` row, intended deviation logged as `deviation`, not a finding.
9. [x] Add "Report": the exact `review.md` round skeleton (header line, `### Important` / `### Minor` / `### Cosmetic`, `R<n>` item layout with Source, Issue, Evidence, Fix, Why), the fix-list question and the box / `(not selected)` rule, verdict line, `No findings.` case.
10. [x] Add "Log": table layout, Stage = `review`, the list of key event rows, write-after-event rule.
11. [x] Add "Finish": summary content, snippets for changes requested and approved (planned skills marked), never-list, writes-only list.
12. [x] Update docs: `docs/workflow/skills.md` (`review` state `exists`; Reads code changes or paths, task folder incl. `implementation/log.md`, all of `.ai-flow/docs/`; Writes `review/review.md`, `log.md`; a short paragraph like the ones for `implementation`), `docs/IDEA.md` stage 5 (parameter, workspace from the log, checks question, severity groups, questions when unsure, fix list, rounds, snippet; skills state line), `README.md` (skills table row `review` as `exists`, planned row without `review`), `docs/workflow/files.md` comment on `review/review.md` (rounds, `R<n>` items), `docs/workflow/cycle.md` legend if it lists existing skills.
13. [x] Read `skills/review/SKILL.md` once for ambiguity: every written file is named, every question is listed, each rule appears once, the `[ ]` items are readable by `implementation` (bulleted `- [ ]` lines, unselected without a box), snippets match the skill names in `docs/workflow/skills.md`.

## Done when
- `skills/review/SKILL.md` exists with valid frontmatter and all sections from steps 2-11.
- A run with no parameter on a repo with uncommitted changes asks which task, takes the workspace from `implementation/log.md` without asking, asks the checks question, and writes only `review/review.md` and `review/log.md`.
- A run with paths reviews exactly those paths, in full.
- Every finding has `R<n>`, a severity group, Source, Issue, Evidence, Fix and Why; doubts were asked one per call and logged as `clarified`.
- After the fix-list question only the selected findings have `[ ]`; `/ai-workflow:implementation <task>/review/review.md` picks exactly those.
- A second run asks `New round` / `Stop`, appends `## Round 2`, marks earlier ticked items `verified` or `not fixed` and leaves round 1 unchanged.
- No code, test or doc file was edited; no commit, push or branch change happened.
- `docs/workflow/skills.md`, `docs/IDEA.md`, `README.md` (and `files.md`, `cycle.md` if needed) match the skill. No other file changed.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-05 | spec | Decision: skill is the plugin skill `skills/review/SKILL.md` (`/ai-workflow:review`), spec number 07 | from user's request and the stage-5 tree in docs/IDEA.md; not asked |
| 2026-12-05 | spec | Decision: default scope = uncommitted changes, optional paths; checks task fit, code quality, architecture, deploy and docs rules; asks with `AskUserQuestion` when unsure; findings important / minor / cosmetic; report `review/review.md`; key events in `review/log.md`; report is the input of `implementation` | stated by user in the request |
| 2026-12-05 | spec | Decision: path is `.ai-flow/tasks/NN-name/review/review.md` (user wrote `task/<task>`) | `tasks/NN-name` is the layout in docs/workflow/files.md; not asked |
| 2026-12-05 | spec | Decision: task binding: task folder in the parameter, else a question listing tasks with `implementation/log.md` plus `New task` (created like in planning/implementation) | user chose "Parametr + pytanie" |
| 2026-12-05 | spec | Decision: workspace taken from `Decision: workspace` in `implementation/log.md` without asking; no log = current directory | user chose "Z logu, bez pytania" after clarification ("implementation robi inny skill, ona już wie co ma robić") |
| 2026-12-05 | spec | Decision: checks (tests, lint, types) asked at start; failures are findings | user chose "Pytaj na starcie" |
| 2026-12-05 | spec | Decision: all findings written; user picks at the end which get `[ ]` (important / important + minor / all / own list) | user chose "User wybiera na końcu" |
| 2026-12-05 | spec | Decision: existing `review.md`: ask whether to run a new round; a new round is appended as a new section to the same file | user: "pyta czy robić, ale dopisuje do tego review w nowej sekcji" |
| 2026-12-05 | spec | Decision: no second-model reviewer, one pass | user chose "Nie, jeden przebieg" |
| 2026-12-05 | spec | Decision: severity definitions, `R<n>` numbering across rounds, item layout (Source, Issue, Evidence, Fix, Why), verification of ticked items, log Stage = `review`, new task asks for a one-line intent, snippets | default chosen by planning from lean-review and implementation; not asked |
| 2026-12-05 | spec | GitHub issue created | issue: #17 https://github.com/makuchpatryk/ai-flow/issues/17 |
| 2026-12-05 | implementation | Decision: workspace: feature branch | `feature/07-review-skill` from `feature/06-implementation-skill` HEAD |
| 2026-12-05 | implementation | Decision: stops: only when something comes up | |
| 2026-12-05 | implementation | Steps 1-11 done | skills/review/SKILL.md |
| 2026-12-05 | implementation | Step 12 done | docs/workflow/skills.md, docs/IDEA.md, README.md, docs/workflow/files.md, docs/workflow/cycle.md |
| 2026-12-05 | implementation | Step 13 done: read for ambiguity; written files named, questions listed, `- [ ] R<n>` items match what `implementation` reads, snippets match skills.md | skills/review/SKILL.md |
