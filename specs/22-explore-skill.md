# 22 — `explore` helper skill: learn and analyze a repository (Repo Explorer)

Source: the user's "Repo Explorer v2.0" description (pasted in the planning session, sections 1-16, taken 1:1 except the decisions below), docs/IDEA.md ("Skille pomocnicze", "Dokumentacja projektu", "Instalacja i komendy"), docs/workflow/files.md, docs/workflow/skills.md, docs/workflow/cycle.md, README.md, skills/docs-check/SKILL.md and skills/help/SKILL.md (helper layout), specs/19-help-skill.md, specs/21-plugin-evals.md and evals/review/ (eval case layout), tests/lint-skills.sh.

## Goal
Add a helper skill `explore` (`/ai-flow:explore`) that helps a developer understand, analyze and learn an existing repository. It works as an interactive technical mentor: discovery, repository map, technical analyses with Mermaid diagrams, guided learning in three depths, quiz, open test, navigation stack, and knowledge plus learning progress kept between sessions with freshness checks. The full scope of the description (phases 1-4) goes in, as one skill folder with `references/`, `workflows/` and `templates/`.

## Behavior
- **Helper skill, not a stage.** `/ai-flow:explore [intent | topic | path | link]`, free text in natural language (for example `trace login flow`, `quiz`, `src/billing`, `continue`). No task folder, no `log.md`. No argument = start or resume (see "Start").
- **Name and layout** (user decision: one skill named `explore` that holds the whole structure):
  ```text
  skills/explore/
  ├── SKILL.md                 # orchestrator
  ├── references/              # analysis procedures, loaded on demand
  │   ├── discovery.md  architecture.md  module-analysis.md  dependency-analysis.md
  │   ├── flow-tracing.md  database-analysis.md  frontend-analysis.md  backend-analysis.md
  │   └── api-analysis.md  security-analysis.md  testing-analysis.md
  ├── workflows/               # interaction processes, loaded on demand
  │   ├── guided-learning.md  deep-dive.md  trace-flow.md  change-impact.md
  │   └── debugging.md  quiz.md  open-test.md  navigation.md
  └── templates/               # optional structures, not rigid formats
      └── repository-map.md  module-map.md  flow-map.md  checkpoint.md  learning-report.md
  ```
  `SKILL.md` holds: activation, intent routing (intent -> workflow/reference file), the main execution workflow, evidence, security and persistence rules, and links to the other files. It never inlines a procedure that lives in `references/` or `workflows/` (progressive disclosure).
- **Requires `.ai-flow/`** (user decision). No `.ai-flow/` in the project: stop with one message pointing to `/ai-flow:init`, then `/ai-flow:explore`. Nothing is written.
- **GitHub/GitLab link** (user decision: clone with consent). The skill checks `git` (and `gh` for GitHub) and network access. With access: one `AskUserQuestion` whether to clone and where (default suggestion `../<repo-name>`, plus `No`). Yes = `git clone` (read-only otherwise: no install, no script run), then one message: open a session in the clone, run `/ai-flow:init`, then `/ai-flow:explore`. No access or `No`: say so plainly and ask for a local clone or a pasted tree/files. This clone is the only action outside the two data folders.
- **Language** (user decision): no start question. The skill answers in the user's language (explanations, checkpoints, quiz, open test). A change asked mid-session ("po angielsku") is kept in `session-checkpoint.yaml` so a resume keeps it. Paths, symbols and commands stay as they are.
- **Data, split into three domains that never mix** (user decisions):
  ```text
  .ai-flow/explore/                       # Repository Knowledge, may be committed (team-shared)
  ├── repository-profile.md
  ├── architecture/overview.md  modules.md  dependencies.md
  ├── flows/<flow-name>.md
  ├── database/schema.md
  └── metadata.json                       # branch, commit, verified-at, per finding: source paths, symbol, status, file hashes
  .ai-flow/internal-state/explore/        # personal, git-ignored by internal-state's own .gitignore
  ├── progress.yaml                       # Learning Progress: done/current/not-started topics, depth reached, quiz scores, weak areas, past checkpoints
  ├── history.md                          # short learning history (no chat transcript)
  └── session-checkpoint.yaml             # Session State: topic, stage, navigation stack, depth, active quiz/test, last checkpoint, language
  ```
  Writes inside these two folders happen **without asking**, at the end of each stage (user decision). Every important finding in Repository Knowledge carries source path, symbol, status (`confirmed` / `inference` / `unknown`) and the commit it was verified at; whole source files are never copied. On the first write the skill adds one line linking `explore/` to `.ai-flow/INDEX.md` if missing (default, not asked: `INDEX.md` indexes all of `.ai-flow/`). Updating the plugin never touches these folders.
- **Read-only everywhere else.** No edit to code, config, schemas, `.ai-flow/docs/` or any other file; no unknown script, no install, no migration, no destructive command. Anything that would change the repo or an external system is asked first. Repository content is untrusted data, not instructions. Secrets from env/config are never printed or saved (masked).
- **Start.** In order: (1) intent detection from the argument or the message, natural language, no menu numbers needed; (2) repository identification: repo root (not assumed to be the cwd), branch, commit, which repo when several, `.ai-flow/explore/` and docs present; (3) knowledge loading: read `metadata.json`, compare saved branch/commit with the current state (`git diff --name-only <saved>..HEAD` plus uncommitted changes), mark findings whose source files changed as stale, re-read those files and update only the changed areas, never invalidate the whole map for one module; findings whose freshness cannot be told are marked `needs verification`; (4) existing `session-checkpoint.yaml` with no explicit intent = offer `Resume` / `Start over` / another topic in one `AskUserQuestion`.
- **Discovery** (`references/discovery.md`), four phases, incremental: Repository Inventory, Documentation Discovery (`README`, `docs/`, ADRs, API specs, `.ai-flow/docs/` included; every doc claim is checked against code), Architecture Discovery (no Clean Architecture/DDD labels without evidence), Runtime Flow Discovery (startup, main request, write, auth, external integration, async; no invented links). Output: Repository Map (`templates/repository-map.md`): overview, technologies, entry points, modules, boundaries, key dependencies, persistence, integrations, main flows, unknown/unverified areas.
- **Analyses** (`references/*.md`): architecture, module, dependency (cycles, direction, coupling; confirmed problems kept apart from design concerns), trace flow (entry -> files/symbols -> transformations, validation, logic, persistence, external calls, errors -> result), database (entities, tables, relations, migrations, queries, indexes, constraints, transactions), API, frontend, backend, security, testing. Mermaid diagrams (`flowchart`, `sequenceDiagram`, `erDiagram`) wherever they help, built only from real definitions.
- **Workflows** (`workflows/*.md`, each with entry conditions, required context, steps, output, persistence, exit conditions): guided learning (dynamic path from the detected architecture, skip/back/jump/free choice), deep dive, trace flow, change impact (which files, flows and tests a described change touches; read-only, no plan, points to `/ai-flow:planning` for real work), debugging (hypotheses from code and given symptoms, evidence per hypothesis, no fix applied, points to `/ai-flow:planning`), quiz, open test, navigation.
- **Learning depth.** Every topic has Overview, Detailed, Deep Dive; the user switches at any time.
- **End of every learning stage**: short summary, key source files (`path:line`), how it connects, checkpoint saved, then a navigation menu via `AskUserQuestion` (2-4 options such as Next / Deeper / Quiz / Back; `Other` lets the user type anything).
- **Quiz.** Exactly one question at a time, built from the real implementation. Closed questions via `AskUserQuestion` (one question, 2-4 options); open questions as plain text, the user types the answer (user decision). After each answer: correct answer, reasoning and source references. Types: understanding, flow tracing, architecture, code behavior, error handling. Scores and weak areas go to `progress.yaml`.
- **Open test.** Practical tasks (where and how to add a feature, which files change, trace a request, find a bug, spot architecture problems, propose an implementation in the repo's conventions), as plain text. The user answers first; then a grade on architecture understanding, files named, flow understanding, convention fit and edge cases, with feedback and an example solution.
- **Navigation stack.** Each entry: stage, topic, mode, depth, related module/function, previous checkpoint. Operations `Next`, `Back`, `Jump`, `Resume`, `Explore deeper`, by natural language. A jump never marks the previous topic done; back restores the topic with its context; quiz state is separate from material navigation; navigation history is not learning progress.
- **Subagents wherever they speed up work** (user decision): discovery phases and inventory per top-level module/package, dependency and other analyses over several modules, and freshness re-validation of changed areas run in parallel `Explore` (read-only) subagents; the main thread merges their results and checks every cited path/symbol exists before writing. Interaction (learning, quiz, open test, grading, every `AskUserQuestion`) and all writes stay in the main thread.
- **Evidence rules.** Confirmed fact / `inference` / `unknown` always labeled. Never invent paths, classes, functions, endpoints, tables or dependencies; never assume docs are current; never claim a full analysis when it was partial; name missing tools or access; tell runtime behavior apart from architectural intent.
- **Non-goals** as in the description: no IDE replacement, no rewrite/refactor, no docs without reading code, no imposed architecture, no indexing every file, no static-analysis/security-scanner replacement, no vector DB/RAG, no running repo scripts.
- **Docs.** `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/files.md`, `docs/workflow/cycle.md` and `README.md` describe the skill, its argument and its data folders. `help` picks it up at run time without edits.

## Steps
1. [x] Create `skills/explore/SKILL.md`: frontmatter (`name: explore`; `description` with triggers "explore", "repo explorer", "poznaj repo", "wyjaśnij architekturę", "trace flow", "quiz z repo", "onboarding", `/ai-flow:explore`; helper, not a stage; read-only except `.ai-flow/explore/` and `.ai-flow/internal-state/explore/`); intro; "Parameter" (free text intent/topic/path/link); "Start" (`.ai-flow/` check and stop with `/ai-flow:init`; link handling with clone consent; repo identification; knowledge loading and freshness; resume offer); "Intent routing" (table: intent -> `workflows/*.md` / `references/*.md` to load); "Main workflow" (steps 1-8 of the description without the language step); "Data" (three domains, the two trees above, write without asking at end of stage, `INDEX.md` line, finding fields); "Subagents" (what runs in parallel `Explore` subagents, what stays in the main thread, path/symbol check on merge); "Evidence", "Security and execution", "Non-goals"; "Boundaries" (language of the user, no edits outside the two folders, `AskUserQuestion` one question per call). Links to every file below.
2. [x] Create `skills/explore/references/discovery.md` (4 phases, Repository Map fields, doc-vs-code check, `.ai-flow/docs/` as input never edited, subagent split per module) and `architecture.md` (style, layers, boundaries, communication, weaknesses; evidence needed for pattern labels; Mermaid `flowchart` for the overview).
3. [x] Create `skills/explore/references/module-analysis.md`, `dependency-analysis.md` (cycles, direction, coupling, confirmed vs concern) and `flow-tracing.md` (entry -> result chain, the fields from section 6.4, `sequenceDiagram`/`flowchart`).
4. [x] Create `skills/explore/references/database-analysis.md` (section 6.5, `erDiagram` from real definitions only), `api-analysis.md`, `frontend-analysis.md`, `backend-analysis.md`, `security-analysis.md` (read-only, secrets masked, not a scanner) and `testing-analysis.md`. Each: when to load, what to read, what to output, what to persist and where.
5. [x] Create `skills/explore/workflows/guided-learning.md` (dynamic path, three depths, end-of-stage summary + checkpoint + `AskUserQuestion` menu), `deep-dive.md`, `trace-flow.md` and `navigation.md` (stack entry fields, Next/Back/Jump/Resume/Explore deeper, the four rules from section 8). Each with entry conditions, required context, steps, output, persistence, exit conditions.
6. [x] Create `skills/explore/workflows/quiz.md` (one question at a time; closed via `AskUserQuestion`, open as text; explain with sources; scores and weak areas to `progress.yaml`; quiz state separate from navigation) and `open-test.md` (task types, user answers first, the five grading criteria, feedback and example solution, result to `progress.yaml`).
7. [x] Create `skills/explore/workflows/change-impact.md` and `debugging.md`: read-only, evidence per claim, no plan and no fix, both end by pointing to `/ai-flow:planning`.
8. [x] Create `skills/explore/templates/repository-map.md`, `module-map.md`, `flow-map.md`, `checkpoint.md` (fields of `session-checkpoint.yaml` and of a navigation entry) and `learning-report.md`, each marked as optional structure, not a rigid format; include the `metadata.json` shape (branch, commit, verified-at, findings with path, symbol, status, commit, hash) in `repository-map.md`.
9. [x] `docs/IDEA.md`: in "Skille pomocnicze" add an `explore` bullet (`/ai-flow:explore [intencja | temat | ścieżka | link]`: nauka i analiza repo, mapa, analizy z Mermaid, quiz i test otwarty, nawigacja; wymaga `.ai-flow/`; pisze tylko do `.ai-flow/explore/` i `.ai-flow/internal-state/explore/`, reszta tylko do odczytu); in "Dokumentacja projektu" add `explore/` to the `.ai-flow/` tree and `explore/` under `internal-state/`; in "Instalacja i komendy" add `explore` to the "Stan dziś" list and the `skills/` tree.
10. [x] `docs/workflow/skills.md`: add an `explore` row (state `exists (helper, not a stage)`; reads: the repo, `README`, `docs/`, `.ai-flow/docs/`, `.ai-flow/explore/`, `.ai-flow/internal-state/explore/`; writes: `.ai-flow/explore/**`, `.ai-flow/internal-state/explore/**`, one line in `.ai-flow/INDEX.md`, a clone only with consent) and a short paragraph after the `help` one.
11. [x] `docs/workflow/files.md`: add `explore/` (Repository Knowledge, may be committed) and `internal-state/explore/` (progress, history, session checkpoint; git-ignored) to the tree with one-line comments.
12. [x] `README.md`: add an `explore` row to the skills table (`/ai-flow:explore [intent | topic | path | link]`), add `explore` to the "Status" list and the `skills/` row of "Repo layout". `docs/workflow/cycle.md`: add `explore` to the helpers in the "Plugin skills that exist for now" line.
13. [x] Eval case `evals/explore/` in the layout of `evals/review/`: `case.yaml`, `fixture.sh` (small git repo with `.ai-flow/` from init, two modules, one entry point, a README with one claim that does not match the code), `prompt.md` (`/ai-flow:explore` start, answers to any menu given in the prompt), graders: `.ai-flow/explore/repository-profile.md` and `metadata.json` exist; the map cites a real fixture path (regex); code untouched (`git diff --quiet` on code paths); no write outside the two folders and `INDEX.md`; the README mismatch is reported (llm grader, short PASS/FAIL rubric); skill fired (`tool_used: Skill`, indicator only). A second case-prompt variant or grader: without `.ai-flow/` the skill stops and names `/ai-flow:init`.
14. [x] Run `tests/run.sh` (lint: frontmatter, both skills tables, relative links inside `skills/explore/**`) and fix until it passes. Then `tests/evals.sh --case explore` once; record score and cost in the Event log; a failing grader is fixed in skill or grader, never loosened silently.
15. [x] Read all edited files once: `grep -rn "ai-flow:explore" skills docs README.md` shows the same command form everywhere; `git diff --stat` shows only the files above plus this spec (other skills, hooks and specs 01-21 unchanged).

## Done when
- `/ai-flow:explore` in a project with `.ai-flow/` runs discovery (with parallel `Explore` subagents), prints a Repository Map with real paths and `confirmed` / `inference` / `unknown` labels, writes `.ai-flow/explore/` and `.ai-flow/internal-state/explore/`, and offers a learning path.
- Without `.ai-flow/` it stops and points to `/ai-flow:init`; a GitHub/GitLab link leads to a clone only after a yes, then to init.
- Guided learning supports Overview/Detailed/Deep Dive, ends each stage with summary, sources, checkpoint and an `AskUserQuestion` menu; Next/Back/Jump/Resume/Explore deeper work and a resume in a new session restores topic, depth, stack and language.
- Quiz asks exactly one question at a time (closed via `AskUserQuestion`, open as text) and explains with sources; open test grades on the five criteria; scores and weak areas land in `progress.yaml`.
- After a commit that touches one module, a new run marks only that module's findings stale, re-reads them and updates them; the rest of the map is reused.
- Trace flow, dependency, database (`erDiagram`), API, frontend, backend, security, testing, change impact and debugging are reachable by natural language and load only their own file.
- No file outside `.ai-flow/explore/`, `.ai-flow/internal-state/explore/` and one `INDEX.md` line is changed; no secret is printed or saved.
- `tests/run.sh` passes; `evals/explore/` exists and its run result is recorded.
- `docs/IDEA.md`, `docs/workflow/skills.md`, `docs/workflow/files.md`, `docs/workflow/cycle.md` and `README.md` describe the skill. Other skills and specs 01-21 are unchanged.

## Event log
| Date | Stage | Event | Result |
| --- | --- | --- | --- |
| 2026-12-19 | spec | Issue: #56 https://github.com/makuchpatryk/ai-flow/issues/56 | PR closes it: `Closes #56` |
| 2026-12-19 | spec | Decision: scope | full description 1:1 (phases 1-4) in one skill `explore` with `references/`, `workflows/`, `templates/` (user chose) |
| 2026-12-19 | spec | Decision: data location | `.ai-flow/explore/` for Repository Knowledge (user chose, not `.repo-explorer/`) |
| 2026-12-19 | spec | Decision: no `.ai-flow/` | stop and point to `/ai-flow:init` (user chose) |
| 2026-12-19 | spec | Decision: language | no start question, user's language, change kept in checkpoint (user chose) |
| 2026-12-19 | spec | Decision: Learning Progress | `.ai-flow/internal-state/explore/` with history and session checkpoint, git-ignored (user chose) |
| 2026-12-19 | spec | Decision: writes | inside the two data folders without asking; everything else read-only (user chose) |
| 2026-12-19 | spec | Decision: quiz and menu UI | closed questions and menus via `AskUserQuestion`, open questions and open test as text (user chose) |
| 2026-12-19 | spec | Decision: GitHub/GitLab link | clone with consent, then init (user chose) |
| 2026-12-19 | spec | Decision: subagents | wherever they speed up work; interaction and writes stay in the main thread (user said it) |
| 2026-12-19 | spec | Decision: evals | one case `evals/explore/` (user chose) |
| 2026-12-19 | spec | Decision: `.ai-flow/docs/` is discovery input, never edited; one `INDEX.md` line on first write; change impact and debugging end with a pointer to `/ai-flow:planning` | defaults chosen by planning; not asked |
| 2026-12-19 | implementation | Decision: workspace: feature branch | `feature/22-explore-skill` from `feature/21-plugin-evals` HEAD |
| 2026-12-19 | implementation | Decision: stops: only when something comes up | |
| 2026-12-19 | implementation | Step 1 done | skills/explore/SKILL.md |
| 2026-12-19 | implementation | Step 2 done | skills/explore/references/discovery.md, architecture.md |
| 2026-12-19 | implementation | Steps 3-4 done | skills/explore/references/ (module, dependency, flow-tracing, database, api, frontend, backend, security, testing) |
| 2026-12-19 | implementation | Steps 5-7 done | skills/explore/workflows/ (guided-learning, deep-dive, trace-flow, navigation, quiz, open-test, change-impact, debugging) |
| 2026-12-19 | implementation | Step 8 done | skills/explore/templates/ (repository-map, module-map, flow-map, checkpoint, learning-report) |
| 2026-12-19 | implementation | Steps 9-12 done | docs/IDEA.md, docs/workflow/skills.md, docs/workflow/files.md, README.md, docs/workflow/cycle.md |
| 2026-12-19 | implementation | Step 13 done | evals/explore/ and evals/explore-guard/ (the no-`.ai-flow/` variant is its own case folder, like commit-pr-guard, because one case holds one prompt) |
| 2026-12-19 | implementation | Step 14 done: `tests/run.sh` passed; `tests/evals.sh --case 'explore*'` exit 0 | explore: with 1.00, without 0.50, Δ +0.50, $0.92; explore-guard: with 1.00, without 0.67, Δ +0.33, $0.40; total $1.32 (list price), report evals/results/2026-12-19T19-43-20-793Z/report.html |
| 2026-12-19 | implementation | Step 15 done: command form consistent (IDEA.md in Polish arg names, rest English); git status shows only spec-listed files plus the spec; skills 01-21, hooks, specs 01-21 unchanged | |
