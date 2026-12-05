# Files of a task

Everything produced while working on a task goes to `.ai-flow/tasks/`. Each task has its own numbered folder. Inside it, each stage has its own folder with a main file and a `log.md`, where that stage's logs are kept.

Which skill writes which file: [skills.md](skills.md).

## Structure

```text
.ai-flow/
├── INDEX.md                 # index of everything under .ai-flow/
├── docs/                    # project documents: architecture, code-quality, deploy, git-rules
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
    │   ├── implementation/
    │   │   └── log.md       # numbered steps S<n> with files and snapshot (rollback), events; checkboxes live in the plan, tech-analysis/plan.md or fix-*.md
    │   ├── review/
    │   │   ├── review.md    # rounds with R<n> findings (important, minor, cosmetic), fix list as [ ] items for planning, verdict
    │   │   └── log.md
    │   ├── tests/           # optional
    │   │   ├── tests.md     # rounds with TST<n> gaps (High, Medium, Nice to have) and test contracts, fix list as [ ] items for planning, verdict
    │   │   └── log.md
    │   ├── security/        # optional
    │   │   ├── security.md  # rounds with SEC<n> findings (High, Medium, Nice to have), fix list as [ ] items for planning, verdict
    │   │   └── log.md
    │   └── commit-pr/
    │       └── log.md       # issue found or created, commits, PR URL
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
