# Flow tracing

Load for tracing how something really happens: UI to persistence, HTTP request to API response, authentication to authorization, event publish and handling, a background job. The interactive side is in [trace-flow](../workflows/trace-flow.md).

## What to trace

From the entry point to the final effect, recording at each hop:

1. **Input**: where it enters (route, handler, command, event, UI action) with `path:line` and symbol.
2. **Files and symbols** in the order they run.
3. **Data transformations**: how the data changes shape (DTO mapping, parsing, serialization).
4. **Validation**: where and how input is checked.
5. **Business logic**: the decisions and rules applied.
6. **Persistence**: what is written or read, and where (table, collection, cache, file).
7. **External calls**: other services, queues, third-party APIs.
8. **Error handling**: what is caught, mapped, retried or lost at each hop.
9. **Final result**: response, state change, emitted event.

## How

1. Find the entry point from the Repository Map or by grep (route string, event name, command name). Several candidates: ask which one.
2. Follow calls by reading, hop by hop. At each hop, read the real called symbol; never assume from a name.
3. Where the code leaves the repo, uses reflection, a DI container, a message bus or generated code and the next hop cannot be seen, stop that branch and mark `unknown` at that hop. Never add a link the code does not contain.
4. Separate runtime behavior (seen in code) from architectural intent (docs, naming).
5. Flows touching several modules may split the unrelated branches (for example the async consumer) into read-only `Explore` subagents; the main thread merges and verifies.

## Diagram

Mermaid, only where it clarifies. `sequenceDiagram` for call order across components, `flowchart` for branching logic. Participants and messages are real symbols.

```mermaid
sequenceDiagram
    participant C as Client
    participant H as handler (path:line)
    participant S as service (path:line)
    C->>H: request
    H->>S: call
    S-->>H: result
```

The example shows the syntax only.

## Persist

[flow map](../templates/flow-map.md) to `.ai-flow/explore/flows/<flow-name>.md`, with the hop list, per-hop source and status, the commit verified at, and the unknown hops. Update `metadata.json`.
