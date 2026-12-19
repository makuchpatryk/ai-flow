# Deep dive

The third learning depth for one topic: internals, edge cases, error handling, architectural decisions, trade-offs and potential problems.

## Entry conditions

A topic exists (a module, flow, mechanism or file) and the user asked to go deeper, or picked Deep Dive. It can start from [guided-learning](guided-learning.md) or from a direct request.

## Required context

The topic's existing notes in `.ai-flow/explore/` (Overview and Detailed material), the freshness status of its source files, the current checkpoint.

## Steps

1. Re-read the topic's source files if the freshness check marked them stale.
2. Go through the implementation internals: read the actual functions, not only signatures. Cite `path:line` and symbols.
3. Cover, as far as the code shows them:
   - **Edge cases**: empty, null, large, concurrent, repeated input; what the code does.
   - **Error handling**: what fails, where it is caught or lost, what the caller sees.
   - **Decisions and trade-offs**: why it likely looks like this; evidence from commits (`git log -S`, `git blame` reading only), ADRs or comments is `confirmed`, a guess about intent is `inference`.
   - **Potential problems**: confirmed bugs or smells (cited) kept apart from concerns (`inference`).
4. Use [flow-tracing](../references/flow-tracing.md) or [dependency analysis](../references/dependency-analysis.md) for the parts that need them; independent parts may go to parallel read-only `Explore` subagents, merged and verified in the main thread.
5. End the stage as in [guided-learning](guided-learning.md): summary, key files, connections, checkpoint, `AskUserQuestion` menu.

## Output

A detailed explanation with cited code, a Mermaid diagram where it helps, and a short list of open questions marked `unknown`.

## Persistence

`progress.yaml`: depth reached for the topic = `deep`. Repository findings that are new go to `.ai-flow/explore/` with source, status and commit. Checkpoint updated.

## Exit conditions

The user goes back up a level, moves to another topic, or asks for a quiz. Jumping away does not mark the topic done.
