# 05 — Skill `planning` (technical analysis by interview, repo scan, second-model plan)

Source: docs/IDEA.md (stage "3. Analiza techniczna", section "Zasada pytań", section "Dokumentacja projektu"), docs/workflow/files.md, docs/workflow/skills.md, docs/workflow/cycle.md, skills/biz-analysis/SKILL.md (the pattern this skill follows), specs/03-biz-analysis-skill.md, skills/commit-pr/SKILL.md (reads `tech-analysis/plan.md`: title and `issue:` line), skills/docs/SKILL.md (names of the `.ai-flow/docs/` files), assets/skills/lean-planning/SKILL.md (reference for the independent-subagent pattern and plan content)

## Goal
Add a plugin skill `skills/planning/SKILL.md`, stage 3 of the work cycle. It takes the business analysis of a task and works on the technical side only: how the repo works today, what has to be added or changed, edge cases and problems, risks, tests. It interviews the user one question at a time with the same numbered log and rollback as `biz-analysis`, has a second model write an independent plan, compares the two with the user and saves one compact `tech-analysis/plan.md` that `implementation` and `commit-pr` read later. It follows the project's `.ai-flow/docs/` (architecture, code quality, deploy).

## Behavior
- Invoked as `/ai-workflow:planning <path to analysis.md, task folder path or description>`.
- **Parameter.**
  - Path to `biz-analysis/analysis.md`, or to an existing `.ai-flow/tasks/NN-name` folder (the skill takes `biz-analysis/analysis.md` from it) = plan that task. A `tech-analysis/log.md` already in the folder means resume (see "Existing log").
  - Plain description text = a new task without business analysis: the skill creates the task folder the way `biz-analysis` does (one control question: next free `NN` + slug, "Other" for own name) and plans from the description. The description is kept in the log as a plain row `task description`.
  - No parameter: list the tasks that have `biz-analysis/analysis.md` and ask which one (highest number first, marked `(Recommended)`, "Other" for a path or a description). Nothing to list: ask one `AskUserQuestion` what the task is about and treat the answer as a description.
  - A task folder with no `analysis.md` and no description in the log: say so and point to `/ai-workflow:biz-analysis`, or ask for a description; never guess.
- **Language.** Taken from `analysis.md` (or from the description). No language question. Section headings, file names and `Q<n>` stay in English.
- **Reads.** `analysis.md`; `design/` of the task if it exists (mocks, as input only); everything in `.ai-flow/docs/` that exists; the repo itself in the repo scan. It does not read the plans or analyses of other tasks.
- **Docs check.** If `architecture.md`, `code-quality.md` or `deploy.md` is missing in `.ai-flow/docs/`, the skill names the missing files and asks one control question once: continue without them (log row `docs missing: <list>`) or stop with the proposal `/ai-workflow:docs <mode>`. A greenfield project with no docs is not blocked. What the docs say is never asked of the user again; deviations from them must be stated explicitly in the plan.
- **Repo scan (before any question about the task).** After the task folder, the existing-log check and the docs check, the skill learns how the repo works from the technical side. It reads `README`, `CLAUDE.md`, `.ai-flow/docs/`, `docs/`, `specs/` and the code (may use an `Explore` agent), focused on what the task touches: structure and modules, patterns to follow, entry points, data and contracts, tests, config. It shows a summary of about 5-10 lines (how it is built today, what the task touches, what already exists that can be reused) and asks one control question: confirm / correct (same loop as `biz-analysis`). Greenfield (no code): log `no repo to scan` and go on. The scan repeats on resume. It is not a deliverable: not saved to a file; what matters goes into `## Approach` and the questions. One plain log row `repo scan done, summary confirmed`. The confirmed summary goes to the second model.
- **Interview rules.** As in `biz-analysis`: `AskUserQuestion` only, one question per call, 2-4 options, recommended first marked `(Recommended)`, never guess, never ask what `analysis.md`, the docs, the repo scan or the user's earlier answers already settle. Technical content only: it does not reopen the business decisions of `analysis.md`.
- **Mandatory areas**, in this order, each deepened until nothing is vague, `n/a` (one log row) instead of skipping:
  1. **Approach and fit**: how the task is solved in this repo and how it fits `architecture.md`, `code-quality.md` and existing patterns; alternatives considered; docs that the change makes stale (these are listed as docs to update).
  2. **Changes**: modules and files to add or change, data, contracts, dependencies, configuration, migrations, deploy and rollout (per `deploy.md`).
  3. **Edge cases and problems**: technical failure modes, concurrency, backward compatibility, performance, security, anything that can go wrong in this repo.
  4. **Risks and trade-offs.**
  5. **Tests**: what tests are written together with the code (unit, contract and similar), where they live. Heavy checks (e2e, full builds, timing) are left to the `test` stage and only noted.
- **Challenge.** Only when the skill sees a real problem (a simpler or better technical way, answers that contradict each other, a conflict with a docs rule): a pointed question with the concrete alternative and a `keep as is` option. A deviation from a docs rule the user keeps is recorded in the plan as `deviation`.
- **Conflict with the business analysis.** If it turns out that a decision in `analysis.md` is technically impossible or disproportionately costly, the skill does not ask for a workaround: it states which point of `analysis.md` is the problem and why, logs the plain row `stopped: conflict with analysis (<point>)`, writes no plan and points to `/ai-workflow:biz-analysis` with the task folder. A later run resumes the interview from the log.
- **Clarification, numbering, log, rollback, resume.** As in `biz-analysis`: `tech-analysis/log.md` (standard table, Stage = `tech-analysis`), interview questions and the version choices after the comparison are `Q<n>`, control questions and events are plain rows, each row written right after the answer, rollback with `cofnij do Qn` / `zmień Qn` in "Other" (one mode, `superseded by rollback to Qn`, re-asked under the next free number, drafts invalidated), existing log: resume / restart / abort.
- **Close gate.** When every area is closed: one control question `Write the plan` / `Keep asking`. Nothing is drafted before the user confirms.
- **Second model.** After the gate, one control question picks the model: sonnet (Recommended), opus, haiku. The skill spawns a fresh `general-purpose` agent (never a fork) with that model. It gets verbatim: the task description or `analysis.md`, the confirmed repo summary, the active Q&A (no superseded rows), the target `plan.md` format, and the paths of the docs. Unlike in `biz-analysis` it reads the docs and the repo itself and does not see the skill's draft. It returns a full independent plan in the target format plus critical remarks (what makes no sense, a better approach, edge cases and risks the Q&A missed, docs rules the plan would break). It does not talk to the user. In parallel the main agent writes its own draft from the same material.
- **Comparison.** As in `biz-analysis`: identical points merged silently; every difference (a decision, step, edge case, risk, test, or a remark not covered by the Q&A) is one numbered `Q<n>` question showing both versions: the skill's, the second model's, "Other". A difference that is a checkable fact about the repo or the docs is checked by the skill in the files first and, if settled, taken without asking. Nothing the user did not choose goes into the plan; dismissed remarks are logged and left out.
- **Output.** `tech-analysis/plan.md`, compact, in this order:
  - `# <task title>` (H1; `commit-pr` writes the `issue: #<n> <url>` line right under it).
  - `## Goal` — 1-3 sentences, what the technical work achieves.
  - `## Approach` — tagged items `decision`, `fit`, `deviation`, `trade-off`, `docs to update`, each with reason, rejected alternative if any, and `(Q<n>)`.
  - `## Steps` — numbered atomic checkbox lines `N. [ ] ...`, each with files and what goes in them; ordered so dependencies come first; tests as steps next to the code they test; all boxes unchecked (`implementation` ticks them). Steps that are production actions (hosted deploys, secrets, migrations on a live database) are not steps for Claude: they go to `Done when` as user actions.
  - `## Edge cases and risks` — `situation -> handling (Q<n>)` and `**[risk]** risk - mitigation (Q<n>)`.
  - `## Tests` — which tests, where, tied to steps; heavy checks marked `for the test stage`.
  - `## Done when` — checkable outcomes and any user actions.
  No open questions, no timeline. Every item cites an active `Q<n>` or a point of `analysis.md`. An existing `plan.md` is overwritten only after the final version is ready.
- **Ends** with a 3-5 line summary and a snippet: `/ai-workflow:implementation .ai-flow/tasks/<NN-name>/tech-analysis/plan.md`. Does not start implementing.
- **Writes** only: the task folder (when created for a description), `tech-analysis/log.md`, `tech-analysis/plan.md`. No code, no other files (never `analysis.md`), no commits, no issue (`commit-pr` creates it).

## Steps
1. [x] Create `skills/planning/SKILL.md` with frontmatter (`name: planning`, description with triggers: "plan", "technical analysis", "analiza techniczna", "planning", `/ai-workflow:planning`) and an intro: technical only, one question per call, follows `.ai-flow/docs/`, writes only the task folder.
2. [x] Add "Parameter and task folder": the four parameter cases (analysis path, task folder, description, none), language rule, creation of `tech-analysis/`, rows `task folder created` and `task description`, the missing-analysis case.
3. [x] Add "Existing log": resume / restart / abort for `tech-analysis/log.md`, same semantics as in `biz-analysis`.
4. [x] Add "Inputs and docs check": what is read (`analysis.md`, `design/`, `.ai-flow/docs/`), the missing-docs control question with the `docs missing: <list>` row, deviations stated in the plan.
5. [x] Add "Repo scan": sources, technical 5-10 line summary, confirm/correct loop, greenfield skip, repeat on resume, not saved, one plain log row, summary passed to the second model.
6. [x] Add "Interview": rules, the five mandatory areas with `n/a` rule, challenge rule with `deviation`, conflict-with-analysis stop (log row and pointer to `biz-analysis`), clarification.
7. [x] Add "Log and numbering" and "Rollback", copied in substance from `biz-analysis` with Stage = `tech-analysis` and the right file names; each rule appears once.
8. [x] Add "Close gate and second model": gate question, model question (sonnet first), fresh `general-purpose` agent prompt (inputs, repo and docs read by the agent itself, no sight of the skill draft, no user contact, returns plan + critical remarks), parallel own draft.
9. [x] Add "Comparison": identical points merged, fact differences settled by reading files, each judgment difference one numbered `Q<n>` with both versions, nothing unchosen enters the plan.
10. [x] Add "Output": the exact `plan.md` skeleton, tags, `N. [ ]` step rule, production-actions rule, overwrite rule, closing summary and the `/ai-workflow:implementation` snippet, the write-only-listed-files rule.
11. [x] Update docs: `docs/workflow/skills.md` (`planning` state `exists`, Reads `analysis.md`, `design/`, `.ai-flow/docs/`, the repo, Writes `tech-analysis/plan.md`, `log.md`), `docs/IDEA.md` stage 3 (repo scan first, numbered log with rollback, independent plan from a second model, comparison, snippet; skills tree/state line), `README.md` (skills table row `planning` as `exists`, status line, repo layout if needed), `docs/workflow/cycle.md` legend if it lists existing skills.
12. [x] Read `skills/planning/SKILL.md` once for ambiguity: every written file is named, every control question is listed, each rule appears once, `plan.md` skeleton matches what `commit-pr` expects (H1 title, `issue:` line under it, `N. [ ]` steps).

## Done when
- `skills/planning/SKILL.md` exists with valid frontmatter and all sections from steps 2-10.
- In a repo with code the first thing after the task folder, the existing-log check and the docs check is the repo scan: a technical summary is shown and confirmed before the first question, and the log has one `repo scan done, summary confirmed` row (no Q number).
- A run on an `analysis.md` produces exactly `.ai-flow/tasks/<NN-name>/tech-analysis/log.md` and `plan.md`, nothing else changed.
- Every technical question and version choice has a `Q<n>` row in `log.md`; after `zmień Q3` the rows from Q3 on read `superseded by rollback to Q3` and are not cited in `plan.md`.
- A decision of `analysis.md` that is technically impossible stops the run with the `stopped: conflict with analysis` row, no plan and the pointer to `biz-analysis`.
- `plan.md` has only Goal, Approach, Steps, Edge cases and risks, Tests, Done when, with unchecked `N. [ ]` steps and `(Q<n>)` sources, and is readable by `commit-pr` (title, `issue:` line placement).
- `docs/workflow/skills.md`, `docs/IDEA.md`, `README.md` (and `cycle.md` if needed) match the skill. No other file changed.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-03 | spec | Decision: model follows `biz-analysis`: numbered `Q<n>` log, rollback, resume/restart/abort, clarification, close gate | user: "podobny do biz-analysis", "pytanie tak samo zadawane question by question"; default chosen by planning, not asked per mechanism |
| 2026-12-03 | spec | Decision: second model writes an independent plan, then comparison per difference | user chose "Niezależny plan" |
| 2026-12-03 | spec | Decision: repo scan first, summary confirmed by the user, not saved, passed to the second model | user chose "Tak, ze streszczeniem do potwierdzenia" |
| 2026-12-03 | spec | Decision: missing `architecture.md` / `code-quality.md` / `deploy.md`: warn and ask once (continue or stop with `/ai-workflow:docs`) | user chose "Ostrzeżenie i pytanie" |
| 2026-12-03 | spec | Decision: parameter: analysis path, task folder, or plain description (new task without biz analysis) | user chose "brak analizy = opis tekstowy" |
| 2026-12-03 | spec | Decision: `plan.md` sections: Goal, Approach, Steps, Edge cases and risks, Tests, Done when | user chose the compact format |
| 2026-12-03 | spec | Decision: mandatory areas: approach and fit, changes (incl. deploy and migrations), edge cases and problems, risks and trade-offs, tests | user chose "Pięć obszarów, bez osobnego deploy" |
| 2026-12-03 | spec | Decision: Tests: tests written with the code are plan steps; heavy checks left to the `test` stage | user chose "Plan = testy do napisania w implementacji" |
| 2026-12-03 | spec | Decision: second model asked every run, sonnet first; it reads the repo and docs itself and does not see the skill draft | user chose "sonnet pierwszy; subagent czyta repo i docs sam" |
| 2026-12-03 | spec | Decision: technically impossible decision in `analysis.md`: stop, point to `biz-analysis`, no plan, `analysis.md` untouched | user chose "Stop i powrót do biz-analysis" |
| 2026-12-03 | spec | Decision: log Stage = `tech-analysis` (folder name), closing snippet = `/ai-workflow:implementation <plan.md>`, skill path `skills/planning/SKILL.md`, spec number 05 | default chosen by planning, not asked |
| 2026-12-03 | spec | Decision: `planning` does not create the GitHub issue; `commit-pr` does | default from specs/04; not asked |
| 2026-12-03 | spec | GitHub issue created | issue: #13 https://github.com/makuchpatryk/ai-flow/issues/13 |
| 2026-12-03 | implementation | Decision: workspace: feature branch | `feature/05-planning-skill` from `main` HEAD |
| 2026-12-03 | implementation | Decision: stops: only something comes up | |
| 2026-12-03 | implementation | Step 1 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 2 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 3 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 4 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 5 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 6 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 7 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 8 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 9 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 10 done | skills/planning/SKILL.md |
| 2026-12-03 | implementation | Step 11 done | docs/workflow/skills.md, docs/IDEA.md, README.md, docs/workflow/cycle.md |
| 2026-12-03 | implementation | Step 12 done: read for ambiguity; written files named, control questions listed, `plan.md` skeleton matches commit-pr (H1 title, `issue:` under it, `N. [ ]` steps) | skills/planning/SKILL.md |
