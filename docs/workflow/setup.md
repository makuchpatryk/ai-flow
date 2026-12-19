# Project setup

Once, at the start: `init` creates the skeleton. The skill `docs-init` writes the documents through an interview, in two rounds: work rules before MVP, system-shape decisions after MVP.

```mermaid
flowchart LR
    I["/ai-flow:init<br/>.ai-flow/ skeleton"] --> P

    subgraph P["Before MVP"]
        direction TB
        P1["/ai-flow:docs-init code-quality"]
        P2["/ai-flow:docs-init git-rules"]
    end

    P --> M(["MVP<br/>work cycle (cycle.md)"])
    M --> S

    subgraph S["After MVP"]
        direction TB
        S1["/ai-flow:docs-init architecture"]
        S2["/ai-flow:docs-init deploy"]
    end
```

Why this order: code-quality and git-rules steer every step from the first commit. Architecture and deploy only make sense once there is something to describe.

See also: [cycle](cycle.md), [files](files.md).
