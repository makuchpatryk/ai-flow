# Skills and files

Which skill reads and writes which file. The diagram shows the main flow only: each stage and the file it produces, with the work loop back to implementation. Full stage order: [cycle.md](cycle.md). Folder layout: [files.md](files.md).

Solid arrow = produces. Dotted arrow = reads or is used by. Dashed return arrow = sends work back to implementation. Dashed border = optional. `init` and `docs` are not drawn; the table has their reads and writes.

```mermaid
flowchart TD
    biz["biz-analysis"] --> analysis[/"biz-analysis/<br/>analysis.md"/]
    analysis -.-> plan
    design[/"design/<br/>mocks"/] -.-> plan
    plan["planning"] --> planMd[/"tech-analysis/<br/>plan.md"/]
    planMd -.-> impl

    impl["implementation"] --> code[/"code"/]
    impl --> implLog[/"implementation/<br/>log.md"/]

    code -.-> rev["review"]
    code -.-> test["test"]
    code -.-> sec["security"]

    rev --> revMd[/"review/<br/>review.md"/]
    test --> testMd[/"tests/<br/>tests.md"/]
    sec --> secMd[/"security/<br/>security.md"/]

    revMd -. "comments" .-> impl
    testMd -. "failures" .-> impl
    secMd -. "findings" .-> impl

    code -.-> cp["commit-pr"]
    cp --> prOut[/"commits + PR"/]
    cp --> cpLog[/"commit-pr/<br/>log.md"/]

    docs[/"docs/<br/>architecture, code-quality, git-rules"/] -.-> plan & impl & rev & test & cp

    classDef optional stroke-dasharray: 5 5
    class design,test,sec optional
```

| Skill | State | Reads | Writes |
| --- | --- | --- | --- |
| `init` | exists | `.ai-flow/INDEX.md` (existence only), `CLAUDE.md` if present | `.ai-flow/INDEX.md`, `.ai-flow/docs/.gitkeep`, `.ai-flow/tasks/.gitkeep`, `CLAUDE.md` |
| `docs` | exists | `.ai-flow/INDEX.md` (existence only), the target file if it exists, other `docs/` files (existence only) | `.ai-flow/docs/architecture.md`, `code-quality.md`, `deploy.md`, `git-rules.md` |
| `biz-analysis` | exists | the user's answers, the project for the app scan (`README`, `CLAUDE.md`, `.ai-flow/docs/`, `specs/`, `docs/`, code) | `biz-analysis/analysis.md`, `log.md` |
| `planning` | exists | `biz-analysis/analysis.md`, `design/`, `.ai-flow/docs/` (architecture, code-quality, deploy), the repo (repo scan), the user's answers | `tech-analysis/plan.md`, `log.md` |
| `implementation` | exists | any file with `[ ]` steps (`tech-analysis/plan.md`, and on a return loop `review/review.md`, `tests/tests.md`, `security/security.md`) or a description, `.ai-flow/docs/` (all files), the code the steps touch | code and tests, ticked steps in the source file, `implementation/log.md` |
| `review` | exists | uncommitted changes, the named paths or the whole repo (`repo`), the task folder (`tech-analysis/plan.md`, `biz-analysis/analysis.md`, `implementation/log.md`), `.ai-flow/docs/` (all files), the user's answers | `review/review.md`, `log.md` |
| `test` | exists | uncommitted changes, the named paths or the whole repo (`repo`) with the tests that target them, the task folder (`tech-analysis/plan.md`, `biz-analysis/analysis.md`, `implementation/log.md`), `.ai-flow/docs/` (all files), manifests and test config, the user's answers | `tests/tests.md`, `log.md` |
| `security` | exists | uncommitted changes, the named paths or the whole repo (`repo`), the task folder (`tech-analysis/plan.md`, `biz-analysis/analysis.md`, `implementation/log.md`), `.ai-flow/docs/` (all files), stack files (manifests, env examples, Dockerfile, CI, framework config), the user's answers | `security/security.md`, `log.md` |
| `commit-pr` | exists | `git-rules.md`, `tech-analysis/plan.md` (task and issue number), code changes | commits, open PR, a GitHub issue if none exists, issue number in `tech-analysis/plan.md`, `commit-pr/log.md` |

Every stage skill also appends to the `log.md` in its own stage folder.

`commit-pr` stops if `git-rules.md` is missing and proposes `/ai-workflow:docs git-rules`. It takes the issue number from `tech-analysis/plan.md` and checks it with `gh issue view`, or searches with `gh issue list --search`. If no issue exists, it creates one with `gh issue create` from the task. Then it commits per `git-rules.md`, pushes and opens the PR with `Closes #<n>`. It never merges.

`implementation` asks where to work (feature branch, worktree or current branch), which checks to run (tests, lint, types) and how often to stop. It numbers every step `S<n>` in `implementation/log.md` with its files and a snapshot, so `cofnij do S<n>` restores the files of later steps. It never commits. It ends with a summary, a Headroom savings report and snippets for review, test, security and `commit-pr`.

`review` takes the uncommitted changes, the paths it is given, or the whole repo with the word `repo`, takes the workspace from `implementation/log.md` and asks which checks to run. It judges the code against the task and `.ai-flow/docs/`, asks when unsure, and writes findings grouped as important, minor and cosmetic as `R<n>` items. The user picks which become `[ ]` items; `implementation` fixes those. A new run appends `## Round <n>` to `review/review.md`. It never edits code.

`test` takes the uncommitted changes, the paths it is given, or the whole repo with the word `repo`, and the tests that target them. It takes the workspace from `implementation/log.md`, asks which checks to run (existing unit tests, coverage only if the tool is installed) and audits business logic, error paths, contracts, data, integrations, user flows, regressions and the quality of existing tests. It writes gaps grouped as High, Medium and Nice to have as `TST<n>` items, each with a kind (`missing` or `weak`), a type (unit, integration, e2e) and a test contract, plus a `Type map` of where integration and e2e tests fit. The user picks which become `[ ]` items; `implementation` writes those tests. A new run appends `## Round <n>` to `tests/tests.md`. It never edits code or tests and never runs device, browser or network tests.

`security` takes the uncommitted changes, the paths it is given, or the whole repo with the word `repo`. It takes the workspace from `implementation/log.md`, discovers the stack and attack surface, walks the areas that apply (secrets and env, data leaks, auth, authorization, injection, frontend, backend, infrastructure, supply chain and CI) and offers only the scanners that are already installed. It writes findings grouped as High, Medium and Nice to have as `SEC<n>` items, with unverifiable settings as plain bullets. The user picks which become `[ ]` items; `implementation` fixes those. A new run appends `## Round <n>` to `security/security.md`. It never edits code, never contacts hosted systems and never prints a secret.

`design/` has no skill: mocks come from outside, for example Claude Design.
