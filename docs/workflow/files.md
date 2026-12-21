# Files of a task

Everything produced while working on a task goes to `.ai-flow/tasks/`. Each task has its own numbered folder. Inside it, each stage has its own folder with a main file and a `log.md`, where that stage's logs are kept.

Which skill writes which file: [skills.md](skills.md).

## Structure

```text
.ai-flow/
├── INDEX.md                 # index of everything under .ai-flow/
├── docs/                    # project documents: architecture, code-quality, deploy, git-rules
├── explore/                 # written by `explore`: repository knowledge (repository-profile.md, architecture/, flows/, database/schema.md, metadata.json), may be committed
├── internal-state/          # machine state of the framework, git-ignored by its own .gitignore, not linked from INDEX.md
│   ├── scans/               # scan cache of `planning` and `biz-analysis`: <task>-<skill>.md with head: <sha>, files: and the confirmed summary
│   ├── locks/
│   │   └── implement-<session_id>.lock  # exists only while an implement run is not done; the hook blocks checks while it exists
│   └── explore/             # written by `explore`: progress.yaml (learning progress), history.md, session-checkpoint.yaml; personal
└── tasks/
    ├── 01-<task-name>/
    │   ├── biz-analysis/
    │   │   ├── analysis.md  # business analysis
    │   │   └── log.md
    │   ├── design/          # optional
    │   │   ├── ...          # mocks, e.g. from Claude Design
    │   │   └── log.md
    │   ├── tech-analysis/
    │   │   ├── plan.md      # technical analysis and steps
    │   │   ├── fix-<sources>-<n>.md  # fix plan from review/test/security findings, steps cite finding ids
    │   │   └── log.md
    │   ├── implement/
    │   │   └── log.md       # numbered steps S<n> with files and snapshot (rollback), events; checkboxes live in the plan, tech-analysis/plan.md or fix-*.md
    │   ├── review/
    │   │   ├── review.md    # rounds with R<n> findings (high, medium, nice to have), fix list as [ ] items for planning, verdict
    │   │   └── log.md
    │   ├── tests/           # optional
    │   │   ├── tests.md     # rounds with TST<n> gaps (High, Medium, Nice to have) and test contracts, fix list as [ ] items for planning, verdict
    │   │   └── log.md
    │   ├── security/        # optional
    │   │   ├── security.md  # rounds with SEC<n> findings (High, Medium, Nice to have), fix list as [ ] items for planning, verdict
    │   │   └── log.md
    │   └── commit-pr/
    │       ├── info.md      # the task's GitHub issue, `issue: #<n> <url>`; the only place the number is stored
    │       └── log.md       # issue found or created, branch, the planned commits, push and PR (written before the commits, no hash or URL)
    ├── 02-<task-name>/
    │   └── ...              # same structure
    └── 03-<task-name>/
        └── ...
```

A stage folder is created when the stage starts. A skipped optional stage leaves no folder. `INDEX.md` indexes all of `.ai-flow/`, including all tasks. A new task gets the next number and the same structure.

## Log

Every `log.md` uses the same table layout:

| Date and time | Stage | Event or decision | Result |
| --- | --- | --- | --- |
|  |  |  |  |

A row is written right after its event; the file is created with the header when the first row is written. `Q<n>`, `S<n>`, `R<n>`, `TST<n>` and `SEC<n>` are in the event text and identify the question, step or finding. Logs written with an older layout (an `Id` first column) keep it and are not migrated: new rows are appended in that file's own layout, with the `Id` cell left empty. The shared rule the skills follow is [skills/_shared/log.md](../../skills/_shared/log.md).

The GitHub issue of the task is not repeated in the logs or in `plan.md`. It is stored only in `commit-pr/info.md`, as the line `issue: #<n> <url>`.

## Worktree runs

When `implement` works in a worktree, the worktree becomes the workspace for the code and for the task folder. The row `Decision: workspace` in `implement/log.md` records `worktree <absolute path> (<branch>)` and is written before the copy, so the main checkout copy of the log always has it; the row `base: <sha>` (the `HEAD` at that moment, written once per task) follows it and is written before the copy too. `implement` then copies the whole task folder and the missing `.ai-flow/docs/` files into the same relative paths of the worktree (never `internal-state/`; the lock stays in the main checkout). From then on `planning`, `review`, `test`, `security`, `docs`, `checkers` and `commit-pr` read the row from the task folder they are given and read and write the worktree copy; the copy in the main checkout is stale until the branch is merged. A recorded worktree path that no longer exists stops the skill, which never falls back to the main checkout.
