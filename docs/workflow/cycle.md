# Work cycle

Every new item starts with business analysis. Mocks, tests and security are optional. Review, tests and security send findings back to technical analysis (`planning`), which writes a fix plan that `implement` executes. A small fix skips `planning`: `/ai-flow:implement <task folder> "<description>"` adds one step to the task.

```mermaid
flowchart TD
    A["1. Business analysis<br/>skill: biz-analysis"] -->|biz spec| B{"Mocks needed?"}
    B -->|yes| C["2. Design / mocks<br/>e.g. Claude Design"]
    B -->|no| D
    C -->|"mocks in tasks/NN/design/"| D["3. Technical analysis<br/>skill: planning"]
    D -->|tech spec| E["4. Implementation<br/>skill: implement"]
    E -->|code + implement/log.md| F["5. Review<br/>skill: review"]
    F -->|"findings"| D
    F -->|accepted| G{"Tests needed?"}
    G -->|yes| H["6. Tests<br/>skill: test"]
    G -->|no| S{"Security needed?"}
    H -->|"gaps"| D
    H -->|ok| S
    S -->|yes| SE["7. Security<br/>skill: security"]
    S -->|no| I
    SE -->|"findings"| D
    SE -->|ok| I["8. Commits and PR<br/>skill: commit-pr"]

    classDef optional stroke-dasharray: 5 5
    class C,H,SE optional
```

Legend: dashed border = optional stage. Plugin skills that exist for now: `init`, `docs-init`, `biz-analysis`, `planning`, `implement`, `review`, `test`, `security`, `commit-pr`, and the helpers `checkers`, `docs`, `help` and `explore` (outside the stages). While `implement` runs, a hook blocks checks; `checkers` runs after it.

Stage 8 (`commit-pr`) opens the PR with `gh` and needs a GitHub remote. With `--no-pr`, or when `gh` or the remote is missing (one question), it commits and pushes only: no issue, no PR; the user opens the PR by hand where needed.

## Question rule

At every stage Claude asks with `AskUserQuestion`, one question per call, until nothing is unclear. In Light, `biz-analysis` and `planning` may bundle up to 4 independent questions of one area in one call (each its own `Q<n>`); Deep stays one per call.

## Fresh session per stage

Stages that end with a next-stage snippet (`biz-analysis`, `planning`, `implement`, `review`, `test`, `security`) advise `/clear` before it. All state is in the task folder, so a new stage does not need the history of the previous one, and each skill's instructions stay out of the next session. The advice is optional; the snippet works either way. A stopped `implement` run gets no such advice with its resume snippet.

See also: [setup](setup.md), [files](files.md), [skills](skills.md).
