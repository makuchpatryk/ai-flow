# AI Flow

A workflow framework for AI coding agents. It gives a project a repeatable cycle: business analysis, optional mocks, technical analysis, implementation, review and optional test and security audits. The agent asks questions one at a time (in Light, `biz-analysis` and `planning` may bundle up to 4 independent questions of one area), and every result is written to the repo next to a log.

Today it ships as a Claude Code plugin. The workflow and the files it creates do not depend on the agent.

> **Status: early.** The `init`, `docs-init`, `biz-analysis`, `planning`, `implement`, `review`, `test`, `security` and `commit-pr` skills exist, plus the helpers `checkers`, `docs`, `help` and `explore`. The rest of the flow is planned. See [docs/IDEA.md](docs/IDEA.md) (notes in Polish).

## Demo

<p align="center">
  <img src="https://github.com/makuchpatryk/ai-flow/releases/download/media/ai-flow-demo.gif" alt="AI Flow demo: init, business analysis, planning, implementation, review, test, security, docs and commit-pr" width="800">
</p>

Walkthrough of the full flow on a sample project (about 2 minutes, scripted). [Download the full-quality MP4](https://github.com/makuchpatryk/ai-flow/releases/download/media/ai-flow-demo.mp4).

## Work cycle

Each new task starts with business analysis. Dashed stages are optional. Review, tests and security say what must be fixed and send it back to technical analysis (`planning`), which writes a fix plan that `implement` executes. A small fix skips `planning`: `/ai-flow:implement <task folder> "<description>"` runs it as one step in the existing task.

Each stage ends with a ready-to-paste snippet for the next one and advises `/clear` first: all state is in the task folder, so the next stage does not need this session's history.

```mermaid
flowchart TD
    A["1. Business analysis"] --> B{"Mocks needed?"}
    B -->|yes| C["2. Design / mocks"]
    B -->|no| D
    C --> D["3. Technical analysis"]
    D --> E["4. Implementation"]
    E --> F["5. Review"]
    F -->|findings| D
    F -->|accepted| G{"Tests needed?"}
    G -->|yes| H["6. Tests"]
    G -->|no| S{"Security needed?"}
    H -->|gaps| D
    H -->|ok| S
    S -->|yes| SE["7. Security"]
    S -->|no| I
    SE -->|findings| D
    SE -->|ok| I["Commits and PR<br/>skill: commit-pr"]

    classDef optional stroke-dasharray: 5 5
    class C,H,SE optional
```

More diagrams: [work cycle](docs/workflow/cycle.md), [project setup](docs/workflow/setup.md), [where files go](docs/workflow/files.md), [skills and files](docs/workflow/skills.md).

## What it creates in your project

```text
.ai-flow/
├── INDEX.md          # index of everything under .ai-flow/
├── docs/             # architecture, code-quality, deploy, git-rules
└── tasks/
    └── 01-<task-name>/   # one numbered folder per task: biz-analysis, design,
                          # tech-analysis, implement, review, tests, security, each with a log.md
```

The agent's instruction file (`CLAUDE.md` in Claude Code) only points to `.ai-flow/INDEX.md`.

## Install

In Claude Code, inside your project:

```text
/plugin marketplace add makuchpatryk/ai-flow
/plugin install ai-flow@ai-flow
```

Then run `/ai-flow:init` to create `.ai-flow/` in the project.

The plugin hook that keeps checks (tests, lint, types) from running while `implement` is not done needs only bash.

## Tests

```bash
tests/run.sh
```

The static checks (plugin validate, skill lint, hook tests, shellcheck) cost no tokens; `shellcheck` is skipped when not installed locally (CI requires it); the model-based evals are described in `evals/README.md`.

Model-based evals run only on your machine, with your own login, and spend plan usage:

```bash
tests/evals.sh
```

Cost and cases are in `evals/README.md`. They are not run in CI.

## Release

Bump by PR, then tag:

1. Run the `Bump plugin version` workflow (Actions tab, `workflow_dispatch`) with `version` `X.Y.Z`. It opens a PR on branch `chore/bump-X.Y.Z` that sets `version` in `.claude-plugin/plugin.json`. It never pushes to `main`.
2. Merge the PR.
3. Tag the merge commit `vX.Y.Z` and push the tag. The `Check release tag` workflow fails when the tag differs from `plugin.json`; it writes nothing.

The bump workflow needs the repo setting Settings > Actions > General > "Allow GitHub Actions to create and approve pull requests". A PR opened with `GITHUB_TOKEN` does not start the `Tests` workflow: close and reopen it, or push an empty commit, when checks are required.

## Skills

Commands below are the Claude Code plugin form. `init`, `implement`, `commit-pr` and `docs-init` run only when you type the command (`/ai-flow:<name>`); Claude never starts them on its own. The other skills can also start from a matching sentence.

| Skill | Command | What it does | State |
| --- | --- | --- | --- |
| `init` | `/ai-flow:init` | Creates the `.ai-flow/` skeleton and the pointer in the instruction file | exists |
| `docs-init` | `/ai-flow:docs-init <mode>` | Writes project documents by interview. Modes: `architecture`, `code-quality`, `deploy`, `git-rules`, `all` | exists |
| `biz-analysis` | `/ai-flow:biz-analysis <description>` | Business analysis by interview: asks Deep or Light first, scans the app, asks numbered questions with rollback, optionally checks the result with a second model (`Skip` available), writes `analysis.md` | exists |
| `checkers` | `/ai-flow:checkers [<task folder>] [--checks tests,lint,types]` | Helper, not a stage: asks which checks to run (or takes `--checks`), runs them in the task's workspace (the worktree for a worktree run) and prints it, finds the commands in `code-quality.md` or the repo and runs each check in its own background subagent. Prints pass or failures with `file:line`. Run it after `implement` is done (a hook blocks it while implement runs). Never fixes anything, writes no file | exists |
| `docs` | `/ai-flow:docs [task folder \| path \| range \| commit \| branch]` | Helper, not a stage: checks changes against `.ai-flow/docs/` (a task folder: changes since its base, else uncommitted; or the given scope). Prints mismatches with `file:line`, the broken rule and why, plus an `Unsure` list. Names missing docs, never fixes anything, writes no file | exists |
| `help` | `/ai-flow:help [skill \| flow \| files]` | Helper, not a stage: prints the flow, the skills and where files go; with an argument only that skill's card, the flow or the file tree. Reads its content from the skills and `docs/workflow/` at run time. Asks nothing, writes no file | exists |
| `explore` | `/ai-flow:explore [intent \| topic \| path \| link]` | Helper, not a stage: helps understand, analyze and learn a repository. Discovery and Repository Map, analyses with Mermaid diagrams (architecture, modules, dependencies, trace flow, database, API and more), guided learning in three depths, quiz, open test, navigation. Needs `.ai-flow/`; writes only `.ai-flow/explore/` (knowledge) and `.ai-flow/internal-state/explore/` (progress), the rest of the repo is read-only | exists |
| `commit-pr` | `/ai-flow:commit-pr [<task folder>] [--no-pr]` | Last stage: follows `git-rules.md`, checks the task's GitHub issue (creates it if missing, after you confirm its text), commits (task logs included, so the working tree ends clean), pushes and opens a PR with `Closes #<n>`. Needs `gh` and a GitHub remote; with `--no-pr`, or when they are missing (one question), it only commits and pushes, with no issue and no PR. Never merges | exists |
| `planning` | `/ai-flow:planning <analysis.md path, report path, task folder or description>` | Technical analysis by interview: scans the repo, follows `.ai-flow/docs/`, asks numbered questions with rollback, compares an independent plan from a second model (optional, `Skip`), writes `plan.md`, Deep or Light (an analysis conflict can be accepted and is planned as a risk). Also plans the open findings of review, test and security reports into `fix-<sources>-<n>.md` (second model optional) | exists |
| `implement` | `/ai-flow:implement <plan file, task folder or description>` | Implements `[ ]` steps one at a time from `plan.md` or a fix plan `fix-*.md` (a plain description is done as one step, `<task folder> "<description>"` adds one such step to an existing task with no plan; reports are refused and sent to `planning`): asks workspace and stop mode, never runs checks (a lock in `.ai-flow/internal-state/locks/` and a plugin hook block them until the run is done; run `/ai-flow:checkers` afterwards), logs numbered steps with rollback, follows `.ai-flow/docs/`, asks last whether to show a Headroom report, only when the Headroom tool exists (tokens and cost without and with Headroom, cache included, and the total saved), never commits | exists |
| `review` | `/ai-flow:review [task folder] [paths] [repo]` | Reviews the changes since the task's base (uncommitted when there is none), given paths or the whole repo (`repo`) against the task and `.ai-flow/docs/`, asks when unsure, writes `review.md` with high / medium / nice to have findings and a fix list for `planning`. Never edits code | exists |
| `security` | `/ai-flow:security [task folder] [paths] [repo]` | Audits the changes since the task's base (uncommitted when there is none), given paths or the whole repo (`repo`) for secrets and env, data leaks, auth, injection, frontend, backend, infrastructure and supply chain. Asks when unsure, runs only installed scanners, writes `security.md` with High / Medium / Nice to have findings and a fix list for `planning`. Never edits code, never prints a secret | exists |
| `test` | `/ai-flow:test [task folder] [paths] [repo]` | Audits whether the changes since the task's base (uncommitted when there is none), given paths or the whole repo (`repo`) are tested well: finds missing and weak tests, says where unit, integration and e2e tests fit, runs only listed test commands, writes `tests.md` with High / Medium / Nice to have gaps, each with a test contract, and a fix list for `planning`. Never edits code or tests | exists |

Suggested setup: run `init`, then `docs-init code-quality` and `docs-init git-rules` before the MVP, and `docs-init architecture` and `docs-init deploy` after it.

Which skill writes in which language is in [docs/workflow/skills.md](docs/workflow/skills.md#language-per-skill).

## Rules of work

- The agent asks one question per call, until nothing is unclear. In Light, `biz-analysis` and `planning` may bundle up to 4 independent questions of one area in one call; Deep stays one per call.
- Every stage writes its result and a `log.md` into the task folder.
- Commits and PRs go through the `commit-pr` skill, which follows the project's `.ai-flow/docs/git-rules.md`.

## Repo layout

| Path | Content |
| --- | --- |
| `skills/` | Plugin skills (`init`, `docs-init`, `biz-analysis`, `planning`, `implement`, `review`, `test`, `security`, `commit-pr`, `checkers`, `docs`, `help`, `explore`) |
| `skills/_shared/` | Rules shared by several skills (log, task folder, workspace, audit rounds, interview, second model, rollback), linked from each `SKILL.md`; not a skill |
| `skills/<name>/references/` | Parts of a skill read only on their path (`planning` fix plan, `test` contract, `implement` rollback and resume, `explore` procedures) |
| `hooks/` | Plugin hook `block-checks.sh` (`hooks.json`): blocks checks while an `implement` run is not done |
| `docs/` | Notes (`IDEA.md`) and workflow docs (`workflow/`) |
| `specs/` | Specs for building the framework itself |
| `libs/` | Instructions for connecting helper tools: Headroom, Jev router, Caveman, Graphify |
