# Workflow: project setup

Source: [IDEA.md](IDEA.md) (Polish notes). Skill and stage names are provisional; some skills do not exist yet. Diagrams use mermaid (GitHub renders them).

Once, at the start: `init` creates the skeleton. The skill `docs` writes the documents through an interview, in two rounds: work rules before MVP, system-shape decisions after MVP.

```mermaid
flowchart LR
    I["/ai-workflow:init<br/>.ai-flow/ skeleton"] --> P

    subgraph P["Before MVP"]
        direction TB
        P1["/ai-workflow:docs code-quality"]
        P2["/ai-workflow:docs git-rules"]
    end

    P --> M(["MVP<br/>work cycle from FLOW_CYCLE.md"])
    M --> S

    subgraph S["After MVP"]
        direction TB
        S1["/ai-workflow:docs architecture"]
        S2["/ai-workflow:docs deploy"]
    end
```

Why this order: code-quality and git-rules steer every step from the first commit. Architecture and deploy only make sense once there is something to describe.

See also: [work cycle](FLOW_CYCLE.md), [artifacts](ARTIFACTS.md).
