# Trace flow (interactive)

Follow one real flow through the layers and explain it. The procedure for reading and recording the flow is [flow-tracing](../references/flow-tracing.md); this file is how it is run with the user.

## Entry conditions

The user names a flow ("login", "what happens when I save an order", "how the job runs") or picks one from the discovered flows list. Repository Knowledge exists.

## Required context

The Repository Map (entry points), any saved `flows/<name>.md` and its freshness, the working language and depth.

## Steps

1. **Resolve the flow** to a real entry point (route, command, event, UI action). Ambiguous: one `AskUserQuestion` with 2-4 candidates found in the repo. Not found: say so, never invent a flow.
2. **Reuse or retrace.** A saved flow whose source files are unchanged since the verified commit is reused; stale hops are re-read.
3. **Trace** hop by hop as in [flow-tracing](../references/flow-tracing.md): input, files and symbols, transformations, validation, business logic, persistence, external calls, error handling, result. Mark hops that cannot be followed `unknown`.
4. **Explain at the chosen depth**: Overview = the chain of components; Detailed = files, symbols and data shape per hop; Deep Dive = edge cases and failure paths ([deep-dive](deep-dive.md)).
5. **Diagram** with Mermaid (`sequenceDiagram` or `flowchart`) where it improves understanding.
6. **End of stage** as in [guided-learning](guided-learning.md): summary, key files, connections, checkpoint, `AskUserQuestion` menu (for example `Trace the error path`, `Quiz on this flow`, `Next topic`).

## Output

The traced flow with per-hop `path:line`, the diagram, the unknown hops and the status of each claim (`confirmed` or `inference`).

## Persistence

`.ai-flow/explore/flows/<flow-name>.md` ([flow map](../templates/flow-map.md)) with source, symbol, status and the commit verified at; `metadata.json` updated; the checkpoint and the topic in `progress.yaml` as usual.

## Exit conditions

The user moves on, goes deeper, or starts a quiz. A partial trace is stated as partial.
