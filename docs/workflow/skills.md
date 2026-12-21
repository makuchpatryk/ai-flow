# Skills and files

Which skill reads and writes which file. The diagram shows the main flow only: each stage and the file it produces, with the work loop back to planning. Full stage order: [cycle.md](cycle.md). Folder layout: [files.md](files.md).

Solid arrow = produces. Dotted arrow = reads or is used by. Dashed return arrow = sends findings back to planning, which writes a fix plan. Dashed border = optional. `init` and `docs-init` are not drawn; the table has their reads and writes.

```mermaid
flowchart TD
    biz["biz-analysis"] --> analysis[/"biz-analysis/<br/>analysis.md"/]
    analysis -.-> plan
    design[/"design/<br/>mocks"/] -.-> plan
    plan["planning"] --> planMd[/"tech-analysis/<br/>plan.md, fix-*.md"/]
    planMd -.-> impl

    impl["implement"] --> code[/"code"/]
    impl --> implLog[/"implement/<br/>log.md"/]

    code -.-> rev["review"]
    code -.-> test["test"]
    code -.-> sec["security"]

    rev --> revMd[/"review/<br/>review.md"/]
    test --> testMd[/"tests/<br/>tests.md"/]
    sec --> secMd[/"security/<br/>security.md"/]

    revMd -. "findings" .-> plan
    testMd -. "gaps" .-> plan
    secMd -. "findings" .-> plan

    code -.-> cp["commit-pr"]
    cp --> prOut[/"commits + PR"/]
    cp --> cpLog[/"commit-pr/<br/>log.md"/]

    docs[/"docs/<br/>architecture, code-quality, git-rules"/] -.-> plan & impl & rev & test & cp

    classDef optional stroke-dasharray: 5 5
    class design,test,sec optional
```

`init`, `implement`, `commit-pr` and `docs-init` run only when typed as `/ai-flow:<name>` (`disable-model-invocation: true`); the other skills can also start from a matching sentence.

| Skill | State | Reads | Writes |
| --- | --- | --- | --- |
| `init` | exists | `.ai-flow/INDEX.md` (existence only), `CLAUDE.md` if present | `.ai-flow/INDEX.md`, `.ai-flow/docs/.gitkeep`, `.ai-flow/tasks/.gitkeep`, `.ai-flow/internal-state/.gitignore`, `CLAUDE.md` |
| `docs-init` | exists | `.ai-flow/INDEX.md` (existence only), the target file if it exists, other `docs/` files (existence only), manifests, tool config, the directory tree and (for `deploy`) CI and Docker files (options only, never `.env*` or secrets) | `.ai-flow/docs/architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md` |
| `biz-analysis` | exists | the user's answers, the project for the app scan (`README`, `CLAUDE.md`, `.ai-flow/docs/`, `specs/`, `docs/`, code) | `biz-analysis/analysis.md`, `log.md`, `.ai-flow/internal-state/scans/<task>-biz-analysis.md` (scan cache) |
| `planning` | exists | `biz-analysis/analysis.md`, `design/`, `.ai-flow/docs/` (architecture, code-quality, deploy), the repo (repo scan), the user's answers; for a fix plan also the open findings of `review/review.md`, `tests/tests.md`, `security/security.md` | `tech-analysis/plan.md`, `tech-analysis/fix-<sources>-<n>.md`, `log.md`, `.ai-flow/internal-state/scans/<task>-planning.md` (scan cache), ticks and pointers on planned findings in the reports |
| `implement` | exists | a plan with `[ ]` steps (`tech-analysis/plan.md` or `tech-analysis/fix-*.md`) or a description done as one step (also `<task folder> "<description>"`: a one-step fix in an existing task), `.ai-flow/docs/` (all files), the code the steps touch | code and tests, ticked steps in the source file, `implement/log.md`, the lock `.ai-flow/internal-state/locks/implement-<session_id>.lock` (deleted at the end of the run) |
| `review` | exists | uncommitted changes, the named paths or the whole repo (`repo`), the task folder (`tech-analysis/plan.md`, `tech-analysis/fix-*.md`, `biz-analysis/analysis.md`, `implement/log.md`), `.ai-flow/docs/` (all files), the user's answers | `review/review.md`, `log.md` |
| `test` | exists | uncommitted changes, the named paths or the whole repo (`repo`) with the tests that target them, the task folder (`tech-analysis/plan.md`, `tech-analysis/fix-*.md`, `biz-analysis/analysis.md`, `implement/log.md`), `.ai-flow/docs/` (all files), manifests and test config, the user's answers | `tests/tests.md`, `log.md` |
| `security` | exists | uncommitted changes, the named paths or the whole repo (`repo`), the task folder (`tech-analysis/plan.md`, `tech-analysis/fix-*.md`, `biz-analysis/analysis.md`, `implement/log.md`), `.ai-flow/docs/` (all files), stack files (manifests, env examples, Dockerfile, CI, framework config), the user's answers | `security/security.md`, `log.md` |
| `checkers` | exists (helper, not a stage) | `.ai-flow/docs/code-quality.md`, manifests and config (`Makefile`, `package.json` and similar), the user's answer | nothing (the summary is printed only) |
| `docs` | exists (helper, not a stage) | the scope (uncommitted changes, a task's changes since its base, paths, a commit range, a commit or a branch), `.ai-flow/docs/` (all files), `implement/log.md` for a task scope | nothing (the result is printed only) |
| `help` | exists (helper, not a stage) | `skills/*/SKILL.md`, `README.md` (skills table), `docs/workflow/cycle.md`, `skills.md` and `files.md` | nothing (the result is printed only) |
| `explore` | exists (helper, not a stage) | the repo (code, `README`, `docs/`, manifests, config), `.ai-flow/docs/` (input only), `.ai-flow/explore/`, `.ai-flow/internal-state/explore/`, the user's answers | `.ai-flow/explore/**` (repository knowledge), `.ai-flow/internal-state/explore/**` (progress, history, session checkpoint), one link line in `.ai-flow/INDEX.md`, a clone only after the user agrees |
| `commit-pr` | exists | `git-rules.md`, `tech-analysis/plan.md` (task) or the `task description` row of the logs, `commit-pr/info.md` (issue number), code changes | commits, open PR, a GitHub issue if none exists and the user confirms it, issue number in `commit-pr/info.md`, `commit-pr/log.md` (no-PR mode: commits and push only) |

Every stage skill also appends to the `log.md` in its own stage folder.

Text that several skills share (the log table, the new task folder, where the code is, audit rounds, interview rules, second model and comparison, rollback of questions) lives once in `skills/_shared/` and each `SKILL.md` links to it. `skills/_shared/` has no `SKILL.md`, so it is not a skill and `help` does not list it. Rarely used paths live in `skills/<name>/references/` and are read only when that path is taken: `planning` fix plan, `test` contract, `implement` rollback and resume.

`commit-pr` stops if `git-rules.md` is missing and proposes `/ai-flow:docs-init git-rules`. It takes the issue number from `commit-pr/info.md` and checks it with `gh issue view`, or searches with `gh issue list --search`. If no issue exists, it shows the title and body (from `plan.md` or the task description) and asks to create, edit or skip; on create it runs `gh issue create` and saves the number only in `commit-pr/info.md`, before any commit (skip means a PR without `Closes`). A failing commit hook ends the run and points to `/ai-flow:implement`. Then it commits per `git-rules.md`, pushes and opens the PR with `Closes #<n>`. The logs and reports of the task (`commit-pr/log.md` too, written before the commits) go into the commits, so no file of the task is left behind; the commit hashes and the PR URL are only in the closing summary, which also reports `git status` (`working tree clean` or the leftover files). It never merges, amends or force-pushes. The PR mode needs `gh` and a GitHub remote. With `--no-pr`, or when either is missing (one question: `Commit without a PR` / `Stop`), it runs in no-PR mode: no issue step, no `gh pr create`, no `Closes`; a saved `issue:` line is ignored, the log has a `mode: no PR (<reason>)` row, and it pushes the work branch (with upstream, no force, no question) when the repo has any remote. The closing summary says no PR was opened. For a worktree run it reads `Decision: workspace`, runs git as `git -C <path>`, reads and writes the task folder in the worktree and uses the worktree branch without asking where to commit.

Every skill asks the control questions that are not about the task (depth, task folder, resume, workspace, stops and similar) together, in one call of up to 4 questions, before it starts. Only these start questions are bundled; the questions about the task stay one per call, except that `biz-analysis` and `planning` in Light may bundle up to 4 independent questions of one area in one call (each its own `Q<n>`; Deep stays one per call).

`biz-analysis` and `planning` ask first how deep to go: **Deep** (the full interview) or **Light** (1-2 questions per area, shorter result with the same sections). The second-model question of both always has `Skip` (no second draft, no comparison); depth never changes it. Both keep the confirmed scan in `.ai-flow/internal-state/scans/` with the `HEAD` SHA and the list of files read; a resume with the same `HEAD` and unchanged files reuses it without a scan or a question, otherwise it re-reads only the changed files and asks again to confirm. The second model of `planning` gets the summary and that file list, and explores only what the list does not cover.

`planning` has two modes. Plan: `analysis.md` or a description in, `plan.md` out. Fix plan: open `[ ]` findings of the review, test and security reports in, `fix-<sources>-<n>.md` out (sources in the order review, test, security; one shared counter). It interviews the user about how to fix, can reject a finding only after a question, treats the second model as optional (`Skip`), and then ticks the planned findings in the reports (`[x]` with the fix file name). When a decision in `analysis.md` is technically impossible or too costly, it asks whether to go back to `biz-analysis` or continue with the analysis as is; an accepted conflict is planned as a `[risk]` (and a `User action:` when needed) and `analysis.md` is never edited.

`implement` executes plans only: `plan.md`, `fix-*.md`, or a description done as one step. A small fix can skip `planning`: `<task folder> "<description>"` adds one step to the existing task, takes the workspace from `Decision: workspace`, asks only the stops question, writes only `fix step` and `S<n>` rows to `implement/log.md` and ends with `checkers` and `commit-pr` snippets. It refuses a report and points to `planning`. It asks where to work (feature branch, worktree or current branch) and how often to stop. It never runs a check: after the start questions it writes a lock file in `.ai-flow/internal-state/locks/` (with the check commands read from `code-quality.md` and the repo), and the plugin hook `hooks/block-checks.sh` blocks check commands and the `checkers` skill, also in subagents, until the lock is deleted at the start of "Finish". Checks run afterwards with `/ai-flow:checkers`. It numbers every step `S<n>` in `implement/log.md` with its files and a snapshot, so `cofnij do S<n>` restores the files of later steps. It never commits. It ends with a summary, a Headroom report only when the Headroom tool exists (otherwise no call, no question, no row; the text is in `references/headroom.md`; asked last, this run only: a table of tokens (estimated) and cost without Headroom, with Headroom (cache included) and saved, one final line with the total saved in tokens and dollars, the split into compression and cache, and the number of requests) and snippets for checks, review, test, security and `commit-pr`. In a worktree it records the path in `Decision: workspace` (`worktree <path> (<branch>)`), copies the whole task folder and the missing docs files into the worktree and keeps working there; the main checkout copy stays stale until the merge (see [files.md](files.md)).

`docs-init` reads the repo once per run in `architecture`, `code-quality` and `deploy` (manifests, tool config, directory tree; for `deploy` only CI and Docker files; never `.env*` or secrets) and offers what it finds as the first `(Recommended)` option of the matching question. Nothing is written without an answer. `git-rules` reads nothing.

`review` takes the changes since the task's `base: <sha>` (or the uncommitted ones when there is no base), the paths it is given, or the whole repo with the word `repo`, takes the workspace from `implement/log.md` and asks which checks to run; the chosen checks run in background `haiku` subagents (see `checkers`) while it reads. It judges the code against the task and `.ai-flow/docs/`, asks when unsure, and writes findings grouped as high, medium and nice to have as `R<n>` items. The report says what must be true after a fix (`Expected:`), not how. The user picks which become `[ ]` items; `planning` plans those. A new run appends `## Round <n>` to `review/review.md` and verifies the findings whose fix steps are done. It never edits code.

`test` takes the changes since the task's `base: <sha>` (or the uncommitted ones when there is no base), the paths it is given, or the whole repo with the word `repo`, and the tests that target them. It takes the workspace from `implement/log.md`, asks which checks to run (existing unit tests, coverage only if the tool is installed; both run in background subagents) and audits business logic, error paths, contracts, data, integrations, user flows, regressions and the quality of existing tests. It writes gaps grouped as High, Medium and Nice to have as `TST<n>` items, each with a kind (`missing` or `weak`), a type (unit, integration, e2e) and a test contract, plus a `Type map` of where integration and e2e tests fit. The user picks which become `[ ]` items; `planning` plans those tests. A new run appends `## Round <n>` to `tests/tests.md` and verifies the gaps whose fix steps are done. It never edits code or tests and never runs device, browser or network tests.

`security` takes the changes since the task's `base: <sha>` (or the uncommitted ones when there is no base), the paths it is given, or the whole repo with the word `repo`. It takes the workspace from `implement/log.md`, discovers the stack and attack surface, walks the areas that apply (secrets and env, data leaks, auth, authorization, injection, frontend, backend, infrastructure, supply chain and CI) and offers only the scanners that are already installed, which run in background subagents. It writes findings grouped as High, Medium and Nice to have as `SEC<n>` items, with unverifiable settings as plain bullets. The report says what must be true after a fix (`Expected:`), not how. The user picks which become `[ ]` items; `planning` plans those. A new run appends `## Round <n>` to `security/security.md` and verifies the findings whose fix steps are done. It never edits code, never contacts hosted systems and never prints a secret.

`checkers` is a helper, not a stage: no `log.md`, no file written. An optional task folder argument makes it run in that task's workspace (read from `Decision: workspace`; the worktree for a worktree run), and it prints `workspace: <path>` first; without it, it runs in the current checkout. It asks which checks to run (tests, lint, types; none is valid) unless `--checks` or the text names them, finds the commands in `code-quality.md` or the repo (asks once, never invents, never installs) and runs every chosen check in its own background `haiku` subagent, in parallel (the same shared rule `skills/_shared/checks.md` serves `review`, `test` and `security`); tests split further only when the project's config shows separate suites. It prints one result per check (`pass`, failures as `file:line: <message>`, or `error: <reason>`). It never fixes anything: a small fix goes as one step through `implement <task folder> "<description>"`, a larger one through `planning` and `implement`. While an `implement` run is not done, a hook blocks it: run it after `implement`.

`docs` is a helper, not a stage: no task folder, no `log.md`, no file written. It checks changed code against `.ai-flow/docs/` (architecture, code-quality, deploy, and git-rules for commit scopes). Without an argument it takes the uncommitted changes; the argument can be a task folder (the changes since its `base: <sha>`, or the uncommitted ones when there is no base), a path or glob, a commit range, a commit or a branch. It prints the scope once, checks in one pass by the main thread and prints mismatches as `file:line`, the broken rule and a short why, plus an `Unsure` list for unclear cases; it asks nothing after the scope. Missing docs are named with `/ai-flow:docs-init <mode>`, never replaced by default rules. It never fixes anything: fixing goes through `planning` and `implement`.

`help` is a helper, not a stage: no task folder, no `log.md`, no file written, no question asked. Without an argument it prints the flow (stages, optional ones, the fix loop), the skills table and the `.ai-flow/` file tree with who writes what; `/ai-flow:help <skill>` prints the card of one skill, `flow` only the flow, `files` only the file tree, anything else `unknown: <arg>` with the valid values. It reads its content at run time from the skills, the README and this folder, so a new skill needs no edit in `help`. It works without `.ai-flow/` in the project.

`explore` is a helper, not a stage: no task folder, no `log.md`. It helps a developer understand, analyze and learn a repository, and answers in the user's language without asking which. It needs `.ai-flow/` (else it points to `/ai-flow:init`); a GitHub or GitLab link leads to a clone only after the user agrees, then to `init`. It discovers the repo in four phases, writes a Repository Map and offers a learning path (Overview, Detailed, Deep Dive), analyses (architecture, modules, dependencies, trace flow, database, API, frontend, backend, security, testing, change impact, debugging) with Mermaid diagrams, one-question quizzes (closed ones through `AskUserQuestion`, open ones as text) and open tests, with a navigation stack (`Next`, `Back`, `Jump`, `Resume`, `Explore deeper`). Repository knowledge (each finding with source path, symbol, status `confirmed` / `inference` / `unknown` and the commit verified at) goes to `.ai-flow/explore/`, and may be committed; learning progress, history and the session checkpoint go to `.ai-flow/internal-state/explore/` and stay local. After the repo changes, only the findings whose source changed are marked stale and re-read. Wherever it speeds up the work it uses parallel read-only `Explore` subagents; questions, quizzes, grading and all writes stay in the main thread. It writes only into those two folders (plus one `INDEX.md` line) and never edits the repo, runs repo scripts or commits. Change impact and debugging report only and point to `planning` for real work.

`design/` has no skill: mocks come from outside, for example Claude Design.

## Language per skill

Project documents live long and many people read them, so they default to English. Task work (analyses, plans, findings, logs) follows the language of the task. File names, headings, ids (`Q<n>`, `S<n>`, `R<n>`, `TST<n>`, `SEC<n>`) and severity labels stay in English everywhere.

| Skill | Language of what it writes |
| --- | --- |
| `init`, `docs-init` | English by default; another language only when the user asks (an argument or a request in the same message). The language the user writes in is not such a request. |
| `biz-analysis` | the language of the task description (or of the answer to the no-parameter question) |
| `planning` | the language of `analysis.md`, or of the description when there is no analysis |
| `implement` | the language of the source file (or of the description) |
| `review`, `test`, `security` | the language of `plan.md`, else `analysis.md`, else the task description |
| `commit-pr` | chat and `log.md` in the user's language; commit, issue and PR text follow `git-rules.md`, English when it names no language |
| `explore` | the user's language (explanations, checkpoints, quizzes); paths, symbols and commands stay as they are |
| `checkers`, `docs`, `help` | no language rule of their own: the reply follows the conversation |
