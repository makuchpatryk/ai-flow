# Workflow: where things go

Source: [IDEA.md](IDEA.md) (Polish notes). Skill and stage names are provisional; some skills do not exist yet. Diagrams use mermaid (GitHub renders them).

Everything produced while working on a task goes to `.ai-flow/tasks/`. Each task has its own numbered folder. Inside it, each stage has its own folder with a main file and a `log.md`, where that stage's logs are kept.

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
    │   │   └── log.md
    │   ├── implementation/
    │   │   └── log.md       # progress and events; step checkboxes live in tech-analysis/plan.md
    │   ├── review/
    │   │   ├── review.md    # comments or approval
    │   │   └── log.md
    │   └── tests/           # optional
    │       ├── tests.md     # test and lint results
    │       └── log.md
    ├── 02-<task-name>/
    │   └── ...              # same structure
    └── 03-<task-name>/
        └── ...
```

A stage folder is created when the stage starts. A skipped optional stage leaves no folder.

## Stage, folder and files

```mermaid
flowchart TB
    ROOT[".ai-flow/"] --> IDX["INDEX.md<br/>links to everything under .ai-flow/"]
    ROOT --> DOCS["docs/<br/>code-quality.md, architecture.md,<br/>deploy.md, git-rules.md"]
    ROOT --> TASKS["tasks/<br/>one folder per task"]

    TASKS --> T1
    TASKS --> T2["02-task-name/<br/>same structure as 01"]
    TASKS --> T3["03-task-name/<br/>...and so on"]

    subgraph T1["01-task-name/"]
        A["biz-analysis/<br/>analysis.md, log.md"]
        C["design/<br/>mocks, log.md"]
        D["tech-analysis/<br/>plan.md, log.md"]
        E["implementation/<br/>log.md"]
        F["review/<br/>review.md, log.md"]
        G["tests/<br/>tests.md, log.md"]
        A --> C --> D --> E --> F --> G
    end

    classDef optional stroke-dasharray: 5 5
    class C,G optional
```

Dashed border on a node = optional stage. `INDEX.md` is the index of all of `.ai-flow/`, including all tasks. A new task gets the next number and the same structure.

## Log

Every `log.md` uses the same table layout:

| Date and time | Stage | Event or decision | Result |
| --- | --- | --- | --- |
|  |  |  |  |

See also: [work cycle](FLOW_CYCLE.md), [setup](SETUP.md).
