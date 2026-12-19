# Architecture analysis

Load for questions about the overall architecture, layers, boundaries and how parts communicate.

## What to produce

- **Style**: the architectural style the code shows (layered, modular monolith, services, event-driven, plugin, pipeline and so on). Name a pattern such as Clean Architecture or DDD only with cited evidence (folder roles plus dependency direction plus naming in code); otherwise `inference` or `unknown`.
- **Layers and responsibilities**: only layers that exist in this project. Per layer: what it owns, with `path` and key symbols.
- **Module boundaries**: where each boundary is (package, folder, public entry file, exported interface) and whether the code respects it.
- **Communication**: how modules talk (direct calls, interfaces, events, queues, HTTP, shared database), with the call sites.
- **Data ownership**: which module owns which data.
- **Weaknesses and inconsistencies**: a confirmed problem (cited code that violates a boundary or the docs) is kept apart from a design concern (a risk worth checking, labeled `inference`).

## How

1. Start from the Repository Map and the entry points.
2. Read the public surface of each module (index/exports, interfaces, route tables) before internals.
3. Check dependency direction by following imports from a few representative files per module; for a full check use [dependency-analysis](dependency-analysis.md).
4. Compare with `README`, `docs/`, ADRs and `.ai-flow/docs/architecture.md`; report mismatches.
5. Several independent modules: analyze them in parallel read-only `Explore` subagents; merge and verify cited paths in the main thread.

## Diagram

Add a Mermaid `flowchart` of modules and their dependency direction when it helps. Build it only from confirmed imports and calls; mark inferred edges with a dashed arrow and a note.

```mermaid
flowchart LR
    api["api (src/api)"] --> service["service (src/service)"]
    service --> repo["repo (src/repo)"]
    service -.-> queue["queue (inference)"]
```

The example only shows the syntax; real diagrams use real module names.

## Persist

`architecture/overview.md` (style, layers, boundaries, weaknesses, with source and commit per finding) and `metadata.json`. Learning side: topic `architecture` in `progress.yaml` only when the user went through it in a learning stage.
