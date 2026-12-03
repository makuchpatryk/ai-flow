# 03 — Skill `biz-analysis` (business analysis by interview, numbered log, second-model check)

Source: docs/IDEA.md (stage "1. Analiza biznesowa", section "Zasada pytań"), docs/workflow/files.md, docs/workflow/skills.md, skills/docs/SKILL.md (skill style, interview rules), specs/02-init-skill.md, assets/skills/lean-planning/SKILL.md (reference for the independent-subagent pattern)

## Goal
Add a plugin skill `skills/biz-analysis/SKILL.md`, the first stage of every new task. It interviews the user about the business problem only (no technical talk), one question at a time, logs every question and answer with a number so the user can roll back, then has a second model write an independent analysis, compares the two with the user and saves one short `analysis.md` that the later `planning` skill reads.

## Behavior
- Invoked as `/ai-workflow:biz-analysis <description or task folder path>`.
- **Parameter.** Description text = new task. Path to an existing `.ai-flow/tasks/NN-name` folder = resume that task. No parameter: one `AskUserQuestion` asking what the task is about. The language of the description is the language of all questions, `log.md` and `analysis.md`; no language question. Section headings, file names and `Q<n>` stay in English.
- **Reads.** The parameter, the user's answers and, in the app scan below, the project itself. It does not read the analyses of other tasks.
- **App scan (first step, before any question about the task).** The skill first learns how the application works from the business side: what it does, who uses it, the main flows and rules, how it is structured today (areas, modules in business terms) and where the described task fits or what it adds. It reads `README`, `CLAUDE.md`, `.ai-flow/docs/`, `specs/`, `docs/` and the code, the code only to infer features and flows, and may use an `Explore` agent for it. It reports in business language, no stack or code detail. It shows a short summary (about 5-10 lines) and asks one control question: confirm / correct (corrections in "Other"; the skill fixes the summary and shows it again). Greenfield (nothing to describe): the skill logs `no app to scan` and goes straight to the interview. The scan runs once per run (also on resume it is repeated, so the picture matches the repo today). It is not a deliverable: the summary is not saved to a file, `analysis.md` gets no extra section, and what matters for the task enters `## Problem` ("how it works today") and the questions asked. The log gets one plain event row `app scan done, summary confirmed` (no summary text, no `Q`, outside rollback). The confirmed summary is passed to the second model (below).
- **New task folder.** The skill proposes `.ai-flow/tasks/<next free NN>-<slug from the description>/` in one `AskUserQuestion`: the proposal first marked `(Recommended)`, "Other" for the user's own name. Then it creates `biz-analysis/` inside (and `.ai-flow/tasks/` if missing). It does not touch `INDEX.md`.
- **Existing log.** If `biz-analysis/log.md` exists in the chosen task: one question, resume (read the active Q&A from the log, continue numbering), restart (mark every Q `superseded by restart`, start a new session, old rows stay) or abort (write nothing).
- **Interview rules.** `AskUserQuestion` only, one question per call, never bundled, 2-4 concrete options, recommended first marked `(Recommended)`. Never guess, never ask what the user already said or the parameter already answers. Business only: no stack, architecture or code questions.
- **Mandatory areas**, each closed before writing: problem and who has it (incl. how it is handled today), scope and out of scope, edge cases, trade-offs, risks and assumptions. Each area is deepened until nothing is vague; an area with nothing to say is written down as `n/a`, never skipped. There is no mandatory goal/success-criteria area.
- **Challenge.** Only when the skill sees a real problem (the task makes no sense, a simpler or better way exists, answers contradict each other) it asks a pointed question with the concrete alternative and a `keep as is` option. No fixed challenge step and no fixed "alternatives" area.
- **Clarification.** The user can write a question or `explain` in "Other". The skill answers in chat and asks the same question again under the same Q number. The log row of that Q gets a short `Clarification: <what was asked>` note in the Result column. No new number.
- **Numbering.** Business interview questions and the version choices after the second-model comparison are numbered `Q1`, `Q2`, ... in the order asked. Control questions (task folder, resume/restart, app summary confirmation, subagent model, "write the plan?") are logged as plain events without a number and are not part of rollback.
- **Log.** `biz-analysis/log.md`, the standard table `Date and time | Stage | Event or decision | Result`. Stage = `biz-analysis`. A numbered row: Event = `Q5: <question>`, Result = the answer. Each answer is written to the log right after it is given, so an interrupted run can resume. Non-numbered events (folder created, model chosen, subagent run, plan saved) are rows without `Q`.
- **Rollback.** The user types in "Other" at any question e.g. `cofnij do Q5` or `zmień Q5` (one mode): Q5 and every later Q are marked in the Result column `superseded by rollback to Q5`, they stay in the log and no longer count as assumptions. The skill asks that question again under the next free number (Q10, ...). Only if the wording is not clearly a rollback does the skill ask what the user meant. A rollback after the drafts or `analysis.md` exist invalidates them: they are redone after the interview closes again.
- **Close gate.** When every mandatory area is closed, one control question: `Write the plan` / `Keep asking`. Rollback via "Other" still works. Nothing is written before the user confirms.
- **Second model.** After the gate, one control question picks the model (haiku first, marked `(Recommended)`, sonnet, opus). The skill spawns a fresh `general-purpose` agent (not a fork) with that model. It gets only the description, the confirmed app summary and the active Q&A verbatim (no superseded rows, no skill draft) and returns: a full analysis in the target format plus critical remarks (what makes no sense, a better alternative, edge cases the Q&A missed). It does not talk to the user. In parallel the main agent writes its own draft from the same Q&A, without seeing the subagent's output.
- **Comparison.** The skill lists every point where the two drafts or the remarks differ and shows both versions. For each difference one numbered `Q<n>` question: take the skill's version, take the second model's version, or "Other". Identical points are merged without asking. Nothing the user did not choose or answer goes into the final text.
- **Output.** `biz-analysis/analysis.md`, short and concrete, three sections only:
  - `## Problem` — what hurts, for whom, how it is handled now, in a few sentences.
  - `## Decisions` — a list; each item: the decision, the reason, the rejected alternative if any, and the source `(Q<n>)`. Scope, out of scope, trade-offs, assumptions and risks live here as tagged items (`scope`, `out of scope`, `trade-off`, `assumption`, `risk`).
  - `## Edge cases` — a list: situation → agreed behavior `(Q<n>)`.
  No open questions: the interview closes them. No technical content. An existing `analysis.md` is overwritten only after the final version is ready.
- **Ends** with a 3-5 line summary and a ready-to-paste snippet in a code block: `/ai-workflow:planning .ai-flow/tasks/<NN-name>/biz-analysis/analysis.md`.
- Writes only: the task folder, `biz-analysis/log.md`, `biz-analysis/analysis.md`. No code, no other files, no commits.

## Steps
1. [x] Create `skills/biz-analysis/SKILL.md` with frontmatter (`name: biz-analysis`, description with triggers: "biz analysis", "business analysis", "analiza biznesowa", "start new task", `/ai-workflow:biz-analysis`) and an intro: business only, one question per call, writes only the task folder.
2. [x] Add "Parameter and task folder": the three parameter cases, language rule, task folder proposal (next free NN + slug, `(Recommended)` first, "Other" for own name), creation of `biz-analysis/`.
3. [x] Add "Existing log": resume / restart / abort question and what each does to the log.
4. [x] Add "App scan" as the first step after the task folder and the existing-log check: sources read (`README`, `CLAUDE.md`, `.ai-flow/docs/`, `specs/`, `docs/`, code for features and flows only, optional `Explore` agent), business-language summary of 5-10 lines (what the app does, who uses it, main flows and rules, structure today, where the task fits), confirm/correct control question, greenfield skip, repeat on resume, one plain log event, nothing saved to a file, summary passed to the second model.
5. [x] Add "Interview rules" and "Mandatory areas" (five areas, `n/a` rule, business-only rule, challenge rule, clarification rule with same Q number).
6. [x] Add "Log and numbering": table layout, `Q<n>` row format, which questions are numbered, write-after-each-answer, the plain-event rows.
7. [x] Add "Rollback": the `cofnij do Qn` / `zmień Qn` single mode, `superseded by rollback to Qn` marking, renumbering by the next free number, invalidation of drafts and `analysis.md`, the ambiguity question.
8. [x] Add "Close gate and second model": gate question, model question, fresh `general-purpose` agent prompt (inputs: description, confirmed app summary, active Q&A; outputs; no user contact; no sight of the skill draft), parallel own draft.
9. [x] Add "Comparison": list of differences, one numbered question per difference with both versions, merge of identical points, nothing unchosen enters the result.
10. [x] Add "Output": the exact `analysis.md` skeleton (Problem incl. how it works today, Decisions, Edge cases, `(Q<n>)` sources, tags), overwrite rule, closing summary and the `/ai-workflow:planning` snippet, the write-only-listed-files rule.
11. [x] Update `docs/workflow/skills.md` (`biz-analysis` state `exists`, Reads `the user's answers and the project (app scan)`, Writes `analysis.md`, `log.md`) and `docs/IDEA.md` stage 1 (app scan first, numbered log with rollback, second-model check, comparison, snippet). Fix `README.md` skill table state if it lists `biz-analysis` as planned.
12. [x] Read `skills/biz-analysis/SKILL.md` once for ambiguity: every written file is named, every control question is listed, each rule appears once.

## Done when
- `skills/biz-analysis/SKILL.md` exists with valid frontmatter and all sections from steps 2-10.
- In a repo with an existing app the first thing a run does after the task folder is the app scan: a business summary is shown and confirmed before the first question about the task, and the log has one `app scan done, summary confirmed` row (no Q number).
- A run on a new description would produce exactly: `.ai-flow/tasks/<NN-name>/biz-analysis/log.md` and `analysis.md`, nothing else.
- Every business question and version choice has a `Q<n>` row in `log.md`; after `zmień Q3` the rows from Q3 on read `superseded by rollback to Q3` and do not appear in `analysis.md`.
- `analysis.md` has only Problem, Decisions, Edge cases, with `(Q<n>)` sources.
- `docs/workflow/skills.md`, `docs/IDEA.md` (and `README.md` if needed) match the skill. No other file changed.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-02 | spec | Decision: output paths: as in IDEA.md | `.ai-flow/tasks/NN-name/biz-analysis/analysis.md` + `log.md`; user's `biz-analysis.md` wording not used |
| 2026-12-02 | spec | Decision: task folder: skill proposes next number + slug in one question, "Other" for own | user: "skill moze pytac o to i dodawac dodatkowa opcje zeby samemu cos zaproponowal zgodnego z bierzacemy nastepnym numerem" |
| 2026-12-02 | spec | Decision: input: description parameter; none = ask what the task is about | user: "skill powinien dostac w paramentrze opis. jezeli skill zostanie wlaczony bez tego zadaje pytanie czego ma dotyczyc zadanie" |
| 2026-12-02 | spec | Decision: other tasks' analyses are not read | user: "nie po to jest pierwszy step" |
| 2026-12-02 | spec | Decision: rollback via "Other" text (`cofnij do Qn`) | |
| 2026-12-02 | spec | Decision: rolled-back Q stay in log marked `superseded by rollback to Qn`, new Q get next numbers | |
| 2026-12-02 | spec | Decision: changing an old answer = rollback to that Q (no dependency analysis) | |
| 2026-12-02 | spec | Decision: `cofnij` and `zmień` are one mode: Qn and later superseded, Qn asked again | user chose "Jeden tryb: cofnij = zmień" |
| 2026-12-02 | spec | Decision: clarification: answered in chat, same Q number, one-line note in the log | |
| 2026-12-02 | spec | Decision: log layout: the standard 4-column table, `Q<n>: question` in Event, answer in Result | keeps one layout across all `log.md` |
| 2026-12-02 | spec | Decision: fixed list of mandatory areas, deepened until clear | |
| 2026-12-02 | spec | Decision: mandatory areas: problem+who, scope/out of scope, edge cases, trade-offs, risks+assumptions | user did not pick goal/success measure |
| 2026-12-02 | spec | Decision: `analysis.md` sections: Problem, Decisions, Edge cases only | user: "Minimalny"; scope, risks, trade-offs written as tagged Decisions |
| 2026-12-02 | spec | Decision: differences between drafts: show both, user picks per difference | |
| 2026-12-02 | spec | Decision: second model asked every run, haiku recommended | user chose "Pytanie o model co run" |
| 2026-12-02 | spec | Decision: second model returns analysis + critical remarks, sees only description and active Q&A | |
| 2026-12-02 | spec | Decision: existing `log.md`: resume / restart / abort question | |
| 2026-12-02 | spec | Decision: resume vs new task: parameter is a task folder path = resume, other text = new description | |
| 2026-12-02 | spec | Decision: language: taken from the description, no question | |
| 2026-12-02 | spec | Decision: interview end: skill proposes, user confirms (`Write the plan` / `Keep asking`) | |
| 2026-12-02 | spec | Decision: challenge only when the skill sees a problem; no mandatory alternatives area | user chose "Tylko gdy zauważy problem" and "Tylko warunkowo, bez obszaru" |
| 2026-12-02 | spec | Decision: closing snippet: `/ai-workflow:planning <path to analysis.md>` | `planning` skill not yet specified |
| 2026-12-02 | spec | Decision: Q numbers only for interview questions and version choices; control questions are plain log events | |
| 2026-12-02 | spec | Decision: skill path `skills/biz-analysis/SKILL.md`, spec number 03 | default chosen by planning, not asked (same pattern as specs 01-02) |
| 2026-12-02 | spec | Decision: rollback invalidates drafts and `analysis.md`; log written after each answer; docs update is step 10 | default chosen by planning, not asked |
| 2026-12-02 | spec | GitHub issue created | issue: #8 https://github.com/makuchpatryk/ai-flow/issues/8 |
| 2026-12-03 | spec | Decision: app scan added as first step: skill learns how the app works (business view) before any task question | user: "przed rozpoczeciem pracy skill musi zrobic analizy od strony biznesowej aplikacji jak dziala appka"; reverses the earlier "reads only parameter and answers" |
| 2026-12-03 | spec | Decision: scan source: repo scan (README, docs, specs, code for flows), user confirms or corrects the summary | |
| 2026-12-03 | spec | Decision: scan is an understanding step only, not saved, no extra section in `analysis.md` | user: "to robi na poczatku przed pytaniami zeby zrozumie apke i co ma byc dodane jak wyglada struktura teraz etc" |
| 2026-12-03 | spec | Decision: log trace: one plain event row, no summary text, no Q | user chose "Tylko jedno zdarzenie w logu" |
| 2026-12-03 | spec | Decision: confirmed summary is passed to the second model; scan repeats on resume; greenfield skips scan | default chosen by planning, not asked (corrections are not logged, so the subagent needs the confirmed text) |
| 2026-12-03 | implementation | Decision: workspace: feature branch | `feature/03-biz-analysis-skill` from `docs/workflow-split` HEAD |
| 2026-12-03 | implementation | Step 1 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 2 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 3 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 4 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 5 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 5 fix: removed extra rule about technical remarks (not in spec) | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 6 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 7 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 8 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 9 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Step 10 done | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Decision: keep `# Analysis: <task name>` H1 in the `analysis.md` skeleton | added during step 10, confirmed by user; not in the original spec text |
| 2026-12-03 | implementation | Step 11 done | docs/workflow/skills.md, docs/IDEA.md, README.md |
| 2026-12-03 | implementation | Decision: log row `task description` (plain, no Q) written at task folder creation; resume reads the description from it | found at step 12 (resume had no description for the app scan and second model); user chose "Wiersz `task description` w logu" |
| 2026-12-03 | implementation | Step 12 done: read for ambiguity, fixed the missing-description gap, every written file named, every control question listed | skills/biz-analysis/SKILL.md |
| 2026-12-03 | implementation | Pushed `feature/03-biz-analysis-skill` to origin | origin |
| 2026-12-03 | implementation | PR opened, base `docs/workflow-split` (user chose), closes #8 | PR #9 https://github.com/makuchpatryk/ai-flow/pull/9 |
